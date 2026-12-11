#!/usr/bin/env bash
# Run the HearMe mobile app.
#
#   ./run.sh                 iOS simulator, local backend (env/dev.json)
#   ./run.sh ios prod        iOS simulator, deployed backend (env/prod.json)
#   ./run.sh android         Android emulator, local backend (env/dev-android.json)
#   ./run.sh web             Chrome (staff dashboard), local backend
#   ./run.sh ios dev --api   also start the Next.js backend on :3100 first
#   ./run.sh apk             release APK for testers, deployed backend (env/prod.json)
#
# Usage: ./run.sh [ios|android|web|apk] [dev|prod] [--api]
set -euo pipefail

cd "$(dirname "$0")"

TARGET="${1:-ios}"
ENV_NAME="${2:-dev}"
START_API=false
for arg in "$@"; do [[ "$arg" == "--api" ]] && START_API=true; done
[[ "$ENV_NAME" == --* ]] && ENV_NAME=dev

# Flutter: fvm if installed, else the fvm-managed stable SDK.
if command -v fvm >/dev/null 2>&1; then
  FLUTTER=(fvm flutter)
else
  FLUTTER=("$HOME/fvm/versions/stable/bin/flutter")
fi

case "$TARGET" in
  apk)
    # Testers' phones cannot reach localhost, so the APK always talks to the deployed backend.
    "${FLUTTER[@]}" build apk --release --dart-define-from-file=env/prod.json
    echo "APK: $(pwd)/build/app/outputs/flutter-apk/app-release.apk"
    exit 0
    ;;
  ios)
    DEVICE_NAME="iPhone 17 Pro"
    if ! xcrun simctl list devices booted | grep -q "Booted"; then
      echo "Booting simulator: $DEVICE_NAME"
      xcrun simctl boot "$DEVICE_NAME" 2>/dev/null || true
    fi
    open -a Simulator
    DEVICE=(-d "$(xcrun simctl list devices booted | grep -Eo '[0-9A-F-]{36}' | head -1)")
    ;;
  android)
    DEVICE=()
    [[ "$ENV_NAME" == dev ]] && ENV_NAME=dev-android
    ;;
  web)
    DEVICE=(-d chrome)
    ;;
  *)
    echo "Unknown target '$TARGET'. Use ios, android, web or apk." >&2
    exit 1
    ;;
esac

ENV_FILE="env/$ENV_NAME.json"
[[ -f "$ENV_FILE" ]] || { echo "Missing $ENV_FILE" >&2; exit 1; }

# Local backend (only for dev). Stopped again when the app exits.
if $START_API && [[ "$ENV_NAME" != prod ]]; then
  if lsof -iTCP:3100 -sTCP:LISTEN >/dev/null 2>&1; then
    echo "Backend already running on :3100"
  else
    echo "Starting backend on :3100"
    (cd ../back-end && npm run dev) &
    API_PID=$!
    trap 'kill "$API_PID" 2>/dev/null || true' EXIT
    sleep 5
  fi
fi

echo "Target: $TARGET | env: $ENV_NAME ($(grep API_URL "$ENV_FILE" | tr -d ' ,"'))"
"${FLUTTER[@]}" pub get
"${FLUTTER[@]}" run "${DEVICE[@]}" --dart-define-from-file="$ENV_FILE"
