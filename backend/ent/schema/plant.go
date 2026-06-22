package schema

import (
	"entgo.io/ent"
	"entgo.io/ent/schema/edge"
	"entgo.io/ent/schema/field"
)

type Plant struct {
	ent.Schema
}

func (Plant) Fields() []ent.Field {
	return []ent.Field{
		field.String("name").NotEmpty(),
		field.String("species").NotEmpty(),
		field.String("description").Optional(),
		field.String("image_url").Optional(),
		field.Int("water_frequency_days").Default(7),
		field.Int("fertilize_frequency_days").Default(30),
		field.String("light_requirements").Default("medium"),
		field.String("temperature_range").Default("18-24"),
		field.String("humidity").Default("medium"),
		field.String("difficulty").Default("easy"),
		field.String("soil_type").Optional(),
		field.Text("care_instructions").Optional(),
		field.Bool("is_verified").Default(false),
	}
}

func (Plant) Edges() []ent.Edge {
	return []ent.Edge{
		edge.To("user_plants", UserPlant.Type),
	}
}
