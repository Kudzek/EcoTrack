package schema

import (
	"entgo.io/ent"
	"entgo.io/ent/schema/edge"
	"entgo.io/ent/schema/field"
)

type ExportLog struct {
	ent.Schema
}

func (ExportLog) Fields() []ent.Field {
	return []ent.Field{
		field.String("export_type").NotEmpty(),
		field.String("file_name").Optional(),
		field.Int("record_count").Optional(),
		field.Time("exported_at").Optional(),
	}
}

func (ExportLog) Edges() []ent.Edge {
	return []ent.Edge{
		edge.From("user", User.Type).Ref("export_logs").Unique().Required(),
	}
}
