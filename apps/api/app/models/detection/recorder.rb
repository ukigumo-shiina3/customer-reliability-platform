module Detection
  # Turns the results of the checks into issues that people work on.
  class Recorder
    # After someone finished an issue, the same condition is left alone for a while:
    # a fix needs time to show, and "no action needed" should not come back every day.
    QUIET_PERIOD = { "done" => 7.days, "dismissed" => 28.days }.freeze

    def self.run(organization, now: Time.current)
      organization.customer_accounts.find_each { |customer| new(customer, now:).record }
      organization.update!(issues_checked_at: now)
    end

    def initialize(customer, now: Time.current)
      @customer = customer
      @now = now
    end

    def record
      results = Checks.new(@customer, now: @now).results
      # One run at a time per customer, so that an issue is not recorded twice.
      @customer.with_lock("FOR NO KEY UPDATE") { results.each { |result| apply(result) } }
    end

    private

    # An unknown result changes nothing: losing sight of an issue does not solve it.
    def apply(result)
      issue = @customer.issues.unfinished.find_by(kind: result.kind)
      if result.found?
        evidence = { summary: result.summary, facts: result.facts, last_found_at: @now, cleared_at: nil }
        if issue
          issue.update!(evidence)
        elsif !quiet?(result.kind)
          @customer.issues.create!(organization_id: @customer.organization_id, kind: result.kind, detected_at: @now, **evidence)
        end
      elsif result.clear? && issue
        issue.clear!(result.summary, at: @now)
      end
    end

    def quiet?(kind)
      last = @customer.issues.where(kind:).where.not(finished_at: nil).order(:finished_at).last
      period = last && QUIET_PERIOD[last.status]
      period.present? && last.finished_at > @now - period
    end
  end
end
