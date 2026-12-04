#!/bin/bash
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/hkw-terminal-pro-install-test.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

PRODUCT="$TMP/product"
FAKE_HOME="$TMP/home"
LOG="$TMP/log"
STORE="$TMP/transactions"
VALID_ZIP="$TMP/pro.zip"
INVALID_ZIP="$TMP/not-pro.zip"
ACTIVE="$FAKE_HOME/Library/Application Support/iTerm2/DynamicProfiles/hekouwang-active-theme.json"
RUNTIME="$FAKE_HOME/.config/hekouwang-terminal"

fail() { printf 'pro-install: %s\n' "$*" >&2; exit 1; }
assert_content() {
  [ -f "$1" ] || fail "missing file: $1"
  [ "$(cat "$1")" = "$2" ] || fail "unexpected content in $1: $(cat "$1")"
}
assert_missing() { [ ! -e "$1" ] || fail "path should not exist: $1"; }

python3 - "$VALID_ZIP" "$INVALID_ZIP" <<'PY'
import sys, zipfile
valid, invalid = sys.argv[1:]
with zipfile.ZipFile(valid, "w") as z:
    z.writestr("VERSION", "2.0.0\n")
    z.writestr("config/themes/palettes/brand.py", "BRAND = True\n")
    z.writestr("config/themes/generators/pro.py", "PRO = True\n")
    z.writestr("config/themes/_apply_pro.sh", "# fake Pro apply module\n")
    z.writestr("pro-payload.txt", "new-payload\n")
with zipfile.ZipFile(invalid, "w") as z:
    z.writestr("VERSION", "2.0.0\n")
    z.writestr("config/themes/palettes/community.py", "COMMUNITY = True\n")
PY

reset_case() {
  rm -rf "$PRODUCT" "$FAKE_HOME" "$LOG" "$STORE" "$TMP/tmp"
  mkdir -p "$PRODUCT/scripts" "$PRODUCT/lib/i18n/en" "$PRODUCT/lib/i18n/zh" \
    "$PRODUCT/config/themes" "$FAKE_HOME" "$LOG" "$TMP/tmp" "$TMP/bin"
  cp "$ROOT/scripts/unlock.sh" "$PRODUCT/scripts/"
  cp "$ROOT/lib/i18n.sh" "$ROOT/lib/aliases.sh" "$ROOT/lib/transaction.sh" \
    "$ROOT/lib/transaction.py" "$ROOT/lib/links.sh" "$PRODUCT/lib/"
  cp "$ROOT/lib/i18n/en/common.sh" "$ROOT/lib/i18n/en/unlock.sh" "$PRODUCT/lib/i18n/en/"
  cp "$ROOT/lib/i18n/zh/common.sh" "$ROOT/lib/i18n/zh/unlock.sh" "$PRODUCT/lib/i18n/zh/"
  printf '2.0.0\n' > "$PRODUCT/VERSION"
  cat > "$PRODUCT/config/themes/_generate.py" <<'PY'
import os
from pathlib import Path
root = Path(__file__).resolve().parent
with open(Path(os.environ["TEST_LOG"]) / "generator", "a", encoding="utf-8") as f:
    f.write("generated\n")
(root / "ember.json").write_text('{"theme":"generated"}\n', encoding="utf-8")
if os.environ.get("FAKE_SKIP_ECOSYSTEM") != "1":
    (root / "ecosystem/ember").mkdir(parents=True, exist_ok=True)
    (root / "ecosystem/ember/colors.sh").write_text("generated-colors\n", encoding="utf-8")
PY
  cat > "$PRODUCT/scripts/theme.sh" <<'SH'
#!/bin/bash
set -eu
theme="$1"
printf '%s\n' "$theme" >> "$TEST_LOG/theme"
active="$HOME/Library/Application Support/iTerm2/DynamicProfiles/hekouwang-active-theme.json"
mkdir -p "$(dirname "$active")" "$HOME/.config/hekouwang-terminal/current"
cp "$(cd "$(dirname "$0")/.." && pwd)/config/themes/$theme.json" "$active"
printf '%s\n' "$theme" > "$HOME/.config/hekouwang-terminal/theme"
printf 'deployed-colors\n' > "$HOME/.config/hekouwang-terminal/current/colors.sh"
SH
  cat > "$PRODUCT/scripts/doctor.sh" <<'SH'
#!/bin/bash
printf '%s\n' "$*" >> "$TEST_LOG/doctor"
printf 'fake doctor report\n'
exit "${FAKE_DOCTOR_RC:-0}"
SH
  chmod +x "$PRODUCT/scripts/unlock.sh" "$PRODUCT/scripts/theme.sh" "$PRODUCT/scripts/doctor.sh"
  for stub in defaults tmux; do
    printf '#!/bin/sh\nexit 1\n' > "$TMP/bin/$stub"
    chmod +x "$TMP/bin/$stub"
  done
}

