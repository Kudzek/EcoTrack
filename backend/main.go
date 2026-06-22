package main

import (
	"context"
	"ecotrack/ent"
	"ecotrack/ent/role"
	"ecotrack/ent/user"
	"ecotrack/handlers"
	"ecotrack/middleware"
	"log"
	"net/http"
	"time"

	"github.com/gin-gonic/gin"
	_ "github.com/lib/pq"
	"golang.org/x/crypto/bcrypt"
)

func main() {
	// Подключение к PostgreSQL
	client, err := ent.Open("postgres", "host=localhost port=5432 user=postgres dbname=ecotrack password=123123123 sslmode=disable")
	if err != nil {
		log.Fatalf("failed opening connection to postgres: %v", err)
	}
	defer client.Close()

	// Автомиграция схемы
	ctx := context.Background()
	if err := client.Schema.Create(ctx); err != nil {
		log.Fatalf("failed creating schema resources: %v", err)
	}

	// Сидируем роли
	seedRoles(ctx, client)
	// Сидируем admin пользователя (временно, для теста)
	seedAdmin(ctx, client)

	// Настраиваем Gin
	r := gin.Default()

	// Публичные роуты
	r.GET("/health", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{
			"status": "ok",
			"time":   time.Now().Format(time.RFC3339),
		})
	})
	r.POST("/auth/register", handlers.Register(client))
	r.POST("/auth/login", handlers.Login(client))

	// Публичные роуты для каталога
	r.GET("/plants", handlers.GetPlants(client))
	r.GET("/plants/:id", handlers.GetPlantByID(client))

	// Защищённые роуты
	api := r.Group("/api")
	api.Use(middleware.AuthMiddleware())
	{
		api.POST("/plants", handlers.CreatePlant(client))
		// TODO: добавим остальные роуты
		api.POST("/user-plants", handlers.AddToCollection(client))
		api.GET("/user-plants", handlers.GetMyPlants(client))
		api.POST("/user-plants/:id/water", handlers.WaterPlant(client))
		api.GET("/user-plants/:id/logs", handlers.GetCareLogs(client))
		api.GET("/stats", handlers.GetStats(client))
	}

	log.Println("Server starting on :8080")
	r.Run(":8080")
}

func seedRoles(ctx context.Context, client *ent.Client) {
	roles := []string{"user", "expert", "admin"}
	for _, name := range roles {
		exists, _ := client.Role.Query().Where(role.Name(name)).Exist(ctx)
		if !exists {
			client.Role.Create().SetName(name).Exec(ctx)
		}
	}
	log.Println("Roles seeded")
}

func seedAdmin(ctx context.Context, client *ent.Client) {
	exists, _ := client.User.Query().Where(user.Email("admin@ecotrack.ru")).Exist(ctx)
	if exists {
		return
	}

	adminRole, _ := client.Role.Query().Where(role.Name("admin")).Only(ctx)
	if adminRole == nil {
		log.Println("Admin role not found")
		return
	}

	hash, _ := bcrypt.GenerateFromPassword([]byte("admin123"), bcrypt.DefaultCost)
	client.User.Create().
		SetEmail("admin@ecotrack.ru").
		SetPasswordHash(string(hash)).
		SetFullName("Администратор").
		SetInitials("Ад").
		SetRole(adminRole).
		SetCreatedAt(time.Now()).
		SetUpdatedAt(time.Now()).
		Save(ctx)

	log.Println("Admin user seeded: admin@ecotrack.ru / admin123")
}
