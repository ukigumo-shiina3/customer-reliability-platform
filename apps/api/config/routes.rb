Rails.application.routes.draw do
  # Liveness only: 200 when the app boots. Database reachability is in GraphQL systemStatus.
  get "up" => "rails/health#show", as: :rails_health_check

  # Used by the admin UI.
  post "/graphql", to: "graphql#execute"

  # Used by observed services. The contract is in docs/ingestion-api.md.
  namespace :ingest do
    namespace :v1 do
      post "events", to: "deliveries#events"
      post "customers", to: "deliveries#customers"
    end
  end
end
