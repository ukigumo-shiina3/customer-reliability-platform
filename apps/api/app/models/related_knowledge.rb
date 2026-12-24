# What the organization already knows about an inquiry.
class RelatedKnowledge
  LIMIT = 3
  # Comparing happens in memory, so only the latest of each are considered.
  CANDIDATES = 500

  # query: what to look for, if not the inquiry itself.
  def initialize(inquiry, query: nil)
    @query = query
    @inquiry = inquiry
    @organization = inquiry.organization
  end

  def articles
    closest(texts[:articles])
  end

  # Only those whose requester confirmed the answer: an answer that did not help is no example.
  def inquiries
    closest(texts[:inquiries])
  end

  def investigations
    closest(texts[:investigations])
  end

  private

  def closest(candidates)
    @similar ||= SimilarTexts.new(texts.values.flat_map(&:values))
    @similar.closest_to(@query || text_of(@inquiry), candidates, limit: LIMIT)
  end

  def texts
    @texts ||= {
      articles: latest(@organization.articles.published, :published_at) { |article| "#{article.title}\n#{article.body}" },
      inquiries: latest(@organization.inquiries.is_resolved.where.not(id: @inquiry.id).includes(:customer_account, :messages), :received_at) do |inquiry|
        text_of(inquiry)
      end,
      investigations: latest(
        @organization.investigations.concluded.where("inquiry_id IS DISTINCT FROM ?", @inquiry.id).includes(:customer_account), :concluded_at
      ) { |investigation| "#{investigation.title}\n#{investigation.cause}" }
    }
  end

  def latest(scope, column, &)
    scope.order(column => :desc, id: :desc).limit(CANDIDATES).index_with(&)
  end

  def text_of(inquiry)
    first = inquiry.messages.select(&:from_requester?).min_by { |message| [ message.created_at, message.id ] }
    "#{inquiry.subject}\n#{first&.body}"
  end
end