run_unlock() {
  env HOME="$FAKE_HOME" XDG_CONFIG_HOME="$FAKE_HOME/.config" \
    HKW_TRANSACTION_ROOT="$STORE" HKW_LANG=en TEST_LOG="$LOG" \
    FAKE_DOCTOR_RC="${FAKE_DOCTOR_RC:-0}" FAKE_SKIP_ECOSYSTEM="${FAKE_SKIP_ECOSYSTEM:-0}" \
    TMPDIR="$TMP/tmp" PATH="$TMP/bin:/usr/bin:/bin" \
    "$PRODUCT/scripts/unlock.sh" "$@"
}

reset_case
run_unlock --help > "$TMP/help.out"
grep -qF 'hkw pro install <zip> --dry-run' "$TMP/help.out" || fail "help does not use the hkw pro install entry"
grep -qF 'hkw pro rollback' "$TMP/help.out" || fail "help does not expose hkw pro rollback"
run_unlock --lang zh --help > "$TMP/help-zh.out"
grep -qF '回滚本次 Pro' "$PRODUCT/lib/i18n/zh/unlock.sh" || fail "Chinese rollback receipt is missing"
grep -qF 'hkw pro rollback' "$TMP/help-zh.out" || fail "Chinese help does not expose hkw pro rollback"

reset_case
run_unlock "$VALID_ZIP" --dry-run > "$TMP/dry.out"
grep -qF 'doctor --status' "$TMP/dry.out" || fail "dry-run omits doctor acceptance"
grep -qF 'hkw pro install <zip>' "$TMP/dry.out" || fail "dry-run omits the CLI entry"
if grep -qF 'python3 _generate.py' "$TMP/dry.out"; then
  fail "dry-run still teaches users to run the generator"
fi
assert_missing "$PRODUCT/config/themes/palettes/brand.py"
assert_missing "$LOG/generator"
assert_missing "$LOG/theme"
assert_missing "$LOG/doctor"

reset_case
if run_unlock "$INVALID_ZIP" > "$TMP/invalid.out" 2>&1; then
  fail "archive without the Pro marker was accepted"
fi
grep -qF 'does not look like' "$TMP/invalid.out" || fail "missing-marker failure is unclear"
assert_missing "$LOG/generator"
assert_missing "$PRODUCT/config/themes/palettes/community.py"

reset_case
run_unlock "$VALID_ZIP" > "$TMP/success.out"
assert_content "$PRODUCT/config/themes/palettes/brand.py" 'BRAND = True'
assert_content "$PRODUCT/pro-payload.txt" 'new-payload'
assert_content "$ACTIVE" '{"theme":"generated"}'
assert_content "$RUNTIME/theme" 'ember'
assert_content "$RUNTIME/current/colors.sh" 'deployed-colors'
assert_content "$LOG/theme" 'ember'
assert_content "$LOG/doctor" '--status'
grep -qF 'Pro modules and generated theme files are present' "$TMP/success.out" \
  || fail "targeted Pro product acceptance did not run"
