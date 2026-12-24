# The customer list: finds the customers of an organization and gathers each one's key facts
# in a fixed number of queries.
class CustomerSearch
  PAGE_SIZE = 15
  LAST_LOGIN = "(SELECT MAX(date) FROM daily_usages WHERE customer_account_id = customer_accounts.id AND login_count > 0)"
  SORTS = {
    name: Arel.sql("customer_accounts.name, customer_accounts.id"),
    last_login: Arel.sql("#{LAST_LOGIN} NULLS FIRST, customer_accounts.id")
  }.freeze

  def initialize(organization, search: nil, data_status: nil, needs_support: false, sort: :name, page: 1, now: Time.current)
    @organization = organization
    @search = search
    @data_status = data_status
    @needs_support = needs_support
    @sort = sort
    @page = page
    @now = now
  end

  def page
    page = Page.new(scope, number: @page, size: PAGE_SIZE)
    { nodes: CustomerSummary.for(page.records, now: @now), total_count: page.total_count,
      page: page.number, page_count: page.page_count }
  end

  private

  def scope
    customers = @organization.customer_accounts.order(SORTS.fetch(@sort))
    if @search.present?
      pattern = "%#{CustomerAccount.sanitize_sql_like(@search.strip)}%"
      customers = customers.where("customer_accounts.name ILIKE :pattern OR customer_accounts.external_id ILIKE :pattern", pattern:)
    end
    customers = customers.where(id: @organization.issues.unfinished.select(:customer_account_id)) if @needs_support
    @data_status ? filter_by_data(customers) : customers
  end

  def filter_by_data(customers)
    active = CustomerSource.joins(:data_source).merge(DataSource.active)
    behind = active.where.not(data_source_id: DataSource.fresh(now: @now)).select(:customer_account_id)
    current = customers.where(id: active.select(:customer_account_id)).where.not(id: behind)
    @data_status == :current ? current : customers.where.not(id: current.reorder(nil).select(:id))
  end
end
