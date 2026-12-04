#!/bin/bash
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/hkw-terminal-cli-test.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
KIT="$TMP/kit"
FAKE_HOME="$TMP/home"
LOG="$TMP/route.log"
mkdir -p "$KIT/bin" "$KIT/lib/i18n/en" "$KIT/lib/i18n/zh" \
  "$KIT/scripts" "$KIT/config/themes/palettes" \
  "$FAKE_HOME/.config/hekouwang-terminal" "$TMP/elsewhere"

cp "$ROOT/bin/hkw" "$KIT/bin/hkw"
cp "$ROOT/lib/cli_info.py" "$KIT/lib/cli_info.py"
cp "$ROOT/lib/i18n.sh" "$ROOT/lib/links.sh" "$KIT/lib/"
cp "$ROOT/lib/i18n/en/common.sh" "$ROOT/lib/i18n/en/hkw.sh" "$KIT/lib/i18n/en/"
cp "$ROOT/lib/i18n/zh/common.sh" "$ROOT/lib/i18n/zh/hkw.sh" "$KIT/lib/i18n/zh/"
chmod +x "$KIT/bin/hkw"
printf '9.8.7\n' > "$KIT/VERSION"
printf 'tokyo-night\n' > "$FAKE_HOME/.config/hekouwang-terminal/theme"
printf '{"Profiles":[{"Name":"Test Theme"}]}\n' > "$KIT/config/themes/tokyo-night.json"
printf '# test palette\n' > "$KIT/config/themes/palettes/community.py"

for name in theme doctor scene font workspace palette import sync install migrate update uninstall unlock; do
  cat > "$KIT/scripts/$name.sh" <<'EOF'
#!/bin/bash
printf '%s' "$(basename "$0")" > "$LOG"
for arg in "$@"; do printf '\t%s' "$arg" >> "$LOG"; done
printf '\n' >> "$LOG"
if [ "$(basename "$0")" = "doctor.sh" ] && [ "${1:-}" = "--status" ]; then
  printf '\033[2mstatus ok\033[0m\n'
fi
exit "${FAKE_DOCTOR_EXIT:-0}"
EOF
  chmod +x "$KIT/scripts/$name.sh"
done

run_hkw() {
  HOME="$FAKE_HOME" LOG="$LOG" HKW_LANG=en "$KIT/bin/hkw" "$@"
}

assert_route() {
  local expected="$1"
  shift
  run_hkw "$@" >/dev/null
  if [ "$(cat "$LOG")" != "$expected" ]; then
    printf 'cli route mismatch for %s\nexpected: %s\nactual:   %s\n' \
      "$*" "$expected" "$(cat "$LOG")" >&2
    exit 1
  fi
}

(
  cd "$TMP/elsewhere"
  HOME="$FAKE_HOME" "$KIT/bin/hkw" --help > "$TMP/help.out"
  HOME="$FAKE_HOME" "$KIT/bin/hkw" --version > "$TMP/version.out"
)
grep -q 'Usage:' "$TMP/help.out"
grep -q 'hkw workspace' "$TMP/help.out"
grep -q 'hkw palette' "$TMP/help.out"
grep -q 'hkw import' "$TMP/help.out"
[ "$(cat "$TMP/version.out")" = "9.8.7" ]
HOME="$FAKE_HOME" "$KIT/bin/hkw" --lang zh --help > "$TMP/help-zh.out"
grep -q '用法：' "$TMP/help-zh.out"
grep -q 'hkw workspace' "$TMP/help-zh.out"
grep -q 'hkw palette' "$TMP/help-zh.out"
grep -q 'hkw import' "$TMP/help-zh.out"
if HOME="$FAKE_HOME" HKW_LANG=zh "$KIT/bin/hkw" unknown > "$TMP/unknown.out" 2>&1; then
  echo 'cli: unknown command succeeded' >&2
  exit 1
fi
grep -q '未知命令' "$TMP/unknown.out"

run_hkw capabilities --json > "$TMP/capabilities.json"
python3 - "$TMP/capabilities.json" <<'PY'
import json, sys
with open(sys.argv[1], encoding="utf-8") as f:
    d = json.load(f)
