require "rails_helper"

RSpec.describe Evals::Cases do
  cases = described_class.all

  it "covers every action in both splits, and every category, without repeating an id" do
    expect(cases.size).to be_between(20, 40)
    expect(cases.map(&:id).uniq.size).to eq(cases.size)
    expect(cases.map(&:category).uniq).to match_array(Inquiry.categories.keys)
    expect(cases.map { |item| [ item.split, item.action ] }.uniq).to match_array(described_class::SPLITS.product(described_class::ACTIONS))
  end

  it "says why, and has something to check an answer by" do
    expect(cases).to all(have_attributes(why: be_present, must_mention: be_present))
    expect(cases.select { |item| item.action == "answer" }).to all(have_attributes(sources: be_present))
  end
end
