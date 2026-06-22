package schema

import (
	"entgo.io/ent"
	"entgo.io/ent/schema/edge"
	"entgo.io/ent/schema/field"
)

type Notification struct {
	ent.Schema
}

func (Notification) Fields() []ent.Field {
	return []ent.Field{
		field.String("title").NotEmpty(),
		field.Text("body").Optional(),
		field.String("notification_type").NotEmpty(),
		field.Bool("is_read").Default(false),
		field.Time("scheduled_at").Optional(),
		field.Time("sent_at").Optional(),
		field.Time("created_at").Optional(),
	}
}

func (Notification) Edges() []ent.Edge {
	return []ent.Edge{
		edge.From("user", User.Type).Ref("notifications").Unique().Required(),
	}
}
