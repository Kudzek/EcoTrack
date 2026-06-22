package handlers

import (
	"context"
	"ecotrack/ent"
	"ecotrack/ent/carelog"
	"ecotrack/ent/careschedule"
	"ecotrack/ent/user"
	"ecotrack/ent/userplant"
	"net/http"
	"strconv"
	"time"

	"github.com/gin-gonic/gin"
)

type AddToCollectionRequest struct {
	PlantID  int    `json:"plant_id" binding:"required"`
	Nickname string `json:"nickname"`
	Location string `json:"location"`
	Notes    string `json:"notes"`
}

func AddToCollection(client *ent.Client) gin.HandlerFunc {
	return func(c *gin.Context) {
		userID, _ := c.Get("user_id")
		uid := userID.(int)

		var req AddToCollectionRequest
		if err := c.ShouldBindJSON(&req); err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
			return
		}

		ctx := context.Background()

		// Проверяем, существует ли растение
		p, err := client.Plant.Get(ctx, req.PlantID)
		if err != nil {
			c.JSON(http.StatusNotFound, gin.H{"error": "plant not found"})
			return
		}

		// Создаём запись в коллекции пользователя
		up, err := client.UserPlant.Create().
			SetUserID(uid).
			SetPlantID(req.PlantID).
			SetNickname(req.Nickname).
			SetLocation(req.Location).
			SetNotes(req.Notes).
			SetAcquiredAt(time.Now()).
			SetHealthScore(100).
			SetCreatedAt(time.Now()).
			SetUpdatedAt(time.Now()).
			Save(ctx)

		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to add plant"})
			return
		}

		// Создаём расписание полива
		_, _ = client.CareSchedule.Create().
			SetUserPlant(up).
			SetCareType("water").
			SetFrequencyDays(p.WaterFrequencyDays).
			SetNextDue(time.Now().AddDate(0, 0, p.WaterFrequencyDays)).
			SetSeason("all").
			SetCreatedAt(time.Now()).
			Save(ctx)

		// Создаём расписание подкормки
		_, _ = client.CareSchedule.Create().
			SetUserPlant(up).
			SetCareType("fertilize").
			SetFrequencyDays(p.FertilizeFrequencyDays).
			SetNextDue(time.Now().AddDate(0, 0, p.FertilizeFrequencyDays)).
			SetSeason("all").
			SetCreatedAt(time.Now()).
			Save(ctx)

		c.JSON(http.StatusCreated, gin.H{
			"message":    "plant added to collection",
			"user_plant": up,
		})
	}
}

func GetMyPlants(client *ent.Client) gin.HandlerFunc {
	return func(c *gin.Context) {
		userID, _ := c.Get("user_id")
		uid := userID.(int)

		ctx := context.Background()
		plants, err := client.UserPlant.Query().
			Where(userplant.HasUserWith(user.ID(uid))).
			WithPlant().
			All(ctx)

		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to fetch plants"})
			return
		}

		c.JSON(http.StatusOK, plants)
	}
}

func WaterPlant(client *ent.Client) gin.HandlerFunc {
	return func(c *gin.Context) {
		userID, _ := c.Get("user_id")
		uid := userID.(int)

		id, err := strconv.Atoi(c.Param("id"))
		if err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": "invalid id"})
			return
		}

		ctx := context.Background()

		// Проверяем, что растение принадлежит пользователю
		up, err := client.UserPlant.Query().
			Where(userplant.ID(id), userplant.HasUserWith(user.ID(uid))).
			WithPlant().
			Only(ctx)

		if err != nil {
			c.JSON(http.StatusNotFound, gin.H{"error": "plant not found"})
			return
		}

		now := time.Now()

		// Обновляем last_watered
		_, _ = client.UserPlant.UpdateOne(up).
			SetLastWatered(now).
			SetUpdatedAt(now).
			Save(ctx)

		// Создаём запись в дневнике
		_, _ = client.CareLog.Create().
			SetUserID(uid).
			SetUserPlantID(id).
			SetActionType("water").
			SetNote("Полив").
			SetPerformedAt(now).
			Save(ctx)

		// Обновляем расписание полива
		schedules, _ := client.CareSchedule.Query().
			Where(careschedule.HasUserPlantWith(userplant.ID(id))).
			All(ctx)

		for _, s := range schedules {
			if s.CareType == "water" {
				client.CareSchedule.UpdateOne(s).
					SetLastPerformed(now).
					SetNextDue(now.AddDate(0, 0, up.Edges.Plant.WaterFrequencyDays)).
					Save(ctx)
			}
		}

		c.JSON(http.StatusOK, gin.H{
			"message":      "plant watered",
			"last_watered": now,
		})
	}
}

func GetCareLogs(client *ent.Client) gin.HandlerFunc {
	return func(c *gin.Context) {
		id, err := strconv.Atoi(c.Param("id"))
		if err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": "invalid id"})
			return
		}

		userID, _ := c.Get("user_id")
		uid := userID.(int)

		ctx := context.Background()

		// Проверяем, что растение принадлежит пользователю
		_, err = client.UserPlant.Query().
			Where(userplant.ID(id), userplant.HasUserWith(user.ID(uid))).
			Only(ctx)

		if err != nil {
			c.JSON(http.StatusNotFound, gin.H{"error": "plant not found"})
			return
		}

		logs, err := client.CareLog.Query().
			Where(carelog.HasUserPlantWith(userplant.ID(id))).
			Order(ent.Desc(carelog.FieldPerformedAt)).
			All(ctx)

		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to fetch logs"})
			return
		}

		c.JSON(http.StatusOK, logs)
	}
}
