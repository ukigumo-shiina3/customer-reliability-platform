# A server where anyone may log in with accounts whose password is published. Turned on by
# PUBLIC_DEMO=1, and never together with real data: everything is replaced once a day.
module PublicDemo
  # One visitor must not be able to spoil it for the others until the next day.
  LOCKED_PERMISSIONS = %i[manage_members manage_detection erase_records].freeze

  def self.on?
    ENV["PUBLIC_DEMO"] == "1"
  end

  def self.locks?(permission)
    on? && LOCKED_PERMISSIONS.include?(permission)
  end

  # Fictional accounts and data with a published password belong nowhere else.
  def self.demo_data_allowed?
    Rails.env.local? || on?
  end
end
