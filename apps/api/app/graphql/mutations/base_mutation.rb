module Mutations
  class BaseMutation < GraphQL::Schema::Mutation
    private

    def current_membership
      context[:membership]
    end

    def current_organization
      current_membership.organization
    end
  end
end
