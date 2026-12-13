#!/bin/bash
set -euo pipefail

REPO_DIR="${GITHUB_WORKSPACE:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
DEV_SRC="$REPO_DIR/qm_b1_copile_230518"
RAMIPS=target/linux/ramips
BOARD_DIR="$RAMIPS/mt7621/base-files/etc/board.d"

sed -i -E '/^src-[^ ]+ +(qmodem|turboacc) /d' feeds.conf.default
cat >> feeds.conf.default <<'EOF'
src-git qmodem https://github.com/FUjr/QModem.git^5cc80e5f9fc218cd50bef9749dc7d0027e8b3072
src-git turboacc https://github.com/chenmozhijin/turboacc.git^530092c532839efb96e9f328d34dbf3adff4b557
EOF

cp "$DEV_SRC/mt7621_qm_b1.dts" "$RAMIPS/dts/"
if ! grep -qx 'define Device/qm_b1' "$RAMIPS/image/mt7621.mk"; then
  printf '\n' >> "$RAMIPS/image/mt7621.mk"
  cat "$DEV_SRC/mt7621.mk" >> "$RAMIPS/image/mt7621.mk"
fi

for script in 01_leds 02_network; do
  target="$BOARD_DIR/$script"
  if ! grep -q '^[[:space:]]*qm,b1)' "$target"; then
    sed -i '0,/case \$board in$/ { /case \$board in$/r '"$DEV_SRC/$script"'
    }' "$target"
  fi
  grep -q '^[[:space:]]*qm,b1)' "$target" || { echo "无法注入 $target" >&2; exit 1; }
  sh -n "$target"
done
