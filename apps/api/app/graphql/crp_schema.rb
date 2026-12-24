class CrpSchema < GraphQL::Schema
  query Types::QueryType

  # Nested customer data makes expensive queries easy to write, so bound them up front.
  max_depth 12
  max_complexity 300
  default_max_page_size 100
  validate_max_errors 20

  disable_introspection_entry_points if Rails.env.production?
end
