require "rails_helper"

RSpec.describe "Job reruns" do
  let(:organization) { Organization.create!(name: "架空の会社") }
  let(:cre) { create_member(role: "cre", organization:) }
  let(:source) { DataSource.issue!(organization:, name: "本番環境", rerun_adapter: "simulated").first }

  def failure(at = 1.hour.ago, run: "r-1", error: "LockWaitTimeoutError", processed: 0, **details)
    batch_event(at, "failed", run:, error_class: error, message: "失敗", processed_count: processed, failed_count: 40, **details)
  end

  def failed_run(*events, **customer)
    observe(source, events: events.presence || [ failure ], **customer).events.where(kind: "batch_finished").order(:occurred_at).last
  end

  def rerun(event, as: cre, reason: "取り込みが終わったことを確認した")
    graphql(<<~GRAPHQL, as:, id: event.id, reason:)
      mutation($id: ID!, $reason: String!) { rerunJob(eventId: $id, reason: $reason) { status } }
    GRAPHQL
  end

  def blockers(event)
    RerunCheck.new(event).blockers
  end

  it "runs a job again once and takes in its result" do
    event = failed_run
    perform_enqueued_jobs(only: RerunJobJob) { rerun(event) }

    attempt = JobRerun.sole
    expect(attempt).to have_attributes(status: "succeeded", requested_by: cre)
    expect(attempt.result_event.details).to include("retry_of_run_id" => "r-1", "processed_count" => 40, "failed_count" => 0)

    rerun(event)
    expect(error_codes).to eq([ "NOT_ALLOWED" ])
    expect(JobRerun.count).to eq(1)
  end

  it "does not run twice when the worker crashes after the service has done the work" do
    rerun(failed_run)
    attempt = JobRerun.sole
    RerunAdapter.for(source).rerun(attempt.event, key: "rerun-#{attempt.id}")

    expect { attempt.perform! }.not_to change(Event, :count)
    expect { attempt.perform! }.not_to change(AuditLog, :count)
    expect(attempt.reload).to be_is_succeeded
  end

  it "says that the result is unknown when the service cannot be reached" do
    allow(RerunAdapter).to receive(:for).and_raise(Errno::ECONNREFUSED)
    perform_enqueued_jobs(only: RerunJobJob) { rerun(failed_run) }

    expect(JobRerun.sole).to have_attributes(status: "unknown", finished_at: be_present)
  end

  it "allows a failure that did nothing, and points to an earlier rerun that helped" do
    event = failed_run(
      failure(3.days.ago, run: "old"), batch_event(2.days.ago, "succeeded", run: "old-2", retry_of_run_id: "old"), failure
    )

    expect(blockers(event)).to be_empty
    expect(RerunCheck.new(event).reasons).to contain_exactly(include("0件"), include("再実行して成功"))
  end

  describe "refuses" do
    it "a job that has succeeded or failed since" do
      event = failed_run
      failed_run(failure(30.minutes.ago, run: "r-2"))
      expect(blockers(event)).to contain_exactly(include("この後にも同じ処理が失敗"))

      observe(source, events: [ batch_event(5.minutes.ago, "succeeded") ])
      expect(blockers(event)).to contain_exactly(include("成功しています"))
      rerun(event)
      expect(error_codes).to eq([ "NOT_ALLOWED" ])
    end

    it "a job that did part of its work, or does not say" do
      expect(blockers(failed_run(failure(processed: 3)))).to contain_exactly(include("途中まで"))
      expect(blockers(failed_run(batch_event(1.hour.ago, "failed"), id: "c-2"))).to contain_exactly(include("途中まで"))
    end

    it "a failure that a rerun has repeated, until the customer's settings change" do
      events = [ failure(3.hours.ago, run: "r-1", error: "CsvError"), failure(2.hours.ago, run: "r-2", error: "CsvError", retry_of_run_id: "r-1") ]
      event = observe(source, at: 1.hour.ago, events:, updated_at: 1.day.ago.iso8601).events.order(:occurred_at).last
      event.customer_account.update!(source_updated_at: 1.day.ago)
      expect(blockers(event.reload)).to contain_exactly(include("原因を直すまで"))

      event.customer_account.update!(source_updated_at: 1.minute.ago)
      expect(blockers(event.reload)).to be_empty
    end

    it "when it cannot tell what happened since, or has no way to ask" do
      event = failed_run
      source.update!(last_received_at: 1.day.ago)
      expect(blockers(event.reload)).to contain_exactly(include("確認できません"))

      source.update!(last_received_at: Time.current, rerun_adapter: nil)
      expect(blockers(Event.find(event.id))).to contain_exactly(include("窓口がありません"))
    end

    it "support staff, other organizations, and requests without a reason" do
      event = failed_run
      rerun(event, as: create_member(role: "cs", organization:))
      expect(error_codes).to eq([ "FORBIDDEN" ])
      rerun(event, as: create_member(organization: Organization.create!(name: "別の会社")))
      expect(error_codes).to eq([ "NOT_FOUND" ])
      rerun(event, reason: " ")
      expect(error_codes).to eq([ "INVALID" ])
      expect(JobRerun.count).to eq(0)
      expect(AuditLog.count).to eq(0)
    end
  end
end
