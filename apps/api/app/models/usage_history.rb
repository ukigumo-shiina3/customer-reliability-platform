# A customer's usage day by day, separating "did nothing" from "we do not know".
class UsageHistory
  # coverage:
  #   :complete - everything up to the end of the day has arrived, so zero means zero
  #   :partial  - the day is not over, or later data has not arrived; counts may still grow
  #   :none     - nothing is known, and usage is nil
  Day = Data.define(:date, :coverage, :usage)

  def initialize(customer)
    @customer = customer
  end

  def days(dates)
    usages = @customer.daily_usages.where(date: dates).index_by(&:date)
    links = @customer.customer_sources.includes(:data_source).to_a

    dates.map do |date|
      usage = usages[date]
      coverage = coverage_of(date, links)
      coverage = :partial if usage && coverage == :none
      usage ||= DailyUsage.new(date:) unless coverage == :none
      Day.new(date:, coverage:, usage:)
    end
  end

  private

  def coverage_of(date, links)
    starts_at = date.in_time_zone
    ends_at = date.next_day.in_time_zone
    sources = links.select { |link| reporting_on?(link, starts_at, ends_at) }.map(&:data_source)
    return :none if sources.empty?

    received = sources.map(&:last_received_at)
    if received.all? { |time| time && time >= ends_at } then :complete
    elsif received.any? { |time| time && time > starts_at } then :partial
    else :none
    end
  end

  def reporting_on?(link, starts_at, ends_at)
    revoked_at = link.data_source.revoked_at
    link.first_received_at < ends_at && (revoked_at.nil? || revoked_at >= ends_at)
  end
end
