package config

import (
	"fmt"
	"log/slog"
	"os"
	"strconv"
	"strings"
	"time"

	"github.com/joho/godotenv"
)

// Config holds every runtime parameter for the API.
type Config struct {
	App AppConfig
	DB  DBConfig
	Auth AuthConfig
	Upload UploadConfig
	CORS CORSConfig
}

type AppConfig struct {
	Name string
	Env  string
	Port string
	BaseURL string
}

type DBConfig struct {
	Host     string
	Port     string
	User     string
	Password string
	Name     string
	SSLMode  string
	TimeZone string
}

// DSN returns the libpq-style connection string.
func (d DBConfig) DSN() string {
	return fmt.Sprintf(
		"host=%s port=%s user=%s password=%s dbname=%s sslmode=%s TimeZone=%s",
		d.Host, d.Port, d.User, d.Password, d.Name, d.SSLMode, d.TimeZone,
	)
}

type AuthConfig struct {
	JWTSecret   string
	JWTTTL      time.Duration
	BcryptCost  int
}

type UploadConfig struct {
	Dir       string
	MaxSizeMB int64
	AllowedTypes []string
}

type CORSConfig struct {
	AllowedOrigins []string
}

// Load reads .env (best-effort) then env vars. Returns a fully resolved Config.
func Load() (*Config, error) {
	// .env is optional in production
	if err := godotenv.Load(); err != nil {
		slog.Info("no .env file found, falling back to OS env")
	}

	jwtTTLHours, err := strconv.Atoi(getenv("JWT_TTL_HOURS", "72"))
	if err != nil {
		return nil, fmt.Errorf("invalid JWT_TTL_HOURS: %w", err)
	}

	bcryptCost, err := strconv.Atoi(getenv("BCRYPT_COST", "10"))
	if err != nil {
		return nil, fmt.Errorf("invalid BCRYPT_COST: %w", err)
	}

	maxUpload, err := strconv.ParseInt(getenv("MAX_UPLOAD_SIZE_MB", "10"), 10, 64)
	if err != nil {
		return nil, fmt.Errorf("invalid MAX_UPLOAD_SIZE_MB: %w", err)
	}

	cfg := &Config{
		App: AppConfig{
			Name:    getenv("APP_NAME", "LeNouveauCoin"),
			Env:     getenv("APP_ENV", "development"),
			Port:    getenv("APP_PORT", "8080"),
			BaseURL: getenv("APP_BASE_URL", "http://localhost:8080"),
		},
		DB: DBConfig{
			Host:     getenv("DB_HOST", "localhost"),
			Port:     getenv("DB_PORT", "5432"),
			User:     getenv("DB_USER", "lenouveaucoin"),
			Password: getenv("DB_PASSWORD", "lenouveaucoin"),
			Name:     getenv("DB_NAME", "lenouveaucoin"),
			SSLMode:  getenv("DB_SSLMODE", "disable"),
			TimeZone: getenv("DB_TIMEZONE", "Europe/Paris"),
		},
		Auth: AuthConfig{
			JWTSecret:  getenv("JWT_SECRET", ""),
			JWTTTL:     time.Duration(jwtTTLHours) * time.Hour,
			BcryptCost: bcryptCost,
		},
		Upload: UploadConfig{
			Dir:       getenv("UPLOAD_DIR", "uploads"),
			MaxSizeMB: maxUpload,
			AllowedTypes: splitCSV(getenv(
				"ALLOWED_IMAGE_TYPES",
				"image/jpeg,image/png,image/webp",
			)),
		},
		CORS: CORSConfig{
			AllowedOrigins: splitCSV(getenv(
				"CORS_ALLOWED_ORIGINS",
				"http://localhost:5173,http://localhost:3000",
			)),
		},
	}

	if cfg.Auth.JWTSecret == "" {
		return nil, fmt.Errorf("JWT_SECRET must be set")
	}
	return cfg, nil
}

func getenv(key, fallback string) string {
	if v, ok := os.LookupEnv(key); ok && v != "" {
		return v
	}
	return fallback
}

func splitCSV(s string) []string {
	parts := strings.Split(s, ",")
	out := make([]string, 0, len(parts))
	for _, p := range parts {
		if t := strings.TrimSpace(p); t != "" {
			out = append(out, t)
		}
	}
	return out
}
