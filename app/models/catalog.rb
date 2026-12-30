# Looks up a barcode in the public database that covers that kind of item.
module Catalog
  class Unavailable < StandardError; end

  class << self
    attr_writer :http

    def http
      @http ||= Http.new
    end

    def source_for(barcode)
      barcode.book? ? OpenLibrary : MusicBrainz
    end

    # Returns every candidate the source offers, in the source's own order.
    # Choosing between them is EditionMatcher's job.
    def search(barcode)
      source = source_for(barcode)
      key = [ "catalog", source::NAME, barcode.ean ]

      Rails.cache.read(key) || source.new(http: http).search(barcode).tap do |candidates|
        Rails.cache.write(key, candidates, expires_in: 1.day) if candidates.any?
      end
    end
  end
end
