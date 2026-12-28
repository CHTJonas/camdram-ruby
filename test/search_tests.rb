require 'test_helper'

class SearchTests < Minitest::Test
  def test_search_show
    entity = @client.search("ÁPÏ Test 1")[0].entity
    assert_equal 6514, entity.id
    assert_equal "This show is a dummy used by Camdram for testing purposes only.", entity.description
    assert_equal "5dd80dad3502e.jpeg", entity.image.filename
    assert_equal 1920, entity.image.width
    assert_equal "ÁPÏ Test 1", entity.name
    assert_equal 29, entity.performances.first.venue.id
    assert_equal "ADC Theatre", entity.performances.first.venue.name
    assert_equal "1997-api-test-1", entity.slug
    assert_equal 38, entity.societies.first.id
    assert_equal "Camdram", entity.societies.first.name
  end

  def test_search_society
    entity = @client.search("CUADC")[0].entity
    assert_equal 1, entity.id
    assert_equal "Cambridge University Amateur Dramatic Club", entity.name
    assert_equal "CUADC", entity.short_name
    assert_equal "cambridge-university-amateur-dramatic-club", entity.slug
    assert_equal "https://www.facebook.com/cuadc/", entity.facebook_id
    assert_nil entity.twitter_id
  end

  def test_search_venue
    entity = @client.search("ADC Theatre")[0].entity
    assert_equal 29, entity.id
    assert_equal "ADC Theatre", entity.name
    assert_equal "ADC Theatre", entity.short_name
    assert_equal "adc-theatre", entity.slug
    assert_equal "https://www.facebook.com/33348320992", entity.facebook_id
    assert_equal "36725639", entity.twitter_id
  end

  def test_search_person
    entity = @client.search("Charlie Jonas")[0].entity
    assert_equal 13865, entity.id
    assert_equal "Charlie Jonas", entity.name
    assert_equal "charlie-jonas", entity.slug
  end

  def test_search_results
    results = @client.search("ÁPÏ Test 1")
    result = results.first
    assert_instance_of Camdram::Search, result
    assert_equal "show", result.entity_type
    assert_equal 6514, result.id
    assert_equal "ÁPÏ Test 1", result.name
    assert_equal "1997-api-test-1", result.slug
    assert_equal Date.parse("1997-01-01"), result.start_at
    assert_kind_of Integer, result.rank
  end

  def test_search_limit_and_pagination
    page1 = @client.search("Footlights", 3, 1)
    page2 = @client.search("Footlights", 3, 2)
    assert_equal 3, page1.length
    assert_equal 3, page2.length
    assert_empty page1.map(&:id) & page2.map(&:id)
    assert_equal page1.map(&:id) + page2.map(&:id), @client.search("Footlights", 6).map(&:id)
  end

  def test_search_escapes_query
    results = @client.search("Rosencrantz & Guildenstern")
    refute_empty results
    results.each { |result| assert_match(/Rosencrantz and Guildenstern/i, result.name) }
    assert_includes results.map(&:slug), "2017-rosencrantz-and-guildenstern-are-dead"
  end

  def test_search_no_results
    assert_equal [], @client.search("zzqqxx-no-such-thing-on-camdram")
  end
end
