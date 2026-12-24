# A company that uses this platform. The customers it observes are a separate concept.
class Organization < ApplicationRecord
  has_many :memberships, dependent: :destroy

  validates :name, presence: true
end
