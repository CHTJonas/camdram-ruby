# Changelog

This project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.0] - UNRELEASED

Version 2 is a major rewrite that moves the HTTP backend onto the
[oauth2](https://rubygems.org/gems/oauth2) gem and drops fields that the
Camdram API has removed. It contains breaking changes.

### Added

- OAuth2 authentication via the `oauth2` gem, including the client credentials
  and authorization code strategies.
- Access tokens obtained using the client credentials strategy are refreshed
  automatically. This can be disabled.
- Public access token methods on the client.
- Multiple clients can be instantiated simultaneously (multiton pattern), and a
  client instance can be removed in multi-threaded environments.
- Faraday can be built with custom middleware through OAuth2.
- `Client#user_agent` and `Client#base_url` readers restored for backwards compatibility with the new backend.
- Vacancies support: auditions, applications and techie adverts.
- New role API endpoint support on people.
- Role tagging support on people and roles.
- Time period support.
- Improved diary features, and better show and diary date searching for venues
  and societies.
- `Show#societies` field.
- `image` field on venues.
- `show_count` and `last_active` fields on search results.
- `theme_color` support on shows, societies and venues.
- Shows, societies, venues, people and users can be reloaded from the API in-place
  using `refresh!`.
- Library-specific exception classes. All exceptions raised by the library are
  now wrapped, and error handling is documented.
- `inspect` methods hide sensitive fields such as tokens and secrets.
- Gemspec metadata: homepage, bug tracker, changelog and source code URIs.

### Changed

- **Breaking:** `Camdram::Organisation` renamed to `Camdram::Society`.
- **Breaking:** Date and time fields are now parsed into `Date`/`DateTime`
  objects, and image MIME types into `MIME::Type` objects.
- **Breaking:** Events and performances now expose `start_at` and
  `repeat_until` instead of `start_date`, `end_date` and `time`.
- **Breaking:** Auditions now expose `start_at` and `end_at` instead of `date`,
  `start_time` and `end_time`.
- Errors from the HTTP/OAuth layer come from the `oauth2` gem instead of the
  old custom error handler.
- JSON is parsed using the parser that ships with `oauth2`.
- Version information is now provided by `Camdram::Version`.
- String literals are frozen.
- Search text is escaped before being sent to the API.
- No warning is printed when client credentials are refreshed.
- Error handling updated to work with recent Faraday and OAuth2 releases.
- Dependencies: now requires `oauth2 ~> 2.0`, `faraday >= 1.0, < 3`,
  `mime-types`, `sync` and `ruby_multiton`. `json` is no longer a dependency, and
  `minitest` is now a development dependency only.

### Removed

- **Breaking:** The deprecated `Show#venue`, `Show#other_venue`,
  `Show#society` and `Show#other_society` fields. Use `Show#societies` and the
  venue on each performance instead.
- **Breaking:** The deprecated date/time fields on events, performances and
  auditions (see Changed).
- **Breaking:** Deprecated class accessors.
- **Breaking:** `Society#news`, `Venue#news` and the `Camdram::News` class.
  Camdram removed its news feature in November 2023, so these endpoints now
  return 404.
- **Breaking:** Read-only mode (`Client#read_only`). All clients now need API
  credentials, using either the client credentials or authorisation code
  strategy.
- **Breaking:** The `CamdramError`, `RedirectError`, `BadRequest`, `Forbidden`,
  `NotFound`, `Unauthorized`, `RateLimit` and `NoApiKey` classes in
  `Camdram::Error`, along with the HTTP status, header and body readers on
  errors. Rescue `ClientError`, `ServerError`, `Timeout` or `GenericException`
  instead.

## [1.2.1] - 2018-12-07

### Added

- Diary support on venues and societies.

### Fixed

- Blank strings in HTTP headers are now detected as well as `nil` values.

## [1.2.0] - 2018-12-05

### Added

- Events diary, with options to give a date range or a term and/or year.

## [1.1.0] - 2018-10-21

### Added

- Access to the venues a user is authorised for (`User#get_venues`).
- `Client#version` returns the version of the library.

### Changed

- The HTTP class now uses the singleton pattern.
- Search entity code refactored.

### Fixed

- Error in the `rake release` task.

## [1.0.0] - 2018-08-27

First release published to RubyGems.

### Added

- Client for the Camdram API, with read-only and authenticated (API token) access.
- Shows, including prices, online booking URL, performances and roles.
- Societies (organisations) and venues, including images, college, Facebook and
  Twitter accounts, social media news feeds, and upcoming shows.
- People and their roles.
- Users, including the shows and societies they are authorised for.
- Site search, with pagination.
- Index of current societies, venues and people.

[2.0.0]: https://github.com/CHTJonas/camdram-ruby/compare/v1.2.1...HEAD
[1.2.1]: https://github.com/CHTJonas/camdram-ruby/compare/v1.2.0...v1.2.1
[1.2.0]: https://github.com/CHTJonas/camdram-ruby/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/CHTJonas/camdram-ruby/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/CHTJonas/camdram-ruby/releases/tag/v1.0.0
