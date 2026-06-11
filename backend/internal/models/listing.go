package models

import (
	"time"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

// ListingStatus is the lifecycle of an ad.
type ListingStatus string

const (
	ListingStatusActive   ListingStatus = "active"
	ListingStatusSold     ListingStatus = "sold"
	ListingStatusArchived ListingStatus = "archived"
)

// Listing is a single classified ad.
type Listing struct {
	ID          uuid.UUID      `gorm:"type:uuid;primaryKey;default:gen_random_uuid()" json:"id"`
	UserID      uuid.UUID      `gorm:"type:uuid;index;not null" json:"user_id"`
	User        *User          `gorm:"foreignKey:UserID" json:"user,omitempty"`
	CategoryID  uuid.UUID      `gorm:"type:uuid;index;not null" json:"category_id"`
	Category    *Category      `gorm:"foreignKey:CategoryID" json:"category,omitempty"`
	Title       string         `gorm:"size:200;not null" json:"title"`
	Description string         `gorm:"type:text;not null" json:"description"`
	Price       float64        `gorm:"type:decimal(12,2);not null;default:0" json:"price"`
	Currency    string         `gorm:"size:3;not null;default:'EUR'" json:"currency"`
	City        string         `gorm:"size:100;index" json:"city"`
	PostalCode  string         `gorm:"size:10;index" json:"postal_code"`
	Status      ListingStatus  `gorm:"size:20;not null;default:'active';index" json:"status"`
	Images      []ListingImage `gorm:"foreignKey:ListingID;constraint:OnDelete:CASCADE" json:"images"`
	CreatedAt   time.Time      `json:"created_at"`
	UpdatedAt   time.Time      `json:"updated_at"`
	DeletedAt   gorm.DeletedAt `gorm:"index" json:"-"`
}

func (Listing) TableName() string { return "listings" }

// ListingImage is a photo attached to a listing.
type ListingImage struct {
	ID        uuid.UUID `gorm:"type:uuid;primaryKey;default:gen_random_uuid()" json:"id"`
	ListingID uuid.UUID `gorm:"type:uuid;index;not null" json:"listing_id"`
	URL       string    `gorm:"size:500;not null" json:"url"`
	Position  int       `gorm:"default:0" json:"position"`
	CreatedAt time.Time `json:"created_at"`
}

func (ListingImage) TableName() string { return "listing_images" }
