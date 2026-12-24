# A user's place in one organization. The role belongs here, not to the user.
class Membership < ApplicationRecord
  class LastAdminError < StandardError; end

  PERMISSIONS = {
    manage_members: %w[admin],
    erase_records: %w[admin],
    handle_inquiries: %w[cs cre admin],
    handle_issues: %w[cs cre admin],
    investigate: %w[cs cre admin],
    write_articles: %w[cs cre admin],
    rerun_jobs: %w[cre admin],
    view_audit_logs: %w[admin],
    manage_improvements: %w[cs cre admin],
    manage_detection: %w[admin]
  }.freeze

  belongs_to :organization
  belongs_to :user
  has_many :sessions, dependent: :destroy

  enum :role, { viewer: "viewer", cs: "cs", cre: "cre", admin: "admin" }, validate: true

  scope :active, -> { where(deactivated_at: nil) }

  def active? = deactivated_at.nil?

  def can?(permission)
    PERMISSIONS.fetch(permission).include?(role) && !PublicDemo.locks?(permission)
  end

  # Whoever stops someone is an active admin, so one always remains.
  def change_access!(active:)
    organization.with_lock do
      reload
      update!(deactivated_at: active ? nil : (deactivated_at || Time.current))
      sessions.delete_all unless active
    end
  end

  # Locks the organization so that two admins demoting each other cannot both succeed.
  def change_role!(new_role)
    organization.with_lock do
      reload
      if admin? && new_role != "admin" && organization.memberships.active.admin.one?
        raise LastAdminError
      end
      update!(role: new_role)
    end
  end
end
