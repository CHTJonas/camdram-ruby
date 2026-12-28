require 'test_helper'

class DiaryTests < Minitest::Test
  def test_diary
    diary = @client.diary("2018-11-01", "2018-11-02")
    assert_equal Date.parse("2018-10-28"), diary.start_date
    assert_equal Date.parse("2018-11-04"), diary.end_date
    period = diary.periods.first
    assert_equal Date.parse("2018-09-30"), period.start_at
    assert_equal Date.parse("2018-12-02"), period.end_at
    assert_equal "Michaelmas Term 2018", period.text
    events = diary.events
    assert_equal 6238, events[2].id
    assert_equal 6466, events[2].show.id
    assert_equal "Witches", events[2].show.name
    assert_equal 30, events[2].venue.id
    assert_equal "Corpus Playroom", events[2].venue.name
  end

  def test_termly_diary
    diary = @client.termly_diary("2015", "lent-term")
    events = diary.events
    assert_equal 4247, events[0].id
    assert_equal 4068, events[0].show.id
    assert_equal "ETG 2014: Macbeth", events[0].show.name
    assert_equal 29, events[0].venue.id
    assert_equal "ADC Theatre", events[0].venue.name
  end

  def test_upcoming_diary
    diary = @client.diary
    assert_operator diary.start_date, :<=, Date.today + 7
    assert_operator diary.end_date, :>, diary.start_date
    diary.events.each do |event|
      assert_instance_of Camdram::Event, event
      assert_kind_of DateTime, event.start_at
      assert_instance_of Camdram::Show, event.show
    end
    (diary.weeks + diary.periods).each { |label| assert_kind_of Date, label.start_at }
  end

  def test_diary_weeks
    diary = @client.termly_diary("2015", "lent-term")
    assert_equal Date.parse("2015-01-11"), diary.start_date
    assert_equal Date.parse("2015-03-08"), diary.end_date
    assert_equal 8, diary.weeks.length
    week = diary.weeks.first
    assert_instance_of Camdram::Diary::Week, week
    assert_equal Date.parse("2015-01-11"), week.start_at
    assert_equal "Week 0", week.text
    assert_equal "Week 1", diary.weeks[1].text
    assert_equal Date.parse("2015-01-18"), diary.weeks[1].start_at
  end

  def test_yearly_diary
    diary = @client.termly_diary(2015)
    assert_equal Date.parse("2014-12-28"), diary.start_date
    assert_equal Date.parse("2015-03-01"), diary.end_date
    event = diary.events.first
    assert_equal 4247, event.id
    assert_equal DateTime.parse("2015-01-13T19:45:00+00:00"), event.start_at
    assert_equal Date.parse("2015-01-17"), event.repeat_until
    assert_equal "ETG 2014: Macbeth", event.show.name
    assert_equal "etg-2014-macbeth", event.show.refresh!.slug
  end
end
