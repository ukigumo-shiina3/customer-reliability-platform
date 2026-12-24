Rails.application.routes.draw do
  # Liveness only: 200 when the app boots. Database reachability is in GraphQL systemStatus.
  get "up" => "rails/health#show", as: :rails_health_check

  post "/graphql", to: "graphql#execute"
end
