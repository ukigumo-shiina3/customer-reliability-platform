module Mutations
  class ChangeDetectionThresholds < BaseMutation
    Detection::Thresholds::DEFINITIONS.each do |key, definition|
      argument key, Integer, required: true, description: "#{definition.label}（#{definition.unit}）"
    end

    type Types::DetectionType, null: false

    def resolve(**values)
      values.each do |key, value|
        definition = Detection::Thresholds::DEFINITIONS.fetch(key)
        next if definition.range.cover?(value)

        raise ApiError.new(:invalid,
          "「#{definition.label}」は#{definition.range.min}〜#{definition.range.max}#{definition.unit}で入力してください。")
      end
      current_organization.tap do |organization|
        organization.change_thresholds!(values)
        DetectIssuesJob.perform_later(organization)
      end
    end
  end
end
