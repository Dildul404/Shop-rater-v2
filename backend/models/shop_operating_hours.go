package models

type ShopOperatingHours struct {
    Day      string  `json:"day"`
    Open     *string `json:"open"`
    Close    *string `json:"close"`
    IsClosed bool    `json:"isClosed"`
}