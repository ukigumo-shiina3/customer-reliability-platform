module Ingestion
  # Turns one customer from a delivery into the values to store.
  class CustomerItem
    FIELDS = %i[id name plan contract_started_on features settings updated_at].freeze

    attr_reader :external_id, :source_updated_at

    def initialize(raw, received_at:)
      fields = Fields.read(raw, name: "customer", allowed: FIELDS)
      @external_id = fields.fetch(:id, :string)
      @source_updated_at = fields.fetch(:updated_at, :time)
      # A future time would block every later update of this customer.
      if @source_updated_at > received_at + EventItem::CLOCK_SKEW
        Fields.invalid!("updated_at is in the future")
      end
      @attributes = {
        external_id: @external_id,
        name: fields.fetch(:name, :string),
        plan: fields.fetch(:plan, :string, required: false),
        contract_started_on: fields.fetch(:contract_started_on, :date, required: false),
        features: fields.fetch(:features, :strings, required: false) || [],
        settings: fields.fetch(:settings, :properties, required: false) || {},
        source_updated_at: @source_updated_at
      }
    end

    attr_reader :attributes
  end
end
