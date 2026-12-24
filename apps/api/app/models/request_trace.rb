# Everything known about one request of the observed service, in the order it happened.
class RequestTrace
  RUNS = 10

  attr_reader :id

  def self.find(organization, id)
    new(organization, id).tap { |trace| raise ActiveRecord::RecordNotFound if trace.events.empty? && trace.inquiries.empty? }
  end

  def initialize(organization, id)
    @organization = organization
    @id = id
  end

  def events
    @events ||= @organization.events.where(request_id: id).includes(:organization, :customer_account).order(:occurred_at, :id).to_a
  end

  def inquiries
    @inquiries ||= @organization.inquiries.where(request_id: id).includes(:customer_account).order(:received_at, :id).to_a
  end

  def investigations
    @organization.investigations.where(request_id: id).includes(:customer_account, assignee: :user).order(created_at: :desc)
  end

  def customers
    (events + inquiries).map(&:customer_account).uniq
  end

  def failed_job
    events.reverse.find { |event| event.kind == "batch_finished" && event.details["status"] == "failed" }
  end

  # Other runs of the same job for the same customer: they tell a failure that a rerun
  # solves from one that it does not.
  def job_runs
    job = events.find { |event| event.kind == "batch_finished" }
    return [] unless job

    job.customer_account.events.where(kind: "batch_finished").where("details->>'job_name' = ?", job.details["job_name"])
      .includes(:organization).order(occurred_at: :desc, id: :desc).limit(RUNS)
  end
end
