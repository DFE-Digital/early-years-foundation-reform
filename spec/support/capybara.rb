require "capybara/rspec"

Capybara.default_max_wait_time = 15
Capybara.save_path = "tmp/capybara"

Capybara.javascript_driver = :playwright

RSpec.configure do |config|
  config.before :each, type: :system do |example|
    driven_by(example.metadata[:js] ? :playwright : :rack_test)
  end
end
