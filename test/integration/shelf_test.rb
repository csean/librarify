require "test_helper"

class ShelfTest < ActionDispatch::IntegrationTest
  ISBN = "9780141439518"

  test "looks up a book and saves the chosen edition" do
    stub_catalog("/api/books" => json_fixture("open_library/books.json"),
                 "/search.json" => json_fixture("open_library/search.json"))

    get lookup_path(barcode: "0-14-143951-3")
    assert_response :success
    assert_select "h2", text: "Pride and Prejudice"

    # Submit exactly what the page would send for the paperback.
    form = css_select("form[action='#{items_path}']").find { |node| node.to_html.include?("OL3700132M") }
    fields = form.css("input[name^=item]").to_h { |input| [ input["name"], input["value"] ] }

    assert_difference("Item.count", 1) { post items_path, params: Rack::Utils.parse_nested_query(fields.to_query) }
    assert_redirected_to root_path

    item = Item.newest_first.first
    assert_equal [ "Pride and Prejudice", "Jane Austen", ISBN, "Paperback", "OL3700132M" ],
                 [ item.title, item.creator, item.barcode, item.format, item.source_id ]
  end

  test "says when you already own it" do
    stub_catalog("/api/books" => {}, "/search.json" => {})
    get lookup_path(barcode: items(:dune).barcode)
    assert_select "[role=status]", text: /You already own this/
  end

  test "offers manual entry when nothing matches" do
    stub_catalog("/api/books" => {}, "/search.json" => {})
    get lookup_path(barcode: ISBN)
    assert_response :success
    assert_select "a[href='#{new_item_path(barcode: ISBN, media_type: "book")}']"
  end

  test "offers manual entry when the catalog is down" do
    stub_catalog("musicbrainz.org" => Catalog::Unavailable)
    get lookup_path(barcode: "724384960650")
    assert_response :service_unavailable
    assert_select "h1", /MusicBrainz/
    assert_select "a[href*='media_type=music']"
  end

  test "explains an incomplete barcode and keeps what was typed" do
    get lookup_path(barcode: "97801")
    assert_response :unprocessable_content
    assert_select "[role=alert]", /isn’t a complete barcode/
    assert_select "input[name=barcode][value='97801']"
  end

  test "adds an item by hand" do
    get new_item_path
    assert_response :success

    post items_path, params: { item: { title: "Zine", media_type: "book", barcode: "" } }
    follow_redirect!
    assert_select "h2", text: "Zine"
  end

  test "shows what to fix when a manual entry is incomplete" do
    assert_no_difference("Item.count") { post items_path, params: { item: { title: "", media_type: "book" } } }
    assert_response :unprocessable_content
    assert_select "[role=alert] li", /Title/
  end

  test "removes an item" do
    assert_difference("Item.count", -1) { delete item_path(items(:dune)) }
    assert_redirected_to root_path
  end

  test "shows an empty shelf" do
    Item.delete_all
    get root_path
    assert_select "p", /Nothing here yet/
  end
end
