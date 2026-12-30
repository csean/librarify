module ItemsHelper
  # "12 items: 8 books, 4 music"
  def shelf_summary(items)
    counts = items.map(&:media_type).tally
    parts = []
    parts << pluralize(counts["book"], "book") if counts["book"]
    parts << "#{counts["music"]} music" if counts["music"]
    "#{pluralize(items.size, "item")}: #{parts.join(", ")}"
  end
end
