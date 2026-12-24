# A company that uses this platform. The customers it observes are a separate concept.
class Organization < ApplicationRecord
  has_many :memberships, dependent: :destroy
  has_many :customer_accounts
  has_many :data_sources
  has_many :events

  validates :name, presence: true
end
