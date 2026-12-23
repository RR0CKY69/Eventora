#!/usr/bin/env bash
# Builds the Eventora Flutter web app on Vercel.
# Flutter is not preinstalled on Vercel, so the SDK is fetched into the
# (gitignored) .flutter-sdk folder and cached by Vercel's build cache when possible.
set -euo pipefail

FLUTTER_DIR="$PWD/.flutter-sdk"
if [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
  echo "==> Installing Flutter (stable channel)..."
  git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi

export PATH="$FLUTTER_DIR/bin:$PATH"
flutter config --no-analytics >/dev/null 2>&1 || true
flutter --version

API_URL="${API_BASE_URL:-http://localhost:8080}"
echo "==> Building web app with API_URL=$API_URL"

flutter pub get
flutter build web --release --dart-define=API_URL="$API_URL"
