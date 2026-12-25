# Server Settings

The same for every player. Set them on the server or in the mission: [cba_settings.sqf](File-cba-settings).

## TAC-BMS Server: 1 Parts

### Map and messages

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Map tracks (BFT) | on | on / off | Friendly tracks and group marks on every map. Off: nothing on the map from BFT. | `tacbft_bft_on` |
| C2 board and measures | on | on / off | The C2 app, its measures (phase lines, objectives, routes), the C2 board and C2 lines in the world. Off: none of them. | `tacbft_c2_on` |
| Drawing on the map | on | on / off | DRAW, DROP MARK, RANGE LINE and NAV. Off: none of them, and no drawings kept or shown. | `tacbft_draw_on` |
| Map tools | on | on / off | MAP TOOLS: ruler, protractor, rings, viewshed and route. Off: no map tools. | `tacbft_maptools_on` |
| Messages (TAC//MSG) | on | on / off | Messages, reports and nets. Off: nobody can send a message. | `tacbft_messaging_on` |
| Vector marks | on | on / off | The Vector Designator's marks: the shared target mark and the personal waypoint. Off: the Vector puts nothing on the map. | `tacbft_vector_on` |

### Devices and radios

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| TAC-BMS diary | on | on / off | The TAC-BMS pages in the map screen's diary: how to use the devices and every setting. Off: no TAC-BMS diary. Restart. | `tacbft_devices_diary` |
| Read ACRE radios | on | on / off | TAC-BMS reads ACRE: the RADIO app and the radio chips. Off: TAC-BMS leaves ACRE alone. | `tacbft_radio_acre_on` |
| Read TFAR radios | on | on / off | TAC-BMS reads TFAR: the RADIO app and the radio chips. Off: TAC-BMS leaves TFAR alone. | `tacbft_radio_tfar_on` |
| TAC//WRIST watch | on | on / off | The wrist watch device. Off: no watch for anyone. | `tacbft_wrist_on` |

### Unit

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Kind of unit | INFANTRY | SPECIAL FORCES / MECH / ARMOR / INFANTRY | With the role each player picks, it sets his first device keys, map layers and quick mark. He changes them after as he likes. | `tacbft_devices_unit` |

### Aircraft

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Flight reports | on | on / off | Aircraft are watched for the air board: WHEELS UP / DOWN, JOKER, BINGO and the rest. No automatic messages. Off: no aircraft watch. | `tacbft_flight_on` |
| Hatchet H-60 cockpit | on | on / off | The pilot and copilot of a Hatchet H-60 get their TAC//MSG taskings on the JVMF page and the BFT on the map page. Does nothing without Hatchet. | `tacbft_hatchet_on` |

## TAC-BMS Server: 2 Apps

### Admin

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| ADMIN PANEL app | on | on / off | The admins' panel in the BFT: players, camera, marks, messages. Off: no admin panel for anyone. | `tacbft_app_adminpanel_on` |

### Flight

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| AIR BOARD app | on | on / off | Every aircraft of your side on one board. Off: no AIR BOARD app. | `tacbft_app_airboard_on` |
| AIRSPACE app | on | on / off | The air measures against the aircraft's height. Off: no AIRSPACE app or tile. | `tacbft_app_airspace_on` |
| JUMP app | on | on / off | JUMP on the app keys for aircraft crew and the group leaders in back: RED / GREEN, sent to everyone aboard as a popup. Off: no JUMP app. | `tacbft_app_jump_on` |
| TASK app | on | on / off | The aircraft's tasking to fly by. Off: no TASK app or tile. | `tacbft_app_task_on` |
| THREAT app | on | on / off | What can hurt the aircraft, and missile warnings. Off: no THREAT app or tile. | `tacbft_app_threat_on` |

### Ground

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| ARTY app | on | on / off | The artillery team's calculator and range tables. Off: no ARTY app or tile. | `tacbft_app_arty_on` |
| ATRAGMX app | on | on / off | The sniper's ballistic solver. Needs ACE's ATragMX. Off: no ATRAGMX app. | `tacbft_app_atragmx_on` |
| MEDIC app | on | on / off | A patient's state from ACE, KAT or ACM medical. Off: no MEDIC app or tile. | `tacbft_app_medic_on` |
| RANGE CARD app | on | on / off | A range card for the weapon in hand. Needs ACE's range card. Off: no RANGE CARD app. | `tacbft_app_rangecard_on` |
| SQUAD app | on | on / off | Your squad's men and their state, and the MY STATUS button. Off: neither. | `tacbft_app_squad_on` |
| TIMER app | on | on / off | The player's stopwatch, countdown and alarms. Off: no TIMER app or tile. | `tacbft_app_timer_on` |
| WEATHER app | on | on / off | Conditions, light and the forecast. Off: no WEATHER app or tile. | `tacbft_app_weather_on` |

## TAC-BMS Server: 3 Map tracks

### Who shows

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| AI show as carrying a device | on | on / off | AI soldiers show on the map as if they carry a device. Crewed vehicles always show. | `tacbft_bft_aiCarry` |
| Admins see every group | on | on / off | An admin sees every group on the map. Each admin can turn it off for himself with #tacbft bft.view. | `tacbft_bft_adminGodView` |
| Men drawn one by one | Own squad | None / Own squad | Which men get their own mark on the map. | `tacbft_bft_memberMarkers` |
| NEAR range (m) | 2000 | 250 - 10000 | The NEAR choice of HOW FAR on the tablet's SETTINGS > BFT: only marks this close show. | `tacbft_bft_nearbyRadius` |

### Group marks

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| One mark per group | off | on / off | On: one mark per group (the older map). Off: one mark per device or crewed vehicle. | `tacbft_bft_groupMarkers` |
| Groups shown at start | All | None / Player groups / All | Groups nobody has turned on or off: which of them show. | `tacbft_bft_autoEnable` |
| Group mark shape | By side | By side / BLUFOR / OPFOR / Independent | By side, or one shape for every group. Anything but By side changes enemy groups too. | `tacbft_bft_markerShape` |
| Group mark sits on | The middle of the men | The leader / The middle of the men | On the group's leader, or in the middle of its men. | `tacbft_bft_trackingMode` |

### Leader's menu

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Leaders edit their mark | on | on / off | Group leaders change their group's mark (name, icon, colour) with ACE self interaction on the map. | `tacbft_bft_mapSettings` |
| Names to pick | "Alpha,Bravo,Charlie,Delta,Echo,Foxtrot" | text | Names a leader can pick for his group, a comma between. | `tacbft_bft_nameOptions` |
| Icons shown first | "inf, motor_inf, mech_inf, air, armor, recon" | text | Icons at the top of the leader's menu, a comma between. | `tacbft_bft_preferredIcons` |
| Icons not allowed | "unknown, uav" | text | Icons a leader cannot pick, a comma between. | `tacbft_bft_iconsBlacklist` |
| Colours shown first | "ColorBLUFOR, ColorOPFOR, ColorIndependent, ColorCivilian, ColorUNKNOWN" | text | Marker colours at the top of the leader's menu, by class name, a comma between. | `tacbft_bft_preferredColors` |
| Colours not allowed | "Default, ColorWEST, ColorEAST, ColorGUER, ColorCIV, Color1_FD_F, Color2_FD_F, Color3_FD_F, Color4_FD_F, Color5_FD_F, Color6_FD_F" | text | Marker colours a leader cannot pick, by class name, a comma between. | `tacbft_bft_colorsBlacklist` |

### Helipads

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Show invisible helipads | on | on / off | Invisible helipads show on the map too. | `tacbft_bft_helipadsInvisible` |
| Join helipads within (m) | 100 | 0 - 500 | Helipads this close show as one mark until you zoom in. 0: never joined. | `tacbft_bft_helipadClusterSize` |

## TAC-BMS Server: 4 Messages

### C2 board

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Report at a measure | Send by itself | Send by itself / Ask him / Board only | When a squad leader reaches a measure on the C2 board: the report goes to C2.reports by itself, he is asked to send it, or only the board is marked. | `tacbft_c2_reportMode` |
| Counts as AT (m) | 25 | 5 - 200 | This close to a point, a marker or a line on the C2 board counts as AT it. | `tacbft_c2_nearRange` |

### Hatchet cockpit

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| To the Hatchet JVMF page | The aircraft's taskings | The aircraft's taskings / Every message | Which messages go to the Hatchet cockpit's JVMF page. | `tacbft_hatchet_crosses` |
| Enemies to the Hatchet JVMF page | off | on / off | Each reported enemy goes to the JVMF page as a position (room for ten). | `tacbft_hatchet_enemies` |

### Messages

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Message templates | NATO | NATO / Short / Mission's own | Which templates the MSG app uses: NATO standard, their short form, or the mission's own (its tac\bft\cards.hpp) over the built-in ones. | `tacbft_messaging_templateSet` |
| Nets | "C2, C2.reports, AIR, FIRES, FIRES.cas, FIRES.arty, FIRES.trans, MEDICAL, MEDICAL.mist, MEDICAL.medevac" | text | The nets every player has, in the order the MSG app lists them, a comma between. A dot puts a net under another: FIRES.cas shows as CAS under FIRES. Do not list squads: each player has his own squad's net. | `tacbft_messaging_namedBoxes` |
| Command group | "" | text | The group a report's ROUTING tick also goes to, by its name in the roster. Empty: no ROUTING tick. | `tacbft_messaging_commandGroup` |
| Close quiet threads (min) | 60 | 0 - 240 | Minutes with nothing new before a thread closes itself. 0: never. | `tacbft_messaging_idleClose` |

### TIC

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| TIC to the whole side | on | on / off | A TIC (troops in contact) goes to everyone on the sender's side and raises the alert. | `tacbft_messaging_ticBroadcast` |
| TIC map mark | on | on / off | A TIC puts a mark on the contact's grid for the sender's side. | `tacbft_messaging_ticMarker` |
| TIC mark shape | "loc_Attack" | text | The map marker a TIC puts down, by its class name. | `tacbft_messaging_ticMarkerType` |
| TIC mark colour | "ColorRed" | text | The TIC mark's colour, by its class name. | `tacbft_messaging_ticMarkerColor` |

## TAC-BMS Server: 5 Layers & tools

### THREAT

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Air defence ring (m) | 5000 | 500 - 20000 | The ring THREAT draws round enemy air defence, and warns inside. A ring drawn with its own size keeps it. | `tacbft_app_threat_aaRange` |

### Layer names

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Squad layer | "SQUAD" | text | The layer only his own squad sees. Empty: no such layer. | `tacbft_draw_layerSquad` |
| Platoon layer | "PLATOON" | text | The layer only his own platoon sees. Empty: no such layer. | `tacbft_draw_layerPlatoon` |
| Command layer | "COMMAND" | text | A layer everyone on the side may follow. Empty: no such layer. | `tacbft_draw_layerC2` |
| Fires layer | "FIRES" | text | A layer everyone on the side may follow. Empty: no such layer. | `tacbft_draw_layerFires` |
| Air layer | "AIR" | text | A layer everyone on the side may follow. Empty: no such layer. | `tacbft_draw_layerAir` |
| Intel layer | "INTEL" | text | A layer everyone on the side may follow. Empty: no such layer. | `tacbft_draw_layerIntel` |

### Map tools

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| VIEWSHED reach (m) | 1000 | 200 - 3000 | How far VIEWSHED looks out from the point. | `tacbft_maptools_viewshedRadius` |

### Vector marks

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Shared target mark | on | on / off | A map mark on the point aimed at with the Vector, for everyone. | `tacbft_vector_markerEnabled` |
| Target mark shape | Dot | Dot / Objective / Destroy / Warning / Unknown / Dot (military) / Objective (military) / Destroy (military) / Warning (military) / Triangle (military) | The shared target mark's shape. | `tacbft_vector_markerType` |
| Target mark colour | Default | Default / Black / Grey / Red / Green / Blue / Orange / Yellow / White | The shared target mark's colour. | `tacbft_vector_markerColor` |
| Name in the world (s) | 120 | 0 - 600 | Seconds the target mark's name shows in the world. 0: never. | `tacbft_vector_marker3DDuration` |
| Target mark lasts (s) | 0 | 0 - 1800 | Seconds before the target mark is deleted. 0: it stays. | `tacbft_vector_markerDuration` |

## TAC-BMS Server: 6 Batteries

### Batteries

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Battery time (min) | 120 | 0 - 600 | Minutes a device runs on a full battery while its screen is up. 0: batteries never run down. | `tacbft_power_batteryTime` |
| Charge time (s) | 30 | 5 - 300 | Seconds a charging pack takes to fill your devices. | `tacbft_power_chargeTime` |

## TAC-BMS Server: 7 Tuning

### Track updates

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Own squad update (s) | 2 | 1 - 30 | Seconds between updates of your own squad's marks. | `tacbft_bft_tickSquad` |
| Others update (s) | 5 | 1 - 60 | Seconds between updates of everyone else's marks. | `tacbft_bft_tickOther` |
| Mark shows old after (s) | 60 | 10 - 600 | Seconds without an update before a mark shows as old. | `tacbft_bft_staleAfter` |
| Mark removed after (min) | 10 | 0 - 60 | Minutes without an update before a mark leaves the map. 0: never. | `tacbft_bft_dropAfter` |
| Target number lasts (min) | 5 | 1 - 30 | Minutes a target number stays on a reported enemy. | `tacbft_bft_targetNumberLife` |
| Most marks drawn | 150 | 10 - 500 | Above this, the farthest marks outside your squad are not drawn. Lower helps the frame rate. | `tacbft_bft_maxTracksDrawn` |

### Group mark motion

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Group mark update (s) | 5 | 1 - 60 | Seconds between group mark updates. | `tacbft_bft_updateDelay` |
| Group mark lag | Smoothed | At once / Smoothed / Delayed | How a group's mark follows the group: at once, smoothed, or delayed. | `tacbft_bft_trailingMode` |
| Lag positions | 5 | 1 - 25 | How many recent positions the lag uses. | `tacbft_bft_trailingCount` |
| Lag weight | 0.75 | 0 - 1 | How fast older positions count less. Lower: the mark follows faster. | `tacbft_bft_trailingWeight` |

### Debug

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Timings in the RPT | on | on / off | Once a minute, how long the costly ticks took, written to the RPT. For load tests. | `tacbft_common_perfLog` |

### Other

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Hatchet map feed (s) | 1 | 1 - 10 | Seconds between the friendly tracks sent to the Hatchet cockpit's map page. | `tacbft_hatchet_feedEvery` |
| VIEWSHED cell (m) | 50 | 20 - 200 | Metres across one VIEWSHED cell. Smaller is finer and slower. | `tacbft_maptools_viewshedCell` |

## TAC-BMS Server: Admins

### Admins

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Admins | "" | text | Steam IDs, a comma between. An admin may do everything. The server's host, anyone logged in with #login and anyone with a Zeus are admins too. | `tacbft_common_admins` |
