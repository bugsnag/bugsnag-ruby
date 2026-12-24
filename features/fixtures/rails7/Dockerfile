ARG RUBY_TEST_VERSION
FROM ruby:$RUBY_TEST_VERSION

# Debian 11 (bullseye, used by ruby:2.7) is end-of-life and its packages have moved to archive.debian.org
RUN if grep -q bullseye /etc/os-release; then \
      sed -i -e 's|deb.debian.org/debian-security|archive.debian.org/debian-security|' \
             -e 's|deb.debian.org/debian|archive.debian.org/debian|' /etc/apt/sources.list; \
    fi

RUN apt-get update && apt-get install -y gnupg

RUN curl -sS https://dl.yarnpkg.com/debian/pubkey.gpg | gpg --dearmor -o /usr/share/keyrings/yarn-archive-keyring.gpg
RUN echo "deb [signed-by=/usr/share/keyrings/yarn-archive-keyring.gpg] https://dl.yarnpkg.com/debian/ stable main" | tee /etc/apt/sources.list.d/yarn.list

RUN apt-get update && apt-get install -y nodejs yarn

WORKDIR /bugsnag
COPY temp-bugsnag-lib ./

WORKDIR /usr/src/app
COPY app/Gemfile /usr/src/app/
RUN bundle install

RUN cat Gemfile.lock

COPY app/ /usr/src/app

RUN bundle exec rake db:migrate

RUN bundle exec rake app:update:bin

CMD ["bundle", "exec", "bin/rails", "s", "-b", "0.0.0.0"]
