# TAC mod family — mods and dependencies

Decided 2026-12-20.

![Mod dependencies](images/mod_dependencies.svg)

Arrow points to the mod that builds on it. Dashed box = optional or planned. Dashed arrow = soft dependency (used if loaded, not required).

## Mods

| Mod | Prefix | Depends on | Holds |
|---|---|---|---|
| TAC//BMS | `tacbft_` | CBA, ACE3 | Devices (full / phone / side + smart watch), app shell, admin panel (a top-bar button, admins only), live tiles, BFT and map views, messaging (threads, templates, tasking), C2 app, notifications, squad radar / nametags, HUDs, random events, ACRE and TFAR support, Hatchet messaging, ACM and KAT medical support, base keybinds |
| TAC//VOIP | `tacvoip_` | BMS | Modern to futuristic mesh radio system (own voice nets). Work in progress |
| TAC//SPECTRUM | `tacspectrum_` | VOIP | EW, intel / hacking, IADS / EMCON, drones, EW mod compats |
| TAC//UNIT | `tacunit_` | BMS | Rank / role, ORBAT, group menu, in-game lobby (switch roles without logging out), arsenal, motor pool, vehicle customizations (skins, components, pylons, cargo) |
| TAC//ALIVE | `tacalive_` | BMS | Optional ALiVE compat: reports and intel to and from ALiVE, and integration with ALiVE combat support |
| TAC//AUGUR | `tacaugur_` | BMS | Personal and squad AI combat assistant. Planned, not now |
| TAC//FIRES | `tacfires_` | BMS | Support (AI and player assets via messaging). Planned, not now |
| TAC//PAC | `tacpac_` | BMS, UNIT (soft: ALIVE, FIRES) | Optional add-on. A free unit manager, like the paid ones units use. DB (local / MongoDB back end, free version available), admin, awards, attendance, OPORD history, web manager. Does not depend on SPECTRUM or VOIP |

## Per-mod docs

- TAC//BMS: DESIGN_OS.md, DESIGN_DEVICES.md and the other BMS docs in this folder
- TAC//VOIP: DESIGN_VOIP.md
- TAC//SPECTRUM: DESIGN_SPECTRUM.md
- TAC//UNIT: its own repo (TAC-UNIT), docs/DESIGN_UNIT.md
- TAC//ALIVE: DESIGN_ALIVE.md
- TAC//PAC: DESIGN_PAC.md
- TAC//AUGUR: DESIGN_AUGUR.md (planned)
- TAC//FIRES: DESIGN_FIRES.md (planned)

## Rules

- Required: CBA, ACE3. Supported: ACRE2, TFAR (support lives in TAC//BMS).

- Every mod runs without PAC.
- CBA holds only the player's own choices and the admins' Steam IDs. Every mission or server value is in the mission's config files (user, 2026-12-20: "lets move back to having config files"; the CBA move of the same day is undone, a CBA text box is one line). docs/new/SETTINGS_CONFIG.md.
- Config files follow the F3 style (github.com/ferstaberinde/F3): the mission carries a config folder, `tac\`, with one sub-folder per mod (`tac\bft\`, `tac\unit\`); the mod ships the defaults. Templates: each repo's `mission/`.
- No mod has a database. PAC adds it (for BMS by providing `tacbft_db_fnc_on/get/put`).
- ORBAT and OPORDs come from config files until PAC is loaded.
- PAC, when loaded, replaces the config files with its DB.
- PAC comm plans work with TAC//VOIP, TFAR or ACRE.
- Base keybinds are set in BMS. Other mods follow them and add new binds only as needed.
- One repo per mod.
- Compats with other mods are optional parts, never hard dependencies.

## Not in scope now

- Reforger.
- DIVINER stays as it is, no updates.
- No migration from DIVINER, JMSB or Ghost for now. Ghost is used for testing.

## Defaults taken (change if wrong)

- Names TAC//SPECTRUM (EW) and TAC//FIRES (support) were not confirmed.
- TAC//AUGUR depends on BMS only.
- PAC prefix `tacpac_` and the other prefixes follow the `tacbft_` pattern.
