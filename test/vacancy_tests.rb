require 'test_helper'

# Vacancies are typically short-lived, changing week by week, and not every
# vacancy is attached to a show.
class VacancyTests < Minitest::Test
  def test_auditions
    auditions = @client.auditions
    assert_kind_of Array, auditions
    skip "No auditions are currently advertised on Camdram" if auditions.empty?
    auditions.each do |audition|
      assert_instance_of Camdram::Audition, audition
      assert_kind_of Integer, audition.id
      assert_vacancy_show audition.show
    end
    assert_show_loads auditions
  end

  def test_techie_adverts
    adverts = @client.techie_adverts
    assert_kind_of Array, adverts
    skip "No techie adverts are currently advertised on Camdram" if adverts.empty?
    adverts.each do |advert|
      assert_instance_of Camdram::TechieAdvert, advert
      assert_kind_of Integer, advert.id
      assert_vacancy_show advert.show
    end
    assert_show_loads adverts
  end

  def test_applications
    applications = @client.applications
    assert_kind_of Array, applications
    skip "No applications are currently advertised on Camdram" if applications.empty?
    applications.each do |application|
      assert_instance_of Camdram::Application, application
      assert_kind_of Integer, application.id
      assert_vacancy_show application.show
    end
    assert_show_loads applications
  end

  private

  def assert_vacancy_show(show)
    return if show.nil?
    assert_instance_of Camdram::Show, show
    refute_nil show.slug
  end

  def assert_show_loads(vacancies)
    show = vacancies.map(&:show).compact.first
    assert_equal show.id, show.refresh!.id unless show.nil?
  end
end
