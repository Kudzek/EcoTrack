package handlers

import (
	"context"
	"ecotrack/ent"
	"ecotrack/ent/role"
	"ecotrack/ent/user"
	"ecotrack/utils"
	"net/http"
	"time"

	"github.com/gin-gonic/gin"
	"golang.org/x/crypto/bcrypt"
)

type RegisterRequest struct {
	Email    string `json:"email" binding:"required,email"`
	Password string `json:"password" binding:"required,min=6"`
	FullName string `json:"full_name" binding:"required"`
}

type LoginRequest struct {
	Email    string `json:"email" binding:"required,email"`
	Password string `json:"password" binding:"required"`
}

func Register(client *ent.Client) gin.HandlerFunc {
	return func(c *gin.Context) {
		var req RegisterRequest
		if err := c.ShouldBindJSON(&req); err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
			return
		}

		ctx := context.Background()

		// Проверяем, существует ли пользователь
		exists, _ := client.User.Query().Where(user.Email(req.Email)).Exist(ctx)
		if exists {
			c.JSON(http.StatusConflict, gin.H{"error": "user already exists"})
			return
		}

		// Хешируем пароль
		hash, err := bcrypt.GenerateFromPassword([]byte(req.Password), bcrypt.DefaultCost)
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to hash password"})
			return
		}

		// Находим роль "user"
		roleEntity, err := client.Role.Query().Where(role.Name("user")).Only(ctx)
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "role not found"})
			return
		}

		// Создаём пользователя
		newUser, err := client.User.Create().
			SetEmail(req.Email).
			SetPasswordHash(string(hash)).
			SetFullName(req.FullName).
			SetInitials(getInitials(req.FullName)).
			SetRole(roleEntity).
			SetCreatedAt(time.Now()).
			SetUpdatedAt(time.Now()).
			Save(ctx)

		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to create user"})
			return
		}

		// Создаём настройки уведомлений по умолчанию
		_, _ = client.NotificationSetting.Create().
			SetUser(newUser).
			SetUpdatedAt(time.Now()).
			Save(ctx)

		// Генерируем токен
		token, err := utils.GenerateToken(newUser.ID, newUser.Email, "user")
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to generate token"})
			return
		}

		c.JSON(http.StatusCreated, gin.H{
			"token": token,
			"user": gin.H{
				"id":        newUser.ID,
				"email":     newUser.Email,
				"full_name": newUser.FullName,
				"role":      "user",
			},
		})
	}
}

func Login(client *ent.Client) gin.HandlerFunc {
	return func(c *gin.Context) {
		var req LoginRequest
		if err := c.ShouldBindJSON(&req); err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
			return
		}

		ctx := context.Background()

		// Ищем пользователя
		u, err := client.User.Query().Where(user.Email(req.Email)).WithRole().Only(ctx)
		if err != nil {
			c.JSON(http.StatusUnauthorized, gin.H{"error": "invalid credentials"})
			return
		}

		// Проверяем пароль
		if err := bcrypt.CompareHashAndPassword([]byte(u.PasswordHash), []byte(req.Password)); err != nil {
			c.JSON(http.StatusUnauthorized, gin.H{"error": "invalid credentials"})
			return
		}

		// Обновляем last_login
		_, _ = client.User.UpdateOne(u).SetLastLoginAt(time.Now()).Save(ctx)

		// Генерируем токен
		roleName := u.Edges.Role.Name
		token, err := utils.GenerateToken(u.ID, u.Email, roleName)
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to generate token"})
			return
		}

		c.JSON(http.StatusOK, gin.H{
			"token": token,
			"user": gin.H{
				"id":        u.ID,
				"email":     u.Email,
				"full_name": u.FullName,
				"role":      roleName,
			},
		})
	}
}

func getInitials(fullName string) string {
	if len(fullName) == 0 {
		return ""
	}
	if len(fullName) >= 2 {
		return fullName[:2]
	}
	return fullName
}
