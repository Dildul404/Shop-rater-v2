package handlers

import (
	"database/sql"
	"encoding/json"
	"net/http"

	"backend/models"
)

func dayOfWeekToString(day uint8) string {
	switch day {
	case 1:
		return "monday"
	case 2:
		return "tuesday"
	case 3:
		return "wednesday"
	case 4:
		return "thursday"
	case 5:
		return "friday"
	case 6:
		return "saturday"
	case 7:
		return "sunday"
	default:
		return ""
	}
}

func GetShops(database *sql.DB) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		// 1. Ambil data shop beserta relasi alamat, koordinat, kategori, kontak, medsos, dan review
		query := `
			SELECT
				s.id,
				s.name,
				s.slug,
				COALESCE(s.description, ''),
				s.latitude,
				s.longitude,
				COALESCE(sa.street, ''),
				COALESCE(loc.name, ''),
				COALESCE(sa.postal_code, ''),
				COALESCE(sa.country, 'Indonesia'),
				COALESCE(c.id, 0),
				COALESCE(c.name, ''),
				COALESCE(c.slug, ''),
				COALESCE(c.icon, ''),
				COALESCE(sc.phone, ''),
				COALESCE(sc.email, ''),
				COALESCE(sc.whatsapp, ''),
				COALESCE(sc.website, ''),
				COALESCE(sm.instagram, ''),
				COALESCE(sm.facebook, ''),
				COALESCE(sm.tiktok, ''),
				COALESCE(AVG(sr.rating), 0) AS avg_rating,
				COUNT(sr.id) AS total_reviews
			FROM shops s
			LEFT JOIN shop_addresses sa ON sa.shop_id = s.id
			LEFT JOIN locations loc ON loc.id = s.location_id
			LEFT JOIN categories c ON c.id = s.category_id
			LEFT JOIN shop_contacts sc ON sc.shop_id = s.id
			LEFT JOIN shop_social_media sm ON sm.shop_id = s.id
			LEFT JOIN shop_reviews sr ON sr.shop_id = s.id
			GROUP BY
				s.id, s.name, s.slug, s.description, s.latitude, s.longitude,
				sa.street, loc.name, sa.postal_code, sa.country,
				c.id, c.name, c.slug, c.icon,
				sc.phone, sc.email, sc.whatsapp, sc.website,
				sm.instagram, sm.facebook, sm.tiktok
			ORDER BY s.id ASC
		`

		rows, err := database.Query(query)
		if err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}
		defer rows.Close()

		shops := []models.Shop{}
		for rows.Next() {
			var s models.Shop
			var locationName string
			if err := rows.Scan(
				&s.ID,
				&s.Name,
				&s.Slug,
				&s.Description,
				&s.Coordinates.Lat,
				&s.Coordinates.Lng,
				&s.Address.Street,
				&locationName,
				&s.Address.PostalCode,
				&s.Address.Country,
				&s.Category.ID,
				&s.Category.Name,
				&s.Category.Slug,
				&s.Category.Icon,
				&s.Contact.Phone,
				&s.Contact.Email,
				&s.Contact.WhatsApp,
				&s.Contact.Website,
				&s.SocialMedia.Instagram,
				&s.SocialMedia.Facebook,
				&s.SocialMedia.TikTok,
				&s.Rating.Average,
				&s.Rating.TotalReviews,
			); err != nil {
				http.Error(w, err.Error(), http.StatusInternalServerError)
				return
			}
			s.Address.City = locationName
			s.Images = []models.ShopImage{}
			s.OperatingHours = []models.ShopOperatingHours{}
			shops = append(shops, s)
		}

		if rows.Err() != nil {
			http.Error(w, rows.Err().Error(), http.StatusInternalServerError)
			return
		}

		// 2. Ambil gambar dari shop_images
		imageRows, err := database.Query(`
			SELECT shop_id, id, url, COALESCE(alt, ''), is_primary
			FROM shop_images
			ORDER BY is_primary DESC, id ASC
		`)
		if err == nil {
			defer imageRows.Close()
			imageMap := map[uint][]models.ShopImage{}
			for imageRows.Next() {
				var shopID uint
				var img models.ShopImage
				if err := imageRows.Scan(&shopID, &img.ID, &img.URL, &img.Alt, &img.IsPrimary); err == nil {
					imageMap[shopID] = append(imageMap[shopID], img)
				}
			}
			for i := range shops {
				if imgs, ok := imageMap[shops[i].ID]; ok {
					shops[i].Images = imgs
				}
			}
		}

		// 3. Ambil jam operasional dari shop_operating_hours
		hourRows, err := database.Query(`
			SELECT shop_id, day_of_week, open_time, close_time, is_closed
			FROM shop_operating_hours
			ORDER BY day_of_week ASC
		`)
		if err == nil {
			defer hourRows.Close()
			hoursMap := map[uint][]models.ShopOperatingHours{}
			for hourRows.Next() {
				var shopID uint
				var dayNum uint8
				var h models.ShopOperatingHours
				if err := hourRows.Scan(&shopID, &dayNum, &h.Open, &h.Close, &h.IsClosed); err == nil {
					h.Day = dayOfWeekToString(dayNum)
					hoursMap[shopID] = append(hoursMap[shopID], h)
				}
			}
			for i := range shops {
				if hrs, ok := hoursMap[shops[i].ID]; ok {
					shops[i].OperatingHours = hrs
				}
			}
		}

		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(shops)
	}
}
