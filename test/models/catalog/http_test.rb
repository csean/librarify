require "test_helper"

class Catalog::HttpTest < ActiveSupport::TestCase
  test "reports a failed connection as unavailable" do
    assert_raises(Catalog::Unavailable) { Catalog::Http.new.get_json("http://127.0.0.1:1/") }
  end
end
