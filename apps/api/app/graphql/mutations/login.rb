module Mutations
  class Login < BaseMutation
    argument :email_address, String, required: true
    argument :password, String, required: true

    field :token, String, null: false
    field :expires_at, GraphQL::Types::ISO8601DateTime, null: false

    def resolve(email_address:, password:)
      user = User.log_in(email_address:, password:)
      # Someone in several organizations enters the one they joined first.
      membership = user&.memberships&.order(:id)&.first
      raise login_failed unless membership

      session = Session.start!(membership)
      { token: session.token, expires_at: session.expires_at }
    end

    private

    def login_failed
      ApiError.new(
        :login_failed,
        "ログインできませんでした。メールアドレスとパスワードを確認してください。続けて間違えると、しばらくログインできなくなります。"
      )
    end
  end
end
