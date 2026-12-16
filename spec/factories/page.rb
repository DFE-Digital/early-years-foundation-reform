StubPage = Data.define(
  :content_list,
  :body,
  :path,
  :title,
  :hero_title,
  :hero_description,
  :introduction,
  :breadcrumbs,
  :to_partial_path,
  :released_at,
  :updated_at,
  :main_content_link,
  :pages,
  :tier1?,
  :tier2?,
  :tier3?,
)

FactoryBot.define do
  factory :page, class: StubPage do
    content_list { content_list }
    body { body }
    path { page_path }
    title { "Food Safety" }
    hero_title { "Food Safety" }
    hero_description { nil }
    introduction { nil }
    breadcrumbs { {} }
    to_partial_path { "default" }
    released_at { Time.zone.now - 1.week }
    updated_at { Time.zone.now - 1.day }
    main_content_link { "#main-content" }
    pages { [] }
    tier1? { true }
    tier2? { false }
    tier3? { false }

    initialize_with do
      new(
        content_list,
        body,
        path,
        title,
        hero_title,
        hero_description,
        introduction,
        breadcrumbs,
        to_partial_path,
        released_at,
        updated_at,
        main_content_link,
        pages,
        tier1?,
        tier2?,
        tier3?,
      )
    end
  end
end