assert d["schema_version"] == 1
assert d["product"] == "hekouwang-terminal"
assert d["product_slug"] == "hekouwang-terminal-lite-skill"
assert d["version"] == "9.8.7"
assert d["edition"] == "lite"
assert d["current_theme"] == "tokyo-night"
assert d["themes"] == ["tokyo-night"]
assert d["capabilities"]["theme"] is True
assert d["capabilities"]["multi_terminal"] is False
assert d["capabilities"]["follow_system"] is False
assert d["capabilities"]["toolchain"] is False
assert d["capabilities"]["scenes"] is False
assert d["capabilities"]["optical_font"] is False
assert d["capabilities"]["workspace"] is False
assert d["capabilities"]["palette"] is False
assert d["capabilities"]["import"] is False
assert d["targets"]["iterm2"] is True
assert d["targets"]["ghostty"] is False
assert d["targets"]["tabby"] is False
assert d["targets"]["cmux"] is False
assert d["commands"]["scene"] is False
assert d["commands"]["workspace"] is False
assert d["commands"]["palette"] is False
assert d["commands"]["import"] is False
PY
run_hkw capabilities > "$TMP/capabilities.out"
grep -q 'current_theme: tokyo-night' "$TMP/capabilities.out"
grep -q 'unavailable' "$TMP/capabilities.out"
if run_hkw capabilities --yaml > /dev/null 2>&1; then
  echo 'cli: capabilities accepted an unknown format' >&2
  exit 1
fi

assert_route $'theme.sh\t--list' theme list
assert_route $'theme.sh\t--preview\ttokyo-night' theme preview tokyo-night
assert_route $'theme.sh\t--plan\ttokyo-night' theme plan tokyo-night
assert_route $'theme.sh\ttokyo-night\t--p3' theme apply tokyo-night --p3 --lang zh
assert_route $'theme.sh\t--rollback' theme rollback
assert_route $'theme.sh\t--rollback\ttx-123' theme rollback tx-123
assert_route $'theme.sh\t--audit\t--gate' theme audit --gate
assert_route $'doctor.sh\t--parity' doctor --parity
assert_route $'sync.sh\t--check' sync --check
assert_route $'install.sh\t--dry-run' install --dry-run
assert_route $'migrate.sh\t--apply' migrate --apply
assert_route $'update.sh\t--check' update --check
assert_route $'uninstall.sh\t--dry-run' uninstall --dry-run
assert_route $'unlock.sh\t/tmp/example.zip\t--dry-run\t--no-apply' \
  pro install /tmp/example.zip --dry-run --no-apply
assert_route $'unlock.sh\t--rollback\t--dry-run' pro rollback --dry-run
if run_hkw theme apply > /dev/null 2>&1; then
  echo 'cli: theme apply accepted a missing name' >&2
  exit 1
fi

printf 'not-called\n' > "$LOG"
if run_hkw scene status > "$TMP/scene-gate.out" 2>&1; then
  echo 'cli: Lite scene gate returned success' >&2
  exit 1
fi
grep -q 'requires Pro' "$TMP/scene-gate.out"
[ "$(cat "$LOG")" = "not-called" ]
if run_hkw font status > "$TMP/font-gate.out" 2>&1; then
  echo 'cli: Lite font gate returned success' >&2
  exit 1
fi
grep -q 'requires Pro' "$TMP/font-gate.out"
[ "$(cat "$LOG")" = "not-called" ]
for feature in workspace palette import; do
  printf 'not-called\n' > "$LOG"
  if run_hkw "$feature" --list > "$TMP/$feature-gate.out" 2>&1; then
    echo "cli: Lite $feature gate returned success" >&2
    exit 1
  fi
  grep -q 'requires Pro' "$TMP/$feature-gate.out"
  [ "$(cat "$LOG")" = "not-called" ]
done

