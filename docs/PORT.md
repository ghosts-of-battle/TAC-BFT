# PORT

How TAC-BFT is built from the suite, and where the port stands. Dec 3 2026.
Audience: Claude Code and the owner.

## Owner decisions (Dec 3 2026)

| # | Decision |
|---|---|
| P1 | TAC-BFT is everything in DIVINER except PAC. DIVINER = TAC-BFT + PAC |
| P2 | Code comes from jmsb-custom-mod (newest). DIVINER-only `radio_mesh` comes from DIVINER |
| P3 | Same code inside ghost, jmsb and DIVINER, each under its own prefix. TAC-BFT is the master. A sync tool copies out with the prefix renamed. Host mods only add integrations |
| P4 | Devices: large tablet, vehicle tablet, phone and side devices, UAV tablet and RDC, plus the new aircraft display (DESIGN_AIR_DISPLAY.md) |
| P5 | All tablet apps except PAC. The systems they run on come too: hacking, ew, jamming, rf, support, support_air, support_fires, support_logistics, cas |
| P6 | Voice is a separate mod (D:\Git\TAC-VOIP, prefix `tacvoip`). TAC-BFT ships no voice. The net row reads ACRE, TFAR or the suite voice, whichever is loaded |
| P7 | A BFT track is a device carrier or a vehicle, not a group. Commander view rolls up |
| P8 | Four precedences: FLASH, IMMEDIATE, PRIORITY, ROUTINE |
| P9 | Every "proposed, not approved" item in README.md is approved. All five Hatchet extras (DESIGN_HATCHET_BRIDGE.md section 6) are approved |
| P10 | Prefix `tacbft`. Hard dependencies: CBA and ACE, always (owner, Dec 3 2026). `tacbft_main` requires `cba_main` and `ace_main` |

These answer README.md Q1 (four precedences), Q2 (scope: P1-P6) and Q5 (all extras).

## Rename rules (jmsb to TAC-BFT)

| jmsb | TAC-BFT |
|---|---|
| `jmfsb` | `tacbft` |
| `JMFSB` | `TACBFT` |
| `JMSB` (word) | `TAC-BFT` |
| `1st Joint Multi-Functional Strike Battalion` | `TAC-BFT` |
| `ghostD` / `ghost_` (radio_mesh only) | `tacbft` / `tacbft_` |
| file names containing `jmfsb` | `tacbft` |

The prefix is one letter longer than `jmfsb`. Code must never hard-code a prefix length: write `select [0, count "tacbft_"]`, not `select [0, 6]`.

## What came over

78 addons: DIVINER's list minus `pac`, plus `devices`, `ew`, `rf`, `support`, `support_air`, `support_fires`, `support_logistics`, `cas`, `adapter_alive`, `loading` (needed by `main_menu`).

`compatibility` holds only DIVINER's sub-addons: global_mobilization, kka3_ace_extension, map_esseker, mcs_acm, nvg_optics_ace, nvg_optics_base, nvg_optics_sps_equipment, nvg_optics_xm157, xm157_spitfire. The jmsb faction overlays (`cdlc_*`, `adf_recut` and the rest) stay in jmsb.

Not brought: voice, adapter_livekit, adapter_von (P6), pac (P1), and jmsb's gear and faction content.

## Optional addons (stage 1b)

Calls into addons TAC-BFT does not ship (voice, pac, maptools, medic, reaction, pointman, adsite, adapter_livekit, qrf, leaders, drone40, c2) go through `OPTFUNC(comp,fnc)` (`main/script_macros.hpp`): the function looked up by name, `{}` when the addon is absent. Every call site was already gated on `isNil QEFUNC(comp,fnc)` or sits in a screen that exits without the addon. A `remoteExec` to such a function names it through a local variable, because HEMTT checks remoteExec strings too.

New code calling an optional addon uses `OPTFUNC`, never `EFUNC`.

## Net row (stage 2)

`common` `fnc_netSystem` picks the voice system: the suite voice (host mods), else ACRE, else TFAR, else none. `fnc_netState` returns the player's nets in the suite voice API's shape, so the device net rows (`devices` `fnc_netEntries`), the tablet net row (`fnc_tabletNets`), the HUD radio widget (`hud` `fnc_widgetRadio`) and the RADIO tile (`tacpad_apps` `fnc_tileData`) read one list.

- ACRE: one row per radio, `CH n`, active = ACRE's current radio, ear = the radio's spatial setting, TX = `acre_api_fnc_isBroadcasting`.
- TFAR: the active SR and active LR radio, `SR CH n` / `LR CH n`, ear = stereo setting, TX = TFAR's `OnTangent` event (`GVAR(netTx)`, `common` XEH_postInit).
- Read only. ACRE and TFAR keep their own keys. Their rows are always reachable, quality 1, never muted, never receive-only. The RADIO app, calls and net management stay suite-voice only.
- ACRE calls are from the ACRE 2.14 functions list. TFAR calls are from TFAR's wiki (pages from 2015-2019) and DIVINER's shipped radio code. Not checked in game.

