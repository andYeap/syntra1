package handlers

import (
	"context"
	"net/http"
	"strings"

	"erp-toko-backend/internal/models"
	"erp-toko-backend/internal/utils"

	"github.com/gin-gonic/gin"
	"golang.org/x/crypto/bcrypt"
	"google.golang.org/api/idtoken"
	"gorm.io/gorm"
)

type AuthHandler struct {
	DB              *gorm.DB
	JWTSecret       string
	GoogleClientIDs []string
}

type registerRequest struct {
	Email    string `json:"email" binding:"required,email"`
	Password string `json:"password" binding:"required,min=6"`
	Name     string `json:"name"`
	Phone    string `json:"phone"`
}

type loginRequest struct {
	Email    string `json:"email" binding:"required,email"`
	Password string `json:"password" binding:"required"`
}

func (h AuthHandler) Register(c *gin.Context) {
	var req registerRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	email := strings.ToLower(strings.TrimSpace(req.Email))

	var existing models.User
	if err := h.DB.Where("email = ?", email).First(&existing).Error; err == nil {
		c.JSON(http.StatusConflict, gin.H{"error": "email sudah terdaftar"})
		return
	} else if err != gorm.ErrRecordNotFound {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "gagal memeriksa user"})
		return
	}

	hashed, err := bcrypt.GenerateFromPassword([]byte(req.Password), bcrypt.DefaultCost)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "gagal hash password"})
		return
	}
	hashStr := string(hashed)

	user := models.User{
		Email:        email,
		PasswordHash: &hashStr,
		Name:         strings.TrimSpace(req.Name),
		Phone:        strings.TrimSpace(req.Phone),
	}
	if err := h.DB.Create(&user).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "gagal membuat user"})
		return
	}

	token, err := utils.GenerateJWT(user.ID, h.JWTSecret)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "gagal generate token"})
		return
	}

	c.JSON(http.StatusCreated, gin.H{
		"message": "register berhasil",
		"token":   token,
		"user": gin.H{
			"id":    user.ID,
			"email": user.Email,
			"name":  user.Name,
			"phone": user.Phone,
		},
	})
}

func (h AuthHandler) Login(c *gin.Context) {
	var req loginRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	email := strings.ToLower(strings.TrimSpace(req.Email))

	var user models.User
	if err := h.DB.Where("email = ?", email).First(&user).Error; err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "email/password tidak valid"})
		return
	}

	if user.PasswordHash == nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "akun ini tidak memiliki password, gunakan login OAuth"})
		return
	}

	if err := bcrypt.CompareHashAndPassword([]byte(*user.PasswordHash), []byte(req.Password)); err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "email/password tidak valid"})
		return
	}

	token, err := utils.GenerateJWT(user.ID, h.JWTSecret)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "gagal generate token"})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"message": "login berhasil",
		"token":   token,
		"user": gin.H{
			"id":    user.ID,
			"email": user.Email,
			"name":  user.Name,
			"phone": user.Phone,
		},
	})
}

type googleLoginRequest struct {
	IDToken string `json:"id_token" binding:"required"`
}

func (h AuthHandler) GoogleLogin(c *gin.Context) {
	if len(h.GoogleClientIDs) == 0 {
		c.JSON(http.StatusBadRequest, gin.H{"error": "GOOGLE_CLIENT_IDS belum dikonfigurasi di backend"})
		return
	}

	var req googleLoginRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	var payload *idtoken.Payload
	var lastErr error
	for _, aud := range h.GoogleClientIDs {
		p, err := idtoken.Validate(context.Background(), req.IDToken, aud)
		if err == nil {
			payload = p
			break
		}
		lastErr = err
	}
	if payload == nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Google ID token tidak valid", "detail": lastErr.Error()})
		return
	}

	sub, _ := payload.Claims["sub"].(string)
	if sub == "" {
		// biasanya sub ada di payload.Subject juga
		sub = payload.Subject
	}
	email, _ := payload.Claims["email"].(string)
	name, _ := payload.Claims["name"].(string)
	if email == "" {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Google token tidak memiliki email"})
		return
	}

	email = strings.ToLower(strings.TrimSpace(email))

	var user models.User
	err := h.DB.Where("email = ?", email).First(&user).Error
	if err != nil && err != gorm.ErrRecordNotFound {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "gagal membaca user"})
		return
	}

	googleSub := sub
	if err == gorm.ErrRecordNotFound {
		user = models.User{
			Email:     email,
			Name:      strings.TrimSpace(name),
			GoogleSub: &googleSub,
		}
		if err := h.DB.Create(&user).Error; err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "gagal membuat user google"})
			return
		}
	} else {
		updates := map[string]interface{}{}
		if user.GoogleSub == nil || *user.GoogleSub == "" {
			updates["google_sub"] = googleSub
		}
		if user.Name == "" && strings.TrimSpace(name) != "" {
			updates["name"] = strings.TrimSpace(name)
		}
		if len(updates) > 0 {
			if err := h.DB.Model(&user).Updates(updates).Error; err != nil {
				c.JSON(http.StatusInternalServerError, gin.H{"error": "gagal update user google"})
				return
			}
			_ = h.DB.Where("id = ?", user.ID).First(&user).Error
		}
	}

	token, err := utils.GenerateJWT(user.ID, h.JWTSecret)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "gagal generate token"})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"message": "login google berhasil",
		"token":   token,
		"user": gin.H{
			"id":    user.ID,
			"email": user.Email,
			"name":  user.Name,
			"phone": user.Phone,
		},
	})
}
