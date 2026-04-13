package handlers

import (
	"net/http"
	"strconv"
	"strings"
	"time"

	"erp-toko-backend/internal/models"

	"github.com/gin-gonic/gin"
	"gorm.io/gorm"
)

type ExpenseHandler struct {
	DB *gorm.DB
}

type expenseRequest struct {
	Deskripsi string  `json:"deskripsi" binding:"required"`
	Jumlah    float64 `json:"jumlah" binding:"required"`
	Tanggal   string  `json:"tanggal" binding:"required"` // format YYYY-MM-DD
}

func (h ExpenseHandler) Create(c *gin.Context) {
	userID := c.GetUint("user_id")
	var req expenseRequest

	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	tanggal, err := time.Parse("2006-01-02", req.Tanggal)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "format tanggal harus YYYY-MM-DD"})
		return
	}

	expense := models.Expense{
		Deskripsi: strings.TrimSpace(req.Deskripsi),
		Jumlah:    req.Jumlah,
		Tanggal:   tanggal,
		UserID:    userID,
	}

	if err := h.DB.Create(&expense).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "gagal menyimpan pengeluaran"})
		return
	}

	c.JSON(http.StatusCreated, expense)
}

func (h ExpenseHandler) List(c *gin.Context) {
	userID := c.GetUint("user_id")
	var expenses []models.Expense

	if err := h.DB.Where("user_id = ?", userID).Order("tanggal desc, id desc").Find(&expenses).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "gagal mengambil pengeluaran"})
		return
	}

	c.JSON(http.StatusOK, expenses)
}

func (h ExpenseHandler) Update(c *gin.Context) {
	userID := c.GetUint("user_id")
	id, err := strconv.Atoi(c.Param("id"))
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "id tidak valid"})
		return
	}

	var expense models.Expense
	if err := h.DB.Where("id = ? AND user_id = ?", id, userID).First(&expense).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "pengeluaran tidak ditemukan"})
		return
	}

	var req expenseRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	tanggal, err := time.Parse("2006-01-02", req.Tanggal)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "format tanggal harus YYYY-MM-DD"})
		return
	}

	expense.Deskripsi = strings.TrimSpace(req.Deskripsi)
	expense.Jumlah = req.Jumlah
	expense.Tanggal = tanggal

	if err := h.DB.Save(&expense).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "gagal update pengeluaran"})
		return
	}

	c.JSON(http.StatusOK, expense)
}

func (h ExpenseHandler) Delete(c *gin.Context) {
	userID := c.GetUint("user_id")
	id, err := strconv.Atoi(c.Param("id"))
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "id tidak valid"})
		return
	}

	result := h.DB.Where("id = ? AND user_id = ?", id, userID).Delete(&models.Expense{})
	if result.Error != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "gagal menghapus pengeluaran"})
		return
	}
	if result.RowsAffected == 0 {
		c.JSON(http.StatusNotFound, gin.H{"error": "pengeluaran tidak ditemukan"})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "pengeluaran dihapus"})
}
