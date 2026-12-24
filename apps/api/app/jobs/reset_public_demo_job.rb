# Removes what visitors wrote, and dates the demo data relative to today again.
class ResetPublicDemoJob < ApplicationJob
  limits_concurrency to: 1, key: :all, duration: 30.minutes

  def perform
    Demo::Loader.new.reset! if PublicDemo.on?
  end
end
