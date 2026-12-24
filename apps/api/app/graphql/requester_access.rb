# Finds the inquiry a requester's link is for.
module RequesterAccess
  def self.find(token)
    Inquiry.find_by_token_for(:requester, token) ||
      raise(ApiError.new(:not_found, "このページは表示できません。URLが間違っているか、期限が切れています。"))
  end
end
