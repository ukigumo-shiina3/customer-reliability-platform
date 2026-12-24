# What people ask about and where the agent did not help, to decide what to improve.
class InquiryTrends
  PERIOD = 28.days

  def initialize(organization, now: Time.current)
    @organization = organization
    @now = now
  end

  # Compared with the 28 days before, the most frequent first.
  def categories
    recent = count((@now - PERIOD)..@now)
    earlier = count((@now - PERIOD * 2)...(@now - PERIOD))
    (recent.keys | earlier.keys).map { |category| { category:, count: recent.fetch(category, 0), previous_count: earlier.fetch(category, 0) } }
      .sort_by { |row| [ -row[:count], -row[:previous_count], row[:category] ] }
  end

  def rated_runs = runs.where.not(helpful: nil).count
  def helpful_runs = runs.where(helpful: true).count

  def causes
    runs.where(helpful: false).group(:unhelpful_cause).count.sort_by { |cause, count| [ -count, cause ] }
      .map { |cause, count| { cause:, count: } }
  end

  private

  def count(period)
    @organization.inquiries.where(received_at: period).group(:category).count
  end

  def runs
    @organization.agent_runs.where(created_at: (@now - PERIOD)..)
  end
end
