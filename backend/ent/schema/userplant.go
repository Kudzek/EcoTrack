package schema

import (
	"entgo.io/ent"
	"entgo.io/ent/schema/edge"
	"entgo.io/ent/schema/field"
)

type UserPlant struct {
	ent.Schema
}

func (UserPlant) Fields() []ent.Field {
	return []ent.Field{
		field.String("nickname").Optional(),
		field.String("photo_url").Optional(),
		field.Time("acquired_at").Optional(),
		field.Time("last_watered").Optional(),
		field.Time("last_fertilized").Optional(),
		field.String("location").Optional(),
		field.String("notes").Optional(),
		field.Int("health_score").Default(100).Min(0).Max(100),
		field.Bool("is_archived").Default(false),
		field.Time("created_at").Optional(),
		field.Time("updated_at").Optional(),
	}
}

func (UserPlant) Edges() []ent.Edge {
	return []ent.Edge{
		edge.From("user", User.Type).Ref("user_plants").Unique().Required(),
		edge.From("plant", Plant.Type).Ref("user_plants").Unique().Required(),
		edge.To("care_schedules", CareSchedule.Type),
		edge.To("care_logs", CareLog.Type),
	}
}
