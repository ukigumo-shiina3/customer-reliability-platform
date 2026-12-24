# Troubles with the same cause, as far as their text can tell: the same class and the same
# message apart from its numbers (a row, an id, a duration).
class ErrorGroup
  PERIOD = 28.days
  LIMIT = 50
  KEY = "md5(COALESCE(details->>'error_class', '') || chr(10) || regexp_replace(COALESCE(details->>'message', ''), '[0-9]+', '#', 'g'))"
  Affected = Data.define(:customer, :count, :first_at, :last_at, :request_id, :inquiries)

  attr_reader :key, :error_class, :message, :count, :customer_count, :first_at, :last_at

  class << self
    # The most widespread first, then the most recent.
    def all(organization, now: Time.current)
      summarize(organization, recent(organization, now)).first(LIMIT)
    end

    def find(organization, key, now: Time.current)
      summarize(organization, recent(organization, now).where("#{KEY} = ?", key)).first || raise(ActiveRecord::RecordNotFound)
    end

    # The key of the group an event belongs to, or nil if it is too old to be in one.
    def key_for(event, now: Time.current)
      fingerprint(event) if event.occurred_at >= now - PERIOD
    end

    # The same value as KEY.
    def fingerprint(event)
      Digest::MD5.hexdigest("#{event.details["error_class"]}\n#{event.details["message"].to_s.gsub(/[0-9]+/, "#")}")
    end

    def recent(organization, now)
      organization.events.troubles.where(occurred_at: (now - PERIOD)..now)
    end

    private

    def summarize(organization, troubles)
      troubles.group(Arel.sql(KEY)).pluck(
        Arel.sql(KEY),
        Arel.sql("(ARRAY_AGG(details->>'error_class' ORDER BY occurred_at DESC, id DESC))[1]"),
        Arel.sql("(ARRAY_AGG(details->>'message' ORDER BY occurred_at DESC, id DESC))[1]"),
        Arel.sql("COUNT(*)"), Arel.sql("COUNT(DISTINCT customer_account_id)"),
        Arel.sql("MIN(occurred_at)"), Arel.sql("MAX(occurred_at)")
      ).map { |facts| new(organization, *facts) }.sort_by { |group| [ -group.customer_count, -group.last_at.to_f ] }
    end
  end

  def initialize(organization, key, error_class, message, count, customer_count, first_at, last_at)
    @organization = organization
    @key = key
    @error_class = error_class
    @message = message
    @count = count
    @customer_count = customer_count
    @first_at = first_at
    @last_at = last_at
  end

  # Each customer with what they have asked since it began for them. Those who have not
  # asked are the ones that would otherwise be missed, so they come first.
  def affected
    rows = troubles.group(:customer_account_id).pluck(
      :customer_account_id, Arel.sql("COUNT(*)"), Arel.sql("MIN(occurred_at)"), Arel.sql("MAX(occurred_at)"),
      Arel.sql("(ARRAY_AGG(request_id ORDER BY occurred_at DESC, id DESC))[1]")
    )
    customers = @organization.customer_accounts.where(id: rows.map(&:first)).index_by(&:id)
    inquiries = @organization.inquiries.where(customer_account_id: customers.keys, received_at: first_at..)
      .order(received_at: :desc).group_by(&:customer_account_id)
    rows.map do |id, count, first_at, last_at, request_id|
      since = inquiries.fetch(id, []).select { |inquiry| inquiry.received_at >= first_at }
      Affected.new(customer: customers.fetch(id), count:, first_at:, last_at:, request_id:, inquiries: since)
    end.sort_by { |affected| [ affected.inquiries.empty? ? 0 : 1, -affected.last_at.to_f ] }
  end

  private

  def troubles
    @organization.events.troubles.where(occurred_at: first_at..last_at).where("#{KEY} = ?", key)
  end
end
