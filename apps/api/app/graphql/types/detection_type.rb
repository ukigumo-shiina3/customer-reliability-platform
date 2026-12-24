module Types
  class DetectionType < BaseObject
    graphql_name "Detection"

    class ConditionType < BaseObject
      graphql_name "DetectionCondition"

      field :kind, IssueKindType, null: false
      field :title, String, null: false
      field :condition, String, null: false
    end

    class ThresholdType < BaseObject
      graphql_name "DetectionThreshold"

      field :key, String, null: false
      field :label, String, null: false
      field :unit, String, null: false
      field :value, Integer, null: false
      field :default, Integer, null: false
      field :min, Integer, null: false
      field :max, Integer, null: false
    end

    field :checked_at, GraphQL::Types::ISO8601DateTime, description: "最後に全顧客を判定した日時", method: :issues_checked_at
    field :conditions, [ ConditionType ], null: false
    field :thresholds, [ ThresholdType ], null: false

    def conditions
      Detection::KINDS.keys.map do |kind|
        { kind: kind.to_s, title: Detection.title(kind), condition: Detection.condition(kind, object.thresholds) }
      end
    end

    def thresholds
      Detection::Thresholds::DEFINITIONS.map do |key, definition|
        { key:, label: definition.label, unit: definition.unit, value: object.thresholds[key],
          default: definition.default, min: definition.range.min, max: definition.range.max }
      end
    end
  end
end
