require "net/http"

module Catalog
  # Fetches JSON, turning every kind of network trouble into Catalog::Unavailable.
  class Http
    # MusicBrainz asks apps to identify themselves with a name and a contact.
    USER_AGENT = ENV.fetch("CATALOG_USER_AGENT", "BarcodeLookupDev/0.1")

    def get_json(url)
      uri = URI(url)
      response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: 5, read_timeout: 10) do |http|
        http.get(uri.request_uri, "User-Agent" => USER_AGENT, "Accept" => "application/json")
      end
      raise Unavailable, "#{uri.host} answered #{response.code}" unless response.is_a?(Net::HTTPSuccess)

      JSON.parse(response.body)
    rescue SocketError, SystemCallError, IOError, Timeout::Error, OpenSSL::SSL::SSLError,
           Net::ProtocolError, Net::HTTPBadResponse, JSON::ParserError => error
      raise Unavailable, "#{uri.host}: #{error.message}"
    end
  end
end
