package handlers

import (
	"net/http"

	"github.com/gin-gonic/gin"
	"github.com/lenouveaucoin/backend/internal/models"
)

// ListCategories — GET /api/categories
func (s *Server) ListCategories(c *gin.Context) {
	var rows []models.Category
	if err := s.DB.
		Where("parent_id IS NULL").
		Order("position ASC, name ASC").
		Find(&rows).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "query_failed"})
		return
	}
	c.JSON(http.StatusOK, gin.H{"items": rows})
}
