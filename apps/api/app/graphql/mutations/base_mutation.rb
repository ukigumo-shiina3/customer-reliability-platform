module Mutations
  class BaseMutation < GraphQL::Schema::Mutation
    # Every change by a member is recorded here, together with the change itself, so that
    # a new mutation cannot forget to. Free text is left out: it may name people, and the
    # record it was written to still has it.
    def resolve_with_support(**arguments)
      return super unless current_membership

      ApplicationRecord.transaction do
        super.tap do |result|
          AuditLog.record!(
            organization: current_organization, membership: current_membership, action: self.class.audit_action,
            subject: (result if result.is_a?(ApplicationRecord)), details: self.class.auditable(arguments).merge(@also_audit || {})
          )
        end
      end
    end

    def self.audit_action
      name.demodulize.underscore
    end

    def self.auditable(values)
      safe = arguments.values.reject { |argument| argument.type.unwrap == GraphQL::Types::String }.map(&:keyword)
      values.slice(*safe)
    end

    private

    # For facts that the arguments do not show, such as what the value was before.
    def also_audit(**details)
      @also_audit = details
    end

    def current_membership
      context[:membership]
    end

    def current_organization
      current_membership.organization
    end
  end
end
