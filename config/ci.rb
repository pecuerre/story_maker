# Run using bin/ci

CI.run do
  step "Setup", "bin/setup --skip-server"

  step "Style: Ruby", "bin/rubocop"

  step "Security: Gem audit", "bin/bundler-audit"
  step "Security: Importmap vulnerability audit", "bin/importmap audit"
  step "Security: JavaScript dependency audit", "bun install --frozen-lockfile && bun audit"
  step "Security: Brakeman code analysis", "bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error"
  step "Tests: Rails", "bin/rails test"
  step "Checks: Dark development data", "env RAILS_ENV=test UNIVERSE=dark bin/rails db:demo:check"
  step "Checks: LOTR development data", "env RAILS_ENV=test UNIVERSE=lotr bin/rails db:demo:check"
  step "Migrations: From-zero check", "env RAILS_ENV=test bin/rails db:drop db:create db:migrate && git diff --exit-code db/schema.rb"

  # Deliberately not a step: the browser suite is manual and sporadic
  # (`docs/development.md`, "Browser suite cadence"). Run `bin/rails test:system` by
  # hand, serially, when the change needs a browser.
  # step "Tests: System", "bin/rails test:system"

  # Optional: set a green GitHub commit status to unblock PR merge.
  # Requires the `gh` CLI and `gh extension install basecamp/gh-signoff`.
  # if success?
  #   step "Signoff: All systems go. Ready for merge and deploy.", "gh signoff"
  # else
  #   failure "Signoff: CI failed. Do not merge or deploy.", "Fix the issues and try again."
  # end
end
