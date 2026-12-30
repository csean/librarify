require "test_helper"

# The fixtures are real responses for ISBN 9780141439518.
class Catalog::OpenLibraryTest < ActiveSupport::TestCase
  setup { @barcode = Barcode.parse("9780141439518") }

  test "combines the records from both endpoints" do
    candidates = search("/api/books" => books, "/search.json" => editions)

    assert_equal %w[ OL37076991M OL3700132M ], candidates.map(&:source_id)
    assert_equal [ "Jane Austen" ], candidates.map(&:creator).uniq
    assert_equal [ @barcode.ean ], candidates.map(&:barcode).uniq
    assert_equal [ nil, "Paperback" ], candidates.map(&:format)
    assert_equal "https://covers.openlibrary.org/b/id/15261362-M.jpg", candidates.last.cover_url
  end

  test "still answers when one endpoint fails" do
    candidates = search("/api/books" => Catalog::Unavailable, "/search.json" => editions)
    assert_equal %w[ OL3700132M ], candidates.map(&:source_id)
  end

  test "is unavailable when both endpoints fail" do
    assert_raises(Catalog::Unavailable) do
      search("/api/books" => Catalog::Unavailable, "/search.json" => Catalog::Unavailable)
    end
  end

  test "returns nothing for an unknown ISBN" do
    assert_empty search("/api/books" => {}, "/search.json" => { "docs" => [] })
  end

  test "asks for the work key, without which Open Library omits editions" do
    http = FakeCatalogHttp.new("/api/books" => {}, "/search.json" => {})
    Catalog::OpenLibrary.new(http: http).search(@barcode)

    url = 2.times.map { http.urls.pop }.find { |requested| requested.include?("/search.json") }
    assert_includes Rack::Utils.parse_query(URI(url).query)["fields"].split(","), "key"
  end

  private

  def search(responses)
    Catalog::OpenLibrary.new(http: FakeCatalogHttp.new(responses)).search(@barcode)
  end

  def books = json_fixture("open_library/books.json")
  def editions = json_fixture("open_library/search.json")
end
