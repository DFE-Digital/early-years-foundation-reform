module EarlyYearsFoundationReform
  class Markdown
    module Templates
    private

      # @return [Slim::Template]
      def download_template
        @download_template ||= Slim::Template.new("app/views/markup/_downloadable_media.html.slim")
      end

      # @return [Slim::Template]
      def image_card_template
        @image_card_template ||= Slim::Template.new("app/views/markup/_image_card.html.slim")
      end

      # @return [Slim::Template]
      def two_thirds_template
        @two_thirds_template ||= Slim::Template.new("app/views/markup/_two_thirds.html.slim")
      end

      # @return [Slim::Template]
      def quote_template
        @quote_template ||= Slim::Template.new("app/views/markup/_quote.html.slim")
      end

      # @return [Slim::Template]
      def blockquote_template
        @blockquote_template ||= Slim::Template.new("app/views/markup/_blockquote.html.slim")
      end

      # @return [Slim::Template]
      def transcript_template
        @transcript_template ||= Slim::Template.new("app/views/markup/_transcript.html.slim")
      end

      # @return [Slim::Template]
      def video_template
        @video_template ||= Slim::Template.new("app/views/markup/_video.html.slim")
      end
    end
  end
end
