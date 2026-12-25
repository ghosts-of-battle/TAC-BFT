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
| P6 | Voice is a separate mod (D:\Git\TAC-VOIP), the source of truth for all voice. It requires TAC-BFT and names its addons `tacbft_voice`, `tacbft_adapter_livekit` (the game VON adapter was removed 2026-12-05); their files sit under `\z\tacvoip`. TAC-BFT ships no voice. The net row reads ACRE, TFAR or the suite voice, whichever is loaded |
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
| `Jmfsb` (mixed case: `CfgTacbftDevices`, `honourTacbftAdmin`, `RscTacbft*`) | `Tacbft`. The sync maps it back to `Jmfsb` (jmsb) or `Ghost` (ghost, DIVINER) |
| `JMSB` (word) | `TAC-BFT` |
| `1st Joint Multi-Functional Strike Battalion` | `TAC-BFT` |
| `ghostD` / `ghost_` (radio_mesh only) | `tacbft` / `tacbft_` |
| file names containing `jmfsb` | `tacbft` |

The prefix is one letter longer than `jmfsb`. Code must never hard-code a prefix length: write `select [0, count "tacbft_"]`, not `select [0, 6]`.

## What came over

78 addons: DIVINER's list minus `pac`, plus `devices`, `ew`, `rf`, `support`, `support_air`, `support_fires`, `support_logistics`, `cas`, `adapter_alive`, `loading` (needed by `main_menu`).

`compatibility` holds only DIVINER's sub-addons: global_mobilization, kka3_ace_extension, map_esseker, mcs_acm, nvg_optics_ace, nvg_optics_base, nvg_optics_sps_equipment, nvg_optics_xm157, xm157_spitfire. The jmsb faction overlays (`cdlc_*`, `adf_recut` and the rest) stay in jmsb.

Not brought: voice, adapter_livekit (P6), pac (P1), and jmsb's gear and faction content.

## Optional addons (stage 1b)

Calls into addons TAC-BFT does not ship (voice, pac, maptools, medic, reaction, pointman, adsite, adapter_livekit, qrf, leaders, drone40, c2) go through `OPTFUNC(comp,fnc)` (`main/script_macros.hpp`): the function looked up by name, `{}` when the addon is absent. Every call site was already gated on `isNil QEFUNC(comp,fnc)` or sits in a screen that exits without the addon. A `remoteExec` to such a function names it through a local variable, because HEMTT checks remoteExec strings too.

New code calling an optional addon uses `OPTFUNC`, never `EFUNC`.

## Net row (stage 2)

`common` `fnc_netSystem` picks the voice system: the suite voice (host mods), else ACRE, else TFAR, else none. `fnc_netState` returns the player's nets in the suite voice API's shape, so the device net rows (`devices` `fnc_netEntries`), the tablet net row (`fnc_tabletNets`), the HUD radio widget (`hud` `fnc_widgetRadio`) and the RADIO tile (`tacpad_apps` `fnc_tileData`) read one list.

- ACRE: one row per radio, `CH n`, active = ACRE's current radio, ear = the radio's spatial setting, TX = `acre_api_fnc_isBroadcasting`.
- TFAR: the active SR and active LR radio, `SR CH n` / `LR CH n`, ear = stereo setting, TX = TFAR's `OnTangent` event (`GVAR(netTx)`, `common` XEH_postInit).
- SELECT NET N (Shift + F1-F8) sets channel N: ACRE on the current radio, TFAR on the active SR radio (`common` `fnc_netSetChannel`). Pressing an ACRE chip makes that radio current (`fnc_netSetActive`). TFAR LR channels are not on a key.
- Otherwise read only. ACRE and TFAR keep their own keys. Their rows are always reachable, quality 1, never muted, never receive-only. The RADIO app, calls and net management stay suite-voice only.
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

## Tracks (stage 3, phase 1 slice A)

`bft` now keeps a track table (DESIGN_BFT_FUNCTIONS.md sections 2-5, 7, 9, 10). Summary in `addons/bft/README.md`, "Tracks".

- One track per device carrier (phone, side devices, RDC, Android) or crewed vehicle. Own squad: one circle per man, drawn by `drawMembers` from the records. Others: NATO frames, drawn by `drawTracks`.
- `trackTick` (1 s PFH): link state, sampling (2 s squad, 5 s others, doubled on amber, none on red), drop. `drawPrepare` builds the per-frame list once per tick.
- Live, stale (fade, age label), dropped. No-GPS slash. `NO LINK` note with a frozen-for timer. The map no longer blanks on GPS denial; your own icon still goes.
- Reported tracks and target numbers are server-held arrays (`tacbft_bft_reported`, `tacbft_bft_targetNumbers`), broadcast with `publicVariable`.
- New settings: `groupMarkers` (old group markers, default off), `aiCarry` (AI count as carrying a device, default on; not in the design docs, added so AI friendlies on foot still show), tick rates, stale/drop timers, target number life, track cap, labels, stale fade, five colours.
- Admin commands for testing: `bft.tracks`, `bft.spot`, `bft.tn`, `bft.clear`.
- Not checked: the slash and target-number pixel offsets, the `NO LINK` note's place on maps inside a controls group, CfgMarkers having `u_*` (unknown) markers - the code falls back to `n_unknown`.

