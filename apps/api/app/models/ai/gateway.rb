module Ai
  # Calls the model, trying again after a passing trouble. It never changes to another
  # model by itself: that could cost money, and would mix up the evaluation.
  class Gateway
    ATTEMPTS = 3
    # A limit for the day is not worth waiting for.
    LONGEST_WAIT = 60

    def initialize(provider = Ai.provider, pause: ->(seconds) { sleep(seconds) }, attempts: ATTEMPTS)
      @provider = provider
      @pause = pause
      @attempts = attempts
    end

    delegate :model, to: :@provider

    def call(request)
      attempt = 1
      begin
        @provider.call(request)
      rescue Unavailable => e
        wait = [ 2**attempt, (e.retry_after if e.is_a?(LimitReached)) ].compact.max
        raise if attempt == @attempts || wait > LONGEST_WAIT

        # Without the message: a provider may repeat the request in it.
        Rails.logger.warn("ai call failed (#{attempt}/#{@attempts}): #{e.class}")
        @pause.call(wait)
        attempt += 1
        retry
      end
    end
  end
end
