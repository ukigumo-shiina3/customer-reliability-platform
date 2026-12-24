module Demo
  # Who appears in the demo. Every company is invented. docs/demo-scenarios.md explains the stories.
  module Catalog
    SOURCES = {
      shared: "ひなた勤怠クラウド 本番",
      dedicated: "ひなた勤怠クラウド 専用環境"
    }.freeze

    # The dedicated environment stopped sending this long ago.
    DEDICATED_STOPPED = 3.days

    HEALTHY_NAMES = %w[
      ソラミミ商会 ワタグモ印刷 コハルビ工務店 ヨツバネ製作所 ツキカゲ運輸 ハナウタ食品
      アサツユ薬局 ミズタマ不動産 カゼノネ楽器 ユウナギ水産 モリノワ介護 ホシクズ電機
    ].freeze

    HINATA = [
      *HEALTHY_NAMES.each_with_index.map do |name, index|
        Customer.new(
          id: format("hinata-%03d", index + 1), name:, users: 8 + index * 3,
          plan: index.even? ? "standard" : "premium", contract_age: 120 + index * 45
        )
      end,
      # Case 1: onboarding stopped after two steps and usage is fading.
      Customer.new(
        id: "hinata-101", name: "コモレビ雑貨店", users: 12, contract_age: 45, steps_done: 2,
        activity: ->(days_ago) { days_ago > 28 ? 1.0 : [ (days_ago - 5) / 28.0, 0 ].max }
      ),
      # Case 2: the file's encoding differs from the setting, so rerunning cannot help.
      Customer.new(
        id: "hinata-102", name: "トマリギ人材サービス", users: 25, plan: "premium", contract_age: 300,
        story: :csv_encoding_mismatch, settings: { "csv_encoding" => "UTF-8" }
      ),
      # Case 4: a lock timeout, which a rerun fixes. It happened once before.
      Customer.new(
        id: "hinata-103", name: "イロドリ物流", users: 40, plan: "premium", contract_age: 500, story: :lock_timeout
      ),
      Customer.new(
        id: "hinata-104", name: "ナナイロ学習塾", users: 9, contract_age: 260,
        activity: ->(days_ago) { days_ago > 35 ? 0.8 : 0 }
      ),
      Customer.new(
        id: "hinata-105", name: "カザグルマ警備", users: 30, plan: "premium", contract_age: 210, story: :api_failures
      ),
      # Its data stopped arriving, which must not be mistaken for the customer having left.
      Customer.new(
        id: "hinata-106", name: "オボロヅキ製薬", users: 55, plan: "premium", contract_age: 700, source: :dedicated
      ),
      # The next two look alarming at a glance but need no help.
      Customer.new(id: "hinata-107", name: "ハルイチバン農園", users: 6, contract_age: 7, steps_done: 2),
      Customer.new(id: "hinata-108", name: "ヒトリシズカ事務所", users: 2, contract_age: 365, activity: ->(_) { 0.5 }),
      # Shares the failure of hinata-105 but has not asked, and is below the limit for an issue.
      Customer.new(
        id: "hinata-109", name: "スズナリ文具", users: 18, plan: "premium", contract_age: 330, story: :rare_api_failures
      )
    ].freeze

    # A second organization, to show that nothing crosses over. The first ID repeats on purpose.
    MINAMO = [
      Customer.new(id: "hinata-001", name: "ナミマクラ旅館", users: 10),
      Customer.new(id: "minamo-002", name: "シオサイ設計", users: 14, plan: "premium")
    ].freeze
  end
end
