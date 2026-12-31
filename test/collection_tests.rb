require 'test_helper'

class CollectionTests < Minitest::Test
  def test_get_societies
    societies = @client.get_societies
    refute_empty societies
    societies.each { |society| assert_instance_of Camdram::Society, society }
    cuadc = societies.find { |society| society.id == 1 }
    refute_nil cuadc
    assert_equal "Cambridge University Amateur Dramatic Club", cuadc.name
    assert_equal "cambridge-university-amateur-dramatic-club", cuadc.slug
    assert_instance_of Camdram::Image, cuadc.image
    assert_equal cuadc.name, cuadc.refresh!.name
  end

  def test_get_venues
    venues = @client.get_venues
    refute_empty venues
    venues.each { |venue| assert_instance_of Camdram::Venue, venue }
    adc = venues.find { |venue| venue.id == 29 }
    refute_nil adc
    assert_equal "ADC Theatre", adc.name
    assert_equal "adc-theatre", adc.slug
    assert_equal "Park Street, Cambridge", adc.address
    assert_in_delta 52.2085, adc.latitude, 0.001
    assert_in_delta 0.1199, adc.longitude, 0.001
  end

  # The list of active people changes week by week.
  def test_get_people
    people = @client.get_people
    people.each do |person|
      assert_instance_of Camdram::Person, person
      assert_kind_of Integer, person.id
      refute_nil person.name
      refute_nil person.slug
    end
    person = people.first
    unless person.nil?
      assert_equal person.id, @client.get_person(person.slug).id
    end
  end
end
