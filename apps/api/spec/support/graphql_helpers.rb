module GraphqlHelpers
  def graphql(query, as: nil, token: nil, **variables)
    token ||= Session.start!(as).token if as
    headers = token ? { "Authorization" => "Bearer #{token}" } : {}
    post "/graphql", params: { query:, variables: }, headers:, as: :json
    response.parsed_body
  end

  def error_codes
    response.parsed_body.fetch("errors", []).map { |error| error.dig("extensions", "code") }
  end
end
