package handlers

import (
	"context"
	"ecotrack/ent"
	"ecotrack/ent/carelog"
	"ecotrack/ent/user"
	"ecotrack/ent/userplant"
	"net/http"
	"time"

	"github.com/gin-gonic/gin"
)

func GetStats(client *ent.Client) gin.HandlerFunc {
	return func(c *gin.Context) {
		userID, _ := c.Get("user_id")
		uid := userID.(int)

		ctx := context.Background()

		// Количество растений
		totalPlants, _ := client.UserPlant.Query().
			Where(userplant.HasUserWith(user.ID(uid))).
			Count(ctx)

		// Поливов сегодня
		today := time.Now().Truncate(24 * time.Hour)
		watersToday, _ := client.CareLog.Query().
			Where(
				carelog.HasUserWith(user.ID(uid)),
				carelog.ActionType("water"),
				carelog.PerformedAtGTE(today),
			).
			Count(ctx)

		// Всего поливов
		totalWaters, _ := client.CareLog.Query().
			Where(
				carelog.HasUserWith(user.ID(uid)),
				carelog.ActionType("water"),
			).
			Count(ctx)

		// Среднее здоровье
		plants, _ := client.UserPlant.Query().
			Where(userplant.HasUserWith(user.ID(uid))).
			All(ctx)

		avgHealth := 100
		if len(plants) > 0 {
			sum := 0
			for _, p := range plants {
				sum += p.HealthScore
			}
			avgHealth = sum / len(plants)
		}

		// Дней в системе
		u, _ := client.User.Get(ctx, uid)
		daysActive := 1
		if u != nil {
			daysActive = int(time.Since(u.CreatedAt).Hours() / 24)
			if daysActive < 1 {
				daysActive = 1
			}
		}

		c.JSON(http.StatusOK, gin.H{
			"total_plants": totalPlants,
			"waters_today": watersToday,
			"total_waters": totalWaters,
			"avg_health":   avgHealth,
			"days_active":  daysActive,
		})
	}
}
