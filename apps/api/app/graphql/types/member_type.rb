module Types
  class MemberType < BaseObject
    field :id, ID, null: false
    field :name, String, null: false
    field :email_address, String, null: false
    field :role, MemberRoleType, null: false

    delegate :name, :email_address, to: :user

    private

    def user
      object.user
    end
  end
end
