module Types
  class DataStatusType < GraphQL::Schema::Enum
    graphql_name "DataStatus"

    value "FRESH", "予定どおり届いている", value: :fresh
    value "DELAYED", "遅れている", value: :delayed
    value "STOPPED", "止まっている", value: :stopped
    value "WAITING", "まだ一度も届いていない", value: :waiting
  end
end
