# An error the user can act on. The message is shown as is, so write it in plain Japanese;
# clients branch on the code.
class ApiError < GraphQL::ExecutionError
  def initialize(code, message)
    super(message, extensions: { "code" => code.to_s.upcase })
  end
end
