package main

import (
	"encoding/json"
	"fmt"
	"log"
	"math/rand"
	"net/http"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/go-redis/redis/v7"
	"gopkg.in/yaml.v2"
)

// URLMapping represents a URL shortening entry
type URLMapping struct {
	ShortCode   string    `json:"short_code"`
	OriginalURL string    `json:"original_url"`
	CreatedAt   time.Time `json:"created_at"`
	Clicks      int       `json:"clicks"`
}

// ShortenRequest represents the request body for shortening a URL
type ShortenRequest struct {
	URL string `json:"url" binding:"required"`
}

// Config represents application configuration
type Config struct {
	Server struct {
		Port string `yaml:"port"`
	} `yaml:"server"`
	Redis struct {
		Host string `yaml:"host"`
		Port string `yaml:"port"`
	} `yaml:"redis"`
}

var (
	redisClient *redis.Client
	urlStore    = make(map[string]*URLMapping)
)

func main() {
	// Initialize Redis client (vulnerable version)
	redisClient = redis.NewClient(&redis.Options{
		Addr: "localhost:6379",
		DB:   0,
	})

	// Test Redis connection
	_, err := redisClient.Ping().Result()
	if err != nil {
		log.Printf("Warning: Redis not available, using in-memory storage: %v", err)
		redisClient = nil
	}

	// Initialize Gin router (vulnerable version)
	router := gin.Default()

	// API routes
	router.POST("/api/shorten", shortenURL)
	router.GET("/api/stats/:code", getStats)
	router.GET("/:code", redirectURL)
	router.GET("/api/health", healthCheck)

	// Start server
	port := ":8080"
	log.Printf("URL Shortener starting on port %s", port)
	if err := router.Run(port); err != nil {
		log.Fatal(err)
	}
}

func shortenURL(c *gin.Context) {
	var req ShortenRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// Generate short code
	shortCode := generateShortCode()

	mapping := &URLMapping{
		ShortCode:   shortCode,
		OriginalURL: req.URL,
		CreatedAt:   time.Now(),
		Clicks:      0,
	}

	// Store in Redis or memory
	if redisClient != nil {
		data, _ := json.Marshal(mapping)
		redisClient.Set(shortCode, data, 0)
	} else {
		urlStore[shortCode] = mapping
	}

	c.JSON(http.StatusCreated, gin.H{
		"short_code":   shortCode,
		"short_url":    fmt.Sprintf("http://localhost:8080/%s", shortCode),
		"original_url": req.URL,
	})
}

func redirectURL(c *gin.Context) {
	code := c.Param("code")

	var mapping *URLMapping

	// Retrieve from Redis or memory
	if redisClient != nil {
		val, err := redisClient.Get(code).Result()
		if err != nil {
			c.JSON(http.StatusNotFound, gin.H{"error": "URL not found"})
			return
		}
		json.Unmarshal([]byte(val), &mapping)
		mapping.Clicks++
		data, _ := json.Marshal(mapping)
		redisClient.Set(code, data, 0)
	} else {
		var ok bool
		mapping, ok = urlStore[code]
		if !ok {
			c.JSON(http.StatusNotFound, gin.H{"error": "URL not found"})
			return
		}
		mapping.Clicks++
	}

	c.Redirect(http.StatusMovedPermanently, mapping.OriginalURL)
}

func getStats(c *gin.Context) {
	code := c.Param("code")

	var mapping *URLMapping

	// Retrieve from Redis or memory
	if redisClient != nil {
		val, err := redisClient.Get(code).Result()
		if err != nil {
			c.JSON(http.StatusNotFound, gin.H{"error": "URL not found"})
			return
		}
		json.Unmarshal([]byte(val), &mapping)
	} else {
		var ok bool
		mapping, ok = urlStore[code]
		if !ok {
			c.JSON(http.StatusNotFound, gin.H{"error": "URL not found"})
			return
		}
	}

	c.JSON(http.StatusOK, mapping)
}

func healthCheck(c *gin.Context) {
	status := "healthy"
	redisStatus := "disconnected"

	if redisClient != nil {
		_, err := redisClient.Ping().Result()
		if err == nil {
			redisStatus = "connected"
		}
	}

	c.JSON(http.StatusOK, gin.H{
		"status": status,
		"redis":  redisStatus,
		"time":   time.Now(),
	})
}

func generateShortCode() string {
	const charset = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
	const length = 6

	rand.Seed(time.Now().UnixNano())
	code := make([]byte, length)
	for i := range code {
		code[i] = charset[rand.Intn(len(charset))]
	}
	return string(code)
}

// LoadConfig loads configuration from YAML file
func LoadConfig(filename string) (*Config, error) {
	var config Config
	// This uses vulnerable yaml.v2
	data := []byte(`
server:
  port: "8080"
redis:
  host: "localhost"
  port: "6379"
`)
	err := yaml.Unmarshal(data, &config)
	return &config, err
}

// Made with Bob
