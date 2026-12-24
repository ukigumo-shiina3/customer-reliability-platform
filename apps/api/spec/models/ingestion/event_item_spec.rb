require "rails_helper"

RSpec.describe Ingestion::EventItem do
  let(:now) { Time.utc(2026, 1, 2) }
  let(:valid) do
    { "id" => "e-1", "type" => "error", "customer_id" => "c-1", "occurred_at" => "2026-01-01T00:00:00Z",
      "details" => { "error_class" => "CsvError", "message" => "失敗", "context" => { "row" => 3, "file" => "a.csv" } } }
  end

  def problem(changes)
    described_class.new(valid.deep_merge(changes), received_at: now)
    nil
  rescue Ingestion::InvalidItem => e
    e.message
  end

  it "accepts a complete event" do
    expect(problem({})).to be_nil
  end

  {
    "a blank id" => { "id" => " " },
    "a numeric id" => { "id" => 1 },
    "an id that is too long" => { "id" => "a" * 256 },
    "a null character, which PostgreSQL cannot store" => { "details" => { "message" => "a\0b" } },
    "a null character in a key" => { "details" => { "context" => { "a\0" => "b" } } },
    "broken UTF-8" => { "request_id" => "\xFF" },
    "a time without an offset" => { "occurred_at" => "2026-01-01T00:00:00" },
    "a time that does not exist" => { "occurred_at" => "2026-13-01T00:00:00Z" },
    "a time in the future" => { "occurred_at" => "2026-01-02T00:06:00Z" },
    "a missing detail" => { "details" => { "message" => nil } },
    "an unknown field" => { "extra" => 1 },
    "an unknown detail" => { "details" => { "email" => "a@example.com" } },
    "a nested context" => { "details" => { "context" => { "nested" => { "a" => 1 } } } },
    "a huge number" => { "details" => { "context" => { "row" => 10**30 } } },
    "details that are not an object" => { "details" => "text" }
  }.each do |description, changes|
    it "refuses #{description}" do
      expect(problem(changes)).to be_present
    end
  end

  it "ignores the order of keys when comparing content" do
    reordered = valid.deep_dup.tap { |raw| raw["details"]["context"] = { "file" => "a.csv", "row" => 3 } }

    digests = [ valid, reordered ].map { |raw| described_class.new(raw, received_at: now).content_digest }

    expect(digests.uniq.size).to eq(1)
  end
end
