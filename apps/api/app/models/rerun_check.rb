# Decides whether running a failed job again is safe and could help.
# When something cannot be known, the answer is no.
class RerunCheck
  def initialize(event, now: Time.current)
    @event = event
    @customer = event.customer_account
    @job_name = event.details["job_name"]
    @now = now
  end

  def allowed? = blockers.empty?

  # Why it must not be run, in words for the person who wants to.
  def blockers
    @blockers ||= [
      ("このサービスには、画面から再実行する窓口がありません。" unless @event.data_source.rerun_adapter),
      ("利用データが届いていないため、すでに成功したかどうかを確認できません。" unless @customer.data_current?(now: @now)),
      later_run,
      ("途中まで処理した記録があります。二重に処理するおそれがあるため、画面からは再実行できません。" if processed_some?),
      ("同じ処理の再実行が、まだ終わっていません。" if other_rerun_going?),
      same_failure_again
    ].compact
  end

  # What speaks for it.
  def reasons
    [
      ("処理できた件数は0件で、二重に処理するおそれはありません。" if @event.details["processed_count"] == 0),
      ("#{time(solved.occurred_at)}に、同じ失敗を再実行して成功しています。" if solved)
    ].compact
  end

  private

  def later_run
    later = runs.where("occurred_at > ?", @event.occurred_at).order(:occurred_at, :id).last
    return unless later

    if later.details["status"] == "succeeded"
      "この失敗の後、#{time(later.occurred_at)}に同じ処理が成功しています。"
    else
      "この後にも同じ処理が失敗しています。最後に失敗した#{time(later.occurred_at)}の記録から再実行してください。"
    end
  end

  # An unknown count is treated like a partial one.
  def processed_some?
    @event.details["processed_count"] != 0
  end

  def other_rerun_going?
    JobRerun.where(customer_account: @customer, job_name: @job_name, finished_at: nil).where.not(event: @event).exists?
  end

  # A rerun uses the same input, so it repeats a failure until the customer's settings change.
  def same_failure_again
    failed = reruns_of_same_failure.where("details->>'status' = 'failed'").order(:occurred_at).last
    return if failed.nil? || @customer.source_updated_at > failed.occurred_at

    "#{time(failed.occurred_at)}の再実行も、同じ理由で失敗しています。原因を直すまで、再実行しても直りません。"
  end

  def solved
    return @solved if defined?(@solved)

    @solved = reruns_of_same_failure.where("details->>'status' = 'succeeded'").order(:occurred_at).last
  end

  def reruns_of_same_failure
    same = runs.where("#{ErrorGroup::KEY} = ?", ErrorGroup.fingerprint(@event)).select(Arel.sql("details->>'run_id'"))
    runs.where("details->>'retry_of_run_id' IN (?)", same)
  end

  def runs
    @customer.events.where(kind: "batch_finished").where("details->>'job_name' = ?", @job_name)
  end

  def time(value)
    value.in_time_zone.strftime("%Y/%-m/%-d %H:%M")
  end
end
