module Ai
  # Calls the model, trying again after a passing trouble. It never changes to another
  # model by itself: that could cost money, and would mix up the evaluation.
  class Gateway
    ATTEMPTS = 3

    def initialize(provider = Ai.provider, pause: ->(seconds) { sleep(seconds) })
      @provider = provider
      @pause = pause
    end

    delegate :model, to: :@provider

    def call(request)
      attempt = 1
      begin
        @provider.call(request)
      rescue Unavailable => e
        raise if attempt == ATTEMPTS

        # Without the message: a provider may repeat the request in it.
        Rails.logger.warn("ai call failed (#{attempt}/#{ATTEMPTS}): #{e.class}")
        @pause.call(2**attempt)
        attempt += 1
        retry
      end
    end
  end
end