## BFT only, menus, tile (stage 3, phase 1 slice B)

`bft`: `mode` / `setMode` / `toggleMode` / `regionVisible` (DESIGN_BFT_UI.md section 3), `breakThrough` (FLASH, TIC via the messaging receive hook), filters kept in the profile (`filter` / `setFilter`, read by `drawPrepare` and `drawMembers`), icon menus (`mapClick` / `hitTest` / `menuOpen` / `act`), the BFT tile (`tile`, a tacpad_apps tile provider) and the BFT page (`app`). `devices`: the tablet rows take the mode (`tabletRows`), the readout strip (`tabletReadout`), BFT ONLY / SHOW ALL, the break-through line (`tabletBft`, `tabletBftChrome`); a mode change reopens the tablet (`tabletReopen`). BFT only shows the map only: no tiles, no side panels (`tacpad` `GVAR(mapOnly)`, set by `devices` `onLoad`). F1-F4 open their apps in every mode (`softKey`). Tile peek removed 2026-12-04 (`peek`, `peekTick`, `keyUp` deleted).

- New settings: `defaultModeFull` / `Phone` / `Side`, `keepNetChipsFull`, `flashBreaksThrough`, `colourSelected`, `colourFlashBar`, `firesGate`. Keybind, unbound: toggle BFT only.
- CFF and CAS open `support`'s `callforfire` and `cas` cards with the grid (`Warno3A.A`, `Line6.A`) and the target number in the description line.
- Not checked: ACE MicroDAGR's `deviceAddWaypoint` name and arguments (called only if it exists), the SHOW ALL size, the menu's place on the vanilla map.

## Views, terrain, drone contacts (stage 3, phase 2)

`bft`: views (`view` / `setView` / `cycleView` / `quickViews` / `viewAllowed` / `viewClass`), the layer table (`VIEW_LAYERS`, `layerShow`, `setLayer`, `registerLayer`) applied in `drawPrepare` and `drawMembers`; runways and helipads (`scanTerrain`, `scanAirfields`, `scanHelipads`, `placeName`) drawn by `drawTracks`; drone contacts (`droneScan`, `droneType`, `droneMark`); MARKER type / size / note (`menuOpen`, `menuAct`, `editTrack` now `[id, field, value]`); SEND AS LZ; Vehicle view centres on the hull. `devices`: the view chip and view bar (`tabletViews`, rows `viewChip` / `viewBar`); views cycle from the chip, the bar and the unbound next / previous view keybinds, no device key. `tacpad_apps`: the MSG tile's value is F·I·P·R when the BFT is loaded.

- New settings: `defaultViewFull` / `Phone` / `Side` / `Vehicle`, `quick_<view>` (seven), `nearbyRadius`, `roleGates`, `showRunways`, `showApproachCones`, `showHelipads`, `helipadsInvisible`, `helipadClusterSize`, `droneContacts`, `droneIdentifyRange`, `droneClusterSize`, `droneContactLife`. Keybinds, unbound: next view, previous view, drone operator mark.
- Track records grow: suspected, count, expires, echelon, note, altitude, extra (fields 11-17, read with `param`).
- Not done: Vehicle view track-up; the view chip on phone and side devices.
- Not checked: drone camera direction, operator mark crosshair point, `ilsDirection` meaning and runway length on modded terrains, terrain helipad objects, AA subcategory test, chip / bar / page sizes.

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
| 3 | BFT redesign to the docs: track table, per-carrier tracks, states, views, target numbers, drone contacts, runways and helipads | Phases 1 and 2 done in code (see Tracks, BFT only, Views). Not done: Vehicle view track-up, view chip on phone and side devices. Not checked in game |
| 4 | Aircraft display | Open |
| 5 | Hatchet bridge and extras | Open |
| 6 | Sync tool: TAC-BFT out to jmsb, ghost, DIVINER | Done. All three synced (see Sync). Not run in game |
| 7 | Port the check tools (`check_all.py` and the rest) | Open |
| - | TAC//WRIST watch (DESIGN_WATCH.md): `addons/wrist`, art from `tools/gen_wrist_art.py`. Sync added it with `--add-addon wrist` | Done in code to the first design. Design changed 2026-12-04 (round, themed, ring): see addons/wrist/README.md. Not checked in game |

## Known gaps

- `systems/functions/fnc_getVehicleLable.sqf` names two insignia images (`bancheered_ca.paa`, `bancheesand_ca.paa`) that are not in `media`. Same gap in jmsb.
- `media\images\Icons\tacbfticon.paa` (the tablet action icon and staging icon) is jmsb's emblem until TAC-BFT has its own.
- `adminpanel` is GPL-3 and ships as its own PBO. Keep it that way.
- Nothing here has been run in game.
- HEMTT needs one commit in the repo before `hemtt check` works.
