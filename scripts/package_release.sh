#!/usr/bin/env bash
# Build Kotlin release APK + rename + ZIP into dist/ (gitignored).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

# Prefer JDK 17 if configured via gradle.properties / JAVA_HOME.
if [[ -z "${JAVA_HOME:-}" ]] && [[ -f gradle.properties ]]; then
  GH="$(sed -n 's/^org.gradle.java.home=//p' gradle.properties | head -1)"
  if [[ -n "$GH" && -d "$GH" ]]; then
    export JAVA_HOME="$GH"
  fi
fi

./gradlew :app:assembleRelease

# Resolve basename / version from .env (fallback defaults).
eval "$(python3 - <<'PY'
from pathlib import Path
vals = {
  'APP_APK_BASENAME': 'wardriving_rf_village_mx',
  'APP_VERSION_NAME': '0.1.2',
}
env = Path('.env')
if env.exists():
  for line in env.read_text().splitlines():
    line=line.strip()
    if not line or line.startswith('#') or '=' not in line: continue
    k,v=line.split('=',1)
    if k in vals: vals[k]=v.strip()
print(f"BASENAME={vals['APP_APK_BASENAME']!r}")
print(f"VERSION={vals['APP_VERSION_NAME']!r}")
PY
)"

APK_SRC="$(ls -1 app/build/outputs/apk/release/*-release.apk | head -1)"
DIST="$ROOT/dist"
mkdir -p "$DIST"
OUT_APK="$DIST/${BASENAME}-release.apk"
cp -f "$APK_SRC" "$OUT_APK"
ZIP_NAME="wardriving_v${VERSION}.zip"
rm -f "$DIST/$ZIP_NAME"
(
  cd "$DIST"
  zip -9 -j "$ZIP_NAME" "$(basename "$OUT_APK")"
)
ls -lh "$OUT_APK" "$DIST/$ZIP_NAME"
echo "OK: $OUT_APK"
