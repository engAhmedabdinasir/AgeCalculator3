#!/usr/bin/env bash
set -euo pipefail

if [ -z "${SUPABASE_URL:-}" ] || [ -z "${SUPABASE_ANON_KEY:-}" ]; then
  echo "Error: SUPABASE_URL and SUPABASE_ANON_KEY environment variables must be set in Vercel." >&2
  exit 1
fi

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
