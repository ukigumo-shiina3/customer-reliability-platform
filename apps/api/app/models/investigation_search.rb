# The investigations of an organization, the most recently touched first.
class InvestigationSearch
  PAGE_SIZE = 20

  def initialize(organization, concluded: nil, assignee: nil, page: 1)
    @organization = organization
    @concluded = concluded
    @assignee = assignee
    @page = page
  end

  def page
    page = Page.new(scope, number: @page, size: PAGE_SIZE)
    { nodes: page.records, total_count: page.total_count, page: page.number, page_count: page.page_count }
  end

  private

  def scope
    found = @organization.investigations.includes(:customer_account, assignee: :user).order(updated_at: :desc, id: :desc)
    found = @concluded ? found.concluded : found.ongoing unless @concluded.nil?
    found = found.where(assignee: @assignee) if @assignee
    found
  end
end
