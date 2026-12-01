source "https://rubygems.org"

ruby "~> 3.3.2"

gem "rails", "~> 8.1.4"

# Web server and database
gem "puma", ">= 5.0"
gem "pg", "~> 1.1"

# Front end: classic asset pipeline, import maps, and Hotwire
gem "sprockets-rails"
gem "importmap-rails"
gem "turbo-rails"
gem "stimulus-rails"

# Background jobs (emails) stored in PostgreSQL, so they survive restarts
gem "solid_queue", "~> 1.2"

# Password hashing for has_secure_password
gem "bcrypt", "~> 3.1.7"

# Indonesian translations for validation messages, dates, and numbers
gem "rails-i18n", "~> 8.0"

# Error monitoring. Only active when SENTRY_DSN is set.
gem "sentry-ruby"
gem "sentry-rails"

# Faster boot through caching; required in config/boot.rb
gem "bootsnap", require: false

# Windows has no zoneinfo files
gem "tzinfo-data", platforms: %i[ windows jruby ]

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"

  # Static security analysis and vulnerable dependency checks
  gem "brakeman", require: false
  gem "bundler-audit", require: false

  # Code style used by Rails itself
  gem "rubocop-rails-omakase", require: false
end

group :development do
  # Console on exception pages
  gem "web-console"
end

group :test do
  gem "minitest", ">= 5.1", "< 7"
  gem "capybara"
end
