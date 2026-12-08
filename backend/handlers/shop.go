package handlers

import (
	"encoding/json"
	"net/http"

	"backend/models"
	"gorm.io/gorm"
)

func GetShops(database *gorm.DB) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		var entities []models.ShopEntity

		err := database.WithContext(r.Context()).
			Preload("Category").
			Preload("Location").
			Preload("Address").
			Preload("Contact").
			Preload("SocialMedia").
			Preload("Reviews").
			Preload("Images", func(tx *gorm.DB) *gorm.DB {
				return tx.Order("is_primary DESC, id ASC")
			}).
			Preload("OperatingHours", func(tx *gorm.DB) *gorm.DB {
				return tx.Order("day_of_week ASC")
			}).
			Order("id ASC").
			Find(&entities).Error
		if err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}

		shops := make([]models.Shop, 0, len(entities))
		for _, e := range entities {
			shops = append(shops, e.ToDTO())
		}

		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(shops)
	}
}
