# A company that uses this platform. The customers it observes are a separate concept.
class Organization < ApplicationRecord
  has_many :memberships, dependent: :destroy
  has_many :customer_accounts
  has_many :data_sources
  has_many :events
  has_many :inquiries
  has_many :issues
  has_many :investigations
  has_many :articles
  has_many :audit_logs
  has_many :agent_runs
  has_many :improvements
  has_many :evaluation_outcomes

  validates :name, presence: true

  def thresholds
    Detection::Thresholds.new(detection_thresholds)
  end

  # Takes every threshold at once; the values must already be within their ranges.
  def change_thresholds!(values)
    update!(detection_thresholds: values.reject { |key, value| Detection::Thresholds::DEFINITIONS.fetch(key).default == value })
  end

  # The readable name of an identifier such as "csv_import", or the identifier itself.
  def label_for(identifier)
    labels.fetch(identifier, identifier)
  end
end
