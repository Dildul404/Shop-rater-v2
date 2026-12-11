package handlers

import (
	"encoding/json"
	"errors"
	"net/http"
	"strings"

	"backend/models"
	"golang.org/x/crypto/bcrypt"
	"gorm.io/gorm"
)

type authRequest struct {
	Name     string `json:"name"`
	Email    string `json:"email"`
	Password string `json:"password"`
}

func writeJSON(w http.ResponseWriter, status int, payload any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	json.NewEncoder(w).Encode(payload)
}

func Register(database *gorm.DB) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		var req authRequest
		if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
			writeJSON(w, http.StatusBadRequest, map[string]string{"error": "Format JSON tidak valid"})
			return
		}

		email := strings.ToLower(strings.TrimSpace(req.Email))
		password := strings.TrimSpace(req.Password)
		if email == "" || !strings.Contains(email, "@") || password == "" {
			writeJSON(w, http.StatusBadRequest, map[string]string{"error": "Email dan password wajib diisi dengan benar"})
			return
		}

		var existing models.UserEntity
		err := database.WithContext(r.Context()).Where("email = ?", email).First(&existing).Error
		if err == nil {
			writeJSON(w, http.StatusConflict, map[string]string{"error": "Email sudah terdaftar"})
			return
		}
		if !errors.Is(err, gorm.ErrRecordNotFound) {
			writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "Gagal memeriksa data pengguna"})
			return
		}

		hash, err := bcrypt.GenerateFromPassword([]byte(password), bcrypt.DefaultCost)
		if err != nil {
			writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "Gagal memproses password"})
			return
		}

		name := strings.TrimSpace(req.Name)
		if name == "" {
			name = strings.Split(email, "@")[0]
		}

		user := models.UserEntity{
			Name:         name,
			Email:        email,
			PasswordHash: string(hash),
			Role:         "customer",
			Status:       "active",
		}

		if err := database.WithContext(r.Context()).Create(&user).Error; err != nil {
			writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "Gagal menyimpan pengguna ke database"})
			return
		}

		writeJSON(w, http.StatusCreated, map[string]any{
			"message": "Registrasi berhasil",
			"user":    user.ToResponse(),
		})
	}
}

func Login(database *gorm.DB) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		var req authRequest
		if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
			writeJSON(w, http.StatusBadRequest, map[string]string{"error": "Format JSON tidak valid"})
			return
		}

		email := strings.ToLower(strings.TrimSpace(req.Email))
		password := strings.TrimSpace(req.Password)
		if email == "" || password == "" {
			writeJSON(w, http.StatusBadRequest, map[string]string{"error": "Email dan password wajib diisi"})
			return
		}

		var user models.UserEntity
		err := database.WithContext(r.Context()).Where("email = ?", email).First(&user).Error
		if errors.Is(err, gorm.ErrRecordNotFound) {
			writeJSON(w, http.StatusUnauthorized, map[string]string{"error": "Email atau password salah"})
			return
		}
		if err != nil {
			writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "Gagal mengambil data pengguna"})
			return
		}

		if user.Status == "suspended" {
			writeJSON(w, http.StatusForbidden, map[string]string{"error": "Akun Anda sedang ditangguhkan"})
			return
		}

		if err := bcrypt.CompareHashAndPassword([]byte(user.PasswordHash), []byte(password)); err != nil {
			writeJSON(w, http.StatusUnauthorized, map[string]string{"error": "Email atau password salah"})
			return
		}

		writeJSON(w, http.StatusOK, map[string]any{
			"message": "Login berhasil",
			"user":    user.ToResponse(),
		})
	}
}
