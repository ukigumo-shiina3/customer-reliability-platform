# Puts an event into words, and names its details.
class EventDescription
  LABELS = {
    "user_id" => "利用者の番号", "duration_ms" => "かかった時間（ミリ秒）", "status" => "応答の番号",
    "error_class" => "エラーの種類", "run_id" => "実行の番号", "retry_of_run_id" => "再実行の元",
    "processed_count" => "処理できた件数", "failed_count" => "処理できなかった件数", "message" => "内容",
    "file_name" => "ファイル名", "row" => "行", "expected_encoding" => "設定の文字コード",
    "detected_encoding" => "ファイルの文字コード", "table" => "対象のデータ", "waited_seconds" => "待った時間（秒）",
    "endpoint" => "APIの場所", "page_size" => "1回に取得する件数"
  }.freeze
  # Already part of the title.
  IN_TITLE = {
    "login" => %w[], "feature_used" => %w[feature], "onboarding_step_completed" => %w[step],
    "api_request" => %w[method path], "error" => %w[message], "batch_finished" => %w[job_name status]
  }.freeze

  def initialize(event)
    @event = event
    @details = event.details
  end

  def title
    case @event.kind
    when "login" then "ログインした"
    when "feature_used" then "「#{label(@details["feature"])}」を使った"
    when "onboarding_step_completed" then "「#{label(@details["step"])}」を終えた"
    when "api_request" then "APIの呼び出し：#{@details["method"]} #{@details["path"]}"
    when "error" then "エラー：#{@details["message"]}"
    when "batch_finished" then "「#{label(@details["job_name"])}」が#{failed? ? "失敗した" : "完了した"}"
    end
  end

  def failed?
    case @event.kind
    when "error" then true
    when "api_request" then @details["status"] >= 500
    when "batch_finished" then @details["status"] == "failed"
    else false
    end
  end

  def facts
    shown = @details.except(*IN_TITLE.fetch(@event.kind), "context").merge(@details["context"] || {})
    shown.compact.map { |key, value| { "label" => LABELS.fetch(key) { label(key) }, "value" => value.to_s } }
  end

  private

  def label(key)
    @event.organization.label_for(key)
  end
end
