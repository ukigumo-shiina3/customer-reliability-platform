module Types
  class QueryType < BaseObject
    graphql_name "Query"
    field_class RootField

    field :viewer, ViewerType, null: false,
      description: "ログイン中の利用者"
    field :members, [ MemberType ], null: false, description: "ログイン中の組織に所属する利用者" do
      argument :include_inactive, Boolean, required: false, default_value: false
    end

    field :customers, CustomerPageType, null: false, description: "顧客企業の一覧" do
      argument :search, String, required: false, description: "企業名または顧客番号の一部"
      argument :data_status, CustomerDataFilterType, required: false
      argument :needs_support, Boolean, required: false, default_value: false, description: "終わっていない課題がある顧客だけ"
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

    field :search, SearchType, null: false, description: "顧客・問い合わせ・エラーをまとめて探す" do
      argument :term, String, required: true, validates: { length: { maximum: 255 } }
    end
    field :request_trace, RequestTraceType, null: false, description: "1つのリクエストで起きたこと" do
      argument :id, String, required: true
    end

    field :investigations, InvestigationPageType, null: false, description: "調査（最近動いた順）" do
      argument :concluded, Boolean, required: false, description: "trueなら終わったもの、falseなら続いているものだけ"
      argument :mine, Boolean, required: false, default_value: false
      argument :page, Integer, required: false, default_value: 1
    end
    field :investigation, InvestigationType, null: false do
      argument :id, ID, required: true
    end

    field :articles, ArticlePageType, null: false, description: "ナレッジの記事（新しく変えた順）" do
      argument :search, String, required: false
      argument :category, InquiryCategoryType, required: false
      argument :page, Integer, required: false, default_value: 1
    end
    field :article, ArticleType, null: false do
      argument :id, ID, required: true
    end

    field :inquiry_trends, InquiryTrendsType, null: false, description: "問い合わせの傾向と、AIが役立たなかった原因"
    field :improvements, [ ImprovementType ], null: false, description: "改善施策。終わっていないもの、優先度の高いものから"
    field :improvement, ImprovementType, null: false do
      argument :id, ID, required: true
    end

    field :ai_report, AiReportType, null: false, description: "AIの評価と使用量" do
      argument :split, String, required: false, description: "tuning か check。省略すると両方"
    end

    field :audit_logs, AuditLogPageType, null: false, permission: :view_audit_logs, description: "操作の記録（新しい順）" do
      argument :member_id, ID, required: false
      argument :page, Integer, required: false, default_value: 1
    end

    field :error_groups, [ ErrorGroupType ], null: false, description: "同じエラーのまとまり（影響した顧客が多い順）"
    field :error_group, ErrorGroupType, null: false do
      argument :key, String, required: true
    end

    field :dashboard, DashboardType, null: false, description: "組織全体の状況"

    field :issues, IssuePageType, null: false, description: "支援が必要な顧客の課題（新しい順）" do
      argument :status, IssueFilterType, required: false
      argument :kind, IssueKindType, required: false
      argument :mine, Boolean, required: false, default_value: false
      argument :page, Integer, required: false, default_value: 1
    end
    field :issue, IssueType, null: false do
      argument :id, ID, required: true
    end
    field :detection, DetectionType, null: false, description: "課題を見つける条件"

    def viewer
      context[:membership]
    end

    def members(include_inactive:)
      memberships = organization.memberships.includes(:user).order(:id)
      include_inactive ? memberships : memberships.active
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

    def search(term:)
      GlobalSearch.new(organization, term)
    end

    def request_trace(id:)
      RequestTrace.find(organization, id)
    end

    def investigations(mine:, **conditions)
      InvestigationSearch.new(organization, assignee: mine ? context[:membership] : nil, **conditions).page
    end

    def investigation(id:)
      organization.investigations.find(id)
    end

    def articles(**conditions)
      ArticleSearch.new(organization, **conditions).page
    end

    def article(id:)
      organization.articles.find(id)
    end

    def inquiry_trends
      InquiryTrends.new(organization)
    end

    def improvements
      organization.improvements.includes(assignee: :user)
        .in_order_of(:status, %w[in_progress planned done dropped]).in_order_of(:priority, %w[high medium low]).order(id: :desc)
    end

    def improvement(id:)
      organization.improvements.find(id)
    end

    def ai_report(split: nil)
      EvaluationReport.new(organization, split:)
    end

    def audit_logs(page:, member_id: nil)
      logs = organization.audit_logs.includes(membership: :user).order(created_at: :desc, id: :desc)
      logs = logs.where(membership_id: member_id) if member_id
      page = Page.new(logs, number: page, size: 50)
      { nodes: page.records, total_count: page.total_count, page: page.number, page_count: page.page_count }
    end

    def error_groups
      ErrorGroup.all(organization)
    end

    def error_group(key:)
      ErrorGroup.find(organization, key)
    end

    def dashboard
      Dashboard.new(organization)
    end

    def issues(mine:, **conditions)
      IssueSearch.new(organization, assignee: mine ? context[:membership] : nil, **conditions).page
    end

    def issue(id:)
      organization.issues.find(id)
    end

    def detection
      organization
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
