module Mutations
  class UpdateMemberAccess < BaseMutation
    description "メンバーの利用を止める、または再開する。止めると、すぐにログアウトさせる"

    argument :member_id, ID, required: true
    argument :active, Boolean, required: true

    type Types::MemberType, null: false

    def resolve(member_id:, active:)
      raise ApiError.new(:not_allowed, "自分の利用は止められません。") if !active && member_id.to_s == current_membership.id.to_s

      current_organization.memberships.find(member_id).tap { |member| member.change_access!(active:) }
    end
  end
end
