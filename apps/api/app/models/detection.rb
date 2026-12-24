# Finds customers who need support. Checks decide, Recorder keeps what they found.
module Detection
  # What each check looks for, in words for people who have not read the code.
  KINDS = {
    no_recent_login: [ "ログインが途絶えている", ->(t) { "#{t.no_login_days}日以上ログインがない" } ],
    onboarding_stalled: [ "初期設定が終わっていない", ->(t) { "契約から#{t.onboarding_days}日以上たっても、初期設定が残っている" } ],
    usage_declining: [ "利用が減っている",
      ->(t) { "直近#{t.usage_period_days}日のログインが、その前の#{t.usage_period_days}日（#{t.usage_min_logins}回以上）より#{t.usage_drop_percent}%以上少ない" } ],
    api_failing: [ "APIの失敗が多い", ->(t) { "24時間にAPIが#{t.api_min_failures}回以上、かつ#{t.api_failure_percent}%以上失敗している" } ],
    batch_failing: [ "処理が失敗したままになっている", ->(_) { "7日以内に失敗した処理が、その後成功していない" } ],
    repeated_inquiries: [ "同じ種類の問い合わせが続いている", ->(t) { "28日間に同じ種類の問い合わせが#{t.repeated_inquiries}件以上ある" } ],
    unresolved_inquiry: [ "問い合わせが長く解決していない", ->(t) { "受付から#{t.unresolved_days}日以上、解決していない" } ]
  }.freeze

  def self.title(kind)
    KINDS.fetch(kind.to_sym).first
  end

  def self.condition(kind, thresholds)
    KINDS.fetch(kind.to_sym).last.call(thresholds)
  end
end
