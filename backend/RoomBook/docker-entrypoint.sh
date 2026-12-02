#!/bin/sh
set -e

rm -f /app/tmp/pids/server.pid

echo "==> Preparing database (create/migrate)..."
bundle exec rails db:prepare

if [ "$AUTO_SEED" = "true" ]; then
  USER_COUNT=$(bundle exec rails runner "puts User.count" 2>/dev/null | tail -n 1)
  if [ "$USER_COUNT" = "0" ]; then
    echo "==> Database is empty, running db:seed..."
    bundle exec rails db:seed
  fi
fi

echo "==> Starting Rails server..."
exec "$@"
