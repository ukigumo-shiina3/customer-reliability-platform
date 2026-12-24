module Types
  class AuditLogType < BaseObject
    graphql_name "AuditLog"

    LABELS = {
      "member_id" => "メンバー", "assignee_id" => "担当者", "to_member_id" => "引き継ぐ相手", "role" => "変更後の役割",
      "role_before" => "変更前の役割", "status" => "状況", "category" => "種類", "kind" => "種類", "internal" => "社内メモ",
      "audience" => "使う範囲", "published" => "公開", "customer_id" => "顧客の番号", "inquiry_id" => "問い合わせの番号",
      "issue_id" => "課題の番号", "investigation_id" => "調査の番号", "article_id" => "記事の番号", "improvement_id" => "改善施策の番号", "priority" => "優先度",
      "done_on" => "行った日", "agent_run_id" => "AIの調査の番号", "helpful" => "役立った", "unhelpful_cause" => "役立たなかった原因",
      "active" => "利用できる", "message_id" => "書き込みの番号", "entry_id" => "調査の記録の番号",
      "event_id" => "失敗の記録の番号",
      **Detection::Thresholds::DEFINITIONS.to_h { |key, definition| [ key.to_s, "#{definition.label}（#{definition.unit}）" ] }
    }.freeze
    MEMBER_KEYS = %w[member_id assignee_id to_member_id].freeze

    field :id, ID, null: false
    field :action, String, null: false
    field :member_name, String, description: "システムが行ったときはnull"
    field :subject_type, String
    field :subject_id, ID
    field :details, [ FactType ], null: false
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false

    def member_name
      object.membership&.user&.name
    end

    def details
      object.details.sort.map { |key, value| { "label" => LABELS.fetch(key, key), "value" => describe(key, value) } }
    end

    private

    def describe(key, value)
      case value
      when nil then "なし"
      when true then "はい"
      when false then "いいえ"
      else
        return member_names[value.to_i] || value if MEMBER_KEYS.include?(key)

        type = key == "role_before" ? MemberRoleType : mutation_arguments[key]
        (type.values.each_value.find { |option| option.value == value }&.description if type&.kind&.enum?) || value.to_s
      end
    end

    # The types of what was given to the mutation, which know the words for its values.
    def mutation_arguments
      field = MutationType.fields[object.action.camelize(:lower)]
      field&.mutation ? field.mutation.arguments.values.to_h { |argument| [ argument.keyword.to_s, argument.type.unwrap ] } : {}
    end

    def member_names
      context[:member_names] ||= object.organization.memberships.includes(:user).to_h { |member| [ member.id, member.user.name ] }
    end
  end
end
