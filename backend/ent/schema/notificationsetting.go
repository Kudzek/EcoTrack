package schema

import (
	"entgo.io/ent"
	"entgo.io/ent/schema/edge"
	"entgo.io/ent/schema/field"
)

type NotificationSetting struct {
	ent.Schema
}

func (NotificationSetting) Fields() []ent.Field {
	return []ent.Field{
		field.Bool("push_enabled").Default(true),
		field.Bool("sound_enabled").Default(true),
		field.Bool("vibration_enabled").Default(true),
		field.Int("reminder_days_before").Default(1),
		field.String("quiet_hours_start").Default("22:00"),
		field.String("quiet_hours_end").Default("08:00"),
		field.Bool("notify_water").Default(true),
		field.Bool("notify_fertilize").Default(true),
		field.Bool("notify_health").Default(true),
		field.Bool("notify_social").Default(true),
		field.Time("updated_at").Optional(),
	}
}

func (NotificationSetting) Edges() []ent.Edge {
	return []ent.Edge{
		edge.From("user", User.Type).Ref("notification_settings").Unique().Required(),
	}
}
