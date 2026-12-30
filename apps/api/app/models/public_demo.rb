# A server where anyone may log in with accounts whose password is published. Turned on by
# PUBLIC_DEMO=1, and never together with real data: everything is replaced once a day.
module PublicDemo
  # One visitor must not be able to spoil it for the others until the next day.
  LOCKED_PERMISSIONS = %i[manage_members manage_detection erase_records].freeze

  # Any number that nothing else in this database locks.
  REFRESH_LOCK = 4_000_613

  def self.on?
    ENV["PUBLIC_DEMO"] == "1"
  end

  # Before the server starts, because a free server may have slept through the daily reset,
  # and regularly while it runs.
  def self.refresh!(now: Time.current)
    ApplicationRecord.transaction do
      # Servers that start at the same moment take turns; the later ones find the data new.
      ApplicationRecord.connection.execute("SELECT pg_advisory_xact_lock(#{REFRESH_LOCK})")
      Rails.application.load_seed
      loader = Demo::Loader.new(now:)
      if loader.loaded_at&.>=(last_reset_due(now))
        # Otherwise the customers' data would count as delayed by the evening.
        loader.catch_up
      else
        loader.reset!
      end
    end
  end

  # Whether visitors can be let in at once, and the data be continued later while they look
  # around. The hourly job does so before the customers' data would count as delayed.
  def self.presentable?(now: Time.current)
    loader = Demo::Loader.new(now:)
    loaded_at, newest = loader.loaded_at, loader.newest
    loaded_at.present? && loaded_at >= last_reset_due(now) && newest > now - Demo::Loader::DELIVERY_INTERVAL * DataSource::DELAYED_AFTER + 2.hours
  end

  # 04:00 in Japan.
  def self.last_reset_due(now)
    today = now.in_time_zone("Asia/Tokyo").change(hour: 4)
    now >= today ? today : today - 1.day
  end

  def self.locks?(permission)
    on? && LOCKED_PERMISSIONS.include?(permission)
  end

  # Fictional accounts and data with a published password belong nowhere else.
  def self.demo_data_allowed?
    Rails.env.local? || on?
  end
end
