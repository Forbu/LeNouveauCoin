package models

import (
	"time"

	"github.com/google/uuid"
)

// Category is a LeBonCoin-style classification (Voitures, Immobilier, etc.).
// Categories may have a parent for sub-categories.
type Category struct {
	ID        uuid.UUID  `gorm:"type:uuid;primaryKey;default:gen_random_uuid()" json:"id"`
	Name      string     `gorm:"size:100;not null" json:"name"`
	Slug      string     `gorm:"size:100;uniqueIndex;not null" json:"slug"`
	Icon      string     `gorm:"size:50" json:"icon,omitempty"`
	ParentID  *uuid.UUID `gorm:"type:uuid;index" json:"parent_id,omitempty"`
	Parent    *Category  `gorm:"foreignKey:ParentID" json:"parent,omitempty"`
	Position  int        `gorm:"default:0" json:"position"`
	CreatedAt time.Time  `json:"created_at"`
	UpdatedAt time.Time  `json:"updated_at"`
}

func (Category) TableName() string { return "categories" }