## Sync (stage 6)

`python tools/sync_out.py <jmsb|ghost|diviner>` is a dry run. `--apply` writes. `--add-addons` also adds addons the host lacks.

- Line merge. Each host file is renamed forward to `tacbft` and diffed against TAC-BFT line by line. Equal lines keep the host's text (branding, long names, its own wording). Changed lines come from TAC-BFT, renamed back. Line endings follow the host.
- Host integrations inside shared files are marked `// @host-begin <host>: <what>` ... `// @host-end`, or one line holding `@host`. The merge lifts them out before the diff and puts them back after the host line they followed.
- PREP / `#include` / `#define` lines that serve the host's own files are kept, unless TAC-BFT's file declares the same name.
- Never deletes. Never overwrites a binary the host has. New binaries are added.
- Host-owned, never written: `media`, `loading`, `main_menu` (art, signs, servers); `main/script_mod.hpp`, `script_version.hpp`, `config.cpp` (brand, version, the ACE requirement); `compatibility` root files; addon `README.md` (each host regenerates); `vehicle/config.cpp` where the host has the Aegis import; `common/gui.hpp`'s brand class line.
- The brand icon is `media\images\Icons\<prefix>icon.paa` (`tacbfticon`, `jmfsbicon`, `ghosticon`). DIVINER kept `ghosticon`; the DIVINER map says so.
- Conflicts: a host file changed since the last sync (hashes in `tools/sync_state/<target>.json`), or before the first sync changed after the copy (Dec 3 2026 12:20), is listed and not written.
- Backups of every overwritten file: `D:\Git\_tacbft_sync_backup\<target>\<time>\`.
- DIVINER: upper prefix is `GHOST` (`GHOST_CATEGORY`); mission globals stay `ghost_` (`ghost_missionConfig_*`, `ghost_radio_*`, `GHOST_Nets`), per DIVINER's CLAUDE.md.

| Host | State (Dec 3 2026) |
|---|---|
| jmsb | Synced. 77 files changed, 2 added. `check_all.py` passes. `radio_mesh` not added |
| ghost | Synced. 137 files changed. `check_all.py` passes. Ghost-only lines (NATO templates, palette, GOB strings) not reviewed: compare with `_tacbft_sync_backup\ghost\20261203-210525` |
| DIVINER | Synced with `--add-addons`: about 812 changed, 875 added, 9 new addons. Two `@host` blocks (players postInit, gear radio presets). 26 superseded DIVINER-only files moved to `_tacbft_sync_backup\diviner\retired-20261203`. `hemtt check`: 0 errors, 0 warnings, 25 older hints in `pac`. CLAUDE.md, CHANGES.md, SYNC.md updated |

## Host-only content (sync must keep it)

| Host | Kept | Why |
|---|---|---|
| jmsb, ghost | `vehicle/imported_config.hpp`, `imported_root.hpp`, `effects.hpp`, `models/`, and their lines in `vehicle/config.cpp` | Aegis-port vehicles. Needs jmsb's `weapons`. Stripped from TAC-BFT |
| jmsb, ghost | `compatibility/cdlc_*` and the other faction overlays | Faction content |
| DIVINER | `pac`, its PAC hooks in groups, gear, tacpad, adminpanel, tacpad_apps | P1 |
| all | `main/script_mod.hpp`, `main/script_macros.hpp` brand lines, `mod.cpp`, logos, main_menu art | Branding |

## Status

| Stage | Contents | State |
|---|---|---|
| 1 | Copy, rename, `hemtt check` with no errors | Done |
| 1b | 80 calls into addons that are not here (HEMTT L-S29) | Done. `OPTFUNC`. `hemtt check`: 1864 sqf, 0 errors, 0 warnings, 0 hints |
| 2 | Net adapter for the net row: ACRE, TFAR, suite voice. ACE stays required (P10) | Done in code. Not checked in game |
| 3 | BFT redesign to the docs: track table, per-carrier tracks, states, views, target numbers, drone contacts, runways and helipads | Open |
| 4 | Aircraft display | Open |
| 5 | Hatchet bridge and extras | Open |
| 6 | Sync tool: TAC-BFT out to jmsb, ghost, DIVINER | Done. All three synced (see Sync). Not run in game |
| 7 | Port the check tools (`check_all.py` and the rest) | Open |

## Known gaps

- `systems/functions/fnc_getVehicleLable.sqf` names two insignia images (`bancheered_ca.paa`, `bancheesand_ca.paa`) that are not in `media`. Same gap in jmsb.
- `media\images\Icons\tacbfticon.paa` (the tablet action icon and staging icon) is jmsb's emblem until TAC-BFT has its own.
- `adminpanel` is GPL-3 and ships as its own PBO. Keep it that way.
- Nothing here has been run in game.
- HEMTT needs one commit in the repo before `hemtt check` works.
