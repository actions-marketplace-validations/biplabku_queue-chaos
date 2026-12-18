FROM ruby:3.3
RUN apt-get update && apt-get install -y --no-install-recommends faketime libpq-dev && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY Gemfile Gemfile.lock ./
RUN bundle install --quiet
COPY app.rb ./
COPY config ./config
