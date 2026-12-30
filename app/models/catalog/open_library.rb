module Catalog
  # Books, by ISBN. Open Library often holds several records for one ISBN, and its
  # two endpoints can return different ones, so this asks both.
  class OpenLibrary
    NAME = "Open Library"
    # "key" looks unused, but without it the search returns no editions at all.
    SEARCH_FIELDS = %w[
      key author_name editions editions.key editions.title editions.publisher
      editions.publish_date editions.format editions.isbn editions.cover_i
    ].join(",")

    def initialize(http: Catalog.http)
      @http = http
    end

    def search(barcode)
      by_isbn, by_search = fetch_all(
        "https://openlibrary.org/api/books?#{{ bibkeys: "ISBN:#{barcode}", format: "json", jscmd: "data" }.to_query}",
        "https://openlibrary.org/search.json?#{{ isbn: barcode.to_s, fields: SEARCH_FIELDS, limit: 5 }.to_query}"
      )

      (from_books(by_isbn, barcode) + from_search(by_search, barcode)).uniq(&:source_id)
    end

    private

    # One endpoint failing is fine. Both failing means the site is down.
    def fetch_all(*urls)
      results = urls.map { |url| Thread.new { fetch(url) } }.map(&:value)
      raise results.first if results.all?(Unavailable)

      results.map { |result| result.is_a?(Unavailable) ? {} : result }
    end

    def fetch(url)
      @http.get_json(url)
    rescue Unavailable => error
      Rails.logger.warn("Open Library request failed: #{error.message}")
      error
    end

    def from_books(response, barcode)
      response.values.map do |book|
        candidate(
          key: book["key"],
          title: [ book["title"], book["subtitle"] ].compact_blank.join(": "),
          creator: names(book["authors"]),
          publisher: names(book["publishers"]),
          released: book["publish_date"],
          barcode: matching_isbn(book["identifiers"].to_h.values_at("isbn_13", "isbn_10").flatten, barcode),
          cover_url: book.dig("cover", "medium")
        )
      end
    end

    def from_search(response, barcode)
      response.fetch("docs", []).flat_map do |work|
        work.dig("editions", "docs").to_a.map do |edition|
          candidate(
            key: edition["key"],
            title: edition["title"],
            creator: work["author_name"].to_a.join(", ").presence,
            format: edition["format"].to_a.first,
            publisher: edition["publisher"].to_a.first,
            released: edition["publish_date"].to_a.first,
            barcode: matching_isbn(edition["isbn"], barcode),
            cover_url: edition["cover_i"] && "https://covers.openlibrary.org/b/id/#{edition["cover_i"]}-M.jpg"
          )
        end
      end
    end

    def candidate(key:, **attributes)
      Candidate.new(source: NAME, source_id: key.delete_prefix("/books/"), media_type: "book", **attributes)
    end

    def names(entries)
      entries.to_a.pluck("name").join(", ").presence
    end

    # Records can list several ISBNs. Prefer the one that was asked for.
    def matching_isbn(isbns, barcode)
      codes = isbns.to_a.filter_map { |isbn| Barcode.parse(isbn) }
      (codes.find { |code| code == barcode } || codes.first)&.ean
    end
  end
end
