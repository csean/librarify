require "test_helper"

# The fixture is made up, following MusicBrainz's documented response format.
class Catalog::MusicBrainzTest < ActiveSupport::TestCase
  test "reads a release" do
    http = FakeCatalogHttp.new("/ws/2/release" => json_fixture("music_brainz/releases.json"))
    candidate = Catalog::MusicBrainz.new(http: http).search(Barcode.parse("724384960650")).sole

    assert_equal "Example Record", candidate.title
    assert_equal "First Artist & Second Artist", candidate.creator
    assert_equal "2×CD + DVD", candidate.format
    assert_equal "Example Label", candidate.publisher
    assert_equal "2001", candidate.year
    assert_equal "music", candidate.media_type
  end

  test "searches with and without the leading zero" do
    http = FakeCatalogHttp.new("/ws/2/release" => { "releases" => [] })
    Catalog::MusicBrainz.new(http: http).search(Barcode.parse("724384960650"))

    query = Rack::Utils.parse_query(URI(http.urls.pop).query)["query"]
    assert_equal "barcode:(0724384960650 OR 724384960650)", query
  end

  test "copes with a release that has almost no details" do
    http = FakeCatalogHttp.new("/ws/2/release" => { "releases" => [ { "id" => "1", "title" => "Untitled" } ] })
    candidate = Catalog::MusicBrainz.new(http: http).search(Barcode.parse("724384960650")).sole

    assert_equal "", candidate.details
    assert_nil candidate.creator
  end
end