mkdir -p "$KIT/config/scenes" "$KIT/config/typography" "$KIT/config/themes/generators"
printf '# brand\n' > "$KIT/config/themes/palettes/brand.py"
printf '# pro generator\n' > "$KIT/config/themes/generators/pro.py"
printf '# pro apply\n' > "$KIT/config/themes/_apply_pro.sh"
printf '# scene engine\n' > "$KIT/config/scenes/_engine.py"
printf '# typography engine\n' > "$KIT/config/typography/_engine.py"
printf '# workspace engine\n' > "$KIT/config/themes/_workspace_pro.sh"
printf '# palette deriver\n' > "$KIT/config/themes/palettes/_derive.py"
printf '# theme importer\n' > "$KIT/config/themes/palettes/_import.py"
assert_route $'scene.sh\tstatus' scene status
assert_route $'font.sh\tstatus' font status
assert_route $'workspace.sh\tlist' workspace list
assert_route $'palette.sh\t--from\t#e08a5f\t--dry-run' palette --from '#e08a5f' --dry-run
assert_route $'import.sh\t--list' import --list
run_hkw capabilities --json > "$TMP/capabilities-pro.json"
python3 - "$TMP/capabilities-pro.json" <<'PY'
import json, sys
with open(sys.argv[1], encoding="utf-8") as f:
    d = json.load(f)
assert d["edition"] == "pro"
assert d["product_slug"] == "hekouwang-terminal-skill"
assert d["capabilities"]["multi_terminal"] is True
assert d["capabilities"]["follow_system"] is True
assert d["capabilities"]["toolchain"] is True
assert d["capabilities"]["scenes"] is True
assert d["capabilities"]["optical_font"] is True
assert d["capabilities"]["workspace"] is True
assert d["capabilities"]["palette"] is True
assert d["capabilities"]["import"] is True
assert d["commands"]["workspace"] is True
assert d["commands"]["palette"] is True
assert d["commands"]["import"] is True
assert d["targets"]["ghostty"] is True
assert d["targets"]["warp"] is True
assert d["targets"]["tabby"] is True
assert d["targets"]["cmux"] is True
assert d["targets"]["bat"] is True
PY

mv "$KIT/scripts/palette.sh" "$KIT/scripts/palette.sh.off"
mv "$KIT/config/themes/_apply_pro.sh" "$KIT/config/themes/_apply_pro.sh.off"
run_hkw capabilities --json > "$TMP/capabilities-partial.json"
python3 - "$TMP/capabilities-partial.json" <<'PY'
import json, sys
with open(sys.argv[1], encoding="utf-8") as f:
    d = json.load(f)
assert d["capabilities"]["palette"] is False
assert d["commands"]["palette"] is False
assert d["capabilities"]["multi_terminal"] is False
assert d["capabilities"]["follow_system"] is False
assert d["targets"]["tabby"] is False
assert d["targets"]["cmux"] is False
PY
if run_hkw palette --list > "$TMP/palette-script-gate.out" 2>&1; then
  echo 'cli: palette succeeded without its product script' >&2
  exit 1
fi
grep -q 'scripts/palette.sh' "$TMP/palette-script-gate.out"
mv "$KIT/scripts/palette.sh.off" "$KIT/scripts/palette.sh"
mv "$KIT/config/themes/_apply_pro.sh.off" "$KIT/config/themes/_apply_pro.sh"

run_hkw doctor --json > "$TMP/doctor.json"
python3 - "$TMP/doctor.json" <<'PY'
import json, sys
with open(sys.argv[1], encoding="utf-8") as f:
    d = json.load(f)
assert d["schema_version"] == 1
assert d["command"] == "doctor"
assert d["mode"] == "status"
assert d["read_only"] is True
assert d["ok"] is True
assert d["status"] == "passed"
assert d["exit_code"] == 0
assert d["checks"]["doctor_status"]["ok"] is True
assert d["current_theme"] == "tokyo-night"
assert d["state"]["current_theme"] == "tokyo-night"
assert "status ok" in d["stdout"]
assert "\x1b" not in d["stdout"]
PY
set +e
FAKE_DOCTOR_EXIT=7 run_hkw doctor --json > "$TMP/doctor-fail.json"
rc=$?
set -e
[ "$rc" -eq 7 ] || {
  echo "cli: doctor JSON changed exit code 7 to $rc" >&2
  exit 1
}
python3 - "$TMP/doctor-fail.json" <<'PY'
import json, sys
with open(sys.argv[1], encoding="utf-8") as f:
    d = json.load(f)
assert d["ok"] is False
assert d["status"] == "failed"
assert d["exit_code"] == 7
assert d["checks"]["doctor_status"]["ok"] is False
PY
if run_hkw doctor --json --fix > /dev/null 2>&1; then
  echo 'cli: doctor JSON accepted a write option' >&2
  exit 1
fi

printf 'cli: ok\n'
