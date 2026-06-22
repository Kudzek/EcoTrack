package schema

import (
	"entgo.io/ent"
	"entgo.io/ent/schema/edge"
	"entgo.io/ent/schema/field"
	"entgo.io/ent/schema/index"
)

type User struct {
	ent.Schema
}

func (User) Fields() []ent.Field {
	return []ent.Field{
		field.String("email").Unique().NotEmpty(),
		field.String("password_hash").NotEmpty(),
		field.String("full_name").NotEmpty(),
		field.String("initials").MaxLen(10),
		field.String("avatar_color").Default("#4CAF50"),
		field.Bool("is_active").Default(true),
		field.Time("last_login_at").Optional(),
		field.Time("created_at").Optional(),
		field.Time("updated_at").Optional(),
	}
}

func (User) Edges() []ent.Edge {
	return []ent.Edge{
		edge.From("role", Role.Type).Ref("users").Unique().Required(),
		edge.To("user_plants", UserPlant.Type),
		edge.To("care_logs", CareLog.Type),
		edge.To("notifications", Notification.Type),
		edge.To("notification_settings", NotificationSetting.Type).Unique(),
		edge.To("diagnosis_history", DiagnosisHistory.Type),
		edge.To("friendships", Friendship.Type),
		edge.To("posts", Post.Type),
		edge.To("export_logs", ExportLog.Type),
	}
}

func (User) Indexes() []ent.Index {
	return []ent.Index{
		index.Fields("email").Unique(),
	}
}