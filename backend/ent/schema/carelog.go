package schema

import (
	"entgo.io/ent"
	"entgo.io/ent/schema/edge"
	"entgo.io/ent/schema/field"
)

type CareLog struct {
	ent.Schema
}

func (CareLog) Fields() []ent.Field {
	return []ent.Field{
		field.String("action_type").NotEmpty(),
		field.String("note").Optional(),
		field.String("photo_url").Optional(),
		field.Int("health_score_after").Optional().Min(0).Max(100),
		field.Time("performed_at").Optional(),
	}
}

func (CareLog) Edges() []ent.Edge {
	return []ent.Edge{
		edge.From("user", User.Type).Ref("care_logs").Unique().Required(),
		edge.From("user_plant", UserPlant.Type).Ref("care_logs").Unique().Required(),
		edge.From("care_schedule", CareSchedule.Type).Ref("care_logs").Unique(),
	}
}
