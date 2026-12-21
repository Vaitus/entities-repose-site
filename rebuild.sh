#!/usr/bin/env bash
set -euo pipefail

SITE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GAME_DIR="$SITE_DIR/../entities-repose"

echo "Building WebAssembly from $GAME_DIR..."
(
  cd "$GAME_DIR"
  CARGO_PROFILE_RELEASE_OPT_LEVEL=s CARGO_PROFILE_RELEASE_STRIP=debuginfo \
    cargo +1.81.0 build --release --locked --target wasm32-unknown-unknown
  rm -rf target/web
  wasm-bindgen --target web --no-typescript --out-dir target/web \
    target/wasm32-unknown-unknown/release/charon.wasm
  cp target/web/charon.js "$SITE_DIR/dist/charon.js"
  gzip -n -6 -c target/web/charon_bg.wasm > "$SITE_DIR/dist/game.bin"
)

echo "Updated $SITE_DIR/dist/{charon.js,game.bin}"

if [[ "${1:-}" == "serve" || "${1:-}" == "--serve" ]]; then
  PORT="${2:-4173}"
  echo "Serving at http://localhost:$PORT (Ctrl+C to stop)"
  exec python3 -m http.server "$PORT" --bind 127.0.0.1 --directory "$SITE_DIR/dist"
fi
