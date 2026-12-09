#!/usr/bin/env bash
# Run directly from the external drive, without copying the project to the Mac.
set -euo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"

BUILD=true
HOT=false
DEVICE_ID=""
for arg in "$@"; do
  case "$arg" in
    --no-build) BUILD=false ;;
    --hot) HOT=true ;;
    --*) printf 'Bilinmeyen seçenek: %s\n' "$arg" >&2; exit 1 ;;
    *)
      if [[ -n "$DEVICE_ID" ]]; then
        printf '%s\n' 'Yalnızca bir simülatör kimliği verebilirsiniz.' >&2
        exit 1
      fi
      DEVICE_ID="$arg"
      ;;
  esac
done

if [[ "$HOT" == true ]]; then
  # Device discovery creates/deletes small directories that are unreliable on
  # exFAT. Keep system temp local; redirect the large compiler output separately.
  export TMPDIR="$(getconf DARWIN_USER_TEMP_DIR 2>/dev/null || printf '/private/tmp')"
  HOT_OUTPUT="$ROOT/.local-assistant/flutter-hot/app.dill"
  mkdir -p "$(dirname -- "$HOT_OUTPUT")"
fi

if [[ -z "$DEVICE_ID" ]]; then
  DEVICE_ID=$(xcrun simctl list devices booted --json | python3 -c '
import json, sys
devices = json.load(sys.stdin)["devices"]
print(next((d["udid"] for group in devices.values() for d in group if d["state"] == "Booted"), ""))
')
fi
if [[ -z "$DEVICE_ID" ]]; then
  printf '%s\n' 'Önce Simulator uygulamasından bir iPhone başlatın.' >&2
  exit 1
fi

if [[ "$BUILD" == true ]]; then
  # Flutter can mistake AppleDouble metadata for CocoaPods configuration files.
  if [[ -d ios/Pods ]]; then
    find ios/Pods -type f -name '._*' -delete
  fi
  flutter build ios --simulator --debug
fi

APP="$ROOT/build/ios/iphonesimulator/Runner.app"
if [[ ! -d "$APP" ]]; then
  printf '%s\n' 'Derleme bulunamadı. bash tool/run_ios.sh komutunu --no-build olmadan çalıştırın.' >&2
  exit 1
fi

# Clean AFTER building, including nested names such as ._._WordlyWidget.appex.
find "$APP" -type f -name '._*' -delete

# Reject incomplete cached frameworks before invoking the simulator installer.
for framework in "$APP"/Frameworks/*.framework; do
  [[ -d "$framework" ]] || continue
  if [[ ! -f "$framework/Info.plist" ]]; then
    printf 'Hazır uygulama paketi eksik: %s/Info.plist bulunamadı.\n' "$framework" >&2
    printf '%s\n' 'Derleme çıktısının onarılması veya yeniden oluşturulması gerekiyor.' >&2
    exit 1
  fi
  executable=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$framework/Info.plist")
  if [[ ! -f "$framework/$executable" ]]; then
    printf 'Hazır uygulama paketi eksik: %s/%s bulunamadı.\n' "$framework" "$executable" >&2
    exit 1
  fi
done

if [[ "$HOT" == true ]]; then
  # Flutter discovers the VM service from launch logs and owns the reload session.
  # The prebuilt, cleaned bundle avoids installing AppleDouble metadata files.
  exec flutter run --debug -d "$DEVICE_ID" --use-application-binary "$APP" \
    --output-dill "$HOT_OUTPUT"
fi

# Launch the existing debug bundle directly. `flutter run` starts a Dart compiler
# even with --use-application-binary and writes another large app.dill to macOS temp.
BUNDLE_ID=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$APP/Info.plist")
xcrun simctl install "$DEVICE_ID" "$APP"
exec xcrun simctl launch --console --terminate-running-process "$DEVICE_ID" "$BUNDLE_ID" \
  --enable-dart-profiling --enable-checked-mode --verify-entry-points
