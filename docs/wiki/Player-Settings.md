# Player Settings

Each player's own. ESC > Options > Addon Options, or the tablet's SETTINGS.

## TAC-BMS Player: ATAK

### Device

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Device up | Battle management | Battle management / ATAK | With an ATAK and a battle management device both carried, which one comes up. | `tacbft_atak_pick` |

### Walking view

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Walking size | 0.305 | 0.15 - 0.6 | The walking ATAK's height, as a share of the screen's. | `tacbft_atak_size` |
| Walking position | Centre | Left / Centre / Right | Where the walking ATAK sits along the bottom of the screen. | `tacbft_atak_position` |
| Walking zoom | 0.05 | 0.005 - 0.5 | The walking ATAK's map zoom: lower is closer. | `tacbft_atak_zoom` |

### Map

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Heading line | off | on / off | A line from you along your facing on the ATAK's map. | `tacbft_atak_heading` |
| Zoom buttons | off | on / off | + and - over the map of the ATAK and the NGBM handheld full screen. Off: the mouse wheel zooms. | `tacbft_atak_zoomButtons` |
| MIL-STD-2525 mark colours | on | on / off | Marks on the ATAK in the 2525 fills (friend, hostile, neutral, unknown); off, in the battle management colours. | `tacbft_atak_marks2525` |

## TAC-BMS Player: Device keys

### Phone keys

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Phone key 1 opens | TAC//MSG | any app or map tool | Which app's page this key shows. Again shows the map. | `tacbft_devices_keyF1` |
| Phone key 2 opens | Squad | any app or map tool | Which app's page this key shows. Again shows the map. | `tacbft_devices_keyF2` |
| Phone key 3 opens | Radio | any app or map tool | Which app's page this key shows. Again shows the map. | `tacbft_devices_keyF3` |
| Phone key 4 opens | Settings | any app or map tool | Which app's page this key shows. Again shows the map. | `tacbft_devices_keyF4` |
| Phone Left arrow shows | Navigation | any app or map tool | The app this arrow shows on the device while you hold it; let go and the map is back. Up and Down zoom the map. | `tacbft_devices_lookLeft` |
| Phone Right arrow shows | TAC//C2 | any app or map tool | The app this arrow shows on the device while you hold it; let go and the map is back. Up and Down zoom the map. | `tacbft_devices_lookRight` |

### Flight panel keys

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Flight panel key 1 opens | TAC//MSG | any app or map tool | Which app's page this key shows. Again shows the map. | `tacbft_devices_sideF1` |
| Flight panel key 2 opens | FLIGHT | any app or map tool | Which app's page this key shows. Again shows the map. | `tacbft_devices_sideF2` |
| Flight panel key 3 opens | Radio | any app or map tool | Which app's page this key shows. Again shows the map. | `tacbft_devices_sideF3` |
| Flight panel key 4 opens | Jump | any app or map tool | Which app's page this key shows. Again shows the map. | `tacbft_devices_sideF4` |
| Map panel key 3 turns | HEIGHT SHADING | None / HEIGHT SHADING / CONTROL MEASURES / DANGER AREAS / RUNWAYS AND HELIPADS / FRIENDLY / ENEMY / SUPPLY POINTS / SENSORS | Two flight panels: the map layer the map panel's third key (Alt + F3) turns on and off. | `tacbft_devices_mapKey3` |
| Map panel key 4 opens | None | any app or map tool | Two flight panels: the app the map panel's fourth key (Alt + F4) shows on the panel with the F keys. | `tacbft_devices_mapKey4` |
| Flight panel Left arrow shows | Navigation | any app or map tool | The app this arrow shows on the device while you hold it; let go and the map is back. Up and Down zoom the map. | `tacbft_devices_sideLookLeft` |
| Flight panel Right arrow shows | TAC//C2 | any app or map tool | The app this arrow shows on the device while you hold it; let go and the map is back. Up and Down zoom the map. | `tacbft_devices_sideLookRight` |

