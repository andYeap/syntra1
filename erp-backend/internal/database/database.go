package database

import (
	"fmt"
	"log"

	"erp-toko-backend/internal/models"

	"gorm.io/driver/mysql"
	"gorm.io/gorm"
	"gorm.io/gorm/logger"
)

// Connect membuka koneksi GORM ke MySQL. dsn contoh:
// root:@tcp(127.0.0.1:3306)/erp_toko_db?charset=utf8mb4&parseTime=True&loc=Local
func Connect(dsn string) (*gorm.DB, error) {
	db, err := gorm.Open(mysql.Open(dsn), &gorm.Config{
		Logger: logger.Default.LogMode(logger.Info),
	})
	if err != nil {
		return nil, fmt.Errorf("gorm open: %w", err)
	}

	sqlDB, err := db.DB()
	if err != nil {
		return nil, fmt.Errorf("sql db: %w", err)
	}
	if err := sqlDB.Ping(); err != nil {
		return nil, fmt.Errorf("ping mysql: %w", err)
	}

	log.Println("MySQL: koneksi OK")
	return db, nil
}

// AutoMigrate membuat/menyesuaikan skema tabel users, products, expenses.
func AutoMigrate(db *gorm.DB) error {
	return db.AutoMigrate(
		&models.User{},
		&models.Product{},
		&models.Expense{},
	)
}
