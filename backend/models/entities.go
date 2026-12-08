package models

// ShopEntity merepresentasikan tabel `shops` di database.
type ShopEntity struct {
	ID          uint     `gorm:"primaryKey;column:id"`
	OwnerID     *uint    `gorm:"column:owner_id"`
	CategoryID  uint     `gorm:"column:category_id"`
	LocationID  uint     `gorm:"column:location_id"`
	Name        string   `gorm:"column:name"`
	Slug        string   `gorm:"column:slug"`
	Description string   `gorm:"column:description"`
	Latitude    float64  `gorm:"column:latitude"`
	Longitude   float64  `gorm:"column:longitude"`
	Status      string   `gorm:"column:status"`

	Category       *CategoryEntity            `gorm:"foreignKey:CategoryID;references:ID"`
	Location       *LocationEntity            `gorm:"foreignKey:LocationID;references:ID"`
	Address        *ShopAddressEntity         `gorm:"foreignKey:ShopID;references:ID"`
	Contact        *ShopContactEntity         `gorm:"foreignKey:ShopID;references:ID"`
	SocialMedia    *ShopSocialMediaEntity     `gorm:"foreignKey:ShopID;references:ID"`
	Images         []ShopImageEntity          `gorm:"foreignKey:ShopID;references:ID"`
	OperatingHours []ShopOperatingHoursEntity `gorm:"foreignKey:ShopID;references:ID"`
	Reviews        []ShopReviewEntity         `gorm:"foreignKey:ShopID;references:ID"`
}

func (ShopEntity) TableName() string { return "shops" }

type CategoryEntity struct {
	ID   uint   `gorm:"primaryKey;column:id"`
	Name string `gorm:"column:name"`
	Slug string `gorm:"column:slug"`
	Icon string `gorm:"column:icon"`
}

func (CategoryEntity) TableName() string { return "categories" }

type LocationEntity struct {
	ID       uint   `gorm:"primaryKey;column:id"`
	Name     string `gorm:"column:name"`
	Type     string `gorm:"column:type"`
	ParentID *uint  `gorm:"column:parent_id"`
}

func (LocationEntity) TableName() string { return "locations" }

type ShopAddressEntity struct {
	ShopID     uint   `gorm:"primaryKey;column:shop_id"`
	Street     string `gorm:"column:street"`
	PostalCode string `gorm:"column:postal_code"`
	Country    string `gorm:"column:country"`
}

func (ShopAddressEntity) TableName() string { return "shop_addresses" }

type ShopContactEntity struct {
	ShopID   uint   `gorm:"primaryKey;column:shop_id"`
	Phone    string `gorm:"column:phone"`
	Email    string `gorm:"column:email"`
	WhatsApp string `gorm:"column:whatsapp"`
	Website  string `gorm:"column:website"`
}

func (ShopContactEntity) TableName() string { return "shop_contacts" }

type ShopSocialMediaEntity struct {
	ShopID    uint   `gorm:"primaryKey;column:shop_id"`
	Instagram string `gorm:"column:instagram"`
	Facebook  string `gorm:"column:facebook"`
	TikTok    string `gorm:"column:tiktok"`
}

func (ShopSocialMediaEntity) TableName() string { return "shop_social_media" }

type ShopImageEntity struct {
	ID        uint   `gorm:"primaryKey;column:id"`
	ShopID    uint   `gorm:"column:shop_id"`
	URL       string `gorm:"column:url"`
	Alt       string `gorm:"column:alt"`
	IsPrimary bool   `gorm:"column:is_primary"`
}

func (ShopImageEntity) TableName() string { return "shop_images" }

type ShopOperatingHoursEntity struct {
	ID        uint    `gorm:"primaryKey;column:id"`
	ShopID    uint    `gorm:"column:shop_id"`
	DayOfWeek uint8   `gorm:"column:day_of_week"`
	OpenTime  *string `gorm:"column:open_time"`
	CloseTime *string `gorm:"column:close_time"`
	IsClosed  bool    `gorm:"column:is_closed"`
}

func (ShopOperatingHoursEntity) TableName() string { return "shop_operating_hours" }

type ShopReviewEntity struct {
	ID     uint  `gorm:"primaryKey;column:id"`
	ShopID uint  `gorm:"column:shop_id"`
	UserID uint  `gorm:"column:user_id"`
	Rating uint8 `gorm:"column:rating"`
}

func (ShopReviewEntity) TableName() string { return "shop_reviews" }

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

// ToDTO mengonversi ShopEntity ke struct response JSON Shop yang diharapkan frontend.
func (e ShopEntity) ToDTO() Shop {
	s := Shop{
		ID:          e.ID,
		Name:        e.Name,
		Slug:        e.Slug,
		Description: e.Description,
		Coordinates: ShopCoordinates{
			Lat: e.Latitude,
			Lng: e.Longitude,
		},
		Images:         make([]ShopImage, 0, len(e.Images)),
		OperatingHours: make([]ShopOperatingHours, 0, len(e.OperatingHours)),
	}

	if e.Address != nil {
		s.Address.Street = e.Address.Street
		s.Address.PostalCode = e.Address.PostalCode
		s.Address.Country = e.Address.Country
	}
	if e.Location != nil {
		s.Address.City = e.Location.Name
	}

	if e.Category != nil {
		s.Category = ShopCategory{
			ID:   e.Category.ID,
			Name: e.Category.Name,
			Slug: e.Category.Slug,
			Icon: e.Category.Icon,
		}
	}

	if e.Contact != nil {
		s.Contact = ShopContact{
			Phone:    e.Contact.Phone,
			Email:    e.Contact.Email,
			WhatsApp: e.Contact.WhatsApp,
			Website:  e.Contact.Website,
		}
	}

	if e.SocialMedia != nil {
		s.SocialMedia = ShopSocialMedia{
			Instagram: e.SocialMedia.Instagram,
			Facebook:  e.SocialMedia.Facebook,
			TikTok:    e.SocialMedia.TikTok,
		}
	}

	for _, img := range e.Images {
		s.Images = append(s.Images, ShopImage{
			ID:        img.ID,
			URL:       img.URL,
			Alt:       img.Alt,
			IsPrimary: img.IsPrimary,
		})
	}

	for _, h := range e.OperatingHours {
		s.OperatingHours = append(s.OperatingHours, ShopOperatingHours{
			Day:      dayOfWeekToString(h.DayOfWeek),
			Open:     h.OpenTime,
			Close:    h.CloseTime,
			IsClosed: h.IsClosed,
		})
	}

	if total := len(e.Reviews); total > 0 {
		var sum uint
		for _, r := range e.Reviews {
			sum += uint(r.Rating)
		}
		s.Rating = ShopRating{
			Average:      float64(sum) / float64(total),
			TotalReviews: uint(total),
		}
	}

	return s
}
