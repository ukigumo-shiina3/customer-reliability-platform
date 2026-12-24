module Detection
  # state:
  #   :found   - the condition holds
  #   :clear   - it does not
  #   :unknown - there is not enough data to say either (ADR 0003)
  # facts are the figures behind the answer, as { "label", "value" } pairs.
  Result = Data.define(:kind, :state, :summary, :facts) do
    def found? = state == :found
    def clear? = state == :clear
  end
end
