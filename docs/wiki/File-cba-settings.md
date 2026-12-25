# cba_settings.sqf

Holds the values of the mod's CBA settings. It can be on the server or in the mission.

## Where it goes

| Place | File | Needs | Good for |
|---|---|---|---|
| Server | `Arma 3\userconfig\cba_settings.sqf`, in the server's Arma 3 folder | The `-filePatching` startup parameter on the server | One set of values for every mission |
| Mission | `cba_settings.sqf`, beside `mission.sqm` | `cba_settings_hasSettingsFile = 1;` in [description.ext](File-description-ext) | This mission only |

- Saving the mission in Eden with CBA loaded turns the mission's file on by itself. The `description.ext` line does it by hand.
- With that line and no file, the mission crashes on a dedicated server.
- A setting written in either file cannot be changed in the game's settings menu.
- The server cannot use `-filePatching`? CBA's `template` folder has `cba_settings_userconfig`. Put your file in it, build it with Addon Builder and load the PBO on the server.

## Without a file

| Where | How |
|---|---|
| Server | Log in as admin. ESC > Options > Game > Configure Addons > **Server** tab |
| Mission | Eden > Settings > Addon Options > **Mission** tab. Save the mission |

Tick **Overwrite Clients** beside a setting to make players use it. It is the same as `force`. **Overwrite Mission** on the Server tab is the same as `force force`.

## What to write

```sqf
// Admins
force tacbft_common_admins = "76561190000000001,76561190000000002";

// The Hatchet cockpit part off
force tacbft_hatchet_on = false;

// Batteries last four hours
force tacbft_power_batteryTime = 240;

// Our nets
force tacbft_messaging_namedBoxes = "C2, AIR, FIRES, MEDICAL";
```

To get the lines: set the values in the menu, press **Export**, and paste the ones that start with `tacbft_`. Export may not work in multiplayer. Do it in Eden.

| Kind | Write it as |
|---|---|
| On/off | `true` or `false` |
| Number | `240` |
| Text or a list | `"C2, AIR, FIRES"` |
| A choice | The value Export gives. It may not be the word on the screen |

## Which value wins

From CBA's own page. The first one named wins.

| Server has | Mission has no `force` | Mission has `force` |
|---|---|---|
| No `force` | Player, mission, server | Mission, player, server |
| `force` | Server, player, mission | Mission, server, player |
| `force force` | Server | Server |

So `force force` on the server beats everything. Settings on the **TAC-BMS Server** tabs are the same for every player.

CBA's full page: [CBA Settings System](https://github.com/CBATeam/CBA_A3/wiki/CBA-Settings-System).

## The server tabs

Set them up in this order:

| Tab | What |
|---|---|
| 1 Parts | Kind of unit. On/off for each part |
| 2 Apps | On/off for each app |
| 3 Map tracks | Who shows, group marks, helipads |
| 4 Messages | Message templates, nets, TIC, C2 board |
| 5 Layers & tools | Layer names, Vector marks, map tools |
| 6 Batteries | Battery and charge time |
| 7 Tuning | Update rates |
| Admins | Steam IDs: [Admins](Admins) |

Every setting, its default and its variable: [Server Settings](Server-Settings).

The value goes to every player. Part switches, app switches, nets and layer names need a mission restart.

## Common ones

| To do this | Set |
|---|---|
| Show only men who carry a device, AI too | `tacbft_bft_aiCarry = false` |
| Hide men drawn one by one | `tacbft_bft_memberMarkers = 0` |
| Batteries never run down | `tacbft_power_batteryTime = 0` |
| Short report forms | `tacbft_messaging_templateSet = "short"` |
| Leaders asked before a C2 report is sent | **Report at a measure**, in Addon Options |
| No admin panel | `tacbft_app_adminpanel_on = false` |
| First keys for armour | `tacbft_devices_unit = "mech"` |
