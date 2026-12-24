module Types
  class AuditLogType < BaseObject
    graphql_name "AuditLog"

    LABELS = {
      "member_id" => "メンバー", "assignee_id" => "担当者", "to_member_id" => "引き継ぐ相手", "role" => "変更後の役割",
      "role_before" => "変更前の役割", "status" => "状況", "category" => "種類", "kind" => "種類", "internal" => "社内メモ",
      "audience" => "使う範囲", "published" => "公開", "customer_id" => "顧客の番号", "inquiry_id" => "問い合わせの番号",
      "issue_id" => "課題の番号", "investigation_id" => "調査の番号", "article_id" => "記事の番号", "event_id" => "失敗の記録の番号",
      **Detection::Thresholds::DEFINITIONS.to_h { |key, definition| [ key.to_s, "#{definition.label}（#{definition.unit}）" ] }
    }.freeze
    MEMBER_KEYS = %w[member_id assignee_id to_member_id].freeze
    ENUMS = {
      "role" => MemberRoleType, "role_before" => MemberRoleType, "category" => InquiryCategoryType, "audience" => ArticleAudienceType,
      "status" => Mutations::HandleIssue::HandlingStatus, "kind" => Mutations::RecordInvestigationEntry::RecordableKind
    }.freeze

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

        ENUMS[key]&.values&.each_value&.find { |option| option.value == value }&.description || value.to_s
      end
    end

    def member_names
      context[:member_names] ||= object.organization.memberships.includes(:user).to_h { |member| [ member.id, member.user.name ] }
    end
  end
end
