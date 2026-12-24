module Ingestion
  # Why one item was refused. Senders branch on the code; the message is for the developer.
  class InvalidItem < StandardError
    attr_reader :code

    def initialize(code, message)
      @code = code
      super(message)
    end
  end
end
