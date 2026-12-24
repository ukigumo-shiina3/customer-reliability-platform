# Counts attempts in a fixed window of time.
class RateCounter < ApplicationRecord
  Exceeded = Class.new(StandardError) do
    attr_reader :retry_after

    def initialize(retry_after)
      @retry_after = retry_after
      super("too many attempts")
    end
  end

  # Raises once there were more than `limit` in the current window. One statement, so that
  # attempts at the same moment are all counted.
  def self.hit!(key, limit:, period:, now: Time.current)
    sql = sanitize_sql([ <<~SQL, { key:, now:, ends: now + period } ])
      INSERT INTO rate_counters AS counter (key, count, expires_at) VALUES (:key, 1, :ends)
      ON CONFLICT (key) DO UPDATE SET
        count = CASE WHEN counter.expires_at <= :now THEN 1 ELSE counter.count + 1 END,
        expires_at = CASE WHEN counter.expires_at <= :now THEN excluded.expires_at ELSE counter.expires_at END
      RETURNING *
    SQL
    counter = find_by_sql(sql).first
    where(expires_at: ..now).delete_all if counter.count == 1
    raise Exceeded, (counter.expires_at - now).ceil if counter.count > limit
  end
end
