package main

import (
	"fmt"
	"log"

	"erp-toko-backend/internal/config"
	"erp-toko-backend/internal/database"
	"erp-toko-backend/internal/routes"
)

func main() {
	cfg := config.Load()

	db, err := database.Connect(cfg.MySQLDSN)
	if err != nil {
		log.Fatalf("database: %v", err)
	}

	if err := database.AutoMigrate(db); err != nil {
		log.Fatalf("auto migrate: %v", err)
	}

	router := routes.Setup(db, cfg.JWTSecret, cfg.GoogleClientIDs, cfg.AllowedOrigins)
	addr := fmt.Sprintf(":%s", cfg.Port)

	log.Printf("server running on http://localhost%s", addr)
	if err := router.Run(addr); err != nil {
		log.Fatalf("run server: %v", err)
	}
}
