#!/bin/bash
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/hkw-terminal-safety-test.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
FAKE_HOME="$TMP/home"
mkdir -p "$FAKE_HOME/.config/hekouwang-terminal" "$FAKE_HOME/.config/ghostty" "$TMP/bin"
for stub in defaults tmux brew zsh; do
  printf '#!/bin/sh\nexit 1\n' > "$TMP/bin/$stub"
  chmod +x "$TMP/bin/$stub"
done
printf '#!/bin/sh\nexit 0\n' > "$TMP/bin/zsh"
chmod +x "$TMP/bin/zsh"

printf 'legacy\n' > "$FAKE_HOME/.zshrc.bak.20200101000000"
printf 'custom = true\n' > "$FAKE_HOME/.config/ghostty/config"
printf 'formula:example\n' > "$FAKE_HOME/.config/hekouwang-terminal/installed-brew.txt"
python3 - "$FAKE_HOME" "$TMP/before.json" <<'PY'
import hashlib, json, pathlib, sys
root = pathlib.Path(sys.argv[1])
data = {str(p.relative_to(root)): hashlib.sha256(p.read_bytes()).hexdigest()
        for p in root.rglob("*") if p.is_file()}
pathlib.Path(sys.argv[2]).write_text(json.dumps(data, sort_keys=True))
PY
HOME="$FAKE_HOME" PATH="$TMP/bin:/usr/bin:/bin" ITERM_SESSION_ID= LC_TERMINAL= TERM_PROGRAM=unknown \
  "$ROOT/scripts/uninstall.sh" --dry-run --yes >/dev/null
python3 - "$FAKE_HOME" "$TMP/after.json" <<'PY'
import hashlib, json, pathlib, sys
root = pathlib.Path(sys.argv[1])
data = {str(p.relative_to(root)): hashlib.sha256(p.read_bytes()).hexdigest()
        for p in root.rglob("*") if p.is_file()}
pathlib.Path(sys.argv[2]).write_text(json.dumps(data, sort_keys=True))
PY
cmp "$TMP/before.json" "$TMP/after.json" >/dev/null || {
  echo "safety: uninstall --dry-run changed files" >&2
  exit 1
}

KEY_HOME="$TMP/keymap-home"
mkdir -p "$KEY_HOME/bin" "$KEY_HOME/.config/ghostty"
cat > "$KEY_HOME/bin/defaults" <<'EOF'
#!/bin/sh
case "${1:-}" in
  export) cat "$HOME/defaults.plist" ;;
  import) cat > "$HOME/defaults.plist" ;;
  read) exit 1 ;;
  *) exit 0 ;;
esac
EOF
for stub in brew pgrep ps tmux; do
  printf '#!/bin/sh\nexit 1\n' > "$KEY_HOME/bin/$stub"
  chmod +x "$KEY_HOME/bin/$stub"
done
chmod +x "$KEY_HOME/bin/defaults"
python3 - "$ROOT/config/keymap.json" "$KEY_HOME/defaults.plist" <<'PY'
import json, plistlib, sys
expected = json.load(open(sys.argv[1], encoding="utf-8"))["GlobalKeyMap"]
keymap = {
    "0xd-0x20000": expected["0xd-0x20000"],
    "0xd-0x20000-0x24": "{ Action = 99; Text = \"custom\"; Version = 1; }",
    "custom-mapping": "{ Action = 42; Text = \"keep\"; Version = 1; }",
}
with open(sys.argv[2], "wb") as f:
    plistlib.dump({
        "GlobalKeyMap": keymap,
        "TabStyleWithAutomaticOption": 5,
        "UseBorder": False,
        "HideTab": False,
        "UnrelatedPreference": "keep",
    }, f)
PY
HOME="$KEY_HOME" PATH="$KEY_HOME/bin:/usr/bin:/bin" ITERM_SESSION_ID= LC_TERMINAL= TERM_PROGRAM=unknown HKW_LANG=en \
  "$ROOT/scripts/uninstall.sh" --yes >/dev/null
python3 - "$KEY_HOME/defaults.plist" <<'PY'
import plistlib, sys
with open(sys.argv[1], "rb") as f:
    preferences = plistlib.load(f)
