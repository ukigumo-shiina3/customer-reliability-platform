module Detection
  # The numbers that decide when something counts as an issue. An organization can change them.
  class Thresholds
    Definition = Data.define(:default, :range, :label, :unit)

    DEFINITIONS = {
      no_login_days: Definition.new(14, 1..90, "ログインがない期間", "日"),
      onboarding_days: Definition.new(14, 1..90, "契約から初期設定を終えるまでの期間", "日"),
      usage_period_days: Definition.new(14, 7..28, "利用の増減を比べる期間", "日"),
      usage_drop_percent: Definition.new(50, 10..100, "ログイン回数の減少", "%"),
      usage_min_logins: Definition.new(10, 1..1000, "減少とみなすのに必要な、以前のログイン回数", "回"),
      api_failure_percent: Definition.new(5, 1..100, "24時間のAPI失敗率", "%"),
      api_min_failures: Definition.new(5, 1..1000, "24時間のAPI失敗回数", "回"),
      repeated_inquiries: Definition.new(3, 2..50, "28日間の同じ種類の問い合わせ", "件"),
      unresolved_days: Definition.new(7, 1..90, "問い合わせが解決していない期間", "日")
    }.freeze

    def initialize(overrides = {})
      @overrides = overrides
    end

    DEFINITIONS.each_key do |key|
      define_method(key) { self[key] }
    end

    def [](key)
      @overrides.fetch(key.to_s) { DEFINITIONS.fetch(key).default }
    end
  end
end
