# A mission's TAC-BFT settings

2026-12-24: every single value is a CBA setting; the mission's files hold only the big data (user: "the config file should be for ... larger items like messaging templates", "all single mission values need to go to CBA"). Design: SETTINGS_CONFIG.md.

## Where

| What | Where |
|---|---|
| On/off for each part and app, every number, name, choice and list | CBA: Addon Options, the TAC-BFT Server tabs; in Eden (Settings > Addon Options > Mission), on the server, or the mission's `cba_settings.sqf` |
| Radio set-up at start, presaves | `tac\bft\radio.hpp` |
| The mission's message cards | `tac\bft\cards.hpp` |
| Which vehicles have a vehicle tablet, and which seats open it | `tac\bft\vehicles.hpp` |
| Each card's quick replies, for who sent it and for the rest | `tac\bft\replies.hpp` |
| The mission's two themes (if wanted) | `tac\bft\themes.hpp` |
| Admins (Steam IDs) | CBA: TAC-BFT Server: Admins |
| Player options | CBA: the TAC-BFT Player tabs, or the tablet's SETTINGS |

- No file is needed. A mission without `tac\bft\` has the mod's defaults.
- The server tabs are global: the server's value goes to every player.
- A part or app switch, and a few others, need a mission restart. CBA marks them. The rest work at once (not checked in game).
- An old mission's `tac\bft\settings.hpp` (class `CfgTacbft`) is no longer read. Delete it and its line in `bft.hpp`.

## The server tabs

In set-up order. Each has headings inside.

| Tab | What |
|---|---|
| TAC-BFT Server: 1 Parts | Kind of unit; on/off for BFT, messages, C2, drawing, map tools, Vector, the watch, TFAR, ACRE, flight reports, Hatchet |
| TAC-BFT Server: 2 Apps | On/off for each app |
| TAC-BFT Server: 3 Map tracks | Who shows, group marks, the leader's menu, helipads |
| TAC-BFT Server: 4 Messages | Cards, nets, TIC, C2 board, Hatchet cockpit |
| TAC-BFT Server: 5 Layers & tools | Map layer names, Vector marks, VIEWSHED, THREAT ring |
| TAC-BFT Server: 6 Batteries | Battery and charge time |
| TAC-BFT Server: 7 Tuning | Update rates, mark lag, debug |
| TAC-BFT Server: Admins | Admin Steam IDs |

## Set up

1. Copy `@tacbft\mission\tac\` into the mission folder.
2. Add the lines from `@tacbft\mission\description.ext` to the mission's `description.ext`: `#include "tac\bft\bft.hpp"` and `cba_settings_hasSettingsFile = 1;`.
3. Change the radio set-up and cards you need.
4. Set the server values in Eden's Addon Options, or copy `@tacbft\mission\cba_settings.sqf` and remove the `//` in front of a line to use it.

## cba_settings.sqf

```
force tacbft_hatchet_on = false;              // a part off
force tacbft_bft_memberMarkers = 1;           // a choice: 0 none, 1 own squad
force tacbft_draw_layerIntel = "";            // text; an empty layer name drops the layer
```

Addon Options > Export writes every setting in this form.

## radio.hpp

Channels only: a name and a number each, a comma between. The number is the frequency in MHz; on the ACRE PRC-343 it is the channel. Only the loaded radio mod's lines are read.

| Key | Radio |
|---|---|
| `tfarSr` | TFAR short range |
| `tfarLr` | TFAR long range |
| `acre343` | ACRE PRC-343 |
| `acre152` | ACRE PRC-152 and PRC-148 |
| `acre117` | ACRE PRC-117F |

```
class CfgTacbftRadio {
    class Default {
        tfarSr = "PLT 100, SQD 1 111, SQD 2 121";
    };
    class Presaves {
        class Squad1 {
            name = "SQUAD 1";
            tfarSr = "SQD 1 111, PLT 100";
        };
    };
};
```

- `Default`: what every player has at start. A line left out keeps the mod's.
- `Presaves`: as many as you like. With this class, the mod's presaves are gone.
- To give a presave at start, in a unit's init: `[this, "SQUAD 1"] call tacbft_common_fnc_radioPresaveSet;`

## cards.hpp

Used only when the CBA setting Message cards (TAC-BFT Server: 4 Messages) is "Mission's own".

```
class CfgTacbftCards {
    class medevac {
        code = "...";       // from the web site's card maker
    };
};
```

- The class name is the card. A name that exists replaces that card; a new name adds one.
- `code` is pasted as the card maker gives it. It is read as values only, never run.
- A card that does not read: one RPT line, and it is left out.

## replies.hpp

Each card's quick replies, for who sent it and for everyone else.

```
class CfgTacbftReplies {
    class casevac {                                   // the card's id
        sender[] = {"execute", "abort", "close"};      // who sent it
        receiver[] = {{"ACCEPT", "inprogress"}, "EN ROUTE", "ON STATION"};
    };
};
```

- An entry: a card's id (sends it), `{"WORD", "cardid"}` (that card named WORD), or words (sent as words).
- A list replaces the mod's for that side; a side left out keeps the mod's (`addons/tacpad/CfgTacbftReplies.hpp`). `{}` = none.
- The sender's list is followed by MY GRID and the player's own phrases; the receiver gets the list only.
- A card the thread does not take at that moment is not shown.

## themes.hpp (if wanted)

Not in the template. Add the file and `#include "themes.hpp"` in `bft.hpp`. Two themes, `Theme1` and `Theme2`, on SETTINGS > THEME under THIS MISSION'S. A field left out keeps the mod's (EMBER and COAST).

```
class CfgTacbftThemes {
    class Theme1 {
        name = "DESERT";                     // "" = no such theme
        ground[] = {0.20, 0.17, 0.12};       // background, {r, g, b} from 0 to 1
        ink[] = {0.95, 0.92, 0.85};          // text and lines
        accent[] = {0.85, 0.55, 0.20};       // selection, alerts
        button[] = {0.28, 0.24, 0.18};
        buttonText[] = {0.95, 0.92, 0.85};
    };
};
```

## vehicles.hpp

Which vehicles have the vehicle tablet (VEHICLE SYSTEM, AIRCRAFT SYSTEM) and which seats open it. The mod has every vehicle: land vehicles (`driver`, `gunner`, `commander`, `turret`, `front`), helicopters and planes (`driver`, `copilot`), boats and subs (`driver`, `gunner`, `commander`, `turret`; the boat frame). The seat rules are cTab's. A class here wins over the mod's; the closest class to the vehicle wins.

Seat words: `driver` (or pilot), `gunner`, `commander`, `copilot`, `turret` (other turrets, not firing-from-vehicle), `front` (the front passenger seat: a passenger seat in the driver's row), `ffv` (every firing-from-vehicle seat), `cargo` (every passenger seat). `seats[] = {};` takes the tablet away.

```
class CfgTacbftVehicles {
    class B_MRAP_01_F {seats[] = {"driver", "front"};};
    class C_Offroad_01_F {seats[] = {"driver", "front"};};
};
```

## Whose wins

1. PAC, when loaded, for what it carries (nets, radio, cards, themes).
2. The CBA values (mission, server) and the mission's `tac\bft\` files.
3. The mod's defaults.