### Tablet keys

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Tablet key 1 opens | TAC//MSG | any app or map tool | What this key opens on the tablets: an app or a map tool. Again closes it. The key is the one of that number on the frame; the UAV tablet prints F1-F4 only, 5-8 are pressed on their labels. | `tacbft_devices_tabF1` |
| Tablet key 2 opens | Drop mark | any app or map tool | What this key opens on the tablets: an app or a map tool. Again closes it. The key is the one of that number on the frame; the UAV tablet prints F1-F4 only, 5-8 are pressed on their labels. | `tacbft_devices_tabF2` |
| Tablet key 3 opens | Draw | any app or map tool | What this key opens on the tablets: an app or a map tool. Again closes it. The key is the one of that number on the frame; the UAV tablet prints F1-F4 only, 5-8 are pressed on their labels. | `tacbft_devices_tabF3` |
| Tablet key 4 opens | Range line (range and bearing) | any app or map tool | What this key opens on the tablets: an app or a map tool. Again closes it. The key is the one of that number on the frame; the UAV tablet prints F1-F4 only, 5-8 are pressed on their labels. | `tacbft_devices_tabF4` |
| Tablet key 5 opens | Navigation | any app or map tool | What this key opens on the tablets: an app or a map tool. Again closes it. The key is the one of that number on the frame; the UAV tablet prints F1-F4 only, 5-8 are pressed on their labels. | `tacbft_devices_tabF5` |
| Tablet key 6 opens | Contacts | any app or map tool | What this key opens on the tablets: an app or a map tool. Again closes it. The key is the one of that number on the frame; the UAV tablet prints F1-F4 only, 5-8 are pressed on their labels. | `tacbft_devices_tabF6` |
| Tablet key 7 opens | Layers | any app or map tool | What this key opens on the tablets: an app or a map tool. Again closes it. The key is the one of that number on the frame; the UAV tablet prints F1-F4 only, 5-8 are pressed on their labels. | `tacbft_devices_tabF7` |
| Tablet key 8 opens | More (turns the keys to the next page) | any app or map tool | What this key opens on the tablets: an app or a map tool. Again closes it. The key is the one of that number on the frame; the UAV tablet prints F1-F4 only, 5-8 are pressed on their labels. | `tacbft_devices_tabF8` |
| Tablet: MORE pages | "" | text | What the F keys open on the pages MORE turns to, in order, comma separated app and tool ids, none for an empty key (SETTINGS > KEYS sets them one by one). Empty: every app and tool that is on no key. | `tacbft_devices_moreOrder` |

### Key labels

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Tablet key labels | on | on / off | Shows what each tablet key does beside it: the app or tool it opens, where Left and Right go, zoom or scroll on Up and Down. A question's answers, and your nets while you hold a radio key, show whatever this is. Off gives the tablet's map the room. | `tacbft_devices_hintsBasic` |
| Phone and flight panel key labels | off | on / off | Shows what each key of the phone and the flight panels does beside it, over their map. Off: nothing over the map, not a question's answers, not your channels. | `tacbft_devices_hintsSmall` |
| Key label style | Icon | Words / Words and icon / Icon | How a key label shows what the key does: words, words and an icon, or an icon. An answer, a net or an app with no icon is always words. | `tacbft_devices_keyLabels` |

### Two flight panels

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Two flight panels: Shift + F3 / F4 apps | "" | text | On NGBM Flight Panels (Left) or (Right), the apps Shift + F3 / F4 step through on the panel with the F keys, in order, comma separated app ids (SETTINGS > KEYS sets them one by one). Empty: every app. | `tacbft_devices_cycleOrder` |

## TAC-BMS Player: Device look

### Screen

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Pop-up hints | on | on / off | Shows a card the first time you open the map, a map tool, an app or a page of the phone: what it is and which keys do what. GOT IT closes a card for good. SETTINGS > SETUP on the tablet shows them all again. | `tacbft_devices_tipsOn` |
| Squad list | off | on / off | Shows your squad's other men in a list over the map of the phone and side devices: number, name, talking, wounded, no link. | `tacbft_devices_squadList` |

