# TAC-BMS

Arma 3 mod by Ghosts of Battle. A tablet, phone, side devices and wrist watch with a live Blue Force map, messages, drawing and apps.

In testing (0.1).

## Needs

- CBA_A3 and ACE3.

Used when loaded, not needed:

| Mod | Gives |
|---|---|
| TFAR or ACRE | ACRE and TFAR support: frequencies, channels, volume, ear, saved setups, presaves |
| KAT or ACM | The MEDIC app reads them in place of plain ACE medical |
| Hatchet H-60 | Taskings, messages and the map on the cockpit screens |
| TAC-VOIP | Voice and the radio app. It is a separate mod |

## Start

- **Tablet:** ACE self-interaction > Tablet. The key has no default: Configure Addons > TAC-BMS > Open Tablet.
- **In a vehicle:** ACE self-interaction > Vehicle tablet, from any seat.
- **Phone, Side Device, Side Device 2, RDC:** put one in the GPS slot. The phone and side devices stay on screen while you walk.
- **Wrist Watch:** put it in the watch slot. O raises it.
- **First time:** the tablet asks for your role and sets its keys and layers. Change it in SETTINGS > SETUP.

## Keys

The F row by default. The numpad is the other layout (Addon Options, Key layout). Every key can be changed.

| Key | Does |
|---|---|
| F1-F4 | Device keys 1-4 |
| Shift + F1-F4 | Tablet keys 5-8 |
| F5 / F6 | Up / Down: zoom or scroll |
| F7 / F8 | Left / Right: apps on the tablet, quick looks on the phone and side devices |
| F9 / F10, with Shift too | The watch's buttons |
| F11 | Troops in contact |

What each device key opens is the player's: SETTINGS > KEYS. The starting keys come from the role. MORE turns to the apps and tools that are on no key.

## On the map

- **BFT:** friendly groups, live, with the layers the player turns on.
- **DROP MARK:** eight marks the player picks. Direction and distance for a spot away from you.
- **DRAW:** markers, lines, squares, circles and tactical graphics, on the layer you pick.
- **RANGE LINE:** range and bearing between two points.
- **NAV:** a route of points with the distance of each leg.

## Apps

| App | Does |
|---|---|
| MSG | Reports, orders and replies by net, squad or player. Who is on net |
| C2 | Control measures, and a status board of squads against them |
| SQUAD | Each man's state, ammo, radio and range. MY STATUS in the tablet's bar sends yours, with a note |
| MEDIC | Patients, from ACE, KAT or ACM |
| ARTY | Calculator and artillery tables |
| RADIO | ACRE and TFAR support |
| WEATHER, TIMER | Conditions and forecast; alarms and a stopwatch |
| RANGE CARD, ATRAGMX | With ACE's range card and ATragMX |
| AIR BOARD | The side's aircraft, for anyone |
| STATE, TASK, AIRSPACE, THREAT | For an aircraft's crew |

Another mod can add its own: `docs/new/APPS_FROM_OTHER_MODS.md`.

## For missions and servers

- **Server and mission values:** Addon Options (CBA), the TAC-BMS Server tabs, in set-up order: 1 Parts, 2 Apps, 3 Map tracks, 4 Messages, 5 Layers & tools, 6 Batteries, 7 Tuning. On/off for each part and app, every number, name and list. The server's value goes to every player. Set them in Eden (Settings > Addon Options > Mission), on the server, or in the mission's `cba_settings.sqf`. Part switches need a restart; CBA marks them.
- **Mission data:** the mission's `tac\bft\` files: the radio set-up and the message templates (and, if wanted, its two themes). Formats: `docs/new/MISSION_FILE.md`.
- **Player settings:** Addon Options (CBA), the TAC-BMS Player tabs. The tablet's SETTINGS changes the same ones.
- **Every setting**, its default, values and what it does: [docs/SETTINGS.md](docs/SETTINGS.md) (made by `python tools/gen_settings_doc.py`).
- **Admins:** Steam IDs in Addon Options, TAC-BMS Server: Admins. The host, anyone logged in with `#login` and anyone with a Zeus are admins too. A Zeus from the admin panel's ZEUS button does not count, and goes when its holder stops being an admin. The admin panel's code box is for the host, `#login` and the listed admins only.
- **Unit:** Kind of unit, TAC-BMS Server: 1 Parts. It sets the starting keys and layers.
- With a radio set-up, only admins change ACRE and TFAR frequencies on the tablet.
- **Training billboards:** Eden, TAC-BMS > Billboards.

### The mission files

