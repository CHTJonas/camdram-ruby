require 'test_helper'

class ClientTests < Minitest::Test
  def test_client
    assert_equal Camdram.base_url, @client.base_url
    assert_equal "Camdram Ruby v#{Camdram::Version.to_s}", @client.user_agent
  end

  def test_custom_user_agent
    client = new_client { |config| config.user_agent = "Camdram Ruby Test Suite" }
    assert_equal "Camdram Ruby Test Suite", client.user_agent
    assert_equal "ÁPÏ Test 1", client.get_show(6514).name
    assert_equal "Camdram Ruby Test Suite", client.user_agent
  end

  def test_custom_base_url
    client = new_client { |config| config.base_url = "https://www.camdram.net" }
    assert_equal "https://www.camdram.net", client.base_url
    assert_equal "ÁPÏ Test 1", client.get_show(6514).name
    assert_equal "https://www.camdram.net", client.base_url
  end

  def test_access_token_lifecycle
    assert_nil @client.access_token_expiring_soon?
    assert_nil @client.access_token
    @client.get_show(6514)
    token = @client.access_token
    refute_nil token[:access_token]
    assert_kind_of Integer, token[:expires_at]
    assert_operator token[:expires_at], :>, Time.now.to_i
    refute @client.access_token_expiring_soon?
  end

  def test_refresh_access_token
    @client.get_show(6514)
    old_token = @client.access_token
    new_token = @client.refresh_access_token!
    refute_equal old_token[:access_token], new_token[:access_token]
    assert_equal new_token[:access_token], @client.access_token[:access_token]
    assert_operator new_token[:expires_at], :>=, old_token[:expires_at]
    assert_equal "ÁPÏ Test 1", @client.get_show(6514).name
  end

  # Use a real access token obtained via client credentials to exercise the
  # authorisation code strategy without needing a user to log in.
  def test_auth_code_strategy
    @client.get_show(6514)
    token = @client.access_token
    token_hash = { access_token: token[:access_token], refresh_token: nil, expires_at: token[:expires_at] }
    client = Camdram::Client.new do |config|
      config.auth_code(token_hash, ENV['APP_ID'], ENV['APP_SECRET'])
    end
    assert_equal token[:access_token], client.access_token[:access_token]
    refute client.access_token_expiring_soon?
    assert_equal "ÁPÏ Test 1", client.get_show(6514).name
    assert_equal @client.user.id, client.user.id
  end

  def test_auth_code_strategy_without_renewal
    @client.get_show(6514)
    token_hash = { access_token: @client.access_token[:access_token], refresh_token: nil, expires_at: nil }
    client = Camdram::Client.new do |config|
      config.auth_code(token_hash, ENV['APP_ID'], ENV['APP_SECRET'])
      config.disable_auto_token_renewal
    end
    assert_equal "ÁPÏ Test 1", client.get_show(6514).name
  end

  def test_auth_code_strategy_without_expiry
    token_hash = { access_token: "mytoken", refresh_token: nil, expires_at: nil }
    client = Camdram::Client.new do |config|
      config.auth_code(token_hash, ENV['APP_ID'], ENV['APP_SECRET'])
    end
    assert_equal false, client.access_token_expiring_soon?
  end

  def test_multiple_clients_are_independent
    other = new_client { |config| config.user_agent = "Another Client" }
    refute_equal @client.user_agent, other.user_agent
    @client.get_show(6514)
    other.get_show(6514)
    refute_equal @client.access_token[:access_token], other.access_token[:access_token]
  end

  def test_orphaned_objects
    show = @client.get_show(6514)
    assert_same show, show.make_orphan
    assert_raises(Camdram::API::OrphanedObject) { show.refresh! }
    assert_raises(Camdram::API::OrphanedObject) { show.roles }
    assert_raises(Camdram::API::OrphanedObject) { show.societies.first.refresh! }
    assert_raises(Camdram::API::OrphanedObject) { show.performances.first.venue.refresh! }
    assert_equal "ÁPÏ Test 1", show.name
    assert_equal "ÁPÏ Test 1", @client.get_show(6514).name
  end
end
