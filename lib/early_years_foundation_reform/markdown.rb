require_relative "markdown/preprocessor"
require_relative "markdown/renderer"
require_relative "markdown/templates"

module EarlyYearsFoundationReform
  class Markdown
    def self.render(markdown, **options)
      renderer = Renderer.new(options, { with_toc_data: true, link_attributes: { class: "govuk-link" } })
      Redcarpet::Markdown.new(renderer, tables: true, no_intra_emphasis: true).render(markdown).strip
    end
  end
end
