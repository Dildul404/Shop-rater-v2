package models

type ShopCategory struct {
    ID   uint   `json:"id"`
    Name string `json:"name"`
    Slug string `json:"slug"`
    Icon string `json:"icon,omitempty"`
}