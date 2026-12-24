# One delivery from a data source, kept to explain gaps: what arrived, when, and what was refused.
class IngestionBatch < ApplicationRecord
  belongs_to :organization
  belongs_to :data_source
  has_many :events
end
