module Types
  class QueryType < BaseObject
    graphql_name "Query"
    field_class RootField

    field :viewer, ViewerType, null: false,
      description: "ログイン中の利用者"
    field :members, [ MemberType ], null: false,
      description: "ログイン中の組織に所属する利用者"

    def viewer
      context[:membership]
    end

    def members
      context[:membership].organization.memberships.includes(:user).order(:id)
    end
  end
end
