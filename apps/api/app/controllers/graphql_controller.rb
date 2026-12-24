class GraphqlController < ApplicationController
  include ActionController::HttpAuthentication::Token::ControllerMethods

  MAX_BYTES = 1.megabyte

  def execute
    return head(:content_too_large) if request.raw_post.bytesize > MAX_BYTES

    session = authenticate_with_http_token { |token| Session.authenticate(token) }
    result = CrpSchema.execute(
      params[:query],
      variables: variables,
      operation_name: params[:operationName],
      context: { session:, membership: session&.membership, client_ip: request.remote_ip }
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
