module Catalog
  # CDs, vinyl and other music releases, by UPC or EAN.
  class MusicBrainz
    NAME = "MusicBrainz"

    def initialize(http: Catalog.http)
      @http = http
    end

    def search(barcode)
      query = { query: "barcode:(#{barcode.variants.join(" OR ")})", fmt: "json", limit: 10 }.to_query
      response = @http.get_json("https://musicbrainz.org/ws/2/release?#{query}")
      response.fetch("releases", []).map { |release| candidate(release) }
    end

    private

    def candidate(release)
      Candidate.new(
        source: NAME,
        source_id: release["id"],
        media_type: "music",
        title: release["title"],
        creator: credit(release["artist-credit"]),
        format: release["media"].to_a.pluck("format").compact.tally.map { |name, count| count > 1 ? "#{count}×#{name}" : name }.join(" + ").presence,
        publisher: release["label-info"].to_a.filter_map { |info| info.dig("label", "name") }.uniq.join(", ").presence,
        released: release["date"].presence,
        country: release["country"],
        barcode: release["barcode"].presence,
        cover_url: "https://coverartarchive.org/release/#{release["id"]}/front-250"
      )
    end

    # Joint credits carry their own separators, such as " & " or " feat. ".
    def credit(artists)
      artists.to_a.map { |artist| "#{artist["name"]}#{artist["joinphrase"]}" }.join.presence
    end
  end
end
