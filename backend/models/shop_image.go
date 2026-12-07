package models

type ShopImage struct {
    ID        uint   `json:"id"`
    URL       string `json:"url"`
    Alt       string `json:"alt"`
    IsPrimary bool   `json:"isPrimary"`
}