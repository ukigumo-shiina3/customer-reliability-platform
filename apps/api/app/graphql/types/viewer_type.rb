module Types
  class ViewerType < BaseObject
    field :member, MemberType, null: false
    field :organization_name, String, null: false
    field :can_manage_members, Boolean, null: false

    def member
      object
    end

    def organization_name
      object.organization.name
    end

    def can_manage_members
      object.can?(:manage_members)
    end
  end
end
