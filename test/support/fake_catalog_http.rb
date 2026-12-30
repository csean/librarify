# Stands in for Catalog::Http. Maps part of a URL to the response it should give.
# An exception class as the response is raised instead.
class FakeCatalogHttp
  attr_reader :urls

  def initialize(responses)
    @responses = responses
    @urls = Queue.new
  end

  def get_json(url)
    @urls << url
    _, response = @responses.find { |part, _| url.include?(part) }
    raise "Unexpected request: #{url}" if response.nil?
    raise response if response.is_a?(Class)

    response
  end
end
