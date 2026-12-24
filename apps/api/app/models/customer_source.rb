# Which data sources report on a customer. If one of them stops, what we know about
# the customer is incomplete.
class CustomerSource < ApplicationRecord
  belongs_to :organization
  belongs_to :customer_account
  belongs_to :data_source
end