### Size and place

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Tablet size | 100 % | 50 - 100 % | How much of the monitor the tablet fills when it is open. 1 is as large as the screen allows; smaller leaves the world visible around it. | `tacbft_devices_tabletFill` |
| Phone size | 25.5 % | 15 - 50 % | How tall the phone's walking view is, as a fraction of the screen's height. The frame keeps its shape; this only scales it. | `tacbft_devices_phoneFill` |
| Phone position | Centre | Centre / Left / Right | Where the phone's walking view sits along the bottom of the screen. | `tacbft_devices_phonePosition` |
| Phone map zoom | 0.015 | 0.005 - 4 | How far the phone and side devices' map is zoomed in. Smaller is closer. The map always stays centred on you. | `tacbft_devices_phoneZoom` |
| Squad names size | 1 | 0.5 - 2 | How big your squad's names are on the handheld's walking view. | `tacbft_devices_squadNamesSize` |
| Flight panel size | 44 % | 33 - 56 % | How tall a flight panel is, as a fraction of the screen's height. | `tacbft_devices_sideFill` |
| Flight panel edge | Left | Left / Right | Which lower corner of the screen the NGBM Flight Panel sits in. NGBM Flight Panels (Left) and (Right) take both corners. | `tacbft_devices_sideEdge` |
| Device opacity | 100 % | 40 - 100 % | How solid the phone or side device is on screen while walking. 1 is fully opaque. | `tacbft_devices_overlayOpacity` |

### Look

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Tablet frame | Auto (UAV skill decides) | Auto (UAV skill decides) / Large tablet / UAV tablet (grips) | Which frame the tablet wears on foot: Auto (the UAV tablet with grips for the UAV skill, the large tablet otherwise), or always the large or the UAV tablet. In an aircraft it is always the flight tablet. The large and UAV screens are the same size. | `tacbft_devices_tabletFrame` |
| Device frame light | Auto (night frame after dark) | Auto (night frame after dark) / Day frame / Night frame | Which frame every device wears: Auto (the night frame, dark with the keys lit, while the sun is down; the day frame otherwise), always the day frame or always the night frame. | `tacbft_devices_frameLight` |
| Map first accent | White | White / Amber | The colour of your own range and bearing and nav lines on the map. White by default; amber is close to the unknown-affiliation yellow. | `tacbft_devices_mfAccent` |
| Device grid digits | 8 figures | 8 figures / 10 figures | How many figures the GPS grid on the phone, side devices and tablet bar shows: 8 (10 m square, the default) or 10 (1 m). | `tacbft_devices_gridDigits` |
| Save pictures | on | on / off | Take Picture saves what you see to your disk, with a phone or ATAK carried. Off: the key does nothing. | `tacbft_devices_savePictures` |

### Compass

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Compass day colour | [0.08, 0.08, 0.08, 1] | colour | The compass arrow on the device maps by day. | `tacbft_tacpad_compassDay` |
| Compass night colour | [1, 1, 1, 1] | colour | The compass arrow on the device maps at night. | `tacbft_tacpad_compassNight` |

## TAC-BMS Player: Draw, tools & ARTY

### ARTY calculator

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| ARTY: MRSI solutions | on | on / off | The calculator lists up to three solutions from one gun, with the delay to fire each, so the rounds land together. | `tacbft_tacpad_apps_artyMrsi` |
| ARTY: MRSI reload gap (s) | 6 | 2 - 30 | Two MRSI solutions are offered only when their times of flight differ by at least this - the time your crew needs to reload and re-lay. | `tacbft_tacpad_apps_artyMrsiGap` |
| ARTY: gun search range (m) | 100 | 10 - 500 | Not in a gun, the calculator solves for the nearest artillery piece within this distance. | `tacbft_tacpad_apps_artyGunRange` |

### Draw bar

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Draw bar: APP-6 side colours | on | on / off | The first row of colours: the APP-6 standard identity colours (on), or the game's own side colours (off). | `tacbft_draw_app6` |

### Nav route

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Active leg | None | any app or map tool | The colour of the line from you to the next point. | `tacbft_draw_navActive` |
| Remaining legs | None | any app or map tool | The colour of the legs after the next point. | `tacbft_draw_navRest` |

