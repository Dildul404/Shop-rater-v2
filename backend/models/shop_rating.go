package models

type ShopRating struct {
    Average      float64 `json:"average"`
    TotalReviews uint    `json:"totalReviews"`
}