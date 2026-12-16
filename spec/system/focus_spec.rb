require "rails_helper"

RSpec.describe "keyboard focus for Contents on this page links", :js do
  let(:page_path) { "/health-and-wellbeing/food-safety" }

  let(:content_list) do
    file_fixture("focus/content_list.md").read
  end

  let(:body) do
    file_fixture("focus/body.md").read
  end

  let(:contentful_page) do
    FactoryBot.build(:page, content_list: content_list, body: body, path: page_path)
  end

  before do
    allow(Page).to receive(:by_slug).and_return(contentful_page)
    visit page_path
  end

  it "keeps keyboard focus and scroll position when following in-page links" do
    # Tab through the page until we reach the second link in the Contents on this page list
    tab_to_link "Section 2"
    page.send_keys(:enter)

    # Verify that the page has navigated to the correct section and that the focused link is correct
    expect_page_to_have_navigated_to_section "section-2"

    # Tab to the next link in the Contents on this page list and verify that the focused link is correct
    page.send_keys(:tab)
    expect_focused_link_to_have_text("a link")

    # Tab to the third link in the Contents on this page list
    tab_to_link "Section 3"
    page.send_keys(:enter)

    # Verify that the page has navigated to the correct section and that the focused link is correct
    expect_page_to_have_navigated_to_section "section-3"

    # Tab to the next link in the Contents on this page list and verify that the focused link is correct
    page.send_keys(:tab)
    expect_focused_link_to_have_text("another link")

    # Scroll to the bottom of the page
    page.execute_script("window.scrollTo(0, document.body.scrollHeight)")

    # Tab to the "Skip to main content" link and verify that the focused link is correct
    tab_to_link "Skip to main content"
    expect_focused_link_to_have_text "Skip to main content"

    # Select the "Skip to main content" link and verify that the page has navigated to the main content section
    page.send_keys(:enter)
    expect_page_to_have_navigated_to_section "main-content"

    # Tab to the next link in the Contents on this page list and verify that the focused link is correct
    page.send_keys(:tab)
    expect_focused_link_to_have_text("Section 1")
  end

  def tab_to_link(text)
    selected_link_text = ""

    while selected_link_text != text
      page.send_keys(:tab)
      selected_link_text = page.evaluate_script("document.activeElement.textContent")
    end
  end

  def expect_page_to_have_navigated_to_section(section_id)
    expect(page.current_url).to end_with("##{section_id}")
    expect(page.evaluate_script("document.activeElement.id")).to eq(section_id)
  end

  def expect_focused_link_to_have_text(text)
    focussed_link = page.find("*:focus")
    expect(focussed_link).to have_text(text)
  end
end