### Drop marks

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Mark 1 | OPFOR:INF | any app or map tool | What DROP MARK's button 1 drops. | `tacbft_draw_mark1` |
| Mark 2 | OPFOR:MOTOR_INF | any app or map tool | What DROP MARK's button 2 drops. | `tacbft_draw_mark2` |
| Mark 3 | OPFOR:ARMOR | any app or map tool | What DROP MARK's button 3 drops. | `tacbft_draw_mark3` |
| Mark 4 | OPFOR:AIR | any app or map tool | What DROP MARK's button 4 drops. | `tacbft_draw_mark4` |
| Mark 5 | BLUFOR:INF | any app or map tool | What DROP MARK's button 5 drops. | `tacbft_draw_mark5` |
| Mark 6 | UNKNOWN:UNKNOWN | any app or map tool | What DROP MARK's button 6 drops. | `tacbft_draw_mark6` |
| Mark 7 | POINT:MIL_OBJECTIVE | any app or map tool | What DROP MARK's button 7 drops. | `tacbft_draw_mark7` |
| Mark 8 | POINT:MIL_WARNING | any app or map tool | What DROP MARK's button 8 drops. | `tacbft_draw_mark8` |

### Map tools

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Bearing units | Both | Degrees / Mils / Both | How the ruler, protractor and route give a bearing. | `tacbft_maptools_angleUnit` |
| Second grid | None | None / Lat / long / MGRS | READ GRID's second line: latitude and longitude, or MGRS, from the terrain's geo point. Not every terrain has one. | `tacbft_maptools_gridSecond` |
| Range ring spacing | 100 | 25 - 2000 | Metres between the RINGS tool's rings. | `tacbft_maptools_ringStep` |
| Range rings | 5 | 1 - 10 | How many rings the RINGS tool draws. | `tacbft_maptools_ringCount` |

### Vector

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Enable Vector Personal Waypoint | on | on / off | Allows dropping a waypoint only you can see on the point aimed at through a [TAC] Vector Designator. One at a time; aiming at it again clears it. | `tacbft_vector_waypointEnabled` |
| Vector Waypoint Type | "mil_dot" | text | Marker type for the personal waypoint. Smaller than the shared target marker - mil_dot is a good default. | `tacbft_vector_waypointType` |
| Vector Waypoint Colour | "ColorYellow" | text | Marker colour for the personal waypoint. Something the shared marker is not. | `tacbft_vector_waypointColor` |

## TAC-BMS Player: Flight

### Flight

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Flight units | Knots, feet, nautical miles | Knots, feet, nautical miles / km/h, metres, kilometres | What the flight apps say heights, speeds and ranges in. | `tacbft_flight_units` |
| Joker fuel | 40 % | 5 - 95 % | The fuel you start an aircraft's JOKER at. Change it for one aircraft in STATE. | `tacbft_flight_joker` |
| Bingo fuel | 25 % | 5 - 95 % | The fuel you start an aircraft's BINGO at. Change it for one aircraft in STATE. | `tacbft_flight_bingo` |

### Hatchet H-60

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Pop up on your device as well | off | on / off | A message that went to the cockpit also pops up on your own screen. It is in TAC//MSG either way. | `tacbft_hatchet_alsoDevice` |
| Show your device in the cockpit | off | on / off | The phone or the flight panels stay up in a Hatchet cockpit, which has its own screens. | `tacbft_hatchet_showDevices` |

## TAC-BMS Player: Map BFT

### Squad

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Member voice rings | on | on / off | A ring round a member's mark while he talks: red on a radio net, magenta in direct voice. Needs game voice (tacbft_voice). | `tacbft_bft_memberVoiceRings` |
| Hide own group marker | on | on / off | Your own group's marker is not drawn on your map - it sits on top of you and hides the ground. Everyone else on your side still sees it, and your own men keep their member marks. | `tacbft_bft_hideOwnGroup` |
| Squad labels | Number only | Number and name / Number only | How each man of your squad is written on the map: his number and name, or his number only. | `tacbft_bft_memberLabel` |

### Tracks

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Track labels | Call sign | Call sign / Call sign and age / Off | What is written beside a track. A stale track always shows its age unless labels are off. | `tacbft_bft_trackLabels` |
| Stale fade | 40 | 10 - 90 | How strong a stale track is drawn, in percent of full strength. | `tacbft_bft_staleFade` |

