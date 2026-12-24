require "rails_helper"

RSpec.describe ErrorGroup do
  let(:organization) { Organization.create!(name: "架空の会社") }
  let(:source) { DataSource.issue!(organization:, name: "本番環境").first }
  let(:now) { Time.current.floor }

  def groups
    described_class.all(organization, now:)
  end

  def ask(customer, at:)
    Inquiry.receive!(organization:, customer_account: customer, subject: "失敗する", category: "defect", requester_name: "花子", body: "本文", at:)
  end

  it "puts errors together that differ only in numbers" do
    observe(source, id: "a", events: [ error_event(now - 3.hours, message: "3行目を読み取れません"), error_event(now - 2.hours, message: "120行目を読み取れません") ])
    observe(source, id: "b", events: [ error_event(now - 1.hour, message: "7行目を読み取れません"), error_event(now - 1.hour, message: "別の失敗") ])

    expect(groups.map { |group| [ group.message, group.count, group.customer_count ] })
      .to eq([ [ "7行目を読み取れません", 3, 2 ], [ "別の失敗", 1, 1 ] ])
    expect(groups.first).to have_attributes(first_at: now - 3.hours, last_at: now - 1.hour)
  end

  it "computes the same key in Ruby as in SQL" do
    observe(source, events: [ error_event(now - 1.hour, message: "３行目 12:30\n\"x\""), batch_event(now - 2.hours, "failed") ])

    expect(organization.events.map { |event| described_class.key_for(event) }).to match_array(groups.map(&:key))
  end

  it "leaves out what is older than the period" do
    observe(source, events: [ error_event(now - 29.days) ])

    expect(groups).to be_empty
    expect(described_class.key_for(organization.events.sole)).to be_nil
  end

  it "lists first the customers who have not asked since it began" do
    asked = observe(source, id: "asked", events: [ error_event(now - 1.hour, request_id: "req-1") ])
    ask(asked, at: now - 30.minutes)
    before = observe(source, id: "before", events: [ error_event(now - 2.hours, request_id: "req-2"), error_event(now - 3.hours) ])
    ask(before, at: now - 1.day)

    affected = groups.sole.affected

    expect(affected.map(&:customer)).to eq([ before, asked ])
    expect(affected.first).to have_attributes(count: 2, inquiries: [], request_id: "req-2")
    expect(affected.second.inquiries.size).to eq(1)
  end

  it "is not visible to other organizations" do
    observe(source, events: [ error_event(now - 1.hour) ])
    other = Organization.create!(name: "別の会社")

    expect(described_class.all(other)).to be_empty
    expect { described_class.find(other, groups.sole.key) }.to raise_error(ActiveRecord::RecordNotFound)
  end
end
