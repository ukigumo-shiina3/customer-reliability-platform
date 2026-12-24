class GraphqlController < ApplicationController
  include ActionController::HttpAuthentication::Token::ControllerMethods

  def execute
    session = authenticate_with_http_token { |token| Session.authenticate(token) }
    result = CrpSchema.execute(
      params[:query],
      variables: variables,
      operation_name: params[:operationName],
      context: { session:, membership: session&.membership }
    )
    render json: result
  end

  private

  # Values stay untrusted: GraphQL validates them against the schema's argument types.
  def variables
    raw = params[:variables]
    raw.is_a?(ActionController::Parameters) ? raw.to_unsafe_h : {}
  end
end
