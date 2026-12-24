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

    field :inquiries, InquiryPageType, null: false, description: "問い合わせの一覧（新しい順）" do
      argument :search, String, required: false, description: "件名または企業名の一部"
      argument :status, InquiryFilterType, required: false
      argument :category, InquiryCategoryType, required: false
      argument :mine, Boolean, required: false, default_value: false, description: "自分が担当するものだけ"
      argument :page, Integer, required: false, default_value: 1
    end
    field :inquiry, InquiryType, null: false do
      argument :id, ID, required: true
    end
    field :requester_inquiry, RequesterInquiryType, null: false, public: true,
      description: "問い合わせた本人に見せる内容" do
      argument :token, String, required: true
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

    def inquiries(mine:, **conditions)
      InquirySearch.new(organization, assignee: mine ? context[:membership] : nil, **conditions).page
    end

    def inquiry(id:)
      organization.inquiries.find(id)
    end

    def requester_inquiry(token:)
      RequesterAccess.find(token)
    end

    private

    def organization
      context[:membership].organization
    end
  end
end
