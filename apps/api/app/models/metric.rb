# One figure together with what it was computed from, so that a reader can judge it.
# value is nil when there is nothing to measure, which is not the same as zero.
# excluded is the number of customers left out because their data is missing.
Metric = Data.define(:value, :count, :total, :excluded) do
  def self.rate(count, total, excluded: 0)
    new(value: total.zero? ? nil : count * 100.0 / total, count:, total:, excluded:)
  end

  # The median, in minutes, of durations given in seconds.
  def self.median_minutes(seconds)
    sorted = seconds.sort
    middle = sorted.size / 2
    median = sorted.size.odd? ? sorted[middle] : (sorted[middle - 1] + sorted[middle]) / 2.0 if sorted.any?
    new(value: median && median / 60.0, count: nil, total: sorted.size, excluded: 0)
  end
end
