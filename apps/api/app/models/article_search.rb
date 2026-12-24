# The articles of an organization, the most recently changed first.
class ArticleSearch
  PAGE_SIZE = 20

  def initialize(organization, search: nil, category: nil, page: 1)
    @organization = organization
    @search = search
    @category = category
    @page = page
  end

  def page
    page = Page.new(scope, number: @page, size: PAGE_SIZE)
    { nodes: page.records, total_count: page.total_count, page: page.number, page_count: page.page_count }
  end

  private

  def scope
    articles = @organization.articles.includes(author: :user).order(updated_at: :desc, id: :desc)
    articles = articles.where(category: @category) if @category
    return articles if @search.blank?

    articles.where("title ILIKE :pattern OR body ILIKE :pattern", pattern: "%#{Article.sanitize_sql_like(@search.strip)}%")
  end
end
