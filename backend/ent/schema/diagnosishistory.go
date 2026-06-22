package schema

import (
	"entgo.io/ent"
	"entgo.io/ent/schema/edge"
	"entgo.io/ent/schema/field"
)

type DiagnosisHistory struct {
	ent.Schema
}

func (DiagnosisHistory) Fields() []ent.Field {
	return []ent.Field{
		field.String("symptoms").NotEmpty(),
		field.String("diagnosis").NotEmpty(),
		field.String("recommendation").NotEmpty(),
		field.Int("confidence_score").Min(0).Max(100),
		field.Bool("was_helpful").Optional(),
		field.Time("created_at").Optional(),
	}
}

func (DiagnosisHistory) Edges() []ent.Edge {
	return []ent.Edge{
		edge.From("user", User.Type).Ref("diagnosis_history").Unique().Required(),
	}
}
