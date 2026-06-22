package schema

import (
	"entgo.io/ent"
	"entgo.io/ent/schema/edge"
	"entgo.io/ent/schema/field"
)

type CareSchedule struct {
	ent.Schema
}

func (CareSchedule) Fields() []ent.Field {
	return []ent.Field{
		field.String("care_type").NotEmpty(),
		field.Int("frequency_days").Min(1),
		field.Time("next_due").Optional(),
		field.Time("last_performed").Optional(),
		field.Bool("is_active").Default(true),
		field.String("season").Default("all"),
		field.Time("created_at").Optional(),
	}
}

func (CareSchedule) Edges() []ent.Edge {
	return []ent.Edge{
		edge.From("user_plant", UserPlant.Type).Ref("care_schedules").Unique().Required(),
		edge.To("care_logs", CareLog.Type),
	}
}
