module Types
  class MetricType < BaseObject
    graphql_name "Metric"
    description "指標と、その計算のもとになった件数"

    field :value, Float, description: "割合は%、時間は分。対象が無いときはnull"
    field :count, Integer, description: "割合の分子"
    field :total, Integer, null: false, description: "割合の分母、または中央値を求めた件数"
    field :excluded, Integer, null: false, description: "データが届いておらず、対象から除いた顧客の数"
  end
end
