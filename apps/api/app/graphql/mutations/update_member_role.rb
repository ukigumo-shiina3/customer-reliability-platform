module Mutations
  class UpdateMemberRole < BaseMutation
    argument :member_id, ID, required: true
    argument :role, Types::MemberRoleType, required: true

    type Types::MemberType, null: false

    def resolve(member_id:, role:)
      membership = current_organization.memberships.find(member_id)
      also_audit(role_before: membership.role)
      membership.change_role!(role)
      membership
    rescue Membership::LastAdminError
      raise ApiError.new(:last_admin, "管理者が1人もいなくなるため変更できません。先に別の人を管理者にしてください。")
    end
  end
end
