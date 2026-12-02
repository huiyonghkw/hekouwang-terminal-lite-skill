#!/bin/bash
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/hkw-terminal-tx-test.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
FAKE_HOME="$TMP/home"
export HKW_TRANSACTION_ROOT="$TMP/store"

ACTIVE="$FAKE_HOME/Library/Application Support/iTerm2/DynamicProfiles/hekouwang-active-theme.json"
CURRENT="$FAKE_HOME/.config/hekouwang-terminal/current"
THEME_STATE="$FAKE_HOME/.config/hekouwang-terminal/theme"
mkdir -p "$(dirname "$ACTIVE")" "$CURRENT"
printf 'before\n' > "$ACTIVE"
printf 'nested-before\n' > "$CURRENT/nested"
printf '%s\n' "$ACTIVE" "$CURRENT" "$THEME_STATE" > "$TMP/paths"

TX="$(HOME="$FAKE_HOME" python3 "$ROOT/lib/transaction.py" snapshot --label test --paths "$TMP/paths")"
printf 'after\n' > "$ACTIVE"
printf 'nested-after\n' > "$CURRENT/nested"
printf 'created\n' > "$THEME_STATE"
HOME="$FAKE_HOME" python3 "$ROOT/lib/transaction.py" rollback "$TX" >/dev/null

[ "$(cat "$ACTIVE")" = "before" ]
[ "$(cat "$CURRENT/nested")" = "nested-before" ]
[ ! -e "$THEME_STATE" ]

PRODUCT="$TMP/product"
mkdir -p "$PRODUCT/config/themes" "$PRODUCT/docs"
printf 'theme-before\n' > "$PRODUCT/config/themes/theme.json"
printf 'doc-before\n' > "$PRODUCT/docs/manual.md"
printf '%s\n' "$PRODUCT/config/themes" "$PRODUCT/docs/manual.md" > "$TMP/product-paths"
PRODUCT_TX="$(HOME="$FAKE_HOME" python3 "$ROOT/lib/transaction.py" snapshot \
  --label paid-update:test --paths "$TMP/product-paths" --product-root "$PRODUCT")"
printf 'theme-after\n' > "$PRODUCT/config/themes/theme.json"
printf 'doc-after\n' > "$PRODUCT/docs/manual.md"
HOME="$FAKE_HOME" python3 "$ROOT/lib/transaction.py" rollback "$PRODUCT_TX" --product-root "$PRODUCT" >/dev/null
[ "$(cat "$PRODUCT/config/themes/theme.json")" = "theme-before" ]
[ "$(cat "$PRODUCT/docs/manual.md")" = "doc-before" ]

printf 'protected\n' > "$ACTIVE"
python3 - "$TX/manifest.json" "$FAKE_HOME/.zshrc" <<'PY'
import json, sys
path, outside = sys.argv[1:]
manifest = json.load(open(path, encoding="utf-8"))
manifest["entries"].append({"path": outside, "kind": "missing", "copy": None})
json.dump(manifest, open(path, "w", encoding="utf-8"))
PY
if HOME="$FAKE_HOME" python3 "$ROOT/lib/transaction.py" rollback "$TX" >/dev/null 2>&1; then
  echo "transaction test accepted an out-of-whitelist rollback path" >&2
  exit 1
fi
[ "$(cat "$ACTIVE")" = "protected" ]

printf 'wrong\n' > "$ACTIVE"
if [ "$(cat "$ACTIVE")" = "before" ]; then
  echo "transaction test cannot distinguish before from wrong" >&2
  exit 1
fi
export HKW_TRANSACTION_ROOT="$TMP/store-retention"
for _ in 1 2 3 4 5 6; do
  HOME="$FAKE_HOME" python3 "$ROOT/lib/transaction.py" snapshot --label retention --paths "$TMP/paths" >/dev/null
done
[ "$(find "$HKW_TRANSACTION_ROOT" -type f -name manifest.json | wc -l | tr -d ' ')" = "6" ]

printf 'transaction: ok\n'
