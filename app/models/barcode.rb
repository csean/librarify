# The number printed on a book or record, stored as 13 digits so that the
# different ways of writing the same code (ISBN-10, ISBN-13, UPC, EAN) are equal.
Barcode = Data.define(:ean) do
  class << self
    # Returns nil when the input isn't a complete, valid code.
    def parse(input)
      code = input.to_s.upcase.gsub(/[^0-9X]/, "")

      case code
      when /\A\d{9}[\dX]\z/ then from_isbn10(code)
      when /\A\d{12}\z/     then from_ean("0#{code}")
      when /\A\d{13}\z/     then from_ean(code)
      end
    end

    private

    def from_isbn10(code)
      digits = code.chars.map { |char| char == "X" ? 10 : char.to_i }
      sum = digits.each_with_index.sum { |digit, index| digit * (10 - index) }
      return unless (sum % 11).zero?

      body = "978#{code[0, 9]}"
      new(ean: "#{body}#{check_digit(body)}")
    end

    def from_ean(code)
      new(ean: code) if check_digit(code[0, 12]) == code[-1].to_i
    end

    def check_digit(body)
      sum = body.chars.each_with_index.sum { |char, index| char.to_i * (index.even? ? 1 : 3) }
      (10 - sum % 10) % 10
    end
  end

  # 978 and 979 are reserved for books, except 979-0, which is sheet music.
  def book?
    ean.start_with?("978", "979") && !ean.start_with?("9790")
  end

  # Catalogs store the same code with or without its leading zero.
  def variants
    [ ean, ean.delete_prefix("0") ].uniq
  end

  def to_s = ean
end
