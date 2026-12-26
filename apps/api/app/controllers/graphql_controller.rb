class GraphqlController < ApplicationController
  include ActionController::HttpAuthentication::Token::ControllerMethods

  MAX_BYTES = 1.megabyte

  before_action :require_web_app

  def execute
    return head(:content_too_large) if request.raw_post.bytesize > MAX_BYTES

    session = authenticate_with_http_token { |token| Session.authenticate(token) }
    result = CrpSchema.execute(
      params[:query],
      variables: variables,
      operation_name: params[:operationName],
      context: { session:, membership: session&.membership, client_ip: }
    )
    render json: result
  end

  private

  # Where anyone can reach this server, only the web app may ask. Without WEB_TOKEN the network must see to that.
  def require_web_app
    head :forbidden unless web_token.nil? || ActiveSupport::SecurityUtils.secure_compare(request.headers["X-Web-Token"].to_s, web_token)
  end

  # The web app knows the visitor's address; between the two servers there are proxies of others.
  def client_ip
    given = request.headers["X-Client-IP"] if web_token
    IPAddr.new(given.to_s).to_s
  rescue IPAddr::Error
    request.remote_ip
  end

  def web_token = ENV["WEB_TOKEN"].presence

  # Values stay untrusted: GraphQL validates them against the schema's argument types.
  def variables
    raw = params[:variables]
    raw.is_a?(ActionController::Parameters) ? raw.to_unsafe_h : {}
  end
end
