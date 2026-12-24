module Types
  class SystemStatusType < BaseObject
    field :database_connected, Boolean, null: false, method: :database_connected?
    field :checked_at, GraphQL::Types::ISO8601DateTime, null: false
  end
end
