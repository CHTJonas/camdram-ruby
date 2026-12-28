require 'test_helper'

class PersonTests < Minitest::Test
  def test_person_by_id
    person = @client.get_person(13865)
    assert_equal 13865, person.id
    assert_equal "Charlie Jonas", person.name
    assert_equal "charlie-jonas", person.slug
  end

  def test_person_by_slug
    person = @client.get_person("charlie-jonas")
    assert_equal 13865, person.id
    assert_equal "Charlie Jonas", person.name
    assert_equal "charlie-jonas", person.slug
  end

  def test_person_tags
    person = @client.get_person(18493)
    assert_equal Set["Primary", "Secondary"], person.role_tags
    assert_equal "Secondary", person.roles[0].tag
    assert_equal "Primary", person.roles[1].tag
  end

  def test_person_roles
    person = @client.get_person("charlie-jonas")
    role = person.roles.first
    assert_equal "Charlie Jonas", role.person_name
    assert_equal "charlie-jonas", role.person_slug
    assert_equal 58004, role.id
    assert_equal "prod", role.type
    assert_equal "Technician", role.role
    assert_equal 0, role.order
    assert_equal 5101, role.show.id
    assert_equal "ETG 2015: Twelfth Night", role.show.name
    assert_equal "etg-2015-twelfth-night", role.show.slug
    assert_equal "9f7045a48117589bff407a0d757ddf2e", role.show.refresh!.image.filename
    assert_equal 13865, role.person.id
    assert_equal "Charlie Jonas", role.person.name
    assert_equal "charlie-jonas", role.person.slug
    assert_equal person.name, role.person.refresh!.name
  end

  def test_person_refresh_and_info
    person = @client.get_person(13865)
    person.name = "Someone Else"
    assert_same person, person.refresh!
    assert_equal "Charlie Jonas", person.name
    assert_equal "/people/charlie-jonas.json", person.url_slug
    info = person.info
    assert_equal 13865, info[:id]
    assert_equal "charlie-jonas", info[:slug]
    assert_match(/Camdram Web Team/, info[:description])
  end

  def test_person_roles_are_complete
    roles = @client.get_person("charlie-jonas").roles
    assert_operator roles.length, :>, 1
    roles.each do |role|
      assert_instance_of Camdram::Role, role
      assert_equal "charlie-jonas", role.person_slug
      assert_instance_of Camdram::Show, role.show
    end
  end
end
