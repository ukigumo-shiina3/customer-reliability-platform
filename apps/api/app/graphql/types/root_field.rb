module Types
  # Every query and mutation requires a login unless it says `public: true`,
  # so forgetting to protect a new field leaves it closed rather than open.
  class RootField < GraphQL::Schema::Field
    attr_reader :permission

    def initialize(*args, public: false, permission: nil, **kwargs, &block)
      @public = public
      @permission = permission
      super(*args, **kwargs, &block)
    end

    def public?
      @public
    end

    def authorized?(object, args, context)
      return super if public?

      membership = context[:membership]
      raise ApiError.new(:unauthenticated, "ログインしてください。") unless membership
      if permission && !membership.can?(permission)
        raise ApiError.new(:forbidden, "この操作を行う権限がありません。")
      end

      super
    end
  end
end
