module Types
  class IssueKindType < GraphQL::Schema::Enum
    graphql_name "IssueKind"

    Detection::KINDS.each_key { |kind| value kind.to_s.upcase, Detection.title(kind), value: kind.to_s }
  end
end
