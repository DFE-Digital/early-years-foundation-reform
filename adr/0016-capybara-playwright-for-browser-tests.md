# 0016. Use Capybara Playwright for Browser Tests

* Status: accepted
* Date: 2026-12-11

## Context and Problem Statement

Rails system specs need to test both server-rendered behaviour and browser behaviour that depends on JavaScript, keyboard interaction or the real browser DOM. The test suite must remain fast and reliable without maintaining two unrelated browser-testing models. Traditionally, we have used `webdrivers` and Selenium for JavaScript system specs, but `webdrivers` gem does not support the latest version of Chrome

## Decision Drivers

* Keep Capybara's existing DSL and RSpec integration.
* Use Playwright for JavaScript and browser-interaction coverage.
* Avoid starting a browser for specs that do not need it.
* Align the test environment with the Playwright dependency already used by the application toolchain.
* Keep failure artefacts and wait behaviour available when browser tests fail.
* Support accessibility checks alongside normal system-spec interactions.

## Considered Options

1. **Continue using RackTest for all system specs.** This is fast and requires no browser process, but it does not execute JavaScript or reproduce browser DOM and keyboard behaviour.
2. **Use Selenium as the JavaScript driver.** This is a mature Capybara integration, but adds a separate browser automation stack and more driver-specific configuration.
4. **Use `capybara-playwright-driver` as the Capybara JavaScript driver.** This preserves the existing Capybara DSL and RSpec system-spec structure while using Playwright as the browser automation engine.

## Decision Outcome

Chosen option: **4. Use `capybara-playwright-driver` as the Capybara JavaScript driver.**

The project will use a mixed system-spec driver strategy:

* System specs without JavaScript requirements use RackTest.
* System specs tagged `:js` use the Playwright driver.

Example:

```ruby
RSpec.describe "browser behaviour", :js do
  it "supports keyboard interaction" do
    visit "/"
    page.send_keys(:tab)
  end
end
```

New JavaScript and browser-behaviour specs should use this pattern rather than introducing another system-testing framework.

### Consequences

**Positive**

* Existing Rails and Capybara conventions remain familiar to the team.
* Non-JavaScript specs stay fast and avoid browser startup.
* Playwright provides real-browser coverage for JavaScript, DOM state and keyboard behaviour.
* Browser screenshots and page artefacts can be retained for debugging.
* Axe and Capybara integration can be used in the same system-spec suite.

**Negative**

* `:js` specs require Playwright browser binaries in addition to Ruby dependencies.
* Browser tests are slower and less deterministic than RackTest specs.
* Playwright version upgrades may require coordinated Ruby and Node.js dependency updates.

## Implementation

* [Gemfile](../Gemfile): declares `capybara-playwright-driver`, `capybara`, and Axe Capybara support.
* [spec/spec_helper.rb](../spec/spec_helper.rb): configures the Playwright JavaScript driver, wait time and Capybara artefact path.
* [spec/rails_helper.rb](../spec/rails_helper.rb): chooses RackTest or Playwright for each system spec from the `:js` tag.
* [spec/system/focus_spec.rb](../spec/system/focus_spec.rb): example of JavaScript and keyboard-focused browser coverage.
* [package.json](../package.json): declares the Playwright Node.js dependency.
