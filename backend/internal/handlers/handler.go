// Package handlers wires HTTP routes to services.
package handlers

import (
	"github.com/gin-gonic/gin"
	"github.com/lenouveaucoin/backend/internal/config"
	"gorm.io/gorm"
)

// Server bundles all handler groups and their dependencies.
type Server struct {
	DB  *gorm.DB
	cfg *config.Config
}

// NewServer constructs a Server.
func NewServer(db *gorm.DB, cfg *config.Config) *Server {
	return &Server{DB: db, cfg: cfg}
}

// Mount registers every route on the supplied Gin engine.
func (s *Server) Mount(r *gin.Engine) {
	// Health
	health := NewHealth(s.DB)
	r.GET("/health", health.Live)
	r.GET("/health/ready", health.Ready)

	api := r.Group("/api")

	// /api/categories — public
	api.GET("/categories", s.ListCategories)

	// /api/listings — public list & detail
	api.GET("/listings", s.ListListings)
	api.GET("/listings/:id", s.GetListing)

	// /api/chat — public, mocked LLM
	api.POST("/chat", s.Chat)

	// /api/auth — public
	auth := api.Group("/auth")
	auth.POST("/register", s.Register)
	auth.POST("/login", s.Login)

	// /api/users — protected
	users := api.Group("/users")
	users.Use(s.AuthMiddleware())
	users.GET("/me", s.Me)
	users.GET("/me/listings", s.MyListings)

	// /api/listings — protected mutations
	api.POST("/listings", s.AuthMiddleware(), s.CreateListing)
	api.DELETE("/listings/:id", s.AuthMiddleware(), s.DeleteListing)
}
