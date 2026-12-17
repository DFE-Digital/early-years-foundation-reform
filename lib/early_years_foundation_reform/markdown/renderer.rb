module EarlyYearsFoundationReform
  class Markdown
    class Renderer < GovukMarkdown::Renderer
      include Redcarpet::Render::SmartyPants
      include EarlyYearsFoundationReform::Markdown::Templates

      # @param document [String]
      # @return [String]
      def preprocess(document)
        Preprocessor.new(document).apply_all.output
      end

      # @param quote [String]
      # @return [String]
      def block_quote(quote)
        blockquote_template.render(nil, quote: quote, citation: nil)
      end
    end
  end
end