### Colours

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Friendly colour | [0.29, 0.565, 0.851] | colour | Friendly tracks outside your squad. | `tacbft_bft_colourFriendly` |
| Hostile colour | [0.851, 0.325, 0.31] | colour | Reported enemy tracks. | `tacbft_bft_colourHostile` |
| Neutral colour | [0.361, 0.722, 0.361] | colour | Reported neutral tracks. | `tacbft_bft_colourNeutral` |
| Unknown colour | [0.91, 0.773, 0.278] | colour | Reported tracks nobody has identified. | `tacbft_bft_colourUnknown` |
| Runway colour | [0.85, 0.35, 0.95] | colour | The box drawn over a runway and its numbers. | `tacbft_bft_colourRunway` |
| Target number colour | [0.91, 0.773, 0.278] | colour | The target number label beside an enemy track. | `tacbft_bft_colourTargetNumber` |
| Selected colour | [0.612, 0.78, 0.949] | colour | The icon menu's outline, and the path and range lines. | `tacbft_bft_colourSelected` |

### Runways and helipads

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Show runways | on | on / off | Runways from the terrain's airfield data and placed airports. The RUNWAYS layer turns them on and off. | `tacbft_bft_showRunways` |
| Show approach cones | on | on / off | A thin cone off each runway's landing end. | `tacbft_bft_showApproachCones` |
| Show helipads | on | on / off | Placed helipads as H markers. The HELIPADS layer turns them on and off. | `tacbft_bft_showHelipads` |

### C2

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| HUD: C2 measures | on | on / off | Draw phase lines, boundaries, routes, objectives and points in the world (AiTR goggles). LOAs and no-fire areas always draw. | `tacbft_c2_hud` |
| C2 board: TIC rows first | on | on / off | Squads in contact sort to the top of the C2 board. | `tacbft_c2_ticTop` |
| C2 board: distance refresh (s) | 5 | 1 - 30 | How often a board cell with no status shows the squad leader's distance to its measure again. | `tacbft_c2_distanceTick` |

## TAC-BMS Player: Tacpad & alerts

### Messages

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Seed test traffic | off | on / off | Posts three sample threads - a FLASH CASEVAC, a SITREP and a CONTACTREP - shortly after you join, so the reader has something in it. For testing the UI; leave off on an operation. | `tacbft_messaging_seedTest` |

### Notifications

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Enable stacked notifications | on | on / off | Off falls back to the plain hint the caller would otherwise have used. | `tacbft_notify_enabled` |
| Hide notifications | off | on / off | Shows no popup and no hint. Notifications are still kept in the tacpad reader's LOG view. | `tacbft_notify_hidden` |
| Corner | Top right | Top left / Top right / Bottom left / Bottom right | Which corner the stack grows from. | `tacbft_notify_corner` |
| Max on screen | 4 | 1 - 6 | Notifications shown at once; the rest queue until a slot frees. | `tacbft_notify_maxVisible` |
| Duration (sec) | 8 | 2 - 30 | How long a notification stays before it fades out. | `tacbft_notify_duration` |
| Width | 22 % | 10 - 50 % | Width of the stack as a fraction of the safe zone. | `tacbft_notify_width` |
| Text size | 1 | 0.5 - 3 | Scales the notification text. The panel grows with it, so a larger size means taller notifications rather than cramped ones. | `tacbft_notify_fontSize` |
| Font | Roboto Condensed | Roboto Condensed / Roboto Condensed Bold / Purista Medium / Purista Bold / Etelka Narrow / Etelka Monospace / Lucida Console / Tahoma Bold | Typeface for notifications. The monospace and console faces suit a technical readout; the Purista faces are what Arma's own UI uses. | `tacbft_notify_font` |

