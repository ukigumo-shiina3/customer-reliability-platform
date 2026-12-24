# What one customer did on one day (Japan time), counted from the events.
#
# A missing row does not mean zero: the data may not have arrived. Read through
# UsageHistory, which tells the two apart.
class DailyUsage < ApplicationRecord
  belongs_to :organization
  belongs_to :customer_account

  COUNT_EVENTS = <<~SQL.squish
    INSERT INTO daily_usages (
      organization_id, customer_account_id, date, login_count, active_user_count, used_features,
      api_request_count, api_failure_count, error_count, batch_count, batch_failure_count
    )
    SELECT
      events.organization_id, events.customer_account_id, days.date,
      COUNT(*) FILTER (WHERE kind = 'login'),
      COUNT(DISTINCT details->>'user_id') FILTER (WHERE kind IN ('login', 'feature_used')),
      COALESCE(ARRAY_AGG(DISTINCT details->>'feature') FILTER (WHERE kind = 'feature_used'), '{}'),
      COUNT(*) FILTER (WHERE kind = 'api_request'),
      COUNT(*) FILTER (WHERE CASE WHEN kind = 'api_request' THEN (details->>'status')::integer >= 500 END),
      COUNT(*) FILTER (WHERE kind = 'error'),
      COUNT(*) FILTER (WHERE kind = 'batch_finished'),
      COUNT(*) FILTER (WHERE kind = 'batch_finished' AND details->>'status' = 'failed')
    FROM (VALUES %<days>s) AS days (customer_account_id, date, starts_at, ends_at)
    JOIN events ON events.customer_account_id = days.customer_account_id
      AND events.occurred_at >= days.starts_at AND events.occurred_at < days.ends_at
    GROUP BY events.organization_id, events.customer_account_id, days.date
    ON CONFLICT (customer_account_id, date) DO UPDATE SET
      login_count = EXCLUDED.login_count, active_user_count = EXCLUDED.active_user_count,
      used_features = EXCLUDED.used_features, api_request_count = EXCLUDED.api_request_count,
      api_failure_count = EXCLUDED.api_failure_count, error_count = EXCLUDED.error_count,
      batch_count = EXCLUDED.batch_count, batch_failure_count = EXCLUDED.batch_failure_count
  SQL

  # Counts the given [customer_account_id, date] pairs again from all their events, so
  # late and repeated events cannot make the numbers drift. The caller must hold the
  # customers' locks: otherwise two deliveries could each miss the other's events.
  def self.recount(customer_days)
    return if customer_days.empty?

    days = customer_days.map do |customer_id, date|
      sanitize_sql_array([
        "(?::bigint, ?::date, ?::timestamp, ?::timestamp)",
        customer_id, date, date.in_time_zone.utc, date.next_day.in_time_zone.utc
      ])
    end
    connection.execute(format(COUNT_EVENTS, days: days.join(", ")))
  end
end
