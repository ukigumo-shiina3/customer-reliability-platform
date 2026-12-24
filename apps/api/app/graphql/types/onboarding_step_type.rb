module Types
  class OnboardingStepType < BaseObject
    graphql_name "OnboardingStep"

    field :key, String, null: false
    field :label, String, null: false
    field :completed_at, GraphQL::Types::ISO8601DateTime
  end
end
