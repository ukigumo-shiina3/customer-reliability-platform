# Ranks texts by how much of a question they share. Japanese has no spaces between words,
# so it compares pairs of neighbouring characters; a pair found in few texts counts for more.
class SimilarTexts
  # On the demo data, related texts scored 0.15 or more and unrelated ones 0.10 or less.
  MIN_SCORE = 0.15
  # Pairs of hiragana are mostly endings and particles, which say nothing about the subject.
  PAIRS = /(?=((?!\p{Hiragana}{2})[\p{Han}\p{Hiragana}\p{Katakana}ー\p{Latin}\d_]{2}))/

  # corpus: everything the organization has written, to tell rare pairs from common ones
  # even when there are few candidates.
  def initialize(corpus)
    @size = corpus.size
    @spread = corpus.flat_map { |text| self.class.pairs(text).to_a }.tally
  end

  def self.pairs(text)
    text.unicode_normalize(:nfkc).downcase.scan(PAIRS).flatten.to_set
  end

  # candidates: { record => text }
  def closest_to(text, candidates, limit:)
    asked = self.class.pairs(text)
    total = asked.sum { |pair| weight(pair) }
    return [] if total.zero?

    scores = candidates.transform_values { |candidate| (self.class.pairs(candidate) & asked).sum { |pair| weight(pair) } / total }
    scores.select { |_, score| score >= MIN_SCORE }.max_by(limit) { |_, score| score }.map(&:first)
  end

  private

  def weight(pair)
    Math.log((@size + 1.0) / (@spread.fetch(pair, 0) + 1)) + 0.1
  end
end
