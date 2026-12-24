module Types
  class MutationType < BaseObject
    graphql_name "Mutation"
    field_class RootField

    # Costly on purpose: aliases must not allow many password guesses in one request.
    field :login, mutation: Mutations::Login, null: false, public: true, complexity: 200
    field :logout, mutation: Mutations::Logout
    field :update_member_role, mutation: Mutations::UpdateMemberRole, permission: :manage_members
  end
end