keymap = preferences["GlobalKeyMap"]
assert "0xd-0x20000" not in keymap, "owned mapping was not removed"
assert "0xd-0x20000-0x24" in keymap, "customized mapping was deleted"
assert "custom-mapping" in keymap, "unrelated mapping was deleted"
assert "TabStyleWithAutomaticOption" not in preferences, "unchanged owned preference was not removed"
assert "UseBorder" not in preferences, "unchanged owned preference was not removed"
assert preferences["HideTab"] is False, "customized preference was deleted"
assert preferences["UnrelatedPreference"] == "keep", "unrelated preference was deleted"
PY

cat > "$FAKE_HOME/.zshrc" <<'EOF'
source "$ZSH/oh-my-zsh.sh"
export BAT_THEME=personal-theme
plugins=(git custom-plugin)
[ -f ~/.zshrc.local ] && source ~/.zshrc.local
test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh" && alias compound=keep
alias personal='printf personal'
touch "$HOME/migration-executed"
EOF
HOME="$FAKE_HOME" PATH="$TMP/bin:/usr/bin:/bin" HKW_LANG=en \
  "$ROOT/scripts/migrate.sh" --apply >/dev/null
grep -qF 'export BAT_THEME=personal-theme' "$FAKE_HOME/.zshrc.local"
grep -qF 'source "$ZSH/oh-my-zsh.sh"' "$FAKE_HOME/.zshrc.local"
grep -qF "alias personal='printf personal'" "$FAKE_HOME/.zshrc.local"
grep -qF 'plugins=(git custom-plugin)' "$FAKE_HOME/.zshrc.local"
grep -qF 'alias compound=keep' "$FAKE_HOME/.zshrc.local"
if grep -qF 'source ~/.zshrc.local' "$FAKE_HOME/.zshrc.local"; then
  echo "safety: migration left a recursive .zshrc.local source" >&2
  exit 1
fi
[ ! -e "$FAKE_HOME/migration-executed" ] || {
  echo "safety: migration executed user shell configuration" >&2
  exit 1
}

RECURSIVE_HOME="$TMP/recursive-home"
mkdir -p "$RECURSIVE_HOME"
printf 'alias keep=1\n' > "$RECURSIVE_HOME/.zshrc"
printf '[ -f ~/.zshrc.local ] && source ~/.zshrc.local\n' > "$RECURSIVE_HOME/.zshrc.local"
if HOME="$RECURSIVE_HOME" PATH="$TMP/bin:/usr/bin:/bin" HKW_LANG=en \
  "$ROOT/scripts/migrate.sh" --apply >/dev/null 2>&1; then
  echo "safety: migration accepted an already recursive .zshrc.local" >&2
  exit 1
fi
[ "$(cat "$RECURSIVE_HOME/.zshrc")" = "alias keep=1" ]
grep -qF 'source ~/.zshrc.local' "$RECURSIVE_HOME/.zshrc.local"

COMPOUND_HOME="$TMP/compound-home"
mkdir -p "$COMPOUND_HOME"
printf '[ -f ~/.zshrc.local ] && source ~/.zshrc.local && export PERSONAL=1\n' > "$COMPOUND_HOME/.zshrc"
if HOME="$COMPOUND_HOME" PATH="$TMP/bin:/usr/bin:/bin" HKW_LANG=en \
  "$ROOT/scripts/migrate.sh" --apply >/dev/null 2>&1; then
  echo "safety: migration accepted a compound self-reference" >&2
  exit 1
fi
grep -qF 'export PERSONAL=1' "$COMPOUND_HOME/.zshrc"
[ ! -e "$COMPOUND_HOME/.zshrc.local" ]

ROLLBACK_HOME="$TMP/rollback-home"
mkdir -p "$ROLLBACK_HOME/bin"
printf 'alias keep=1\n' > "$ROLLBACK_HOME/.zshrc"
printf 'if [[\n' > "$ROLLBACK_HOME/.zshrc.local"
cat > "$ROLLBACK_HOME/bin/zsh" <<'EOF'
#!/bin/sh
if [ "${1:-}" = "-n" ] && [ "${2:-}" = "$HOME/.zshrc.local" ]; then exit 1; fi
exit 0
EOF
chmod +x "$ROLLBACK_HOME/bin/zsh"
if HOME="$ROLLBACK_HOME" PATH="$ROLLBACK_HOME/bin:/usr/bin:/bin" HKW_LANG=en \
  "$ROOT/scripts/migrate.sh" --apply >/dev/null 2>&1; then
  echo "safety: migration accepted invalid existing .zshrc.local syntax" >&2
  exit 1
