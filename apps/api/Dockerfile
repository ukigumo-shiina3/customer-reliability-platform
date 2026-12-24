# The API for production: docker build -t crp-api apps/api
FROM ruby:3.4.13-slim AS base
WORKDIR /app
ENV RAILS_ENV=production PORT=3001 BUNDLE_DEPLOYMENT=1 BUNDLE_WITHOUT=development:test BUNDLE_PATH=/usr/local/bundle
RUN apt-get update -qq && apt-get install -y --no-install-recommends libpq5 libyaml-0-2 libjemalloc2 && rm -rf /var/lib/apt/lists/*

FROM base AS build
RUN apt-get update -qq && apt-get install -y --no-install-recommends build-essential git libpq-dev libyaml-dev pkg-config
COPY Gemfile Gemfile.lock .ruby-version ./
RUN bundle install && rm -rf "$BUNDLE_PATH"/ruby/*/cache
COPY . .
RUN SECRET_KEY_BASE_DUMMY=1 bundle exec bootsnap precompile app/ lib/

FROM base
RUN useradd --create-home app
COPY --from=build /usr/local/bundle /usr/local/bundle
COPY --from=build --chown=app:app /app /app
USER app
EXPOSE 3001
# Seeds are for the public demo only; elsewhere they refuse to run.
CMD ["bash", "-c", "bin/rails db:prepare && if [ \"$PUBLIC_DEMO\" = 1 ]; then bin/rails db:seed; fi && exec bin/rails server -b 0.0.0.0"]