grep -qF 'Pro deployment is present for theme ember' "$TMP/success.out" \
  || fail "targeted Pro deployment acceptance did not run"
grep -qF 'hkw pro rollback' "$TMP/success.out" || fail "success receipt omits rollback"
run_unlock --rollback > "$TMP/rollback.out"
assert_missing "$PRODUCT/config/themes/palettes/brand.py"
assert_missing "$PRODUCT/config/themes/ember.json"
assert_missing "$PRODUCT/pro-payload.txt"
assert_missing "$ACTIVE"
assert_missing "$RUNTIME/theme"
assert_missing "$RUNTIME/current/colors.sh"

reset_case
mkdir -p "$(dirname "$ACTIVE")" "$RUNTIME/current"
printf 'before-active\n' > "$ACTIVE"
printf 'before-colors\n' > "$RUNTIME/current/colors.sh"
printf 'tokyo-night\n' > "$RUNTIME/theme"
set +e
FAKE_DOCTOR_RC=23 run_unlock "$VALID_ZIP" > "$TMP/doctor-fail.out" 2>&1
rc=$?
set -e
[ "$rc" = "23" ] || fail "doctor exit code was swallowed: $rc"
grep -qF 'after the Pro checks passed' "$TMP/doctor-fail.out" \
  || fail "doctor failure was misreported as missing Pro files"
grep -qF 'restored the pre-update product and deployment files automatically' "$TMP/doctor-fail.out" \
  || fail "doctor failure did not report automatic rollback"
assert_missing "$PRODUCT/config/themes/palettes/brand.py"
assert_missing "$PRODUCT/config/themes/ember.json"
assert_missing "$PRODUCT/pro-payload.txt"
assert_content "$ACTIVE" 'before-active'
assert_content "$RUNTIME/theme" 'tokyo-night'
assert_content "$RUNTIME/current/colors.sh" 'before-colors'

reset_case
printf 'before-payload\n' > "$PRODUCT/pro-payload.txt"
set +e
FAKE_SKIP_ECOSYSTEM=1 run_unlock "$VALID_ZIP" > "$TMP/pro-fail.out" 2>&1
rc=$?
set -e
[ "$rc" = "1" ] || fail "missing generated Pro output was accepted: $rc"
grep -qF 'config/themes/ecosystem/ember/colors.sh' "$TMP/pro-fail.out" \
  || fail "missing generated Pro output was not identified"
assert_content "$PRODUCT/pro-payload.txt" 'before-payload'
assert_missing "$PRODUCT/config/themes/palettes/brand.py"
assert_missing "$PRODUCT/config/themes/ember.json"
assert_missing "$LOG/theme"
assert_missing "$LOG/doctor"

reset_case
run_unlock "$VALID_ZIP" --no-apply > "$TMP/no-apply.out"
assert_content "$PRODUCT/config/themes/palettes/brand.py" 'BRAND = True'
assert_content "$LOG/doctor" '--status'
assert_missing "$LOG/theme"
assert_missing "$ACTIVE"
grep -qF 'theme deployment was skipped as requested' "$TMP/no-apply.out" \
  || fail "--no-apply receipt is unclear"
grep -qF 'hkw pro rollback' "$TMP/no-apply.out" || fail "--no-apply receipt omits rollback"

reset_case
printf '3.0.0\n' > "$PRODUCT/VERSION"
if run_unlock "$VALID_ZIP" --no-apply > "$TMP/downgrade.out" 2>&1; then
  fail "downgrade was accepted without --allow-downgrade"
fi
assert_missing "$LOG/generator"
run_unlock "$VALID_ZIP" --no-apply --allow-downgrade > "$TMP/allow-downgrade.out"
assert_content "$PRODUCT/VERSION" '2.0.0'
assert_content "$LOG/doctor" '--status'

printf 'pro-install: ok\n'
