package main

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/lenouveaucoin/backend/internal/config"
	"github.com/lenouveaucoin/backend/internal/database"
	"github.com/lenouveaucoin/backend/internal/handlers"
	"github.com/lenouveaucoin/backend/internal/middleware"
	"github.com/lenouveaucoin/backend/internal/models"
	"github.com/lenouveaucoin/backend/pkg/logger"
)

func main() {
	// ── Config ────────────────────────────────────────────────
	cfg, err := config.Load()
	if err != nil {
		fmt.Fprintf(os.Stderr, "config: %v\n", err)
		os.Exit(1)
	}

	// ── Logger ────────────────────────────────────────────────
	slogger := logger.New(cfg.App.Env)
	slog.SetDefault(slogger)

	// ── Database ──────────────────────────────────────────────
	db, err := database.New(cfg.DB, slogger)
	if err != nil {
		slogger.Error("db connect failed", slog.String("err", err.Error()))
		os.Exit(1)
	}

	// Auto-migrate every model.
	if err := db.AutoMigrate(
		&models.User{},
		&models.Category{},
		&models.Listing{},
		&models.ListingImage{},
	); err != nil {
		slogger.Error("automigrate failed", slog.String("err", err.Error()))
		os.Exit(1)
	}

	// Install French FTS infrastructure.
	if err := models.EnsureSearchInfrastructure(db); err != nil {
		slogger.Error("fts init failed", slog.String("err", err.Error()))
		os.Exit(1)
	}

	// Seed categories (idempotent).
	if err := database.SeedCategories(db); err != nil {
		slogger.Error("seed categories failed", slog.String("err", err.Error()))
		os.Exit(1)
	}

	// ── Gin engine ────────────────────────────────────────────
	if cfg.App.Env == "production" {
		gin.SetMode(gin.ReleaseMode)
	}
	r := gin.New()
	r.Use(gin.Recovery())
	r.Use(middleware.Logger(slogger))
	r.Use(middleware.CORS(cfg.CORS.AllowedOrigins))

	// Static files (uploaded images)
	r.Static("/uploads", cfg.Upload.Dir)

	// Wire handlers
	srv := handlers.NewServer(db, cfg)
	srv.Mount(r)

	// ── HTTP server ───────────────────────────────────────────
	addr := ":" + cfg.App.Port
	httpServer := &http.Server{
		Addr:              addr,
		Handler:           r,
		ReadHeaderTimeout: 10 * time.Second,
	}

	// Graceful shutdown
	go func() {
		slogger.Info("LeNouveauCoin API listening", slog.String("addr", addr))
		if err := httpServer.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			slogger.Error("listen failed", slog.String("err", err.Error()))
			os.Exit(1)
		}
	}()

	stop := make(chan os.Signal, 1)
	signal.Notify(stop, syscall.SIGINT, syscall.SIGTERM)
	<-stop
	slogger.Info("shutting down")

	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	if err := httpServer.Shutdown(ctx); err != nil {
		slogger.Error("shutdown failed", slog.String("err", err.Error()))
	}
}