fi
[ "$(cat "$ROLLBACK_HOME/.zshrc")" = "alias keep=1" ]
[ "$(cat "$ROLLBACK_HOME/.zshrc.local")" = "if [[" ]

printf 'touch "$HOME/doctor-executed"\n' > "$FAKE_HOME/.zshrc"
HOME="$FAKE_HOME" PATH="$TMP/bin:/usr/bin:/bin" HKW_LANG=en \
  "$ROOT/scripts/doctor.sh" --quiet >/dev/null 2>&1 || true
[ ! -e "$FAKE_HOME/doctor-executed" ] || {
  echo "safety: default doctor executed ~/.zshrc" >&2
  exit 1
}
HOME="$FAKE_HOME" PATH="$TMP/bin:/usr/bin:/bin" HKW_LANG=en \
  "$ROOT/scripts/doctor.sh" --profile --quiet >/dev/null 2>&1 || true
[ ! -e "$FAKE_HOME/doctor-executed" ] || {
  echo "safety: doctor --profile executed ~/.zshrc" >&2
  exit 1
}

if grep -Eq 'git clone|znap source' "$ROOT/config/zshrc.template" "$ROOT/config/zshrc.template.zh"; then
  echo "safety: shell startup can still download plugins" >&2
  exit 1
fi
if grep -q 'ghfast.top' "$ROOT/scripts/install.sh"; then
  echo "safety: installer still uses a third-party script proxy" >&2
  exit 1
fi
if grep -Eq '^export HOMEBREW_(BOTTLE_DOMAIN|API_DOMAIN|PIP_INDEX_URL)=' \
  "$ROOT/config/zshrc.template" "$ROOT/config/zshrc.template.zh"; then
  echo "safety: persistent shell config still enables package mirrors" >&2
  exit 1
fi

ROLLBACK_ACTIVE="$FAKE_HOME/Library/Application Support/iTerm2/DynamicProfiles/hekouwang-active-theme.json"
mkdir -p "$(dirname "$ROLLBACK_ACTIVE")"
printf 'before\n' > "$ROLLBACK_ACTIVE"
printf '%s\n' "$ROLLBACK_ACTIVE" > "$TMP/rollback-paths"
HOME="$FAKE_HOME" HKW_TRANSACTION_ROOT="$TMP/unlock-store" \
  python3 "$ROOT/lib/transaction.py" snapshot --label paid-update:test --paths "$TMP/rollback-paths" >/dev/null
printf 'after\n' > "$ROLLBACK_ACTIVE"
HOME="$FAKE_HOME" HKW_TRANSACTION_ROOT="$TMP/unlock-store" HKW_LANG=en \
  "$ROOT/scripts/unlock.sh" --rollback --dry-run >/dev/null
[ "$(cat "$ROLLBACK_ACTIVE")" = "after" ] || {
  echo "safety: unlock --rollback --dry-run changed files" >&2
  exit 1
}

OPTION_HOME="$TMP/option-home"
if HOME="$OPTION_HOME" XDG_CONFIG_HOME="$OPTION_HOME/.config" PATH="$TMP/bin:/usr/bin:/bin" \
  "$ROOT/scripts/theme.sh" tokyo-night --dry-run >/dev/null 2>&1; then
  echo "safety: theme accepted unknown --dry-run" >&2
  exit 1
fi
[ ! -e "$OPTION_HOME/.config/hekouwang-terminal" ] || {
  echo "safety: unknown theme option still created runtime state" >&2
  exit 1
}
if HOME="$OPTION_HOME" XDG_CONFIG_HOME="$OPTION_HOME/.config" PATH="$TMP/bin:/usr/bin:/bin" \
  "$ROOT/scripts/theme.sh" tokyo-night --font >/dev/null 2>&1; then
  echo "safety: theme accepted --font without a value" >&2
  exit 1
