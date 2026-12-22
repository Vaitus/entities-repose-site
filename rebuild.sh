#!/usr/bin/env bash
set -euo pipefail

SITE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GAME_DIR="$SITE_DIR/../entities-repose"

echo "Building WebAssembly from $GAME_DIR... (this takes a few minutes)"
(
  cd "$GAME_DIR"
  rustup target add wasm32-unknown-unknown --toolchain stable
  cargo +stable build --profile web --locked --target wasm32-unknown-unknown

  # wasm-bindgen has to match the version in Cargo.lock exactly, so keep a copy per version
  VERSION="$(grep -A1 '^name = "wasm-bindgen"$' Cargo.lock | sed -n 's/^version = "\(.*\)"$/\1/p')"
  TOOLS="$GAME_DIR/target/wasm-bindgen-$VERSION"
  if [[ ! -x "$TOOLS/bin/wasm-bindgen" ]]; then
    cargo +stable install wasm-bindgen-cli --version "$VERSION" --locked --root "$TOOLS"
  fi

  rm -rf target/web
  "$TOOLS/bin/wasm-bindgen" --target web --no-typescript --remove-name-section \
    --out-dir target/web target/wasm32-unknown-unknown/web/charon.wasm
  cp target/web/charon.js "$SITE_DIR/dist/charon.js"
  gzip -n -6 -c target/web/charon_bg.wasm > "$SITE_DIR/dist/game.bin"
)

echo "Updated $SITE_DIR/dist/{charon.js,game.bin}"

if [[ "${1:-}" == "serve" || "${1:-}" == "--serve" ]]; then
  PORT="${2:-4173}"
  echo "Serving at http://localhost:$PORT (Ctrl+C to stop)"
  exec python3 -m http.server "$PORT" --bind 127.0.0.1 --directory "$SITE_DIR/dist"
fi
