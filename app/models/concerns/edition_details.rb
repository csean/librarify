# Shared by saved items and catalog results, which describe an edition the same way.
module EditionDetails
  # Catalogs write dates as "2003", "2001-03-12" or "June 1, 2005".
  def year
    released.to_s[/\d{4}/]
  end

  def details
    [ format, publisher, year, country ].compact_blank.join(" · ")
  end
end