None are needed: without them a mission has the mod's defaults. The template is `@tacbft\mission\`:

- `description.ext`: two lines, `#include "tac\bft\bft.hpp"` and `cba_settings_hasSettingsFile = 1;`.
- `tac\bft\radio.hpp`: the radio set-up at start and the presaves.
- `tac\bft\cards.hpp`: the mission's message templates (see "Editing a message template" below).
- `tac\bft\vehicles.hpp`: which vehicles have a vehicle tablet, and which seats open it.
- `tac\bft\replies.hpp`: each template's quick replies, for who sent it and for the rest.
- `cba_settings.sqf`: the mission's CBA settings. A few examples; Addon Options > Export gives the rest.

### Editing a message template

A template in `tac\bft\cards.hpp` with the id of a template that exists replaces it.

1. Find the template's id below.
2. On the TAC-Web site's card maker, start from that built-in template, change it, and copy its code.
3. In `cards.hpp`, add a class named with the id, its `code` the copied text (quotes doubled, as the site gives it):
   ```
   class CfgTacbftCards {
       class casevac {
           code = "[""9-LINE CASEVAC"",""CASEVAC"",[...],[...]]";
       };
   };
   ```
4. Set Addon Options > TAC-BMS Server > 4 Messages > Message templates to "Mission's own". Without it the file's templates are not read.
5. To take a template out: `code = "["""","""",[],[[""hidden"",true]]]";`.

A template that does not read is one line in the RPT and is left out. Messages already sent on a template still show.

The built-in ids:

| Reports | Requests | Replies |
|---|---|---|
| `contactrep` SALUTE, `mist` MIST, `tic` TIC, `sitrep` SITREP, `casevac` 9-LINE CASEVAC, `frago` FRAGO, `defrep` DEFREP, `uxo9` UXO / IED, `freetext` MESSAGE, `bda` BDA, `opord` OPORD, `mettc` METT-TC | `cas` CAS, `checkin` CHECK-IN, `onstation` ON STATION, `pickup` PICKUP, `hlz` INSERT, `extract` EXTRACT, `airdrop` PARADROP, `jump` JUMP, `qrf` QRF, `resupply` RESUPPLY, `callforfire` / `cffpolar` / `cffshift` CALL FOR FIRE | `roger`, `wilco`, `inprogress` ON TASK, `cantco`, `close`, `readback`, `in`, `clearedhot`, `abort` |

### Quick replies per template

`tac\bft\replies.hpp`: for each template, the buttons under its thread (and on the device keys while you read it), one list for who sent it (`sender[]`) and one for everyone else (`receiver[]`). An entry is a template id, `{"WORD", "templateid"}` for a template under another name, or words sent as words. A list replaces the mod's for that side; a side left out keeps the mod's. The mod's lists: `addons/tacpad/CfgTacbftReplies.hpp`.

After the sender's list come MY GRID and the player's own phrases (Addon Options, Quick replies). The receiver gets the list only. A template with no list for a side has the general row: ROGER, WILCO, ON TASK, CANTCO, CLOSE and the player's phrases.

### Storage

TAC-BMS has no database. The server keeps message templates and drawings in its own profile, for each mission. C2 measures and boards are not kept after a restart.

A database comes from the PAC addon, not from TAC-BMS. When an addon provides `tacbft_db_fnc_on`, `tacbft_db_fnc_get` and `tacbft_db_fnc_put`, the templates, drawings and C2 are also kept there and read from there first. A set-up it puts in `tacbft_db_web` stands in place of this file's templates, nets, radios, drawing channels and colours.

## Build

Built with [HEMTT](https://hemtt.dev).

- `hemtt check` - lints
- `hemtt build` - debug build into `.hemttout/build`
- `hemtt release` - release build into `.hemttout/release`, archive in `releases/`. Close Arma first if it runs from there
- `hemtt launch` - build and start Arma with CBA and ACE

Version: `addons/main/script_version.hpp`. `BUILD` goes up by one on every `hemtt release`.

## Layout

- `addons/` - 33 addons, each with its own README. `main` holds the prefix, version and macros; every other addon requires `tacbft_main`.
- `docs/new/` - the current design and guides. `DESIGN_OS.md` section 7.5 is the build log. `docs/old/` is history.
- `art/`, `tools/` - sources and generators for icons, marks, device frames and billboards. Not shipped.
- `extras/blank` - template for a new addon. Copy it to `addons/<name>` and replace `blank` / `Blank` / `BLANK`.
- `include/` - CBA, A3 and cTab headers so HEMTT can resolve their includes.
