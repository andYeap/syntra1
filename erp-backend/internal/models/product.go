package models

import (
	"gorm.io/gorm"
)

// Product inventaris toko (Mode ERP).
type Product struct {
	gorm.Model
	NamaBarang string  `gorm:"size:255;not null"`
	Kode       string  `gorm:"size:100;not null;uniqueIndex:idx_user_kode,priority:2"`
	Stok       int     `gorm:"not null;default:0"`
	Kategori   string  `gorm:"size:100"`
	Golongan   string  `gorm:"size:100"`
	HargaBeli  float64 `gorm:"type:decimal(15,2);not null;default:0"`
	HargaJual  float64 `gorm:"type:decimal(15,2);not null;default:0"`
	UserID     uint    `gorm:"not null;uniqueIndex:idx_user_kode,priority:1;index"`

	User User `gorm:"foreignKey:UserID;references:ID"`
}
