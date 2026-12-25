# Moving the mission settings to CBA (SUPERSEDED)

**Superseded by SETTINGS_CONFIG.md (2026-12-24): single values are CBA settings, the data (radio, cards, themes) stays in the mission's config files. Kept for its history.** Undone 2026-12-20: back to mission config files. Design, 2026-12-20 (user: "work on the design of moving all the settings to cba"). Built 2026-12-20 (source, after build 0.1.0.53); not tested in game.

## Now

- `tac\bft\settings.hpp` (`CfgTacbft`) holds 83 values: 24 on/off switches, one per part, and 59 settings.
- `common` `fnc_cfgLoad` reads them once at start. They can't be changed in game.
- The player options are already CBA settings, in 7 "TAC-BFT Player" tabs. The admin Steam IDs are too ("TAC-BFT Server: Admins").
- Each value already lands in the variable a CBA setting would use (`tacbft_<part>_<name>`). The code that reads them does not change.

## After

All 83 become CBA settings, and `settings.hpp` goes away.

| Who | Where |
|---|---|
| Mission maker | Eden: Settings > Addon Options > Mission tab, saved in the mission. Or the mission's `cba_settings.sqf`, which stays (user, 2026-12-20: "the cba settings in a mission can stay"). |
| Server admin | Addon Options > Server tab, or the server's `cba_settings.sqf`. |
| Admin in game | Addon Options > Server tab while playing. |
| Player | Addon Options > Client tab (as now). |

The data files move too (user, 2026-12-20: "can we move it all to cba"). `tac\bft\config.hpp` goes away with them.

## The data in CBA

| File now | In CBA | Settings |
|---|---|---|
| `layers.hpp` | one name per layer, a text box each | 6 |
| `nets.hpp` | one text line, like `namedBoxes` | 1 |
| `radio\tfar.hpp`, `radio\acre.hpp` | the default and room for 4 presaves (user, 2026-12-20: "room for 4 presaves"): one text line per radio, `PLT 100, SQD 1 111, ...`; a presave also has a name | default 5, presaves 4 x 6 = 24 |
| `theme.hpp` | two themes only (user: "limit it to two themes"): a name and 5 colours each (ground, ink, accent, button, button text) | 12 |
| `templates.hpp` | 5 message card slots (user, 2026-12-20: "5"): a class name and a large code box each | 10 |

### Radio

- One line per radio: TFAR short range and long range (2), ACRE PRC-343, PRC-152 / 148 and PRC-117F (3). Only the one for the loaded radio mod is read.
- A line is the channels in order, each a name and a frequency: `PLT 100, SQD 1 111, SQD 2 121`. On the PRC-343 a name and its channel: `PLT 16, SQD 1 1` (its frequencies are fixed).
- Presave 1-4: a name (`SQUAD 1`) and the same lines. An empty name is no presave.
- The init line stays: `[this, "SQUAD 1"] call tacbft_common_fnc_radioPresaveSet;`, by the presave's name.

### Message cards

- Cards are made on the new web site's card generator (user: "we will be making a new one, we will have a message template generator"). It gives the code to paste.
- Each slot is two settings:
  - **Class name.** The name of a card that exists, to replace it, or a new name, to add one.
  - **Code.** The card from the generator, pasted in a large box.
- The code is one SQF array, `["Title", "Short", [lines], [options]]`. These are the same lines and options `tacbft_messaging_fnc_registerTemplate` takes now. It is read with `parseSimpleArray`, which reads values only and never runs code, so a pasted card can't run anything.
- A card that doesn't read: one RPT line and a note to admins. The slot is skipped.
- The cards register after `CBA_settingsInitialized` on every machine, as the mission's source. A PAC card still wins.
- Not checked: whether CBA's text box can be several lines high. If it can't, the code is one long line, and the generator gives it that way.

## The tabs

Next to the ones there now:

| Tab | What | Count |
|---|---|---|
| TAC-BFT Server: Parts | on/off for each part and app | 24 |
| TAC-BFT Server: BFT | tracking, markers, drones, helipads | 31 |
| TAC-BFT Server: Messages | `messaging` and `c2` reports | 13 |
| TAC-BFT Server: Map tools | VIEWSHED, vector marker, THREAT ring, Hatchet | 11 |
| TAC-BFT Server: Other | device unit (`devices` `unit`), ISR variable, debug (`perfLog`, `boardDebug`; user, 2026-12-20: "yes") | 4 |
| TAC-BFT Server: Message cards | 5 card slots | 10 |
| TAC-BFT Server: Radio | radio default and 4 presaves | 29 |
| TAC-BFT Server: Map layers & themes | 6 layer names, 2 themes | 18 |

Every one is global: the server's value goes to every player.

## Rules

- A BOOL is a checkbox. A choice (`options[]`) is a list. A number with min/max is a slider. Everything else is a text box.
- Name and tooltip in plain words, same as the `settings.hpp` comments now.
- Parts: an on/off switch needs a mission restart. CBA marks it so.
- Most other settings are read when used, so a change works at once. A setting read only at start is also marked as needing a restart. Which ones those are is checked one by one in step 2.
- No dead settings: every one is read somewhere.

## The catch: timing

Several parts read their on/off in preInit: at least `app_airspace`, `app_arty`, `app_medic`, `app_state`, `app_task`, `app_threat`, `app_timer`, `app_weather` and `c2`.

Not checked: whether the server's CBA value has reached a player by preInit. CBA's own docs say to read settings after `CBA_settingsInitialized`.

So the preInit work that depends on a switch moves after that event, or into postInit. Step 1 finds every such read.

## Steps

1. List every read of a mission value in preInit and preStart, and move each one after `CBA_settingsInitialized`.
2. For each part: turn its `CfgTacbft.hpp` declarations into `CBA_fnc_addSetting` lines in its `initSettings.inc.sqf`, with the tab, plain name, tooltip, default and range. Mark the restart ones.
3. The data settings above, each read where its file is read now (`fnc_channels`, `fnc_netNames`, `fnc_radioPlan`, `fnc_missionSchemes`, `fnc_loadTemplates`).
4. Remove `fnc_cfgLoad`, `fnc_cfgValue`, the 26 `CfgTacbft.hpp` files and the whole `mission/tac` folder. `mission/` keeps `cba_settings.sqf` (examples and Addon Options > Export, not every setting: about 150 lines would not be simple) and `description.ext` keeps one line, `cba_settings_hasSettingsFile = 1;`. Do the same in the test mission. Old missions are cleaned up by hand, no RPT line (user, 2026-12-20: "we will clean up the missions").
5. Docs: `MISSION_FILE.md` "Mission settings" becomes "Settings are in Addon Options". Update the READMEs' settings tables and the root README set-up steps.
6. `hemtt check`, build, a list of what to test in game.
