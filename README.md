> **Warning**
> If you are viewing this README on the `main` branch then please note that this may contain as yet unreleased changes.
> You probably want to checkout a tag using the GitHub interface and view documentation for that specific version.
> In particular, version 2 has not been released to RubyGems yet.

# The Camdram Ruby Gem

[![Gem Version](https://badge.fury.io/rb/camdram.svg)](https://badge.fury.io/rb/camdram)
[![Build Status](https://github.com/CHTJonas/camdram-ruby/actions/workflows/ci.yml/badge.svg)](https://github.com/CHTJonas/camdram-ruby/actions/workflows/ci.yml)

The Camdram gem is an API wrapper and interface for [Camdram](https://www.camdram.net) 🎭 that's made with love ❤️ and written in Ruby 💎.

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'camdram', '~> 2.0'
```

And then run `bundle install`.

Or install it yourself as:

```shell
gem install camdram
```

Note that the latest version published on RubyGems is currently 1.2.1, which predates the version 2 API documented here.
Until version 2 is released, you can use it by installing the gem straight from GitHub:

```ruby
gem 'camdram', github: 'CHTJonas/camdram-ruby'
```

The intention is that this gem should work on all currently-supported versions of Ruby.
Older versions may work, but are not guaranteed.

## Usage

Version 2 comes with significant backend changes which allow you to use the [client credentials](https://datatracker.ietf.org/doc/html/rfc6749#section-4.4) OAuth strategy in addition to [authorisation code](https://datatracker.ietf.org/doc/html/rfc6749#section-4.1).
You will need a Camdram API app ID and secret, which you can create on the [My Apps](https://www.camdram.net/api/apps) page.

The `user_agent` and `base_url` settings shown below are optional.
By default requests are sent to `https://www.camdram.net` with a user agent of `Camdram Ruby v<gem version>`.

### Client Credentials

Use this strategy if you are writing a server-side application that accesses the Camdram API itself or on behalf of the developer who created it.

```ruby
require 'camdram/client'
client = Camdram::Client.new do |config|
  config.client_credentials(app_id, app_secret)
  config.user_agent = "MyApp v1.0.0"
  config.base_url = "https://www.camdram.net"
end
```

An access token is requested automatically when the first API call is made and is renewed automatically shortly before it expires.

### Authorisation Code

Use this strategy if you are authenticating a user via Camdram login and then acting on that user's behalf with an access token you already have (e.g. from [omniauth-camdram](https://github.com/camdram/omniauth-camdram)).
You will need to pass in a hash containing the access token, the refresh token and the [Unix time](https://en.wikipedia.org/wiki/Unix_time) at which the access token expires.

```ruby
require 'camdram/client'
token_hash = {access_token: "mytoken", refresh_token: "myrefreshtoken", expires_at: 1767225600}
client = Camdram::Client.new do |config|
  config.auth_code(token_hash, app_id, app_secret)
  config.user_agent = "MyApp v1.0.0"
  config.base_url = "https://www.camdram.net"
end
```

The gem will use the refresh token to obtain a new access token shortly before it expires, printing a warning when it does so.
If you don't want to refresh the access token, don't have a refresh token or don't know when the access token expires, you can disable automatic renewal:

```ruby
token_hash = {access_token: "mytoken", refresh_token: nil, expires_at: nil}
client = Camdram::Client.new do |config|
  config.auth_code(token_hash, app_id, app_secret)
  config.disable_auto_token_renewal
  config.user_agent = "MyApp v1.0.0"
  config.base_url = "https://www.camdram.net"
end
```

### Read only

It's also possible to perform read-only requests to the Camdram API without API credentials, however this is *strongly* discouraged.

```ruby
require 'camdram/client'
client = Camdram::Client.new do |config|
  config.read_only
  config.user_agent = "MyApp v1.0.0"
  config.base_url = "https://www.camdram.net"
end
```

### Managing access tokens

The client exposes a few methods for working with the underlying OAuth2 access token.
This may be useful if you need to persist the token between sessions (e.g. in a database) and refresh it in the background.

```ruby
client.access_token                 # => Hash containing the access token, refresh token, expiry time etc.
client.access_token_expiring_soon?  # => true if the access token expires within the next 30 seconds
client.refresh_access_token!        # Manually refresh the access token
```

## Documentation

Full documentation is generated automatically from the source code by [YARD](https://yardoc.org) and is available to view on
[RubyDoc.info](https://www.rubydoc.info/gems/camdram).
Note that this only covers versions that have been released to RubyGems.
You can generate documentation for the current source code yourself by running `gem install yard && yard doc` and then opening `doc/index.html`.

## Examples

Just some of the things you can do after configuring a `client` object:

```ruby
client.user
client.user.get_shows
client.user.get_shows[0].societies
client.user.get_shows[0].performances
client.user.get_shows[0].performances[0].venue
client.user.get_societies
client.user.get_societies[0].name
client.user.get_societies[0].twitter_id
client.user.get_venues
client.user.get_venues[0].slug
client.user.get_venues[0].facebook_id
```

These actions retrieve public information:

```ruby
client.get_show(6171)
client.get_show("2018-lucky")
client.get_show("2018-lucky").roles

client.get_society(1)
client.get_society("cambridge-university-amateur-dramatic-club")
client.get_societies

client.get_venue(29)
client.get_venue("adc-theatre")
client.get_venues

client.get_person(13865)
client.get_person("charlie-jonas")
client.get_person("charlie-jonas").roles

client.get_society("the-cambridge-footlights").shows
client.get_society("the-cambridge-footlights").shows("2024-01-01", "2025-01-01")
client.get_venue("cambridge-arts-theatre").shows
client.get_venue("adc-theatre").diary

client.search("Footlights")
client.search("Footlights")[0].entity

client.diary                               # Upcoming events
client.diary("2025-10-01", "2025-10-08")   # Events between two dates
client.termly_diary(2025, "michaelmas-term")
client.time_periods(2025)

client.auditions
client.techie_adverts
client.applications
```

Every object has an `info` method which returns its attributes as a hash.
Additionally shows, societies, venues and people can be reloaded from the API in-place by calling their `refresh!` method:

```ruby
society = client.get_society(1)
society.info
society.refresh!
```

It's always a good idea to handle exceptions gracefully within your application. To that end, the Camdram gem raises the following:

```ruby
begin
  client.get_show("this-show-does-not-exist")
rescue Camdram::Error::Timeout => e
  # Handle HTTP socket and DNS lookup timeouts
rescue Camdram::Error::ClientError => e
  # Handle HTTP 4xx errors
rescue Camdram::Error::ServerError => e
  # Handle HTTP 5xx errors
rescue Camdram::Error::GenericException => e
  # Handle any other kind of error
  # (note that all of the above classes inherit from GenericException)
end
```

In addition, `Camdram::Error::Misconfigured` is raised if a client is created without a valid config block and `ArgumentError` is raised if you look up an object with something other than an integer ID or a string slug.

## Advanced Config

Need control of the HTTP backend, timeouts, headers, logging, proxying, client certificates etc.?
The Camdram gem uses the [OAuth2](https://github.com/ruby-oauth/oauth2) gem as its backend,
which in turn uses [Faraday](https://github.com/lostisland/faraday) for making HTTP requests.
This allows for a great deal of customisation.

You can pass a block when choosing an authentication strategy which will in turn be passed the Faraday connection:

```ruby
require 'camdram/client'
client = Camdram::Client.new do |config|
  config.client_credentials(app_id, app_secret) do |faraday|
    faraday.request  :url_encoded           # form-encode POST params (required)
    faraday.response :logger                # log requests to $stdout
    faraday.options.open_timeout = 2        # seconds to wait for a connection to open
    faraday.options.timeout = 5             # seconds to wait for a response
    faraday.proxy = 'http://hostname:8080'  # send requests via a proxy
    faraday.adapter  :net_http              # make requests with Net::HTTP (required)
  end
end
```

Note that passing a block replaces the default middleware stack, so you must include the `url_encoded` request middleware and an adapter yourself.
With Faraday 2, adapters other than Net::HTTP are distributed as separate gems (e.g. [faraday-patron](https://github.com/lostisland/faraday-patron)) which you will need to add to your Gemfile.
Be sure to checkout the documentation for Faraday and the adapter you want to use for more complex setups than the above.
If you don't pass any block then the OAuth2/Faraday defaults will be used (Net::HTTP at the time of writing).

If you want to see the parsed response to every API request while debugging, set the `DEBUG` environment variable to any value.

### Multi-threaded environments

Objects returned by the API keep a reference to the client that created them so that they can make further requests (e.g. `show.roles`).
If you keep a pool of clients and need to detach an object from its client, call `make_orphan` on it.
Any later attempt to make an API request from that object will raise `Camdram::API::OrphanedObject`.

## Development

First download a copy of the source code:

```shell
git clone https://github.com/CHTJonas/camdram-ruby.git && cd camdram-ruby
```

Then install the dependencies (including the development dependencies needed for testing):

```shell
bundle install
```

### Running the test suite

The test suite uses [Minitest](https://github.com/minitest/minitest) and makes real requests against the API for the live Camdram production instance, so you'll need an Internet connection and working set of API credentials.
You can create an API app and obtain an app ID and secret from your [Camdram API dashboard](https://www.camdram.net/api/apps).

Pass your credentials to the tests using the `APP_ID` and `APP_SECRET` environment variables:

```shell
APP_ID=yourappid APP_SECRET=yourappsecret bundle exec rake test
```

The test suite will refuse to start if either of these variables is not set.

To run a single test file or single test within a file, pass it to Rake with the `TEST`/`TESTOPTS` options:

```shell
APP_ID=yourappid APP_SECRET=yourappsecret bundle exec rake test TEST=test/show_tests.rb
APP_ID=yourappid APP_SECRET=yourappsecret bundle exec rake test TEST=test/show_tests.rb TESTOPTS="--name=test_show_by_id"
```

Some tests check details of your own Camdram account (e.g. `test/user_tests.rb`) and many check live data which may change over time, so you may need to adjust the expected values if you are running the tests with your own credentials.

Because the tests rely on a remote service, any test that raises one of the gem's exceptions (e.g. due to a timeout or an HTTP error) is automatically retried up to 5 times using [minitest-retry](https://github.com/y-yagi/minitest-retry).
If you want to see the parsed API responses while debugging, set `DEBUG=1` as well.

## Contributing

Bug reports, enhancements and pull requests are welcome on [GitHub](https://github.com/CHTJonas/camdram-ruby)!
If you think this is something you can do yourself:

1. Fork it ( https://github.com/CHTJonas/camdram-ruby/fork )
2. Create your feature branch (`git checkout -b my-new-feature`)
3. Commit your changes (`git commit -am 'Add some feature'`)
4. Push to the branch (`git push origin my-new-feature`)
5. Create a new Pull Request

## Versioning

This library aims to adhere to [Semantic Versioning 2.0.0](https://semver.org/).
Violations of this scheme should be reported as bugs.
Specifically, if a minor or patch version is released that breaks backward compatibility,
that version should be immediately yanked and/or a new version should be immediately released that restores compatibility.
Breaking changes to the public API will only be introduced with new major versions.
As a result of this policy, you can (and should) specify a dependency on this gem using
[pessimistic constraints](https://guides.rubygems.org/versioning) with two digits of precision:

```ruby
gem 'camdram', '~> 2.0'
```

See the [CHANGELOG](CHANGELOG.md) for details of the changes in each version.

## Copyright

Copyright (c) 2018 Charlie Jonas and contributors.
See [LICENSE](LICENSE) for details.
