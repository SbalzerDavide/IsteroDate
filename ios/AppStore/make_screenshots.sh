#!/bin/zsh
# Genera gli screenshot grezzi per l'App Store Connect.
# Uso: ./make_screenshots.sh   (da qualsiasi cartella)
set -euo pipefail

HERE=${0:A:h}
PROJECT="$HERE/../UteroDate.xcodeproj"
OUT="$HERE/screenshots/raw"
DD="${TMPDIR:-/tmp}/uterodate-screens-dd"
BUNDLE=com.davidesbalzer.uterodate

# Dispositivi richiesti: iPhone 6.9" e iPad 13".
typeset -A DEVICES
DEVICES=(
  iphone69 "iPhone 18 Pro Max"
  ipad13   "iPad Pro 13-inch (M5)"
)

# Ultima mestruazione: 23 novembre 2026 (con "oggi" = inizio dicembre mostra
# una data passata, una consigliata e le alternative).
LAST_PERIOD=$(python3 -c "import time,datetime;print(time.mktime(datetime.datetime(2026,11,23,12).timetuple())-978307200)")

mkdir -p "$OUT"

xcodebuild build -project "$PROJECT" -scheme UteroDate -configuration Debug \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath "$DD" -quiet
APP="$DD/Build/Products/Debug-iphonesimulator/UteroDate.app"

shot() { # device-udid nome appearance [argomenti app...]
  local udid=$1 name=$2 appearance=$3; shift 3
  xcrun simctl ui "$udid" appearance "$appearance"
  xcrun simctl terminate "$udid" "$BUNDLE" 2>/dev/null || true
  xcrun simctl launch "$udid" "$BUNDLE" \
    -lastPeriod "$LAST_PERIOD" -cycleLength 28 -periodLength 5 \
    -AppleLanguages "(it)" -AppleLocale it_IT "$@" >/dev/null
  sleep 4
  xcrun simctl io "$udid" screenshot --type=png "$OUT/$name.png" >/dev/null
  echo "  ✓ $name"
}

for key in ${(k)DEVICES}; do
  device=${DEVICES[$key]}
  udid=$(xcrun simctl list devices available | grep -F "    $device (" | head -1 | sed -E 's/.*\(([0-9A-F-]{36})\).*/\1/')
  echo "→ $device ($udid)"
  xcrun simctl boot "$udid" 2>/dev/null || true
  xcrun simctl bootstatus "$udid" -b >/dev/null
  xcrun simctl status_bar "$udid" override --time "9:41" --dataNetwork wifi \
    --wifiMode active --wifiBars 3 --cellularMode active --cellularBars 4 \
    --batteryState charged --batteryLevel 100
  xcrun simctl install "$udid" "$APP"

  shot "$udid" "${key}-1-home"       light
  shot "$udid" "${key}-2-cicli"      light -scrollToCycle 2
  shot "$udid" "${key}-3-info"       light --show-info
  shot "$udid" "${key}-4-home-dark"  dark
  shot "$udid" "${key}-5-cicli-dark" dark  -scrollToCycle 3

  xcrun simctl ui "$udid" appearance light
  xcrun simctl status_bar "$udid" clear
done

echo "Screenshot salvati in $OUT"
