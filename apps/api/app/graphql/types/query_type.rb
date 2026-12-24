module Types
  class QueryType < BaseObject
    graphql_name "Query"
    field_class RootField

    field :viewer, ViewerType, null: false,
      description: "ログイン中の利用者"
    field :members, [ MemberType ], null: false,
      description: "ログイン中の組織に所属する利用者"

    field :customers, CustomerPageType, null: false, description: "顧客企業の一覧" do
      argument :search, String, required: false, description: "企業名または顧客番号の一部"
      argument :data_status, CustomerDataFilterType, required: false
      argument :sort, CustomerSortType, required: false, default_value: :name
      argument :page, Integer, required: false, default_value: 1
    end
    field :customer, CustomerType, null: false, description: "顧客企業の詳細" do
      argument :id, ID, required: true
    end

    def viewer
      context[:membership]
    end

    def members
      organization.memberships.includes(:user).order(:id)
    end

    def customers(**conditions)
      CustomerSearch.new(organization, **conditions).page
    end

    def customer(id:)
      organization.customer_accounts.find(id)
    end

    private

    def organization
      context[:membership].organization
    end
  end
end