### Tacpad

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Enable tacpad | on | on / off | Draws the tacpad panels on the map screen. Off leaves the vanilla map exactly as it was. | `tacbft_tacpad_enabled` |
| Display mode | Tablet | Native / Tablet | NATIVE draws the tacpad on the map screen as it always has. TABLET takes it off the map and puts the same screens inside a device - open it from the ACE self-interaction menu under Equipment, or its key. The vanilla map stays a plain map. | `tacbft_tacpad_displayMode` |
| Panel opacity | 92 % | 30 - 100 % | How solid a panel's ground is over the map. The text stays fully opaque at any setting - a translucent panel you cannot read is not a panel. | `tacbft_tacpad_opacity` |
| Keep clear of reserved areas | on | on / off | Slides a panel out of the game menu, the chat overlay and the map's scale and contour legend when you drop it on one. Off lets you put a panel anywhere, including on top of your own chat. | `tacbft_tacpad_respectZones` |
| Quick replies | [roger, wilco, WAIT ONE, SMOKE OUT, LZ SECURE, NEGATIVE] | text | The buttons under an open thread, separated by commas. A template id (roger, wilco, inprogress, cantco, close) sends that reply; anything else is sent as the words themselves. Five per row. | `tacbft_tacpad_quickReplies` |
| UI size | 1 | 0.5 - 2 | Scales the whole tacpad - panels, rows and type together. The in-game settings screen steps it by 1, 5 or 10 percent; this is the same number. | `tacbft_tacpad_uiScale` |
| Text size | 1.2 | 0.6 - 2.5 | Scales all tacpad text. Rows and headers grow with it, so a larger setting means fewer rows visible rather than text spilling out of them. | `tacbft_tacpad_textScale` |

