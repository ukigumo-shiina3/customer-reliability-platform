module Ai
  # Stands in for a model in development, tests and the public demo. It gets the
  # same records and obeys the same rules as a real one, but only puts them together:
  # its figures say nothing about the quality of an AI.
  class Mock
    def model = "mock"

    def call(request)
      records = JSON.parse(request.messages.first[:text])["records"]
      Reply.new(tool_calls: [], content: conclude(records), input_tokens: 0, output_tokens: 0)
    end

    private

    def conclude(found)
      failures = found.dig("request_events", "events").to_a.select { |event| event["failed"] }
      return hand_over(failures, found) if failures.any?

      article = found.dig("search_articles", "articles").to_a.find { |candidate| candidate["body"] }
      past = found.dig("search_past_inquiries", "inquiries").to_a.first
      if article then answer(article["body"], article["source"])
      elsif past then answer(past["answer"], past["source"])
      else ask
      end
    end

    def answer(text, source)
      reply("answer", "お問い合わせありがとうございます。\n\n#{text}\n\n解決しない場合は、このままご返信ください。", [ source ])
    end

    def ask
      reply("ask", "お問い合わせありがとうございます。\n\n状況を確認するため、次の点を教えてください。\n" \
        "・どの画面で、どの操作をしたときか\n・いつ起きたか\n・画面に表示された内容", [])
    end

    def hand_over(failures, found)
      related = found.dig("search_articles", "articles").to_a.first(1)
      reply("hand_over", "お問い合わせありがとうございます。\n\nこちらでも処理の失敗を確認しました。担当者が詳しく確認し、あらためてご連絡します。",
        failures.map { |event| event["source"] }.uniq + related.map { |article| article["source"] },
        "facts" => failures.map { |event| "#{event["occurred_at"]}：#{event["title"]}" },
        "guesses" => [], "missing" => [ "失敗の原因が、直したあとの再実行で解消するか" ],
        "next_steps" => [ "リクエストの記録を開き、再実行できるかを確かめる" ])
    end

    def reply(action, text, sources, handover = {})
      { "action" => action, "reply" => text, "sources" => sources,
        "handover" => { "facts" => [], "guesses" => [], "missing" => [], "next_steps" => [] }.merge(handover) }
    end
  end
end
