package models

import (
	"time"

	"gorm.io/gorm"
)

// Expense pencatatan pengeluaran ringan (Mode 2).
type Expense struct {
	gorm.Model
	Deskripsi string    `gorm:"size:500;not null"`
	Jumlah    float64   `gorm:"type:decimal(15,2);not null"`
	Tanggal   time.Time `gorm:"type:date;not null"`
	UserID    uint      `gorm:"not null;index"`

	User User `gorm:"foreignKey:UserID;references:ID"`
}
