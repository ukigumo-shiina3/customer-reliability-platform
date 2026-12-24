module Types
  class AuditLogPageType < BaseObject
    graphql_name "AuditLogPage"

    field :nodes, [ AuditLogType ], null: false
    field :total_count, Integer, null: false
    field :page, Integer, null: false
    field :page_count, Integer, null: false
  end
end
