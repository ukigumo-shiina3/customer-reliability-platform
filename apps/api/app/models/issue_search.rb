# The issue list of an organization, newest first.
class IssueSearch
  PAGE_SIZE = 20

  def initialize(organization, status: nil, kind: nil, assignee: nil, page: 1)
    @organization = organization
    @status = status
    @kind = kind
    @assignee = assignee
    @page = page
  end

  def page
    page = Page.new(scope, number: @page, size: PAGE_SIZE)
    { nodes: page.records, total_count: page.total_count, page: page.number, page_count: page.page_count }
  end

  private

  def scope
    issues = @organization.issues.includes(:customer_account, assignee: :user).order(detected_at: :desc, id: :desc)
    issues = @status == :unfinished ? issues.unfinished : issues.where(status: @status) if @status
    issues = issues.where(kind: @kind) if @kind
    issues = issues.where(assignee: @assignee) if @assignee
    issues
  end
end
