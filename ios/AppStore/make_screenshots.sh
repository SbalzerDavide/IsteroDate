#!/bin/zsh
# Genera gli screenshot grezzi per l'App Store Connect.
# Uso: ./make_screenshots.sh   (da qualsiasi cartella)
set -euo pipefail

HERE=${0:A:h}
PROJECT="$HERE/../UteroDate.xcodeproj"
OUT="$HERE/screenshots/raw"
DD="${TMPDIR:-/tmp}/uterodate-screens-dd"
BUNDLE=com.davidesbalzer.uterodate

# Dispositivi richiesti: iPhone 6.3" (1206×2622, quello che App Store Connect
# chiede oggi) e iPad 13".
typeset -A DEVICES
DEVICES=(
  iphone63 "iPhone 18 Pro"
  ipad13   "iPad Pro 13-inch (M5)"
)

# Lingue (sovrascrivibili: LANGS="it en" ./make_screenshots.sh) e relativi locale.
LANGS=(${=LANGS:-it en es fr de})
typeset -A LOCALES
LOCALES=(it it_IT en en_US es es_ES fr fr_FR de de_DE)

# Ultima mestruazione: 23 novembre 2026 (con "oggi" = inizio dicembre mostra
# una data passata, una consigliata e le alternative).
LAST_PERIOD=$(python3 -c "import time,datetime;print(time.mktime(datetime.datetime(2026,11,23,12).timetuple())-978307200)")


xcodebuild build -project "$PROJECT" -scheme UteroDate -configuration Debug \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath "$DD" -quiet
APP="$DD/Build/Products/Debug-iphonesimulator/UteroDate.app"

shot() { # device-udid lingua nome appearance [argomenti app...]
  local udid=$1 lang=$2 name=$3 appearance=$4; shift 4
  mkdir -p "$OUT/$lang"
  xcrun simctl ui "$udid" appearance "$appearance"
  xcrun simctl terminate "$udid" "$BUNDLE" 2>/dev/null || true
  xcrun simctl launch "$udid" "$BUNDLE" \
    -lastPeriod "$LAST_PERIOD" -cycleLength 28 -periodLength 5 \
    -AppleLanguages "($lang)" -AppleLocale "${LOCALES[$lang]}" --no-ads "$@" >/dev/null
  sleep 4
  xcrun simctl io "$udid" screenshot --type=png "$OUT/$lang/$name.png" >/dev/null
  echo "  ✓ $lang/$name"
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

  for lang in $LANGS; do
    shot "$udid" $lang "${key}-1-home"       light
    shot "$udid" $lang "${key}-2-cicli"      light -scrollToCycle 2
    shot "$udid" $lang "${key}-3-info"       light --show-info
    shot "$udid" $lang "${key}-4-home-dark"  dark
    shot "$udid" $lang "${key}-5-cicli-dark" dark  -scrollToCycle 3
  done

  xcrun simctl ui "$udid" appearance light
  xcrun simctl status_bar "$udid" clear
done

echo "Screenshot salvati in $OUT"
