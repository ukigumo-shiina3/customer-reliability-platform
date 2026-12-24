# A company that uses this platform. The customers it observes are a separate concept.
class Organization < ApplicationRecord
  has_many :memberships, dependent: :destroy
  has_many :customer_accounts
  has_many :data_sources
  has_many :events
  has_many :inquiries

  validates :name, presence: true

  # The readable name of an identifier such as "csv_import", or the identifier itself.
  def label_for(identifier)
    labels.fetch(identifier, identifier)
  end
end
