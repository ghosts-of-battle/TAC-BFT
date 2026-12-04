# DESIGN_VIEWS

The seven map views, map features, drone contacts.
Pictures: DESIGN_BFT_VIEWS_MOCKUPS.html.

![Views mockups](images/mockups_views.png)

## 1. What a view is

A view is a named set of map layers. It is separate from the mode (Full / BFT only).

How views are switched is in DESIGN_BFT_UI.md section 4.

## 2. Layers per view

| Layer | Commander | Ground | Airspace | TAC | STRIKE | ISR | Vehicle |
|---|---|---|---|---|---|---|---|
| Own squad, individuals | Rolled up | Yes | Faded | Yes | Faded | Faded | Dismounts only |
| Other friendlies | Rolled up by squad | Nearby | Faded | Nearby | Fire units only | Faded | Vehicles, rolled up when far |
| Reported enemy | Yes | Yes | Air defense only | Yes | Yes | Yes | Yes, anti-armour emphasised |
| Target numbers | Yes | Yes | No | Yes | Yes, large | Yes | Yes |
| Control measures | Yes | Yes | LZs only | Yes | No | No | Routes, checkpoints, phase lines |
| Air tracks | Yes | No | Yes, with altitude and heading | Nearby | Yes | Drones only | Nearby |
| Airspace measures | No | No | Yes | No | Yes | No | No |
| Threat rings | Yes | No | Yes | Nearby | Yes | Yes | Yes |
| Impact areas, gun-target lines | No | No | Yes | Yes | Yes | No | No |
| Sensor footprints | No | No | No | No | No | Yes | No |
| Runways | Bar only | No | Yes, with approach cone | No | Bar only | No | No |
| Helipads | When zoomed in | When zoomed in | Yes | When zoomed in | No | No | No |
| Sustain pips | Yes | No | No | No | No | No | Convoy health |

"Nearby" is a radius setting, default 2 km.
"Rolled up" is one icon per squad or platoon with echelon dots and a count.
"Faded" is drawn small at low strength so it does not compete.

## 3. What each view is for

| View | For | Notes |
|---|---|---|
| Commander | Overview of all forces | Roll-up by default. Sustain pips: ammo, fuel, casualties |
| Ground | The squad on foot | No air picture |
| Airspace | Pilots, JFOs | Corridors, restricted zones, runways, helipads |
| TAC | Team leader's working view | Ground plus whatever air and fires are close |
| STRIKE | JFO | Targets with status, fire units with readiness, lines of fire |
| ISR | Drone operators | Where each sensor is looking and what it holds |
| Vehicle | Crews | Track-up, centred on the hull, route and checkpoints |

## 4. Access and defaults

| View | Who (when role gates are on) |
|---|---|
| Ground, TAC | Everyone |
| Vehicle | Anyone mounted. On foot it shows the last vehicle faded |
| Commander | Team leader and above |
| STRIKE | `isJFO` |
| ISR | `isISR` |
| Airspace | Pilots and `isJFO` |

Without DIVINER loaded there are no role flags, so all views are open.

| Device | Default view |
|---|---|
| Phone, side devices | Ground |
| Large tablet | TAC |
| Vehicle tablet | Vehicle |
| Aircraft display | TAC, track-up |

## 5. Layers with no data yet

Air tracks, airspace measures, threat rings, impact areas, sensor footprints and sustain depend on things outside this mod or not yet built.

Rule: every layer is fed through a registration call (DESIGN_BFT_FUNCTIONS.md section 7). A view ships with the layer in its list. The layer draws nothing until something registers data for it.

## 6. Runways

| Item | Behaviour |
|---|---|
| Source | The terrain's own airfield data: main airport, secondary airports, placed dynamic airports such as a carrier |
| When | Read once at mission start. Dynamic ones re-checked on a slow timer |
| Symbol | A bar along the runway heading |
| Label | Runway numbers from the heading, both ends: `09 / 27` |
| Name | Nearest named location |
| Approach | A thin cone off the landing end (Airspace view only) |
| Length | Estimated from the taxi points. If that fails, a fixed length |
| Settings | Show runways. Show approach cones |

Known: position and approach direction are stored per airport.
Not known: how reliable a length estimate is on modded terrains.
Terrains with no airport data detect nothing. A leader must be able to draw a strip by hand as a control measure.

## 7. Helipads

| Item | Behaviour |
|---|---|
| Source | Every placed helipad object, visible and invisible |
| Symbol | "H" marker |
| Label | Nearest named location plus a number: "Molos H3" |
| Clusters | Pads within 100 m collapse into one marker with a count until zoomed in |
| Rooftop and ship pads | Included. Elevation in details |
| Settings | Show helipads. Include invisible pads. Cluster distance |

## 8. Drone contacts

Friendly drones add enemy units to the map.

| Step | Behaviour |
|---|---|
| Source | Any friendly drone with a working link, player-flown or AI |
| Detects | Enemy inside its sensor cone with line of sight |
| First appears as | Unknown, with the drone's callsign as the source |
| Identified | Turns hostile with a type once inside identify range: INF, VEH, ARMOR, AA |
| While seen | Marker follows the enemy on each tick |
| When lost | Stays at the last position as a dashed "suspected" marker and fades |
| Grouping | One marker per cluster, with a count |

| Rule | Default |
|---|---|
| Who sees drone contacts | Every friendly with a link |
| Identify range | 600 m |
| Cluster size | 50 m |
| Expiry | 10 min after last seen |
| Drone jammed or link lost | No new contacts. Existing ones go suspected |
| Drone destroyed | Its live contacts go suspected at once |
| Operator mark | A key in the drone camera pins what is under the crosshair as a normal reported marker, which does not expire |
| Target numbers | Can be assigned to drone contacts |

The JMSB mod already has recon-contact rules for the watch HUD (seen within 2 km while someone has line of sight, dashed box without). Reuse that logic if it can be shared. Do not build a second detection system beside it.

## 9. Not built here

Corridors, restricted zones, gun-target lines and impact areas are drawn in the mockups to show what the Airspace and STRIKE views are for. Nothing in this mod creates them yet. They arrive through the layer registration call when a fires or airspace app exists.
