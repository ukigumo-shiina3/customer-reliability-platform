# One page of records, with what the reader needs to move between pages.
class Page
  attr_reader :records, :total_count, :number

  def initialize(scope, number:, size:)
    @size = size
    @total_count = scope.count(:all)
    @number = number.clamp(1, page_count)
    @records = scope.limit(size).offset((@number - 1) * size).to_a
  end

  def page_count
    [ @total_count.fdiv(@size).ceil, 1 ].max
  end
end
