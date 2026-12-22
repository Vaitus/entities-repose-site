# Entities’ Repose

This static Site contains a browser build of the local edition of [eri’s game](https://github.com/eerii/charon). Only the contents of `dist/` are served. The game embeds its assets. The loading screen also uses a separate copy of the font.

## Refreshing the game

Install stable Rust (1.97.1 or newer) with rustup and check out the game in the adjacent `entities-repose` folder. Then run this from here to regenerate the two runtime files. Add `serve` to also serve the game on http://localhost:4173.

```sh
./rebuild.sh
```

The script installs the matching wasm-bindgen version in the game's `target` folder. The build takes a few minutes because it is optimised for size.

Serve `dist/` over HTTP. The launcher in `start.js` decompresses the WebAssembly module in the browser. Serve `game.bin` as a binary file without a gzip Content-Encoding header. The launcher also handles the winit event loop and the WebGL color attachment limit in this Bevy release. Retest these workarounds after engine upgrades.

## Publishing

Every push to `main` publishes `dist/` on GitHub Pages at https://vaitus.github.io/entities-repose-site/ (see `.github/workflows/pages.yml`).
