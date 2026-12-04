# TAC-BFT

Arma 3 mod by Ghosts of Battle, built with [HEMTT](https://hemtt.dev).
The suite's devices, BFT, TAC//MSG and mission framework, without PAC. Voice is the separate TAC-VOIP mod.

Design: `docs/README.md`. Port status and rules: `docs/PORT.md`.

Requires CBA_A3 and ACE3.

## Build

- `hemtt check` - lints
- `hemtt build` - debug build into `.hemttout/build`
- `hemtt release` - release build into `.hemttout/release`, archive in `releases/`
- `hemtt launch` - build and start Arma with CBA and ACE

## Layout

- `addons/` - 78 addons. `main` holds the prefix, version and macros; every other addon requires `tacbft_main`.
- `extras/blank` - template for a new addon. Copy it to `addons/<name>` and replace `blank` / `Blank` / `BLANK`.
- `include/` - CBA, A3 and cTab headers so HEMTT can resolve their includes.

Version: `addons/main/script_version.hpp`. `BUILD` goes up by one on every `hemtt release`.
