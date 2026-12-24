module Mutations
  class SaveArticle < BaseMutation
    description "記事を作る。IDを渡すと、その記事を書き換える"

    argument :article_id, ID, required: false
    argument :investigation_id, ID, required: false, description: "もとになった調査。作るときだけ使う"
    argument :title, String, required: true
    argument :body, String, required: true
    argument :category, Types::InquiryCategoryType, required: true
    argument :audience, Types::ArticleAudienceType, required: true
    argument :published, Boolean, required: true, description: "falseなら下書き"

    type Types::ArticleType, null: false

    def resolve(published:, article_id: nil, investigation_id: nil, **attributes)
      article = article_id ? current_organization.articles.find(article_id) : build(investigation_id)
      article.update!(**attributes, published_at: published ? article.published_at || Time.current : nil)
      article
    end

    private

    def build(investigation_id)
      investigation = current_organization.investigations.find(investigation_id) if investigation_id
      current_organization.articles.new(author: current_membership, investigation:)
    end
  end
end
