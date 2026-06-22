package handlers

import (
	"context"
	"ecotrack/ent"
	"ecotrack/ent/plant"
	"net/http"
	"strconv"

	"github.com/gin-gonic/gin"
)

func GetPlants(client *ent.Client) gin.HandlerFunc {
	return func(c *gin.Context) {
		ctx := context.Background()
		search := c.Query("search")

		query := client.Plant.Query()

		if search != "" {
			query = query.Where(plant.NameContains(search))
		}

		plants, err := query.All(ctx)
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to fetch plants"})
			return
		}

		c.JSON(http.StatusOK, plants)
	}
}

func GetPlantByID(client *ent.Client) gin.HandlerFunc {
	return func(c *gin.Context) {
		id, err := strconv.Atoi(c.Param("id"))
		if err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": "invalid id"})
			return
		}

		ctx := context.Background()
		p, err := client.Plant.Get(ctx, id)
		if err != nil {
			c.JSON(http.StatusNotFound, gin.H{"error": "plant not found"})
			return
		}

		c.JSON(http.StatusOK, p)
	}
}

func CreatePlant(client *ent.Client) gin.HandlerFunc {
	return func(c *gin.Context) {
		roleVal, _ := c.Get("role")
		if roleVal != "admin" && roleVal != "expert" {
			c.JSON(http.StatusForbidden, gin.H{"error": "insufficient permissions"})
			return
		}

		var req struct {
			Name                   string `json:"name" binding:"required"`
			Species                string `json:"species" binding:"required"`
			Description            string `json:"description"`
			WaterFrequencyDays     int    `json:"water_frequency_days"`
			FertilizeFrequencyDays int    `json:"fertilize_frequency_days"`
			LightRequirements      string `json:"light_requirements"`
			TemperatureRange       string `json:"temperature_range"`
			Humidity               string `json:"humidity"`
			Difficulty             string `json:"difficulty"`
			SoilType               string `json:"soil_type"`
			CareInstructions       string `json:"care_instructions"`
		}

		if err := c.ShouldBindJSON(&req); err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
			return
		}

		ctx := context.Background()
		p, err := client.Plant.Create().
			SetName(req.Name).
			SetSpecies(req.Species).
			SetDescription(req.Description).
			SetWaterFrequencyDays(req.WaterFrequencyDays).
			SetFertilizeFrequencyDays(req.FertilizeFrequencyDays).
			SetLightRequirements(req.LightRequirements).
			SetTemperatureRange(req.TemperatureRange).
			SetHumidity(req.Humidity).
			SetDifficulty(req.Difficulty).
			SetSoilType(req.SoilType).
			SetCareInstructions(req.CareInstructions).
			Save(ctx)

		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to create plant"})
			return
		}

		c.JSON(http.StatusCreated, p)
	}
}
