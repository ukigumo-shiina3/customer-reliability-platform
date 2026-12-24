# What the agent may look at while it handles one inquiry. Read-only. The organization and
# the customer are fixed here and are not arguments, so no text can make the model ask
# about someone else.
class AgentTools
  MAX_TEXT = 2_000
  TROUBLES = 5

  QUERY = { type: "object", properties: { query: { type: "string", description: "調べたいことを表す文" } }, required: [ "query" ] }.freeze
  DEFINITIONS = [
    { name: "search_articles", description: "ナレッジの記事を探す。社内向けの記事は題名だけを返す", parameters: QUERY },
    { name: "search_past_inquiries", description: "解決した過去の問い合わせと、その回答を探す", parameters: QUERY },
    { name: "customer_status", description: "問い合わせた顧客の設定、初期設定の進み具合、最近の失敗を見る", parameters: { type: "object", properties: {} } },
    { name: "request_events", description: "問い合わせた顧客の、1つのリクエストで起きたことを古い順に見る",
      parameters: { type: "object", properties: { request_id: { type: "string" } }, required: [ "request_id" ] } }
  ].freeze

  # Every source that a tool has returned: { "article:1" => "題名" }
  attr_reader :sources

  def initialize(inquiry)
    @inquiry = inquiry
    @customer = inquiry.customer_account
    @sources = {}
  end

  # Always answers: a mistake by the model is told to the model.
  def run(name, arguments)
    definition = DEFINITIONS.find { |candidate| candidate[:name] == name }
    return { "error" => "no such tool" } unless definition

    given = definition[:parameters][:required].to_a.map { |key| arguments[key] }
    return { "error" => "missing or invalid arguments" } unless given.all? { |value| value.is_a?(String) && value.present? }

    public_send(name, *given)
  end

  def search_articles(query)
    found = RelatedKnowledge.new(@inquiry, query:).articles.map do |article|
      # An internal text that the model never sees cannot end up in a reply.
      shown = article.for_customer? ? { "body" => cut(article.body) } : { "note" => "社内向け。担当者だけが読める" }
      { "source" => source("article", article.id, article.title), "title" => article.title, **shown }
    end
    { "articles" => found }
  end

  def search_past_inquiries(query)
    found = RelatedKnowledge.new(@inquiry, query:).inquiries.filter_map do |inquiry|
      # Without the customer or the question: they belong to someone else.
      answer = inquiry.messages.reject { |message| message.from_requester? || message.internal? }.max_by(&:id)
      { "source" => source("inquiry", inquiry.id, inquiry.subject), "answer" => cut(answer.body) } if answer
    end
    { "inquiries" => found.uniq { |inquiry| inquiry["answer"] } }
  end

  def customer_status
    profile = CustomerProfile.new(@customer)
    troubles = @customer.events.troubles.order(occurred_at: :desc, id: :desc).limit(TROUBLES).includes(:organization)
    {
      "source" => source("customer", @customer.id, "#{@customer.name}の記録"),
      "data_is_current" => @customer.data_current?,
      "settings" => profile.settings.to_h { |setting| setting.values_at(:label, :value) },
      "onboarding" => profile.onboarding_steps.to_h { |step| [ step[:label], step[:completed_at] ? "完了" : "未完了" ] },
      "recent_troubles" => troubles.map { |event| describe(event).except("details") }
    }
  end

  def request_events(request_id)
    events = @customer.events.where(request_id:).includes(:organization).order(:occurred_at, :id).to_a
    return { "events" => [] } if events.empty?

    shown = source("request", request_id, "リクエスト #{request_id}")
    { "events" => events.map { |event| { "source" => shown, **describe(event) } } }
  end

  private

  def describe(event)
    description = EventDescription.new(event)
    { "occurred_at" => event.occurred_at.in_time_zone.strftime("%Y-%m-%d %H:%M"), "title" => cut(description.title), "failed" => description.failed?,
      "details" => description.facts.to_h { |fact| [ fact["label"], cut(fact["value"]) ] } }
  end

  def source(type, id, title)
    "#{type}:#{id}".tap { |key| @sources[key] = title }
  end

  def cut(text)
    text.to_s.truncate(MAX_TEXT)
  end
end
