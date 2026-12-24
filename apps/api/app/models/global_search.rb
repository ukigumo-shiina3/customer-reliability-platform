# Looks through customers, inquiries and troubles at once, for someone who holds
# only a name, a request id, or a piece of an error message.
class GlobalSearch
  LIMIT = 20
  Matches = Data.define(:nodes, :total_count)

  attr_reader :term

  def initialize(organization, term)
    @organization = organization
    @term = term.strip
    @pattern = "%#{ApplicationRecord.sanitize_sql_like(@term)}%"
  end

  def customers
    matches(@organization.customer_accounts.order(:name, :id), "name ILIKE :pattern OR external_id ILIKE :pattern")
  end

  def inquiries
    matches(@organization.inquiries.includes(:customer_account).order(received_at: :desc, id: :desc), <<~SQL.squish)
      inquiries.subject ILIKE :pattern OR inquiries.request_id ILIKE :pattern OR EXISTS (
        SELECT 1 FROM inquiry_messages WHERE inquiry_messages.inquiry_id = inquiries.id AND inquiry_messages.body ILIKE :pattern
      )
    SQL
  end

  def troubles
    matches(@organization.events.troubles.includes(:organization, :customer_account).order(occurred_at: :desc, id: :desc), <<~SQL.squish)
      events.request_id ILIKE :pattern OR events.details->>'message' ILIKE :pattern OR events.details->>'error_class' ILIKE :pattern
    SQL
  end

  # Set when the term is itself a request id, even of a request that went well.
  def request_id
    @term if @organization.events.exists?(request_id: @term)
  end

  private

  def matches(scope, condition)
    # An empty term would match everything.
    found = @term.empty? ? scope.none : scope.where(condition, pattern: @pattern)
    Matches.new(nodes: found.limit(LIMIT), total_count: found.count)
  end
end
