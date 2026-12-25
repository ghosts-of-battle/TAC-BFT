# Single values in CBA, data in config files

Decided 2026-12-24 (user: "the config file should be for ... larger items like messaging templates, things of that nature"; "all single mission values need to go to CBA"; "don't overload CBA ... break up CBA into logical pages and tabs"; "Think usability"). Replaces the 2026-12-20 rule (every mission value in config files) and SETTINGS_CBA.md (everything in CBA, radio and cards as text lines).

Why: a single value is easiest as a CBA setting (set in Eden or in game, no file to edit). Long, structured data (a radio plan, a message card, a colour theme) does not fit a one-line CBA box.

## The rule

- **CBA** holds every single value: on/off switches, numbers, choices, one-line texts, comma lists, marker classes, layer names. The player's own choices (the "TAC-BFT Player" tabs), the admins' Steam IDs, and every server or mission value (the numbered "TAC-BFT Server" tabs).
- Every server value is **global**: the server's value goes to every player.
- **Config files** in the mission's `tac\bft\` hold only the big data: `radio.hpp` (`CfgTacbftRadio`), `cards.hpp` (`CfgTacbftCards`), and, if a mission wants its own, `themes.hpp` (`CfgTacbftThemes`). The mod ships the defaults of each.
- Same variable names as before (`tacbft_<addon>_<name>`), so the code that reads them did not change.
- PAC, when loaded, still stands over the data it carries (nets, radio, cards, themes).

## Timing

- CBA's docs say to read settings after `CBA_settingsInitialized`. Every part does its start-up work there (`tacbft_common_fnc_runAfterSettingsInit`, or the event itself). C2 was the last one that read its switch at the top of postInit; it waits now too.
- Read only at start, so marked "needs restart" in CBA: every part and app switch, the nets (the server opens them at start), the six layer names, the helipad pair, the kind of unit. The rest are read when used.
- Not checked in game: that the server's value has reached a client by then, and that a change made in game reaches the parts that read on use.

## The tabs

In the order an admin sets a server up. Numbered, so they list in that order whatever CBA sorts by (not checked how CBA orders tabs). About fifteen a tab, headings inside.

| Tab | Headings | Count |
|---|---|---|
| TAC-BFT Server: 1 Parts | Unit, Map and messages, Devices and radios, Aircraft | 12 |
| TAC-BFT Server: 2 Apps | Ground, Flight, Admin | 13 |
| TAC-BFT Server: 3 Map tracks | Who shows, Group marks, Leader's menu, Helipads | 17 |
| TAC-BFT Server: 4 Messages | Messages, TIC, C2 board, Hatchet cockpit | 12 |
| TAC-BFT Server: 5 Layers & tools | Layer names, Vector marks, Map tools, THREAT | 13 |
| TAC-BFT Server: 6 Batteries | Batteries (`power`) | 2 |
| TAC-BFT Server: 7 Tuning | Track updates, Group mark motion, Other, Debug | 13 |
| TAC-BFT Server: Admins | Admins | 1 |

The player tabs are unchanged.

## Mission files

```
description.ext          #include "tac\bft\bft.hpp"
                         cba_settings_hasSettingsFile = 1;
cba_settings.sqf         the mission's CBA values (a few examples in the template)
tac\bft\bft.hpp          includes the files below
tac\bft\radio.hpp        class CfgTacbftRadio: the default and the presaves
tac\bft\cards.hpp        class CfgTacbftCards: the mission's message cards
tac\bft\themes.hpp       class CfgTacbftThemes: the two themes (not in the template)
```

Formats: MISSION_FILE.md.

An old mission's `tac\bft\settings.hpp` (`CfgTacbft`) is no longer read: no code path, no RPT line (user, 2026-12-20: "we will clean up the missions"). Delete it and its `#include` in `bft.hpp`; set any value it changed in Addon Options.

## Built

1. Every `CfgTacbft.hpp` declaration became a `CBA_fnc_addSetting` in its addon's `initSettings.inc.sqf`. BOOL a checkbox, options a list, NUMBER with min/max a slider, the rest a text box.
2. Removed: `common` `fnc_cfgLoad`, `fnc_cfgValue`, `CFG_TACBFT`, the 27 `CfgTacbft.hpp`, the template's `settings.hpp`.
3. The themes moved from 12 `CfgTacbft` values to `CfgTacbftThemes` (`tacpad_apps` `CfgTacbftThemes.hpp`, `fnc_missionSchemes`).
4. Template, docs, READMEs.
