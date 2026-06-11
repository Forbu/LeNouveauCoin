package database

import (
	"github.com/google/uuid"
	"github.com/lenouveaucoin/backend/internal/models"
	"gorm.io/gorm"
)

// SeedCategories inserts the LeBonCoin-style top-level categories
// if they don't already exist. Idempotent: keyed on slug.
func SeedCategories(db *gorm.DB) error {
	seeds := []models.Category{
		{Name: "Véhicules", Slug: "vehicules", Icon: "directions_car", Position: 1},
		{Name: "Immobilier", Slug: "immobilier", Icon: "home", Position: 2},
		{Name: "Mode", Slug: "mode", Icon: "checkroom", Position: 3},
		{Name: "Maison", Slug: "maison", Icon: "chair", Position: 4},
		{Name: "Multimédia", Slug: "multimedia", Icon: "smartphone", Position: 5},
		{Name: "Loisirs", Slug: "loisirs", Icon: "sports_esports", Position: 6},
		{Name: "Animaux", Slug: "animaux", Icon: "pets", Position: 7},
		{Name: "Emploi", Slug: "emploi", Icon: "work", Position: 8},
		{Name: "Services", Slug: "services", Icon: "handyman", Position: 9},
		{Name: "Autres", Slug: "autres", Icon: "category", Position: 99},
	}

	for _, c := range seeds {
		var existing models.Category
		err := db.Where("slug = ?", c.Slug).First(&existing).Error
		if err == gorm.ErrRecordNotFound {
			c.ID = uuid.New()
			if err := db.Create(&c).Error; err != nil {
				return err
			}
		} else if err != nil {
			return err
		}
	}
	return nil
}
