require "test_helper"

# The browser suite is manual, so the only thing that keeps it from being
# forgotten is the recorded date and the reminder that reads it. These examples
# pin both halves: the document keeps a line the reader can parse, and the reader
# stays silent until the threshold and then names the elapsed days.
class SystemTestCadenceTest < ActiveSupport::TestCase
  RECORDED = Date.new(2026, 12, 13)

  test "the documentation records the last full browser run" do
    assert_instance_of Date, SystemTestCadence.recorded_on
  end

  test "a recorded date in the future is a mistake, not a current record" do
    # A future date would make every later day look recent and silence the reminder
    # forever, which is the failure this test exists to catch.
    assert_operator SystemTestCadence.recorded_on, :<=, Date.current
  end

  test "the date is read from the documented line and the prose after it is ignored" do
    text = "# Test suite\n\nLast full browser suite run: 2026-12-13 (259 tests, green)\n"

    assert_equal RECORDED, SystemTestCadence.recorded_on(text)
  end

  test "a document with no recorded run answers nil instead of guessing" do
    assert_nil SystemTestCadence.recorded_on("# Test suite\n\nNo record here.\n")
  end

  test "the reminder stays silent until the record is a week old" do
    assert_nil SystemTestCadence.reminder(
      today: RECORDED + SystemTestCadence::STALE_AFTER_DAYS - 1, recorded: RECORDED
    )
  end

  test "the reminder names the elapsed days and the recorded date at the threshold" do
    reminder = SystemTestCadence.reminder(
      today: RECORDED + SystemTestCadence::STALE_AFTER_DAYS, recorded: RECORDED
    )

    assert_includes reminder, "#{SystemTestCadence::STALE_AFTER_DAYS} days"
    assert_includes reminder, "2026-12-13"
    assert_includes reminder, "bin/rails test:system"
  end

  test "the reminder keeps counting past the threshold" do
    reminder = SystemTestCadence.reminder(today: RECORDED + 30, recorded: RECORDED)

    assert_includes reminder, "30 days"
  end

  test "no recorded date means no reminder" do
    assert_nil SystemTestCadence.reminder(today: RECORDED, recorded: nil)
  end
end
