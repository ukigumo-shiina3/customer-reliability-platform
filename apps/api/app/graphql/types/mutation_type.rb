module Types
  class MutationType < BaseObject
    graphql_name "Mutation"
    field_class RootField

    # Costly on purpose: aliases must not allow many password guesses in one request.
    field :login, mutation: Mutations::Login, null: false, public: true, complexity: 200
    field :logout, mutation: Mutations::Logout
    field :update_member_role, mutation: Mutations::UpdateMemberRole, permission: :manage_members
    field :update_member_access, mutation: Mutations::UpdateMemberAccess, permission: :manage_members
    field :erase_inquiry_message, mutation: Mutations::EraseInquiryMessage, permission: :erase_records
    field :erase_investigation_entry, mutation: Mutations::EraseInvestigationEntry, permission: :erase_records

    with_options permission: :handle_inquiries do
      field :create_inquiry, mutation: Mutations::CreateInquiry
      field :reply_to_inquiry, mutation: Mutations::ReplyToInquiry
      field :organize_inquiry, mutation: Mutations::OrganizeInquiry
      field :rate_agent_run, mutation: Mutations::RateAgentRun
      field :start_agent_run, mutation: Mutations::StartAgentRun
      field :renew_requester_link, mutation: Mutations::RenewRequesterLink
      field :close_inquiry, mutation: Mutations::CloseInquiry
    end

    field :handle_issue, mutation: Mutations::HandleIssue, permission: :handle_issues
    field :change_detection_thresholds, mutation: Mutations::ChangeDetectionThresholds, permission: :manage_detection

    field :rerun_job, mutation: Mutations::RerunJob, permission: :rerun_jobs

    field :save_improvement, mutation: Mutations::SaveImprovement, permission: :manage_improvements
    field :save_article, mutation: Mutations::SaveArticle, permission: :write_articles

    with_options permission: :investigate do
      field :start_investigation, mutation: Mutations::StartInvestigation
      field :record_investigation_entry, mutation: Mutations::RecordInvestigationEntry
      field :hand_over_investigation, mutation: Mutations::HandOverInvestigation
      field :conclude_investigation, mutation: Mutations::ConcludeInvestigation
      field :reopen_investigation, mutation: Mutations::ReopenInvestigation
    end

    # For the person who asked. The signed token stands in for a login.
    field :requester_reply, mutation: Mutations::RequesterReply, public: true
    field :requester_confirm, mutation: Mutations::RequesterConfirm, public: true
  end
end
