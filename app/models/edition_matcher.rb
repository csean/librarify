# Decides which edition you're holding, given a barcode and the candidates a
# catalog returned for it.
#
# This is a placeholder. It keeps the catalog's order and never claims to be sure,
# so the app always asks. The rules to implement are in
# test/models/edition_matcher_test.rb: delete the `skip` line there to start.
class EditionMatcher
  attr_reader :barcode, :candidates

  def initialize(barcode, candidates)
    @barcode = barcode
    @candidates = candidates
  end

  # Candidates from most to least likely, with duplicate records combined.
  def ranked
    candidates
  end

  # True when the first ranked candidate is safe to present as the answer.
  def confident?
    false
  end
end
