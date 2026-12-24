module Types
  class ViewerType < BaseObject
    field :member, MemberType, null: false
    field :organization_name, String, null: false
    field :can_manage_members, Boolean, null: false
    field :can_handle_inquiries, Boolean, null: false
    field :can_handle_issues, Boolean, null: false
    field :can_investigate, Boolean, null: false
    field :can_write_articles, Boolean, null: false
    field :can_rerun_jobs, Boolean, null: false
    field :can_view_audit_logs, Boolean, null: false
    field :can_manage_improvements, Boolean, null: false
    field :can_erase_records, Boolean, null: false
    field :can_manage_detection, Boolean, null: false

    def member
      object
    end

    def organization_name
      object.organization.name
    end

    def can_manage_members
      object.can?(:manage_members)
    end

    def can_handle_inquiries
      object.can?(:handle_inquiries)
    end

    def can_handle_issues
      object.can?(:handle_issues)
    end

    def can_investigate
      object.can?(:investigate)
    end

    def can_write_articles
      object.can?(:write_articles)
    end

    def can_rerun_jobs
      object.can?(:rerun_jobs)
    end

    def can_view_audit_logs
      object.can?(:view_audit_logs)
    end

    def can_manage_improvements
      object.can?(:manage_improvements)
    end

    def can_erase_records
      object.can?(:erase_records)
    end

    def can_manage_detection
      object.can?(:manage_detection)
    end
  end
end
