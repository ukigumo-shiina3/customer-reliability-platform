# Removes what visitors wrote, and dates the demo data relative to today again.
class RefreshPublicDemoJob < ApplicationJob
  limits_concurrency to: 1, key: :all, duration: 30.minutes

  def perform
    PublicDemo.refresh! if PublicDemo.on?
  end
end
