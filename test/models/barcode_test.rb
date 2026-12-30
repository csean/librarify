require "test_helper"

class BarcodeTest < ActiveSupport::TestCase
  test "ignores spaces and hyphens" do
    assert_equal "9780141439518", Barcode.parse(" 978-0-14-143951-8 ").ean
  end

  test "an ISBN-10 equals its ISBN-13" do
    assert_equal Barcode.parse("9780141439518"), Barcode.parse("0141439513")
  end

  test "accepts an ISBN-10 ending in X" do
    assert_equal "9780804429573", Barcode.parse("080442957x").ean
  end

  test "a UPC equals the EAN with a leading zero" do
    assert_equal Barcode.parse("0724384960650"), Barcode.parse("724384960650")
  end

  test "rejects a wrong digit in any format" do
    [ "9780141439519", "0141439514", "724384960651" ].each { |code| assert_nil Barcode.parse(code), code }
  end

  test "rejects incomplete or missing input" do
    [ nil, "", "abc", "978014143951", "97801414395180" ].each { |code| assert_nil Barcode.parse(code), code.inspect }
  end

  test "tells books from everything else" do
    assert_predicate Barcode.parse("9780141439518"), :book?
    assert_not_predicate Barcode.parse("724384960650"), :book?
    assert_not_predicate Barcode.parse("9790001000017"), :book?
  end
end
