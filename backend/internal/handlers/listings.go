package handlers

import (
	"errors"
	"fmt"
	"mime/multipart"
	"net/http"
	"path/filepath"
	"strconv"
	"strings"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
	"github.com/lenouveaucoin/backend/internal/models"
	"gorm.io/gorm"
)

// ────────────────────────────────────────────────────────────────
//  DTOs
// ────────────────────────────────────────────────────────────────

type createListingRequest struct {
	CategoryID  string  `form:"category_id"  binding:"required,uuid"`
	Title       string  `form:"title"        binding:"required,min=2,max=200"`
	Description string  `form:"description"  binding:"required,min=2"`
	Price       float64 `form:"price"        binding:"gte=0"`
	Currency    string  `form:"currency"`
	City        string  `form:"city"         binding:"omitempty,max=100"`
	PostalCode  string  `form:"postal_code"  binding:"omitempty,max=10"`
}

type listingDTO struct {
	ID          uuid.UUID            `json:"id"`
	Title       string               `json:"title"`
	Description string               `json:"description"`
	Price       float64              `json:"price"`
	Currency    string               `json:"currency"`
	City        string               `json:"city"`
	PostalCode  string               `json:"postal_code"`
	Status      models.ListingStatus `json:"status"`
	Category    *models.Category     `json:"category,omitempty"`
	User        *userPayload         `json:"user,omitempty"`
	Images      []models.ListingImage `json:"images"`
	CreatedAt   string               `json:"created_at"`
}

type listingsPage struct {
	Items []listingDTO `json:"items"`
	Page  int          `json:"page"`
	Limit int          `json:"limit"`
	Total int64        `json:"total"`
}

// ────────────────────────────────────────────────────────────────
//  Public: list & detail
// ────────────────────────────────────────────────────────────────

// ListListings — GET /api/listings
//
// Query params:
//
//	q           full-text query
//	category    category slug or uuid
//	city        exact match
//	min_price   float
//	max_price   float
//	page, limit pagination (default 1 / 20, max 50)
func (s *Server) ListListings(c *gin.Context) {
	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	if page < 1 {
		page = 1
	}
	limit, _ := strconv.Atoi(c.DefaultQuery("limit", "20"))
	if limit < 1 || limit > 50 {
		limit = 20
	}
	offset := (page - 1) * limit

	q := strings.TrimSpace(c.Query("q"))
	city := strings.TrimSpace(c.Query("city"))
	cat := strings.TrimSpace(c.Query("category"))
	minPrice, _ := strconv.ParseFloat(c.Query("min_price"), 64)
	maxPrice, _ := strconv.ParseFloat(c.Query("max_price"), 64)

	tx := s.DB.Model(&models.Listing{}).
		Preload("Category").
		Preload("Images").
		Preload("User").
		Where("status = ?", models.ListingStatusActive)

	if q != "" {
		// FTS with the 'french' config — plainto_tsquery is safe (no injection).
		rank := "ts_rank(search_vector, plainto_tsquery('french', ?))"
		tx = tx.Where("search_vector @@ plainto_tsquery('french', ?)", q).
			Order(gorm.Expr(rank+" DESC", q))
	} else {
		tx = tx.Order("created_at DESC")
	}
	if city != "" {
		tx = tx.Where("city ILIKE ?", "%"+city+"%")
	}
	if cat != "" {
		if id, err := uuid.Parse(cat); err == nil {
			tx = tx.Where("category_id = ?", id)
		} else {
			tx = tx.Joins("JOIN categories ON categories.id = listings.category_id").
				Where("categories.slug = ?", cat)
		}
	}
	if minPrice > 0 {
		tx = tx.Where("price >= ?", minPrice)
	}
	if maxPrice > 0 {
		tx = tx.Where("price <= ?", maxPrice)
	}

	var total int64
	if err := tx.Count(&total).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "count_failed"})
		return
	}

	var rows []models.Listing
	if err := tx.Offset(offset).Limit(limit).Find(&rows).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "query_failed"})
		return
	}

	items := make([]listingDTO, 0, len(rows))
	for _, r := range rows {
		items = append(items, toListingDTO(r))
	}
	c.JSON(http.StatusOK, listingsPage{
		Items: items, Page: page, Limit: limit, Total: total,
	})
}

// GetListing — GET /api/listings/:id
func (s *Server) GetListing(c *gin.Context) {
	id, err := uuid.Parse(c.Param("id"))
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "bad_id"})
		return
	}
	var l models.Listing
	if err := s.DB.
		Preload("Category").
		Preload("Images").
		Preload("User").
		First(&l, "id = ?", id).Error; err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			c.JSON(http.StatusNotFound, gin.H{"error": "not_found"})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": "query_failed"})
		return
	}
	c.JSON(http.StatusOK, toListingDTO(l))
}

// ────────────────────────────────────────────────────────────────
//  Protected: create / delete / mine
// ────────────────────────────────────────────────────────────────

