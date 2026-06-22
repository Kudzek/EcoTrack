package schema

import (
	"entgo.io/ent"
	"entgo.io/ent/schema/edge"
	"entgo.io/ent/schema/field"
)

type Friendship struct {
	ent.Schema
}

func (Friendship) Fields() []ent.Field {
	return []ent.Field{
		field.String("status").Default("pending"),
		field.Int("friend_id").Positive(),
		field.Time("created_at").Optional(),
		field.Time("accepted_at").Optional(),
	}
}

func (Friendship) Edges() []ent.Edge {
	return []ent.Edge{
		edge.From("user", User.Type).Ref("friendships").Unique().Required(),
	}
}
