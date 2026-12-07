package models

type ShopAddress struct {
    Street     string `json:"street"`
    District   string `json:"district"`
    City       string `json:"city"`
    Province   string `json:"province"`
    PostalCode string `json:"postalCode"`
    Country    string `json:"country"`
}