export const ACTIONS: Record<string, string> = {
  logout: "ログアウトした",
  update_member_role: "メンバーの役割を変えた",
  update_member_access: "メンバーの利用を止めた・再開した",
  erase_inquiry_message: "問い合わせの書き込みを削除した",
  erase_investigation_entry: "調査の記録を削除した",
  renew_requester_link: "相手に送るページのURLを変えた",
  create_inquiry: "問い合わせを登録した",
  reply_to_inquiry: "問い合わせに書き込んだ",
  organize_inquiry: "問い合わせの担当者・種類を変えた",
  start_agent_run: "AIに問い合わせを調べさせた",
  close_inquiry: "問い合わせを確認なしで終了した",
  handle_issue: "課題の状況・担当者を変えた",
  change_detection_thresholds: "課題の条件を変えた",
  rerun_job: "失敗した処理を再実行した",
  job_rerun_finished: "再実行が終わった",
  save_article: "ナレッジの記事を保存した",
  save_improvement: "改善施策を保存した",
  rate_agent_run: "AIの調査を評価した",
  start_investigation: "調査を始めた",
  record_investigation_entry: "調査を記録した",
  hand_over_investigation: "調査を引き継いだ",
  conclude_investigation: "調査を終えた",
  reopen_investigation: "調査を再開した",
};

const PATHS: Record<string, string> = {
  Inquiry: "/inquiries",
  CustomerIssue: "/issues",
  Issue: "/issues",
  Investigation: "/investigations",
  Article: "/articles",
  Improvement: "/improvements",
};

/** Where the changed record can be seen, if it has a page. */
export function subjectHref(type?: string | null, id?: string | null) {
  return type && id && PATHS[type] ? `${PATHS[type]}/${id}` : undefined;
}
