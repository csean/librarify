ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require_relative "support/fake_catalog_http"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    teardown { Catalog.http = nil }

    def json_fixture(name)
      ::JSON.parse(file_fixture(name).read)
    end

    # No test talks to the real catalogs.
    def stub_catalog(responses)
      Catalog.http = FakeCatalogHttp.new(responses)
    end
  end
end