// CreateListing — POST /api/listings   (multipart, field "images" for photos)
func (s *Server) CreateListing(c *gin.Context) {
	uid, ok := userIDFromCtx(c)
	if !ok {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "unauthorized"})
		return
	}

	var req createListingRequest
	if err := c.ShouldBind(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "validation", "details": err.Error()})
		return
	}

	catID, err := uuid.Parse(req.CategoryID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "bad_category_id"})
		return
	}

	// Validate category exists
	var cat models.Category
	if err := s.DB.First(&cat, "id = ?", catID).Error; err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "unknown_category"})
		return
	}

	currency := strings.ToUpper(strings.TrimSpace(req.Currency))
	if currency == "" {
		currency = "EUR"
	}

	l := models.Listing{
		UserID:      uid,
		CategoryID:  catID,
		Title:       strings.TrimSpace(req.Title),
		Description: strings.TrimSpace(req.Description),
		Price:       req.Price,
		Currency:    currency,
		City:        strings.TrimSpace(req.City),
		PostalCode:  strings.TrimSpace(req.PostalCode),
		Status:      models.ListingStatusActive,
	}
	if err := s.DB.Create(&l).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "create_failed"})
		return
	}

	// Handle uploaded images (optional)
	form, err := c.MultipartForm()
	if err == nil && form != nil {
		files := form.File["images"]
		for i, fh := range files {
			url, err := s.saveUpload(fh)
			if err != nil {
				c.JSON(http.StatusInternalServerError, gin.H{
					"error": "upload_failed", "details": err.Error(),
				})
				return
			}
			if err := s.DB.Create(&models.ListingImage{
				ListingID: l.ID,
				URL:       url,
				Position:  i,
			}).Error; err != nil {
				c.JSON(http.StatusInternalServerError, gin.H{"error": "image_save_failed"})
				return
			}
		}
	}

	// Reload with relations for response
	s.DB.Preload("Category").Preload("Images").Preload("User").First(&l, "id = ?", l.ID)
	c.JSON(http.StatusCreated, toListingDTO(l))
}

// DeleteListing — DELETE /api/listings/:id
func (s *Server) DeleteListing(c *gin.Context) {
	uid, ok := userIDFromCtx(c)
	if !ok {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "unauthorized"})
		return
	}
	id, err := uuid.Parse(c.Param("id"))
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "bad_id"})
		return
	}

	var l models.Listing
	if err := s.DB.First(&l, "id = ?", id).Error; err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			c.JSON(http.StatusNotFound, gin.H{"error": "not_found"})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": "query_failed"})
		return
	}
	if l.UserID != uid {
		c.JSON(http.StatusForbidden, gin.H{"error": "not_owner"})
		return
	}
	if err := s.DB.Delete(&l).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "delete_failed"})
		return
	}
	c.JSON(http.StatusOK, gin.H{"deleted": id})
}

// MyListings — GET /api/users/me/listings
func (s *Server) MyListings(c *gin.Context) {
	uid, ok := userIDFromCtx(c)
	if !ok {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "unauthorized"})
		return
	}
	var rows []models.Listing
	if err := s.DB.
		Preload("Category").
		Preload("Images").
		Where("user_id = ?", uid).
		Order("created_at DESC").
		Find(&rows).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "query_failed"})
		return
	}
	items := make([]listingDTO, 0, len(rows))
	for _, r := range rows {
		items = append(items, toListingDTO(r))
	}
	c.JSON(http.StatusOK, gin.H{"items": items, "total": len(items)})
}

// ────────────────────────────────────────────────────────────────
//  Helpers
// ────────────────────────────────────────────────────────────────

func toListingDTO(l models.Listing) listingDTO {
	dto := listingDTO{
		ID:          l.ID,
		Title:       l.Title,
		Description: l.Description,
		Price:       l.Price,
		Currency:    l.Currency,
		City:        l.City,
		PostalCode:  l.PostalCode,
		Status:      l.Status,
		Category:    l.Category,
		Images:      l.Images,
		CreatedAt:   l.CreatedAt.Format("2006-01-02T15:04:05Z07:00"),
	}
	if l.User != nil {
		u := userPayload{ID: l.User.ID, Email: l.User.Email, Name: l.User.Name}
		dto.User = &u
	}
	return dto
}

// saveUpload persists a multipart file under <UploadDir>/<uuid>.<ext>
// and returns the public URL.
func (s *Server) saveUpload(fh *multipart.FileHeader) (string, error) {
	// Validate mime
	allowed := s.cfg.Upload.AllowedTypes
	if len(allowed) > 0 {
		ok := false
		for _, t := range allowed {
			if fh.Header.Get("Content-Type") == t {
				ok = true
				break
			}
		}
		if !ok {
			return "", fmt.Errorf("unsupported_content_type: %s", fh.Header.Get("Content-Type"))
		}
	}

	// Validate size
	maxBytes := s.cfg.Upload.MaxSizeMB * 1024 * 1024
	if fh.Size > maxBytes {
		return "", fmt.Errorf("file_too_large: %d > %d bytes", fh.Size, maxBytes)
	}

	// Ensure dir
	dir := s.cfg.Upload.Dir
	if err := ensureDir(dir); err != nil {
		return "", err
	}

	// Build safe filename
	ext := strings.ToLower(filepath.Ext(fh.Filename))
	allowedExt := map[string]bool{".jpg": true, ".jpeg": true, ".png": true, ".webp": true}
	if !allowedExt[ext] {
		ext = ".jpg"
	}
	name := uuid.NewString() + ext
	dst := filepath.Join(dir, name)

	// Save
	if err := saveMultipart(fh, dst); err != nil {
		return "", err
	}
	// Public URL — served by Gin static route
	return "/uploads/" + name, nil
}
