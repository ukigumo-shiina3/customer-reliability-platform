class CrpSchema < GraphQL::Schema
  query Types::QueryType
  mutation Types::MutationType

  # Nested customer data makes expensive queries easy to write, so bound them up front.
  max_depth 12
  max_complexity 300
  default_max_page_size 100
  complexity_cost_calculation_mode :future
  validate_max_errors 20
  max_query_string_tokens 5_000

  disable_introspection_entry_points if Rails.env.production?

  # The same answer for "does not exist" and "belongs to another organization".
  rescue_from(ActiveRecord::RecordNotFound) do
    raise ApiError.new(:not_found, "対象が見つかりません。")
  end

  # Model messages are written for the user.
  rescue_from(ActiveRecord::RecordInvalid) do |error|
    raise ApiError.new(:invalid, error.record.errors.map(&:message).uniq.join(" "))
  end

  rescue_from(Investigation::NotAllowed, JobRerun::NotAllowed, AgentRun::NotAllowed, Erasure::NotAllowed) do |error|
    raise ApiError.new(:not_allowed, error.message)
  end
end
