require "test_helper"

# The rules for EditionMatcher (app/models/edition_matcher.rb), roughly easiest first.
# Delete the `skip` line below to start.
class EditionMatcherTest < ActiveSupport::TestCase
  UPC = "724384960650"

  setup { skip "Yours to write: delete this line to start" }

  # --- Ranking ---

  test "has no answer without candidates" do
    assert_empty match.ranked
    assert_not_predicate match, :confident?
  end

  test "puts a matching barcode ahead of a different one" do
    wrong = edition(title: "Something Else", barcode: "9780441172719")
    right = edition(title: "Example Record")

    assert_equal [ right, wrong ], match(wrong, right).ranked
  end

  test "treats a UPC and its 13-digit form as the same barcode" do
    wrong = edition(title: "Something Else", barcode: "9780441172719")
    right = edition(title: "Example Record", barcode: "0#{UPC}")

    assert_equal right, match(wrong, right).ranked.first
  end

  test "ranks a missing barcode between a match and a mismatch" do
    mismatch = edition(title: "A", barcode: "9780441172719")
    unknown = edition(title: "B", barcode: nil)
    exact = edition(title: "C")

    assert_equal [ exact, unknown, mismatch ], match(mismatch, unknown, exact).ranked
  end

  test "breaks a tie in favor of the record with more details" do
    sparse = edition(title: "A", publisher: nil, released: nil)
    full = edition(title: "B")

    assert_equal [ full, sparse ], match(sparse, full).ranked
  end

  test "keeps the catalog's order when nothing separates two records" do
    editions = %w[ C A B ].map { |title| edition(title: title) }
    assert_equal editions, match(*editions).ranked
  end

  # --- Combining duplicates ---

  test "combines records that differ only in case, spacing and punctuation" do
    ranked = match(edition(title: "Mr. Example's  Record"), edition(title: "mr examples record")).ranked
    assert_equal 1, ranked.size
  end

  # Open Library really does this for ISBN 9780141439518.
  test "a missing detail is not a difference, and gets filled in from the duplicate" do
    no_format = edition(format: nil, cover_url: "https://example.com/cover.jpg")
    no_cover = edition(format: "CD", cover_url: nil)

    combined = match(no_format, no_cover).ranked.sole
    assert_equal "CD", combined.format
    assert_equal "https://example.com/cover.jpg", combined.cover_url
  end

  test "keeps different formats apart" do
    assert_equal 2, match(edition(format: "CD"), edition(format: "Vinyl")).ranked.size
  end

  test "keeps a reissue apart, but not the same year written differently" do
    assert_equal 2, match(edition(released: "1987"), edition(released: "2020")).ranked.size
    assert_equal 1, match(edition(released: "2001"), edition(released: "2001-03-12")).ranked.size
  end

  # --- Confidence ---

  test "is confident when one edition has the barcode" do
    other = edition(title: "Something Else", barcode: "9780441172719")
    assert_predicate match(other, edition), :confident?
  end

  test "is confident when the only rivals were duplicates" do
    assert_predicate match(edition(title: "Example Record"), edition(title: "EXAMPLE RECORD")), :confident?
  end

  test "is not confident when two editions share the barcode" do
    assert_not_predicate match(edition(format: "CD"), edition(format: "Vinyl")), :confident?
  end

  test "is not confident when the only candidate has another barcode, or none" do
    assert_not_predicate match(edition(barcode: "9780441172719")), :confident?
    assert_not_predicate match(edition(barcode: nil)), :confident?
  end

  private

  def match(*candidates)
    EditionMatcher.new(Barcode.parse(UPC), candidates)
  end

  def edition(**overrides)
    @next_id = @next_id.to_i + 1
    Catalog::Candidate.new(
      source: "Test", source_id: @next_id.to_s, media_type: "music", title: "Example Record",
      creator: "Example Artist", format: "CD", publisher: "Example Label", released: "2001",
      barcode: UPC, **overrides
    )
  end
end
