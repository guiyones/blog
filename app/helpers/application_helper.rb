module ApplicationHelper
  def popular_tags
    Post.published
      .pluck(:tags)
      .compact
      .flat_map { |t| t.split(",").map(&:strip) }
      .reject(&:blank?)
      .tally
      .sort_by { |_, count| -count }
  end
end
