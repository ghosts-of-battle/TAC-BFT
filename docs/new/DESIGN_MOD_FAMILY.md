# TAC// NEXT GEN BATTLE SUITE — mods and dependencies

Decided 2026-12-20.

Renamed 2026-12-25: TAC//VOIP is now TAC//NGTN (next generation tactical network). TAC//SPECTRUM is now TAC//NGEW (next generation EW). TAC//NGAV (next generation augmented vision, goggles) added. The base mod TAC//BMS is now TAC//NGBM (next generation battle management). TAC//PAC is now TAC//NGPS (next generation personnel system). TAC//UNIT is now TAC//NGFM (next generation force management). AUGUR is now TAC//NGCM (next generation combat manager). FIRES is now TAC//NGFS (next generation fire support). TAC//ALIVE keeps its name. The whole family is called TAC// NEXT GEN BATTLE SUITE (TAC//NGBS). Every TAC//NGBS mod builds on TAC//NGBM.

![Mod dependencies](images/mod_dependencies.svg)

Arrow points to the mod that builds on it. Dashed box = optional or planned. Dashed arrow = soft dependency (used if loaded, not required).

Steam Workshop image (1920x1080): art/Steam/TAC_NGBS_mod_family.png

## Mods

| Mod | Prefix | Depends on | Holds |
|---|---|---|---|
| TAC//NGBM | `tacbft_` | CBA, ACE3 | Devices (full / phone / side + smart watch), app shell, admin panel (a top-bar button, admins only), live tiles, BFT and map views, messaging (threads, templates, tasking), C2 app, notifications, squad radar / nametags, HUDs, random events, ACRE and TFAR support, Hatchet messaging, ACM and KAT medical support, base keybinds |
| TAC//NGTN | `tacngtn_` | NGBM | Modern to futuristic mesh radio system (own voice nets). Work in progress |
| TAC//NGEW | `tacngew_` | NGTN | EW, intel / hacking, IADS / EMCON, drones, EW mod compats |
| TAC//NGFM | `tacngfm_` | NGBM | Rank / role, ORBAT, group menu, in-game lobby (switch roles without logging out), arsenal, motor pool, vehicle customizations (skins, components, pylons, cargo) |
| TAC//ALIVE | `tacalive_` | NGBM | Optional ALiVE compat: reports and intel to and from ALiVE, and integration with ALiVE combat support |
| TAC//NGCM | `tacngcm_` | NGBM | Personal and squad AI combat manager. Planned, not now |
| TAC//NGFS | `tacngfs_` | NGBM | Support (AI and player assets via messaging). Planned, not now |
| TAC//NGAV | `tacngav_` | NGBM | Goggles that take the place of the NGBM tablets (Rivet Integrated Task Systems as reference) |
| TAC//NGPS | `tacngps_` | NGBM, NGFM (soft: NGFS) | Optional add-on. A free unit manager, like the paid ones units use. Always free, never a charge. DB (local / MongoDB back end), admin, awards, attendance, OPORD history, web manager. Does not depend on NGEW or NGTN |

## Per-mod docs

- TAC//NGBM: DESIGN_OS.md, DESIGN_DEVICES.md and the other NGBM docs in this folder
- TAC//NGTN: DESIGN_NGTN.md
- TAC//NGEW: DESIGN_NGEW.md
- TAC//NGFM: its own repo (TAC-UNIT), docs/DESIGN_NGFM.md
- TAC//ALIVE: DESIGN_ALIVE.md
- TAC//NGPS: DESIGN_NGPS.md
- TAC//NGCM: DESIGN_NGCM.md (planned)
- TAC//NGFS: DESIGN_NGFS.md (planned)
- TAC//NGAV: DESIGN_NGAV.md

## Rules

- Required: CBA, ACE3. ACRE2 and TFAR support lives in TAC//NGBM (not shown on the Workshop slide).

- Every mod runs without NGPS.
- CBA holds only the player's own choices and the admins' Steam IDs. Every mission or server value is in the mission's config files (user, 2026-12-20: "lets move back to having config files"; the CBA move of the same day is undone, a CBA text box is one line). docs/new/SETTINGS_CONFIG.md.
- Config files follow the F3 style (github.com/ferstaberinde/F3): the mission carries a config folder, `tac\`, with one sub-folder per mod (`tac\bft\`, `tac\unit\`); the mod ships the defaults. Templates: each repo's `mission/`.
- No mod has a database. NGPS adds it (for NGBM by providing `tacbft_db_fnc_on/get/put`).
- ORBAT and OPORDs come from config files until NGPS is loaded.
- NGPS, when loaded, replaces the config files with its DB.
- NGPS comm plans work with TAC//NGTN, TFAR or ACRE.
- Base keybinds are set in NGBM. Other mods follow them and add new binds only as needed.
- One repo per mod.
- Compats with other mods are optional parts, never hard dependencies.

## Not in scope now

- Reforger.
- DIVINER stays as it is, no updates.
- No migration from DIVINER, JMSB or Ghost for now. Ghost is used for testing.

## Defaults taken (change if wrong)

- Names TAC//NGEW (EW) and TAC//NGFS (support) were not confirmed.
- TAC//NGCM and TAC//ALIVE depend on NGBM only. NGPS does not depend on ALIVE.
- NGPS prefix `tacngps_` and the other prefixes follow the `tacbft_` pattern.
