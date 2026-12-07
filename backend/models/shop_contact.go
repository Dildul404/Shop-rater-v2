package models

type ShopContact struct {
    Phone    string `json:"phone"`
    Email    string `json:"email,omitempty"`
    WhatsApp string `json:"whatsapp,omitempty"`
    Website  string `json:"website,omitempty"`
}