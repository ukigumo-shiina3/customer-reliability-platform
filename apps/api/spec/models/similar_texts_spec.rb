require "rails_helper"

RSpec.describe SimilarTexts do
  let(:texts) do
    { csv: "従業員のCSVを取り込めません", closing: "月次の締め処理が失敗しました", leave: "休暇申請を取り消したいです" }
  end

  def closest(question)
    described_class.new(texts.values).closest_to(question, texts, limit: 3)
  end

  it "finds texts about the same thing in other words" do
    expect(closest("ＣＳＶの取り込みで従業員が登録されません")).to eq([ :csv ])
    expect(closest("月次締めが終わらない。締め処理の失敗と出る")).to eq([ :closing ])
  end

  it "does not take common endings for likeness" do
    expect(closest("ログインできませんでした。教えてください")).to be_empty
    expect(closest("しました")).to be_empty
    expect(closest("")).to be_empty
  end
end