fi

printf 'personal-prompt\n' > "$FAKE_HOME/.config/starship.toml"
printf 'tokyo-night\n' > "$FAKE_HOME/.config/hekouwang-terminal/theme"
HOME="$FAKE_HOME" XDG_CONFIG_HOME="$FAKE_HOME/.config" BAT_CONFIG_DIR="$FAKE_HOME/.config/bat" \
  PATH="$TMP/bin:/usr/bin:/bin" HKW_LANG=en "$ROOT/scripts/sync.sh" --pull >"$TMP/sync.out" 2>&1 || {
  cat "$TMP/sync.out"
  exit 1
}
[ "$(cat "$FAKE_HOME/.config/starship.toml")" = "personal-prompt" ] || {
  echo "safety: sync replaced a customized starship config" >&2
  exit 1
}

EXPORT_KIT="$TMP/export-kit"
mkdir -p "$EXPORT_KIT/scripts"
cp "$ROOT/scripts/sync.sh" "$EXPORT_KIT/scripts/"
cp -R "$ROOT/lib" "$EXPORT_KIT/"
printf 'safe\n' > "$EXPORT_KIT/safe.txt"
printf 'outside-secret\n' > "$TMP/outside-secret.txt"
ln -s "$TMP/outside-secret.txt" "$EXPORT_KIT/outside-link"
git -C "$EXPORT_KIT" init -q
git -C "$EXPORT_KIT" add safe.txt outside-link
if HOME="$FAKE_HOME" HKW_LANG=en "$EXPORT_KIT/scripts/sync.sh" --export "$TMP/unsafe-export.zip" >/dev/null 2>&1; then
  echo "safety: sync export accepted an outside symlink" >&2
  exit 1
fi
[ ! -e "$TMP/unsafe-export.zip" ]
rm "$EXPORT_KIT/outside-link"
HOME="$FAKE_HOME" HKW_LANG=en "$EXPORT_KIT/scripts/sync.sh" --export "$TMP/safe-export.zip" >/dev/null
python3 - "$TMP/safe-export.zip" <<'PY'
import sys, zipfile
with zipfile.ZipFile(sys.argv[1]) as z:
    assert z.read("safe.txt") == b"safe\n"
    assert "outside-link" not in z.namelist()
PY

mkdir -p "$TMP/sweep/ecosystem/orphan" "$TMP/sweep/warp"
printf 'generated\n' > "$TMP/sweep/ecosystem/orphan/colors.sh"
printf 'personal\n' > "$TMP/sweep/ecosystem/orphan/custom.txt"
printf '{}\n' > "$TMP/sweep/orphan.json"
printf 'accent: red\n' > "$TMP/sweep/warp/personal.yaml"
printf '# Generated by config/themes/_generate.py\naccent: red\n' > "$TMP/sweep/warp/orphan.yaml"
python3 - "$ROOT" "$TMP/sweep" <<'PY'
import os, sys
root, work = sys.argv[1:]
sys.path.insert(0, os.path.join(root, "config/themes"))
import _generate
os.chdir(work)
_generate.sweep({}, True)
PY
[ -f "$TMP/sweep/ecosystem/orphan/custom.txt" ]
[ ! -e "$TMP/sweep/ecosystem/orphan/colors.sh" ]
[ ! -e "$TMP/sweep/orphan.json" ]
[ -f "$TMP/sweep/warp/personal.yaml" ]
[ ! -e "$TMP/sweep/warp/orphan.yaml" ]

(
  export HOME="$FAKE_HOME" HKW_BAK_DIR="$FAKE_HOME/backups"
  . "$ROOT/lib/bak.sh"
  date() { printf '20260101000000\n'; }
  printf 'first\n' > "$HOME/source"
  first="$(hkw_bak_copy "$HOME/source" zshrc)"
  printf 'second\n' > "$HOME/source"
  second="$(hkw_bak_copy "$HOME/source" zshrc)"
  [ "$first" != "$second" ]
  [ "$(cat "$first")" = "first" ]
  [ "$(cat "$second")" = "second" ]
)

printf 'safety: ok\n'
