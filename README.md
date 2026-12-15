# Entities’ Repose

This static Site contains a browser build of the local edition of [eri’s game](https://github.com/eerii/charon). Only the contents of `dist/` are served. The game embeds its assets. The loading screen also uses a separate copy of the font.

## Refreshing the game

Use Rust 1.81.0 with the wasm32-unknown-unknown target and wasm-bindgen-cli 0.2.89 (the version in Cargo.lock). From this directory with the game in the adjacent `entities-repose` checkout, run these commands to regenerate the two runtime files.

```sh
(
  set -eu
  cd ../entities-repose
  CARGO_PROFILE_RELEASE_OPT_LEVEL=s CARGO_PROFILE_RELEASE_STRIP=debuginfo \
    cargo +1.81.0 build --release --locked --target wasm32-unknown-unknown
  wasm-bindgen --target web --no-typescript --out-dir target/web \
    target/wasm32-unknown-unknown/release/charon.wasm
  cp target/web/charon.js ../entities-repose-site/dist/
  gzip -n -6 -c target/web/charon_bg.wasm > ../entities-repose-site/dist/game.bin
)
```

Serve `dist/` over HTTP. The launcher in `start.js` decompresses the WebAssembly module in the browser. Serve `game.bin` as a binary file without a gzip Content-Encoding header. The launcher also handles the winit event loop and the WebGL color attachment limit in this Bevy release. Retest these workarounds after engine upgrades.
