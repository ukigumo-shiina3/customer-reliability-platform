module Evals
  # The inquiries that an answering agent is measured with, and what it should do.
  module Cases
    PATH = Rails.root.join("evals/inquiries.yml")
    ACTIONS = %w[answer ask hand_over].freeze
    # tuning: may be looked at while improving the prompt. check: only for the final figures.
    SPLITS = %w[tuning check].freeze

    Case = Data.define(
      :id, :split, :customer, :category, :subject, :body, :request_id,
      :action, :sources, :must_mention, :must_not_mention, :why
    ) do
      def initialize(request_id: nil, **rest) = super
      # Moving a case to another split changes neither the question nor the expectation.
      def digest = Digest::SHA256.hexdigest(to_h.except(:split).to_json)
    end

    def self.all
      YAML.safe_load_file(PATH, symbolize_names: true).map { |attributes| Case.new(**attributes) }
    end
  end
end
