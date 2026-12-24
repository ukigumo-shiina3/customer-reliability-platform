# The inquiry list of an organization, newest first.
class InquirySearch
  PAGE_SIZE = 20

  def initialize(organization, search: nil, status: nil, category: nil, assignee: nil, page: 1)
    @organization = organization
    @search = search
    @status = status
    @category = category
    @assignee = assignee
    @page = page
  end

  def page
    page = Page.new(scope, number: @page, size: PAGE_SIZE)
    { nodes: page.records, total_count: page.total_count, page: page.number, page_count: page.page_count }
  end

  private

  def scope
    inquiries = @organization.inquiries.includes(:customer_account, assignee: :user).order(received_at: :desc, id: :desc)
    inquiries = @status == :unfinished ? inquiries.unfinished : inquiries.where(status: @status) if @status
    inquiries = inquiries.where(category: @category) if @category
    inquiries = inquiries.where(assignee: @assignee) if @assignee
    return inquiries if @search.blank?

    pattern = "%#{Inquiry.sanitize_sql_like(@search.strip)}%"
    inquiries.joins(:customer_account)
      .where("inquiries.subject ILIKE :pattern OR customer_accounts.name ILIKE :pattern", pattern:)
  end
end
