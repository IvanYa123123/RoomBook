FROM ruby:3.3.12-slim

WORKDIR /app

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
      build-essential \
      libpq-dev \
      libyaml-dev \
      pkg-config \
      curl && \
    rm -rf /var/lib/apt/lists/*

COPY Gemfile ./
RUN bundle install --jobs 4 --retry 3

COPY . .

RUN sed -i 's/\r$//' docker-entrypoint.sh bin/* && \
    chmod +x docker-entrypoint.sh bin/* && \
    mkdir -p tmp/pids storage

EXPOSE 3000

ENTRYPOINT ["./docker-entrypoint.sh"]
CMD ["bundle", "exec", "rails", "server", "-b", "0.0.0.0", "-p", "3000"]
