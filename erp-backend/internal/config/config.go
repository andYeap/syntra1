package config

import (
	"os"
	"strings"

	"github.com/joho/godotenv"
)

type AppConfig struct {
	Port            string
	MySQLDSN        string
	JWTSecret       string
	GoogleClientIDs []string
	AllowedOrigins  []string
}

func Load() AppConfig {
	_ = godotenv.Load()

	allowedOrigins := splitAndTrim(getEnv("ALLOWED_ORIGINS", "*"))
	if len(allowedOrigins) == 0 {
		allowedOrigins = []string{"*"}
	}

	// Koyeb dan platform lain inject PORT secara otomatis.
	// Fallback ke APP_PORT lalu ke 8080 jika keduanya tidak ada.
	port := os.Getenv("PORT")
	if port == "" {
		port = getEnv("APP_PORT", "8080")
	}

	return AppConfig{
		Port:            port,
		MySQLDSN:        getEnv("MYSQL_DSN", "root:@tcp(127.0.0.1:3306)/erp_toko_db?charset=utf8mb4&parseTime=True&loc=Local"),
		JWTSecret:       getEnv("JWT_SECRET", "dev-secret-ganti-di-production"),
		GoogleClientIDs: splitAndTrim(getEnv("GOOGLE_CLIENT_IDS", "")),
		AllowedOrigins:  allowedOrigins,
	}
}

func getEnv(key, fallback string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return fallback
}

func splitAndTrim(value string) []string {
	if value == "" {
		return nil
	}
	parts := strings.Split(value, ",")
	out := make([]string, 0, len(parts))
	for _, p := range parts {
		p = strings.TrimSpace(p)
		if p != "" {
			out = append(out, p)
		}
	}
	return out
}