### Colours

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Colour scheme | TAC-BMS Night | TAC-BMS Day / Field Grey / Olive / Sand / TAC-BMS Night / Night / Red / Night Olive / Night Sand / Custom | Four day grounds and four night ones, in matching pairs: TAC-BMS DAY with TAC-BMS NIGHT (the unit's ranger green and tan; night is the default), FIELD GREY with NIGHT / RED, OLIVE with NIGHT OLIVE, SAND with NIGHT SAND. A night scheme is a dark ground with the day scheme's own accent held down to what does not blow your eyes out at 0200. CUSTOM uses the three colours below. Also switchable in-game from the gear under the message reader. | `tacbft_tacpad_scheme` |
| Custom: ground | "" | text | Panel background as r,g,b from 0 to 1, e.g. 0.05,0.06,0.05. Used only by the Custom scheme. | `tacbft_tacpad_customGround` |
| Custom: text | "" | text | Text and divider colour as r,g,b from 0 to 1. Used only by the Custom scheme. | `tacbft_tacpad_customInk` |
| Custom: accent | "" | text | Selection, alerts and FLASH traffic as r,g,b from 0 to 1. Used only by the Custom scheme. | `tacbft_tacpad_customAccent` |
| Button colour | "" | text | Fill of every button, hex (#4CAF50) or r,g,b from 0 to 1. Empty: the colour scheme's. Picked from swatches on the tablet: SETTINGS > THEME. | `tacbft_tacpad_buttonColour` |
| Button text colour | "" | text | Text on a button that has a colour of its own, hex or r,g,b from 0 to 1. Empty: the colour scheme's. | `tacbft_tacpad_buttonText` |

### Panels and tiles

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Show live tiles | on | on / off | The band across the top of the tablet: weather, timer, radio and the other apps that have a tile. Clicking a tile opens that app. Which tiles, and in what order: SETTINGS > LIVE TILES. | `tacbft_tacpad_apps_show_tiles` |
| Live tiles at | Top | Top / Side | Where the tablet shows its live tiles: across the top, or down the left of the map. | `tacbft_tacpad_apps_tilePlace` |
| Live tile rows | One row | One row / Two rows | How many rows the tile band stands in. One is the design's band across the top; two stacks the same tiles in half the width. | `tacbft_tacpad_apps_tileRows` |
| Show squad list | on | on / off | The left rail: one row per man with a health swatch. | `tacbft_tacpad_apps_show_squad` |
| Show message reader | on | on / off | The docked message reader. Needs the messaging addon - without it the panel says so. | `tacbft_tacpad_apps_show_reader` |
| Show troops in contact button | on | on / off | The big one under the rail. One press marks the map, alerts the side and files a contact report on the command net. A mission that would rather a contact report was filled in properly can take it off the screen. | `tacbft_tacpad_apps_show_tic` |
| Show map tools | on | on / off | The tool strip along the bottom: centre, ruler, protractor, route, grid, viewshed and clear. | `tacbft_tacpad_apps_show_tools` |
| Show settings gear | on | on / off | The gear under the message reader that opens the settings screen. Off leaves Addon Options as the only way to change the suite. | `tacbft_tacpad_apps_show_settings` |
| Live tile layout | "" | text | Tile id to slot number or off, comma separated - medic:1,arty:off. Set it from the tablet: SETTINGS > LIVE TILES. Tiles not named show in the default order. | `tacbft_tacpad_apps_tileLayout` |

## TAC-BMS Player: Vehicle

### Fuel

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Fuel low | 60 % | 5 - 95 % | At or under this the word FUEL is yellow, on VEHICLE STATUS and its tile. | `tacbft_devices_vehicleFuelLow` |
| Fuel critical | 30 % | 5 - 95 % | Under this the word FUEL is red, on VEHICLE STATUS and its tile. | `tacbft_devices_vehicleFuelCritical` |

## TAC-BMS Player: Watch

### TAC//WRIST

| Setting | Default | Values | What it does | Variable |
|---|---|---|---|---|
| Screen: Time | on | on / off | The Time screen is in the watch's cycle. | `tacbft_wrist_screen_time` |
| Screen: Squad | on | on / off | The Squad screen is in the watch's cycle. | `tacbft_wrist_screen_squad` |
| Screen: Nav | on | on / off | The Nav screen is in the watch's cycle. | `tacbft_wrist_screen_nav` |
| Screen: HALO | on | on / off | The HALO screen is in the watch's cycle. | `tacbft_wrist_screen_halo` |
| Screen: Dive | on | on / off | The Dive screen is in the watch's cycle. | `tacbft_wrist_screen_dive` |
| Screen: Net | on | on / off | The Net screen is in the watch's cycle. | `tacbft_wrist_screen_net` |
| Auto: Nav | on | on / off | The Nav screen comes up by itself when you set a waypoint, and goes back when that ends. F2 pins a screen and stops this. | `tacbft_wrist_auto_nav` |
| Auto: HALO | on | on / off | The HALO screen comes up by itself in freefall or under a canopy, and goes back when that ends. F2 pins a screen and stops this. | `tacbft_wrist_auto_halo` |
| Auto: Dive | on | on / off | The Dive screen comes up by itself underwater, and goes back when that ends. F2 pins a screen and stops this. | `tacbft_wrist_auto_dive` |
| Opening screen | Time | Time / Last used | The screen the watch shows when raised. | `tacbft_wrist_openScreen` |
| Altitude on HALO | Above ground | Above ground / Above sea level | What the HALO screen measures from. F1 on the screen flips it. | `tacbft_wrist_haloAltitude` |
| Height units | Metres | Metres / Feet | Altitude and depth. F1 on the Dive screen flips it there. | `tacbft_wrist_units` |
| Opening height | 1000 | 100 - 4000 | Metres above ground you mean to open at. The HALO screen counts down to it. | `tacbft_wrist_openHeight` |
| Squad range | 50 m | 50 m / 100 m / 250 m | The Squad screen's outer ring, in metres. F1 on the screen steps it. | `tacbft_wrist_squadRange` |
| Backlight | Auto | Auto / Manual | Auto: lit at night, F4 turns it off. Manual: off until F4. | `tacbft_wrist_backlight` |
| Ring: waypoints | on | on / off | A blue dot on the ring at each waypoint's bearing, up to four: your map waypoint, then your group's. | `tacbft_wrist_ringWaypoints` |
| Local time offset | 0 | -12 - 14 | Hours added to mission time for the Time screen's local clock. Mission time is Zulu, as TAC//MSG writes it. F1 on the Time screen flips local and Zulu. | `tacbft_wrist_localOffset` |
| Position across | 8 | 0 - 95 | Left edge of the watch, in percent of the screen width. | `tacbft_wrist_posX` |
| Position down | 62 | 0 - 95 | Top edge of the watch, in percent of the screen height. | `tacbft_wrist_posY` |
| Size | 100 | 50 - 200 | Watch size, in percent. | `tacbft_wrist_size` |
