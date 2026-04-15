module PostsHelper
  def markdown(text)
    return "" if text.blank?

    cleaned = clean_for_markdown(text)

    renderer = Redcarpet::Render::HTML.new(link_attributes: { target: "_blank", rel: "noopener" })
    md = Redcarpet::Markdown.new(renderer,
      autolink: true,
      fenced_code_blocks: true,
      no_intra_emphasis: true,
      strikethrough: true,
      tables: true,
      highlight: true
    )
    md.render(cleaned).html_safe
  end

  private

  def clean_for_markdown(text)
    in_code_block = false
    result = []

    text.lines.each do |line|
      line = line.delete("\r")

      if line.strip.start_with?("```")
        in_code_block = !in_code_block
        result << "\n" unless result.last == "\n"
        result << line.lstrip
        result << "\n"
      elsif in_code_block
        result << line
      else
        line = line.lstrip
        line = line.sub(/\A(\#{1,6})([^\#\s])/, '\1 \2')

        is_header = line.match?(/\A\#{1,6}\s/)
        is_hr = line.match?(/\A-{3,}\s*\z/)
        is_list_item = line.match?(/\A[-*+]\s/) || line.match?(/\A\d+\.\s/)
        is_blank = line.strip.empty?
        is_block = is_header || is_hr

        # Find the last non-blank line
        prev_content = result.reverse.find { |l| !l.strip.empty? }
        prev_is_list = prev_content&.match?(/\A[-*+]\s|\A\d+\.\s/)

        # Skip blank lines between consecutive list items
        if is_blank && prev_is_list
          next
        end

        # Add blank line before headers, hrs, and first list item
        if (is_block || (is_list_item && !prev_is_list)) && result.last != "\n"
          result << "\n"
        end

        result << line

        # Add blank line after headers and horizontal rules
        if is_block
          result << "\n"
        end
      end
    end

    result.join
  end
end
