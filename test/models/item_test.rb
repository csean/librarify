require "test_helper"

class ItemTest < ActiveSupport::TestCase
  test "stores barcodes in one form however they were typed" do
    item = Item.create!(title: "Pride and Prejudice", media_type: "book", barcode: "0-14-143951-3")
    assert_equal "9780141439518", item.barcode
  end

  test "allows a blank barcode but not a wrong one" do
    assert_predicate Item.new(title: "Zine", media_type: "book", barcode: ""), :valid?

    item = Item.new(title: "Zine", media_type: "book", barcode: "123")
    assert_not item.valid?
    assert_includes item.errors, :barcode
  end

  test "requires a title and a known type" do
    item = Item.new(title: " ", media_type: "toaster")
    assert_not item.valid?
    assert_equal %i[ media_type title ], item.errors.attribute_names.sort
  end

  test "only accepts secure cover links" do
    assert_not Item.new(title: "Zine", media_type: "book", cover_url: "javascript:alert(1)").valid?
    assert_not Item.new(title: "Zine", media_type: "book", cover_url: "javascript:1\nhttps://x").valid?
  end

  test "finds the year in the ways catalogs write dates" do
    { "2003" => "2003", "2001-03-12" => "2001", "June 1, 2005" => "2005", nil => nil }.each do |released, year|
      actual = Item.new(released: released).year
      year ? assert_equal(year, actual) : assert_nil(actual)
    end
  end
end
