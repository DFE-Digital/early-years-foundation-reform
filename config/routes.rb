Rails.application.routes.draw do
  get "health", to: "application#check"

  get "400", to: "errors#bad_request", via: :all
  get "404", to: "errors#not_found", via: :all
  get "422", to: "errors#unprocessable_entity", via: :all
  get "500", to: "errors#internal_server_error", via: :all
  get "503", to: "errors#service_unavailable", via: :all

  # explicit redirect for old link
  get "get-help-to-improve-your-practice/send-meeting-the-needs-of-all-children", to: redirect("/get-help-to-improve-your-practice/meeting-the-needs-of-all-children")

  # 301 redirects
  redirects = YAML.load_file(Rails.root.join("config/redirects/301_redirects.yml"))["redirects"]
  redirects.each do |redirect|
    get redirect["old"], to: redirect(redirect["new"], status: 301)
  end

  get "/.well-known/security.txt",
      to: redirect("https://vdp.security.education.gov.uk/.well-known/security.txt", status: 301)

  constraints proc { Rails.application.preview? || Rails.env.test? } do
    resources :resources, id: /[^\/]+/, only: %i[show]
  end

  resources :settings, only: %i[create]

  get ":section", to: "pages#index",
                  constraints: { section: %r{[^/.]+} }
  get ":section/:slug", to: "pages#show",
                        constraints: { section: %r{[^/.]+}, slug: %r{[^/.]+} }
  get ":section/:overview/:slug", to: "pages#show",
                                  constraints: { section: %r{[^/.]+}, overview: %r{[^/.]+}, slug: %r{[^/.]+} }

  post "change", to: "hook#change"
  post "release", to: "hook#release"

  root to: "home#index"
end
