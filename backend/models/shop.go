package models

type Shop struct {
    ID             uint                `json:"id"`
    Name           string              `json:"name"`
    Slug           string              `json:"slug"`
    Description    string              `json:"description"`
    Address        ShopAddress         `json:"address"`
    Coordinates    ShopCoordinates     `json:"coordinates"`
    Category       ShopCategory        `json:"category"`
    OperatingHours []ShopOperatingHours `json:"operatingHours"`
    Contact        ShopContact         `json:"contact"`
    SocialMedia    ShopSocialMedia     `json:"socialMedia"`
    Images         []ShopImage         `json:"images"`
    Rating         ShopRating          `json:"rating"`
    Distance       *float64             `json:"distance,omitempty"`
}