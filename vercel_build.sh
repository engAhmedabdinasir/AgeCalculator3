#!/usr/bin/env bash
set -euo pipefail

sanitize_var() {
  local val="$1"
  local key="$2"
  val="${val#"$key="}"
  val="$(printf '%s' "$val" | tr -d "\"'\r\n" | xargs)"
  printf '%s' "$val"
}

SUPABASE_URL="$(sanitize_var "${SUPABASE_URL:-}" "SUPABASE_URL")"
SUPABASE_ANON_KEY="$(sanitize_var "${SUPABASE_ANON_KEY:-}" "SUPABASE_ANON_KEY")"

if [ -z "$SUPABASE_URL" ] || [ -z "$SUPABASE_ANON_KEY" ]; then
  echo "Error: SUPABASE_URL and SUPABASE_ANON_KEY environment variables must be set in Vercel." >&2
  exit 1
fi

if [[ "$SUPABASE_URL" != http://* && "$SUPABASE_URL" != https://* ]]; then
  SUPABASE_URL="https://$SUPABASE_URL"
fi

echo "Building web for Supabase URL: $SUPABASE_URL"

git config --global --add safe.directory "$(pwd)/flutter"

if [ ! -x "flutter/bin/flutter" ]; then
  rm -rf flutter
  git clone https://github.com/flutter/flutter.git --branch stable --depth 1
fi

export PATH="$PWD/flutter/bin:$PATH"
export CI=true

flutter config --no-analytics --enable-web
flutter pub get
flutter build web --release \
  --dart-define=SUPABASE_URL="$SUPABASE_URL" \
  --dart-define=SUPABASE_ANON_KEY="$SUPABASE_ANON_KEY"
