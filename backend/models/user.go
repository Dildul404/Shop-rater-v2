package models

import "time"

// UserEntity merepresentasikan tabel `users` di database shop_rater_v2.
type UserEntity struct {
	ID           uint      `gorm:"primaryKey;column:id"`
	Name         string    `gorm:"column:name;size:150;not null"`
	Email        string    `gorm:"column:email;size:255;uniqueIndex;not null"`
	PasswordHash string    `gorm:"column:password_hash;size:255;not null"`
	Role         string    `gorm:"column:role;default:customer"`
	AvatarURL    *string   `gorm:"column:avatar_url;size:500"`
	Status       string    `gorm:"column:status;default:active"`
	CreatedAt    time.Time `gorm:"column:created_at"`
	UpdatedAt    time.Time `gorm:"column:updated_at"`
}

func (UserEntity) TableName() string { return "users" }

// UserResponse adalah DTO JSON yang dikirim ke frontend (tanpa password_hash).
type UserResponse struct {
	ID     uint    `json:"id"`
	Name   string  `json:"name"`
	Email  string  `json:"email"`
	Role   string  `json:"role"`
	Avatar *string `json:"avatar"`
	Status string  `json:"status"`
}

func (u UserEntity) ToResponse() UserResponse {
	return UserResponse{
		ID:     u.ID,
		Name:   u.Name,
		Email:  u.Email,
		Role:   u.Role,
		Avatar: u.AvatarURL,
		Status: u.Status,
	}
}
