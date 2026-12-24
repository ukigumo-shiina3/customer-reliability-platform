# Something that happened in the observed service. Never changed after it is received.
class Event < ApplicationRecord
  belongs_to :organization
  belongs_to :customer_account
  belongs_to :data_source
  belongs_to :ingestion_batch

  def readonly?
    persisted?
  end
end
