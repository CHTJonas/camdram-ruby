require 'test_helper'

class ErrorTests < Minitest::Test
  def setup; end

  def self.client(socket_timeout, request_timeout)
    Camdram::Client.new do |config|
      config.client_credentials(ENV['APP_ID'], ENV['APP_SECRET']) do |faraday|
        faraday.request  :url_encoded
        faraday.adapter  :net_http do |http|
          http.open_timeout = socket_timeout
          http.read_timeout = request_timeout
        end
      end
    end
  end

  def self.causes(exception)
    causes = []
    causes << exception.class while (exception = exception.cause)
    causes
  end

  def test_open_timeout
    result = false
    client = ErrorTests.client(1/1000, 1)
    begin
      client.user
    rescue Camdram::Error::Timeout => e
      assert_includes ErrorTests.causes(e), Net::OpenTimeout
      result = true
    end
    assert result
  end

  def test_read_timeout
    result = false
    client = ErrorTests.client(1, 1/1000)
    begin
      client.user
    rescue Camdram::Error::Timeout => e
      assert_includes ErrorTests.causes(e), Net::ReadTimeout
      result = true
    end
    assert result
  end

  def test_connection_refused
    client = new_client { |config| config.base_url = 'http://127.0.0.1:1' }
    e = assert_raises(Camdram::Error::GenericException) { client.get_show(6514) }
    refute_kind_of Camdram::Error::Timeout, e
    assert_includes ErrorTests.causes(e), Errno::ECONNREFUSED
  end

  def test_not_found
    client = new_client
    e = assert_raises(Camdram::Error::ClientError) { client.get_show("this-show-does-not-exist") }
    assert_includes ErrorTests.causes(e), OAuth2::Error
    assert_raises(Camdram::Error::ClientError) { client.get_society(999_999_999) }
    assert_raises(Camdram::Error::ClientError) { client.get_venue("this-venue-does-not-exist") }
    assert_raises(Camdram::Error::ClientError) { client.get_person("this-person-does-not-exist") }
  end

  def test_non_json_response
    client = new_client
    e = assert_raises(Camdram::Error::GenericException) { client.send(:get, '/') }
    assert_includes ErrorTests.causes(e), JSON::ParserError
  end

  def test_invalid_client_credentials
    client = Camdram::Client.new do |config|
      config.client_credentials('invalid-app-id', 'invalid-app-secret')
    end
    assert_raises(Camdram::Error::ClientError) { client.get_show(6514) }
  end

  def test_invalid_access_token
    token_hash = { access_token: 'invalid-access-token', refresh_token: nil, expires_at: nil }
    client = Camdram::Client.new do |config|
      config.auth_code(token_hash, ENV['APP_ID'], ENV['APP_SECRET'])
      config.disable_auto_token_renewal
    end
    assert_raises(Camdram::Error::ClientError) { client.get_show(6514) }
  end

  def test_expired_access_token_without_refresh_token
    token_hash = { access_token: 'expired-access-token', refresh_token: nil, expires_at: 1 }
    client = Camdram::Client.new do |config|
      config.auth_code(token_hash, ENV['APP_ID'], ENV['APP_SECRET'])
    end
    assert_output(nil, /refreshing expired access token/) do
      assert_raises(Camdram::Error::GenericException) { client.get_show(6514) }
    end
  end

  def test_misconfigured_client
    assert_raises(Camdram::Error::Misconfigured) { Camdram::Client.new }
    assert_raises(Camdram::Error::Misconfigured) { Camdram::Client.new { |config| } }
  end

  def test_invalid_lookup_arguments
    client = new_client
    [nil, 1.5, :symbol, ['array']].each do |arg|
      assert_raises(ArgumentError) { client.get_show(arg) }
      assert_raises(ArgumentError) { client.get_society(arg) }
      assert_raises(ArgumentError) { client.get_venue(arg) }
      assert_raises(ArgumentError) { client.get_person(arg) }
    end
  end
end
