package models

import (
	"gorm.io/gorm"
)

// User pemilik data produk & pengeluaran. Password diisi hash Bcrypt (Tahap 2).
type User struct {
	gorm.Model
	Email        string  `gorm:"size:191;uniqueIndex;not null"`
	PasswordHash *string `gorm:"size:255;column:password_hash"` // nil jika hanya OAuth (Tahap 3)
	Name         string  `gorm:"size:191"`
	Phone        string  `gorm:"size:32;index"`
	GoogleSub    *string `gorm:"size:191;uniqueIndex"` // sub dari Google OAuth (opsional)
	FirebaseUID  *string `gorm:"size:128;uniqueIndex"` // UID Firebase (opsional, Tahap 3)

	Products []Product `gorm:"constraint:OnUpdate:CASCADE,OnDelete:CASCADE;"`
	Expenses []Expense `gorm:"constraint:OnUpdate:CASCADE,OnDelete:CASCADE;"`
}
