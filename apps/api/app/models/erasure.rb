# Removes text that should never have been written, such as someone's personal data. That
# something was there, by whom and when stays visible. Records are otherwise never changed (ADR 0012).
module Erasure
  ERASED = "（この内容は削除しました）"

  class NotAllowed < StandardError; end

  # What the agent wrote may repeat the message, so that goes as well.
  def self.message!(message)
    inquiry = message.inquiry
    inquiry.with_lock do
      raise NotAllowed, "AIが調べている間は削除できません。終わってからもう一度お試しください。" if inquiry.agent_runs.exists?(status: "running")

      overwrite(message, body: ERASED)
      inquiry.agent_runs.where.not(reply: nil).update_all(reply: ERASED)
      inquiry.agent_runs.update_all(handover: {}, sources: [], steps: [], question_digest: nil)
    end
  end

  # A conclusion is kept twice: as an entry and on the investigation.
  def self.entry!(entry)
    investigation = entry.investigation
    investigation.with_lock do
      overwrite(entry, body: ERASED)
      next unless entry.is_conclusion?

      kept = %w[cause remedy prevention].select { |key| investigation[key].present? }
      investigation.update_columns(kept.index_with(ERASED))
    end
  end

  # Past the guard that keeps the records from being changed.
  def self.overwrite(record, **values)
    record.class.where(id: record.id).update_all(values)
  end
  private_class_method :overwrite
end
