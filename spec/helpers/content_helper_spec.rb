require "rails_helper"

describe "ContentHelper", type: :helper do
  describe "#m" do
    subject(:html) { helper.m(input) }

    context "with plain text" do
      let(:input) { "text" }

      it "returns text within p tags" do
        expect(html).to eq '<p class="govuk-body-m">text</p>'
      end
    end

    context "with markdown" do
      let(:input) { "## text" }

      it "translates markdown" do
        expect(html).to eq '<h2 id="text" class="govuk-heading-m">text</h2>'
      end
    end

    context "with custom markup" do
      describe "button" do
        let(:input) { "{button}[text](/link){/button}" }

        it "creates a button link" do
          expect(html).to eq <<~HTML.strip
            <p class="govuk-body-m"><a href="/link" class="govuk-link govuk-button">
            text
            </a></p>
          HTML
        end
      end

      describe "external" do
        let(:input) { "{external}[text](https://forms.external.com/foo.aspx?id=xxx){/external}" }

        it "creates an external link" do
          expect(html).to eq <<~HTML.strip
            <p class="govuk-body-m"><a href="https://forms.external.com/foo.aspx?id=xxx" class="govuk-link" target="_blank" rel="noopener noreferrer">
            text (opens in a new tab)
            </a></p>
          HTML
        end
      end

      describe "Big quote prompt" do
        let(:input) do
          <<~MARKUP
            {quote}
            Life is trying things to see if they work.

            Ray Bradbury
            {/quote}
          MARKUP
        end

        it "builds semantic markup" do
          expect(html).to eq '<div class="blockquote-container"><blockquote class="quote"><p class="govuk-body-m">Life is trying things to see if they work.</p><cite>Ray Bradbury</cite></blockquote></div>'
        end
      end

      describe "blockquote" do
        let(:input) do
          <<~MARKUP
            {blockquote}
            Life is trying things to see if they work.

            Ray Bradbury
            {/blockquote}
          MARKUP
        end

        it "builds the correct markup" do
          expect(html).to eq '<div class="govuk-inset-text-wrapper"><div class="govuk-inset-text" role="note"><p class="govuk-body-m">Life is trying things to see if they work.</p></div><p>Ray Bradbury</p></div>'
        end

        context "with a standard markdown blockquote" do
          let(:input) do
            <<~MARKUP
              > Life is trying things to see if they work.
            MARKUP
          end

          it "builds the correct markup" do
            expect(html.squish).to eq '<div class="govuk-inset-text-wrapper"><div class="govuk-inset-text" role="note"><p class="govuk-body-m">Life is trying things to see if they work.</p> </div></div>'
          end
        end
      end

      describe "Row templates" do
        let(:input) do
          <<~MARKUP
            {two_thirds}
            Description of an image

            ![image title](/path/to/image)
            {/two_thirds}
          MARKUP
        end

        it "builds semantic markup" do
          expect(html).to eq '<div class="govuk-grid-row"><div class="govuk-grid-column-two-thirds"><p class="govuk-body-m">Description of an image</p></div><div class="govuk-grid-column-one-third"><p class="govuk-body-m"><img src="/path/to/image" alt="image title"></p></div></div>'
        end
      end
    end

    describe "Video markup" do
      let(:input) do
        <<~MARKUP
          {video}
          video
          This is a video title
          {/video}
        MARKUP
      end

      it "renders the embedded video" do
        expect(html).to have_css("iframe")
      end

      it "renders an iframe with a title" do
        expect(html).to include 'title="This is a video title"'
      end
    end

    describe "Video markup with vimeo video provider specified" do
      let(:input) do
        <<~MARKUP
          {video}
          video
          This is a vimeo video title
          vimeo
          {/video}
        MARKUP
      end

      it "renders the embedded video" do
        expect(html).to have_css("iframe")
      end

      it "renders an iframe with a title" do
        expect(html).to include 'title="This is a vimeo video title"'
      end

      it "limits embed quality to 1080p" do
        expect(html).to include "max_quality=1080p"
      end
    end

    describe "Video markup with youtube video provider specified" do
      let(:input) do
        <<~MARKUP
          {video}
          video
          This is a youtube video title
          youtube
          {/video}
        MARKUP
      end

      it "renders the embedded video" do
        expect(html).to have_css("iframe")
      end

      it "renders an iframe with a title" do
        expect(html).to include 'title="This is a youtube video title"'
      end

      it "does not add the vimeo quality cap parameter" do
        expect(html).not_to include "max_quality=1080p"
      end
    end

    describe "Downloads" do
      let(:input) do
        <<~MARKUP
          {download}
          title
          size
          pdf_url_text
          thumb_url_text
          2 Pages
          {/download}
        MARKUP
      end

      it "has pages" do
        expect(html).to include "2 Pages"
      end
    end

    describe "Image card" do
      let(:input) do
        <<~MARKUP
          {image_card}
          This is the image card title
          This is image text
          //This is the image
          {/image_card}
        MARKUP
      end

      it "renders a title" do
        expect(html).to include "This is the image card title"
      end
    end

    describe "Transcript markup" do
      let(:input) do
        <<~MARKUP
          {transcript}
          This is transcript text
          {/transcript}
        MARKUP
      end

      it "builds semantic markup" do
        expect(html).to include '<span class="govuk-details__summary-text">Transcript</span>'
      end
    end
  end

  describe "Not found error" do
    subject(:not_found_resource) { helper.not_found }

    context "with plain text" do
      it "returns text for not found" do
        expect(not_found_resource.title).to eq "Page not found"
      end
    end
  end

  describe "Internal server error" do
    subject(:internal_server_resource) { helper.internal_server_error }

    context "with plain text" do
      it "returns text for internal server error" do
        expect(internal_server_resource.title).to eq "Internal Server Error"
      end
    end
  end

  describe "Unprocessable entity error" do
    subject(:unprocessable_entity_resource) { helper.unprocessable_entity }

    context "with plain text" do
      it "returns text for unprocessible entity error" do
        expect(unprocessable_entity_resource.title).to eq "The change you wanted was rejected"
      end
    end
  end

  describe "Service unavailable error" do
    subject(:service_unavailable_resource) { helper.service_unavailable }

    context "with plain text" do
      it "returns text for service unavailable" do
        expect(service_unavailable_resource.title).to eq "Sorry, the site is unavailable"
      end
    end
  end

  describe "#placeholder_resource" do
    subject(:placeholder_resource) { helper.placeholder_resource("example") }

    context "with name passed in" do
      it "returns content using name" do
        expect(placeholder_resource.title).to eq "Title for example"
      end
    end
  end

  describe "#card_thumbnail" do
    let(:page) { Page.by_slug(slug) }

    context "with image" do
      let(:slug) { "reducing-paperwork" }

      it do
        expect(helper.card_thumbnail(page)).to include "images.ctfassets"
      end
    end

    context "with placeholder" do
      let(:slug) { "interactions" }

      it do
        expect(helper.card_thumbnail(page)).to start_with "<img class="
      end
    end
  end

  describe "#placeholder_thumbnail" do
    it do
      expect(helper.placeholder_thumbnail).to be_a OpenStruct
      expect(helper.placeholder_thumbnail.url).to eql "https://placehold.co/380x254/347ca9/FFFFFF/png"
    end
  end
end
