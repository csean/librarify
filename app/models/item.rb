class Item < ApplicationRecord
  include EditionDetails

  MEDIA_TYPES = %w[ book music ].freeze

  normalizes :title, :creator, with: ->(value) { value.squish }
  normalizes :barcode, with: ->(value) { Barcode.parse(value)&.ean || value.strip.presence }

  validates :title, presence: true
  validates :media_type, inclusion: { in: MEDIA_TYPES }
  validates :cover_url, format: { with: %r{\Ahttps://\S+\z}, message: "must start with https://" }, allow_blank: true
  validate :barcode_is_complete, if: -> { barcode.present? }

  scope :newest_first, -> { order(created_at: :desc, id: :desc) }

  private

  def barcode_is_complete
    errors.add(:barcode, "isn't complete. Check the digits.") unless Barcode.parse(barcode)
  end
end
