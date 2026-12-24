# Who changed what, and when. Written in the same transaction as the change, and never altered.
class AuditLog < ApplicationRecord
  belongs_to :organization
  belongs_to :membership, optional: true

  def self.record!(organization:, action:, membership: nil, subject: nil, details: {})
    create!(organization:, membership:, action:, subject_type: subject&.class&.name, subject_id: subject&.id, details:)
  end

  def readonly?
    persisted?
  end
end
