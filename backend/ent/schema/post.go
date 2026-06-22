package schema

import (
	"entgo.io/ent"
	"entgo.io/ent/schema/edge"
	"entgo.io/ent/schema/field"
)

type Post struct {
	ent.Schema
}

func (Post) Fields() []ent.Field {
	return []ent.Field{
		field.String("content").NotEmpty(),
		field.String("image_url").Optional(),
		field.Int("likes_count").Default(0),
		field.Int("comments_count").Default(0),
		field.Time("created_at").Optional(),
		field.Time("updated_at").Optional(),
	}
}

func (Post) Edges() []ent.Edge {
	return []ent.Edge{
		edge.From("user", User.Type).Ref("posts").Unique().Required(),
	}
}
