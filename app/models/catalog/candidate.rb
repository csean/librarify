module Catalog
  # One edition that a catalog thinks could match the barcode.
  Candidate = Data.define(
    :source, :source_id, :media_type, :title, :creator, :format,
    :publisher, :released, :country, :barcode, :cover_url
  ) do
    include EditionDetails

    def initialize(source:, source_id:, media_type:, title:, creator: nil, format: nil,
                   publisher: nil, released: nil, country: nil, barcode: nil, cover_url: nil)
      super
    end
  end
end
