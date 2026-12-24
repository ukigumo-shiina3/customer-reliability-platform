# Health of this platform itself, not of the customers it observes.
class SystemStatus
  attr_reader :checked_at

  def self.current
    new(database_connected: database_reachable?, checked_at: Time.current)
  end

  def self.database_reachable?
    ActiveRecord::Base.connection.select_value("SELECT 1") == 1
  rescue ActiveRecord::ActiveRecordError => e
    Rails.logger.error("database health check failed: #{e.class}")
    false
  end
  private_class_method :database_reachable?

  def initialize(database_connected:, checked_at:)
    @database_connected = database_connected
    @checked_at = checked_at
  end

  def database_connected?
    @database_connected
  end
end
