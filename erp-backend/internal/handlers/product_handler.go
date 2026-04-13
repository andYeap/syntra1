package handlers

import (
	"net/http"
	"strconv"
	"strings"

	"erp-toko-backend/internal/models"

	"github.com/gin-gonic/gin"
	"gorm.io/gorm"
)

type ProductHandler struct {
	DB *gorm.DB
}

type productRequest struct {
	NamaBarang string  `json:"nama_barang" binding:"required"`
	Kode       string  `json:"kode" binding:"required"`
	Stok       int     `json:"stok"`
	Kategori   string  `json:"kategori"`
	Golongan   string  `json:"golongan"`
	HargaBeli  float64 `json:"harga_beli"`
	HargaJual  float64 `json:"harga_jual"`
}

func (h ProductHandler) Create(c *gin.Context) {
	userID := c.GetUint("user_id")
	var req productRequest

	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	product := models.Product{
		NamaBarang: strings.TrimSpace(req.NamaBarang),
		Kode:       strings.TrimSpace(req.Kode),
		Stok:       req.Stok,
		Kategori:   strings.TrimSpace(req.Kategori),
		Golongan:   strings.TrimSpace(req.Golongan),
		HargaBeli:  req.HargaBeli,
		HargaJual:  req.HargaJual,
		UserID:     userID,
	}

	if err := h.DB.Create(&product).Error; err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "gagal menyimpan produk (cek kode unik per user)"})
		return
	}

	c.JSON(http.StatusCreated, product)
}

func (h ProductHandler) List(c *gin.Context) {
	userID := c.GetUint("user_id")
	var products []models.Product

	if err := h.DB.Where("user_id = ?", userID).Order("id desc").Find(&products).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "gagal mengambil produk"})
		return
	}

	c.JSON(http.StatusOK, products)
}

func (h ProductHandler) Update(c *gin.Context) {
	userID := c.GetUint("user_id")
	id, err := strconv.Atoi(c.Param("id"))
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "id tidak valid"})
		return
	}

	var product models.Product
	if err := h.DB.Where("id = ? AND user_id = ?", id, userID).First(&product).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "produk tidak ditemukan"})
		return
	}

	var req productRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	product.NamaBarang = strings.TrimSpace(req.NamaBarang)
	product.Kode = strings.TrimSpace(req.Kode)
	product.Stok = req.Stok
	product.Kategori = strings.TrimSpace(req.Kategori)
	product.Golongan = strings.TrimSpace(req.Golongan)
	product.HargaBeli = req.HargaBeli
	product.HargaJual = req.HargaJual

	if err := h.DB.Save(&product).Error; err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "gagal update produk"})
		return
	}

	c.JSON(http.StatusOK, product)
}

func (h ProductHandler) Delete(c *gin.Context) {
	userID := c.GetUint("user_id")
	id, err := strconv.Atoi(c.Param("id"))
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "id tidak valid"})
		return
	}

	result := h.DB.Where("id = ? AND user_id = ?", id, userID).Delete(&models.Product{})
	if result.Error != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "gagal menghapus produk"})
		return
	}
	if result.RowsAffected == 0 {
		c.JSON(http.StatusNotFound, gin.H{"error": "produk tidak ditemukan"})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "produk dihapus"})
}
