module Mutations
  class Logout < BaseMutation
    type Boolean, null: false

    def resolve
      context[:session].destroy!
      true
    end
  end
end
