module Ingestion
  # Turns one event from a delivery into the values to store.
  class EventItem
    FIELDS = %i[id type customer_id occurred_at request_id details].freeze
    CLOCK_SKEW = 5.minutes

    # The details each type carries: name => [type, required].
    TYPES = {
      "login" => { user_id: [ :string, true ] },
      "feature_used" => { feature: [ :string, true ], user_id: [ :string, false ] },
      "onboarding_step_completed" => { step: [ :string, true ] },
      "api_request" => {
        method: [ %w[GET POST PUT PATCH DELETE], true ],
        path: [ :text, true ],
        status: [ :integer, true ],
        duration_ms: [ :integer, false ]
      },
      "error" => {
        error_class: [ :string, true ],
        message: [ :text, true ],
        context: [ :properties, false ]
      },
      "batch_finished" => {
        job_name: [ :string, true ],
        run_id: [ :string, true ],
        status: [ %w[succeeded failed], true ],
        processed_count: [ :integer, false ],
        failed_count: [ :integer, false ],
        error_class: [ :string, false ],
        message: [ :text, false ],
        retry_of_run_id: [ :string, false ]
      }
    }.freeze

    attr_reader :external_id, :customer_external_id, :occurred_at

    def initialize(raw, received_at:)
      fields = Fields.read(raw, name: "event", allowed: FIELDS)
      @external_id = fields.fetch(:id, :string)
      @kind = fields.fetch(:type, TYPES.keys)
      @customer_external_id = fields.fetch(:customer_id, :string)
      @request_id = fields.fetch(:request_id, :string, required: false)
      @occurred_at = fields.fetch(:occurred_at, :time)
      if @occurred_at > received_at + CLOCK_SKEW
        Fields.invalid!("occurred_at is in the future")
      end
      @details = read_details(fields.fetch(:details, :object))
    end

    def attributes
      {
        external_id:, kind: @kind, request_id: @request_id, occurred_at: @occurred_at,
        details: @details, content_digest:
      }
    end

    # Tells a resend of the same event from a different event that reuses its ID.
    def content_digest
      @content_digest ||= Digest::SHA256.hexdigest(
        [ @kind, customer_external_id, @request_id, @occurred_at.iso8601(6), @details.sort ].to_json
      )
    end

    private

    def read_details(raw)
      schema = TYPES.fetch(@kind)
      fields = Fields.read(raw, name: "details", allowed: schema.keys)
      schema.to_h { |name, (type, required)| [ name.to_s, fields.fetch(name, type, required:) ] }
        .compact
        .transform_values { |value| value.is_a?(Hash) ? value.sort.to_h : value }
    end
  end
end
