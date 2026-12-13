# How long the browser suite has gone unrun.
#
# `bin/rails test:system` drives a real browser, so it is the one check measured
# in minutes rather than seconds: 12 m 18 s serial on 2026-12-13, against 2 m 17 s
# for the whole request suite. It is therefore manual and sporadic by policy
# (`docs/development.md`, "Browser suite cadence") rather than part of
# `bin/rails test`, `bin/ci`, or an automatic CI job.
#
# Sporadic needs a clock, or it quietly becomes never. The recorded date lives in
# the document that owns the policy -- one line in `docs/development.md` -- and
# this module is its only reader, so the two cannot drift into a second source of
# truth. `test_helper` prints `reminder` after a run, which is how the agent
# working in this repository sees the age: a green request suite still says that
# the browser half has not been looked at for a while.
#
# The date is parsed, not guessed. A missing or malformed line answers `nil`, and
# `test/lib/system_test_cadence_test.rb` fails on it, so the reminder cannot be
# silenced by deleting the fact it reads.
module SystemTestCadence
  DOCUMENT = "docs/development.md"

  # Anything after the date is prose for a human: the test count, the result, the
  # configuration. Only the leading `YYYY-MM-DD` is read.
  RECORDED_RUN = /^\s*Last full browser suite run:\s*(\d{4}-\d{2}-\d{2})/

  # A week. The browser suite is a smoke suite, not a per-change check, so the
  # reminder is deliberately quiet for a work week and then reports the elapsed
  # days on every run until the record is refreshed.
  STALE_AFTER_DAYS = 7

  class << self
    # The date of the last full browser run as recorded in the documentation.
    def recorded_on(text = document)
      date = text[RECORDED_RUN, 1]

      date && Date.iso8601(date)
    end

    def days_since(today: Date.current, recorded: recorded_on)
      (today - recorded).to_i
    end

    # `nil` while the record is current, so an ordinary run says nothing. Once the
    # record is `STALE_AFTER_DAYS` old or older, every run repeats how long it has
    # been -- the message is meant for whoever is working in the tree, and it has to
    # name the command, the record, and who decides.
    def reminder(today: Date.current, recorded: recorded_on)
      return nil if recorded.nil?

      days = days_since(today: today, recorded: recorded)
      return nil if days < STALE_AFTER_DAYS

      "Browser suite: #{days} days since the last `bin/rails test:system` run " \
        "(recorded #{recorded} in #{DOCUMENT}). It is manual on purpose: tell the owner and " \
        "ask whether to run it now, then update that line once it passes."
    end

    private

    def document
      Rails.root.join(DOCUMENT).read
    end
  end
end
