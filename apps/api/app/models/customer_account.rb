# A company that uses the observed service. It never logs in to this platform.
class CustomerAccount < ApplicationRecord
  belongs_to :organization
  has_many :events
end
