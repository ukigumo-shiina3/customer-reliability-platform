require "rails_helper"

RSpec.describe "Articles" do
  let(:organization) { Organization.create!(name: "架空の会社") }
  let(:member) { create_member(role: "cs", organization:) }
  let(:customer) { observe(DataSource.issue!(organization:, name: "本番環境").first) }

  def save(as: member, title: "CSVを取り込めないとき", published: true, **arguments)
    graphql(<<~GRAPHQL, as:, title:, published:, **arguments)
      mutation($id: ID, $investigation: ID, $title: String!, $published: Boolean!) {
        saveArticle(articleId: $id, investigationId: $investigation, title: $title, body: "従業員のCSVの文字コードを確認する",
          category: DEFECT, audience: INTERNAL, published: $published) { id publishedAt }
      }
    GRAPHQL
  end

  def ask(subject, body: "本文", resolved: false)
    Inquiry.receive!(organization:, customer_account: customer, subject:, category: "defect", requester_name: "花子", body:).tap do |inquiry|
      next unless resolved

      inquiry.reply!(member, "回答")
      inquiry.confirm_resolved!
    end
  end

  def related(inquiry)
    graphql(<<~GRAPHQL, as: member, id: inquiry.id).dig("data", "inquiry", "related")
      query($id: ID!) {
        inquiry(id: $id) { related { articles { title } inquiries { subject } investigations { title } } }
      }
    GRAPHQL
  end

  it "keeps the first publication date when an article is changed, and drops it when withdrawn" do
    save
    article = Article.sole
    article.update!(published_at: 3.days.ago)

    expect { save(id: article.id, title: "新しい題名") }.not_to change { article.reload.published_at }
    expect(article.title).to eq("新しい題名")
    save(id: article.id, published: false)
    expect(article.reload.published_at).to be_nil
  end

  it "refuses an empty title, viewers and other organizations" do
    save(title: " ")
    expect(error_codes).to eq([ "INVALID" ])
    save(as: create_member(role: "viewer", organization:))
    expect(error_codes).to eq([ "FORBIDDEN" ])
    expect(Article.count).to eq(0)

    save
    save(id: Article.sole.id, as: create_member(organization: Organization.create!(name: "別の会社")))
    expect(error_codes).to eq([ "NOT_FOUND" ])
  end

  it "offers what helped with similar inquiries, but not drafts or unsolved ones" do
    save
    save(title: "従業員のCSVの下書き", published: false)
    ask("従業員のCSVが取り込めない", resolved: true)
    ask("従業員のCSVが取り込めません")
    Investigation.start_for!(ask("従業員CSVの取り込み失敗"), assignee: member).conclude!(member, cause: "従業員CSVの文字コード", remedy: "案内")

    expect(related(ask("CSVの取り込み", body: "従業員のCSVを取り込めない"))).to eq(
      "articles" => [ { "title" => "CSVを取り込めないとき" } ],
      "inquiries" => [ { "subject" => "従業員のCSVが取り込めない" } ],
      "investigations" => [ { "title" => "従業員CSVの取り込み失敗" } ]
    )
  end

  it "never offers what another organization knows" do
    other = Organization.create!(name: "別の会社")
    save(as: create_member(role: "cs", organization: other))

    expect(related(ask("CSVを取り込めない"))["articles"]).to eq([])
  end
end
