require 'test_helper'

class SocietyTests < Minitest::Test
  def test_society_by_id
    society = @client.get_society(1)
    assert_equal 1, society.id
    assert_equal "Cambridge University Amateur Dramatic Club", society.name
    assert_equal "CUADC", society.short_name
    assert_equal "cambridge-university-amateur-dramatic-club", society.slug
    assert_equal "The Cambridge University Amateur Dramatic Club is England's oldest student dramatic society and the resident company at the ADC Theatre. We offer membership to anybody aged 17 or over who is a student in a higher educational institution and resides within the city of Cambridge. We put on around 20 shows every year and aim to spread interest in the theory and practice of theatre in order to encourage the active involvement of students, regardless of their previous experience.\r\n\r\n**2026-27 Committee**\r\n[President](mailto:president@cuadc.org) - [Scarlett Clegg](https://www.camdram.net/people/scarlett-clegg)\r\n[Vice President](mailto:vicepresident@cuadc.org) - [Josh Pritchard](https://www.camdram.net/people/josh-pritchard)\r\n[Junior Treasurer](mailto:treasurer@cuadc.org) - [Finley Robertson](https://www.camdram.net/people/finley-robertson)\r\n[Secretary](mailto:secretary@cuadc.org) - [Dhyan Ruparel](https://www.camdram.net/people/dhyan-ruparel)\r\n[Technical Director](mailto:td@cuadc.org) - [Clotilde Dumont](https://www.camdram.net/people/clotilde-dumont)\r\n\r\n[Technicians’ Rep](mailto:technician@cuadc.org) - [Lochie Mackie](https://www.camdram.net/people/lochie-mackie)\r\n[Stage Managers’ Rep](mailto:sm@cuadc.org) - [Talia Davis](https://www.camdram.net/people/talia-davis)\r\n[Club Publicist](mailto:publicist@cuadc.org) - [Joseph Henderson](https://www.camdram.net/people/joseph-henderson)\r\n[Directors’ Rep](mailto:director@cuadc.org) - [Chester Chen](https://www.camdram.net/people/chester-chen)\r\n[Producers’ Rep](mailto:producer@cuadc.org) - [Scarlett Parker](https://www.camdram.net/people/scarlett-parker)\r\n[Actors’ Reps](mailto:actor@cuadc.org) - [Edward Campbell](https://www.camdram.net/people/edward-campbell) and [Sophia O'Callaghan](https://www.camdram.net/people/sophia-ocallaghan)\r\n[Designers’ Rep](mailto:designer@cuadc.org) - [Eleanor Russell](https://www.camdram.net/people/eleanor-russell)\r\n[Membership Secretary](mailto:members@cuadc.org) - [Jenna Braban](https://www.camdram.net/people/jenna-braban)\r\n[Social and Outreach Secretary](mailto:outreach@cuadc.org) - [Bella Phillips](https://www.camdram.net/people/bella-phillips)\r\n[Writers’ Rep](mailto:writer@cuadc.org) - [Thomas Gladstone](https://www.camdram.net/people/thomas-gladstone)\r\n[Webmaster](mailto:webmaster@cuadc.org) - [Kristy Poon](https://www.camdram.net/people/kristy-poon)\r\n[Welfare Officers' Rep](mailto:welfare@cuadc.org) - [Caelyn Boey](https://www.camdram.net/people/caelyn-boey)\r\n\r\n[Duck](mailto:duck@cuadc.org) - Diana", society.description
    assert_equal "https://www.facebook.com/cuadc/", society.facebook_id
    assert_nil society.twitter_id
    assert_equal society, society.refresh!
  end

  def test_society_by_slug
    society = @client.get_society("camdram")
    assert_equal 38, society.id
    assert_equal "Camdram", society.name
    assert_equal "Camdram", society.short_name
    assert_equal "1002481303", society.twitter_id
    assert_equal society, society.refresh!
  end

  def test_society_image
    society = @client.get_society(1)
    image = society.image
    assert_equal 4367, image.id
    assert_equal 1071, image.width
    assert_equal 461, image.height
    assert_equal "69e37c8427524.png", image.filename
    assert_equal "png", image.extension
    assert_equal DateTime.parse("2026-04-18T12:43:48+00:00"), image.created_at
  end

  def test_society_shows
    society = @client.get_society('cambridge-american-stage-tour')
    shows = society.shows("2017-09-01", "2018-01-01")
    show = shows.first
    assert_equal 5823, show.id
    assert_equal "CAST 2017: A Midsummer Night's Dream", show.name
    assert_equal "William Shakespeare", show.author
    assert_equal "drama", show.category
    assert_equal "Cambridge American Stage Tour", show.societies.first.name
    assert_equal 5790, show.performances.first.id
    assert_equal "ADC Theatre", show.performances.first.venue.name
  end

  def test_society_diary
    society = @client.get_society('cambridge-american-stage-tour')
    diary = society.diary("2017-09-01", "2018-01-01")
    event = diary.events.first
    assert_equal DateTime.parse("2017-09-06T18:30:00+00:00"), event.start_at
    assert_nil event.repeat_until
  end

  def test_society_shows_from_date_only
    society = @client.get_society('cambridge-american-stage-tour')
    shows = society.shows("2017-09-01")
    refute_empty shows
    assert_equal 5823, shows.first.id
  end

  def test_society_upcoming_shows
    shows = @client.get_society(1).shows
    assert_kind_of Array, shows
    shows.each { |show| assert_instance_of Camdram::Show, show }
  end

  def test_society_info
    society = @client.get_society("camdram")
    info = society.info
    assert_equal 38, info[:id]
    assert_equal "Camdram", info[:name]
    assert_equal "camdram", info[:slug]
    assert_equal "1002481303", info[:twitter_id]
    assert_equal "/societies/camdram.json", society.url_slug
  end
end
