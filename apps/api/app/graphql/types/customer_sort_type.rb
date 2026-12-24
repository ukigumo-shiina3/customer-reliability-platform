module Types
  class CustomerSortType < GraphQL::Schema::Enum
    graphql_name "CustomerSort"

    value "NAME", "名前順", value: :name
    value "LAST_LOGIN", "最後のログインが古い順", value: :last_login
  end
end
