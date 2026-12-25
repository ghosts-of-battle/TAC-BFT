# Signs

`tacbft_signs`

Billboards for a training area: the TAC//BFT controls, in the Ghosts of Battle
sign style. In Eden: TAC-BMS > Billboards. Zeus can place them too.

| Class | Board | Picture |
|---|---|---|
| `tacbft_signs_fKeys` | F keys: one device | `data/f_keys.paa` |
| `tacbft_signs_fKeysDual` | F keys: two flight panels | `data/f_keys_dual.paa` |
| `tacbft_signs_fKeysAtak` | F keys: ATAK | `data/f_keys_atak.paa` |
| `tacbft_signs_numpad` | Numpad | `data/numpad.paa` |
| `tacbft_signs_smallDevices` | Phone and flight panel | `data/small_devices.paa` |
| `tacbft_signs_tablet` | Tablet | `data/tablet.paa` |
| `tacbft_signs_flightTablet` | Flight tablet | `data/flight_tablet.paa` |
| `tacbft_signs_flyingDevices` | Flying devices | `data/flying_devices.paa` |
| `tacbft_signs_flightPanels` | Two flight panels | `data/flight_panels.paa` |
| `tacbft_signs_apps` | Your apps | `data/apps.paa` |
| `tacbft_signs_mapTools` | Marks and Lines | `data/map_tools.paa` |
| `tacbft_signs_messages` | Messages | `data/messages.paa` |

Each is the game's `Land_Billboard_F` with its picture set in config; there are
no scripts.

## What a board may say

- The keys are the mod's defaults.
- No board says which app is on a key. Players pick that, so a board says
  "APP 1", "APP 2" and where to pick it.

## Changing one

`python tools/gen_signs.py` draws all nine: the PNG to `art/signs/`, the PAA to
`addons/signs/data/`. The words are in that script. Change a default key in the
mod and the board has to be changed there as well.
