require 'test_helper'

class TimePeriodTests < Minitest::Test
  def test_time_period
    period = @client.time_periods(2018).first
    assert_equal "Lent Term 2018", period.full_name
    assert_equal "Lent Term", period.name
    assert_equal "Lent", period.short_name
    assert_equal "lent-term", period.slug
    assert_equal DateTime.parse("2018-01-14T00:00:00+00:00"), period.start_at
    assert_equal DateTime.parse("2018-03-25T00:00:00+00:00"), period.end_at
  end

  def test_time_periods_for_year
    periods = @client.time_periods(2018)
    assert_equal ["Lent Term 2018", "Easter Vacation 2018", "Easter Term 2018", "Summer Vacation 2018", "Michaelmas Term 2018", "Christmas Vacation 2018/2019"], periods.map(&:full_name)
    periods.each_cons(2) { |a, b| assert_equal a.end_at, b.start_at }
  end

  def test_time_periods_default_to_current_year
    periods = @client.time_periods
    refute_empty periods
    assert_equal @client.time_periods(Date.today.year).map(&:info), periods.map(&:info)
    assert_match(/#{Date.today.year}/, periods.first.full_name)
  end
end
