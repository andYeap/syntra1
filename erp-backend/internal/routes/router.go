package routes

import (
	"time"

	"erp-toko-backend/internal/handlers"
	"erp-toko-backend/internal/middleware"

	"github.com/gin-contrib/cors"
	"github.com/gin-gonic/gin"
	"gorm.io/gorm"
)

func Setup(db *gorm.DB, jwtSecret string, googleClientIDs []string, allowedOrigins []string) *gin.Engine {
	router := gin.Default()

	// CORS — izinkan Flutter web dan semua origin yang dikonfigurasi
	corsConfig := cors.Config{
		AllowMethods:     []string{"GET", "POST", "PUT", "DELETE", "OPTIONS"},
		AllowHeaders:     []string{"Origin", "Content-Type", "Authorization"},
		ExposeHeaders:    []string{"Content-Length"},
		AllowCredentials: false,
		MaxAge:           12 * time.Hour,
	}

	if len(allowedOrigins) == 1 && allowedOrigins[0] == "*" {
		corsConfig.AllowAllOrigins = true
	} else {
		corsConfig.AllowOrigins = allowedOrigins
	}

	router.Use(cors.New(corsConfig))

	// Keep-alive endpoint — dipanggil oleh cron-job.org tiap 14 menit
	// agar Render.com free tier tidak sleep.
	router.GET("/ping", func(c *gin.Context) {
		c.JSON(200, gin.H{"pong": true})
	})

	api := router.Group("/api/v1")
	{
		api.GET("/health", func(c *gin.Context) {
			c.JSON(200, gin.H{
				"status":  "ok",
				"service": "syntra-erp-backend",
			})
		})

		authHandler := handlers.AuthHandler{
			DB:              db,
			JWTSecret:       jwtSecret,
			GoogleClientIDs: googleClientIDs,
		}
		auth := api.Group("/auth")
		{
			auth.POST("/register", authHandler.Register)
			auth.POST("/login", authHandler.Login)
			auth.POST("/google", authHandler.GoogleLogin)
		}

		productHandler := handlers.ProductHandler{DB: db}
		expenseHandler := handlers.ExpenseHandler{DB: db}

		protected := api.Group("")
		protected.Use(middleware.JWTAuth(jwtSecret))
		{
			protected.GET("/products", productHandler.List)
			protected.POST("/products", productHandler.Create)
			protected.PUT("/products/:id", productHandler.Update)
			protected.DELETE("/products/:id", productHandler.Delete)

			protected.GET("/expenses", expenseHandler.List)
			protected.POST("/expenses", expenseHandler.Create)
			protected.PUT("/expenses/:id", expenseHandler.Update)
			protected.DELETE("/expenses/:id", expenseHandler.Delete)
		}
	}

	return router
}
