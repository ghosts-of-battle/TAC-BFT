# DESIGN_BFT_FUNCTIONS

Data model, state machines, functions, events, settings, checks. Behaviour only, no code.

Notes to Code:

- This repo is empty. Names below are proposals with a `tacbft_` prefix. Pick the final prefix and keep one scheme.
- A working BFT already exists in `D:\Git\jmsb-custom-mod\addons` (`jmfsb_` prefix). Port what works. Do not write a second BFT from nothing.
- Hard dependency: CBA. Everything else is optional. See section 11.

## 1. Pieces

```mermaid
flowchart LR
  S[Sampler] --> T[Track table]
  D[Drone detection] --> T
  R[Reports and marks] --> T
  A[Runways and helipads] --> T
  X[Registered layers] --> T
  E[EW / jamming] --> L[Link state] --> S
  T --> V[View filter] --> M[Map layer]
  T --> B[BFT tile]
  T --> H[Hatchet BFT feed]
  C[CBA settings] --> S
  C --> V
  W[Mode and view state] --> U[Device renderer]
  M --> U
  N[Notifications] --> K[Break-through] --> U
```

One track table holds everything that can be on the map. A view is a filter over it. A new feature is a new kind of row, not a new system.

Everything runs on the client. Unit positions are already on every client, so the sampler adds no network traffic. Only human actions are sent: reports, marks, target numbers, clears.

## 2. Data

### 2.1 Track record

| Field | Type | Notes |
|---|---|---|
| id | string | Net ID, or a generated ID for non-objects |
| kind | enum | self, squad, friendly, friendlyAir, hostile, hostileAir, neutral, unknown, runway, helipad, measure |
| layer | string | Which view layer draws it |
| source | enum | sampler, person, drone, aircraft, terrain, registered |
| sourceName | string | Callsign of the reporter or drone |
| callsign | string | |
| teamColour | colour | squad only |
| roleLetter | string | TL, +, R, FO or empty |
| pos | position | Last reported, not current |
| heading | number | Last reported |
| altitude | number | Air tracks |
| lastReport | time | Mission time of the last good sample |
| state | enum | live, stale, dropped |
| gpsOk | bool | false draws the slash |
| suspected | bool | true draws the dashed frame |
| count | number | Cluster or roll-up size |
| type | string | INF, VEH, ARMOR, AA and so on |
| targetNumber | record or none | label, assigned at, by squad |
| expires | time or never | Drone contacts |

### 2.2 Per-player state

| Field | Stored |
|---|---|
| mode per device class: full, bftOnly | Profile |
| view per device class | Profile |
| quick-view set | Profile |
| filters per view | Profile |
| linkState | Memory |
| breakThrough: on, reason | Memory |
| peekOpen | Memory |
| lockedTrack, rangeLine | Memory |
| Aircraft display: panel positions, sizes, pages, active panel, instrument mode | Profile |

## 3. Track life cycle

```mermaid
stateDiagram-v2
  [*] --> Live: first report
  Live --> Live: report received
  Live --> Stale: no report for staleAfter
  Stale --> Live: report received
  Stale --> Dropped: no report for dropAfter
  Dropped --> Live: report received
```

A unit reports on a tick when all are true:

- it carries a device, or is in a vehicle
- it is not being jammed
- the viewer is not being jammed

Otherwise the record keeps its old position and ages. `gpsOk` goes false as soon as a report is missed for a jamming reason, which draws the slash before the fade.

| Kind | Sampled | Ages | Removed |
|---|---|---|---|
| squad, friendly, friendlyAir | Yes | Yes | At dropAfter |
| hostile, neutral, unknown from a person | No | Shows age | Only by a manual clear |
| hostile, unknown from a drone | While the drone holds it | Yes | At `expires` |
| runway, helipad | No | No | Never |

## 4. Sampler

| Rule | Value |
|---|---|
| Tick, squad tracks | 2 s |
| Tick, other tracks | 5 s |
| Runs when | A device is equipped. It need not be open |
| Amber link | Tick interval doubled |
| Red link | No samples accepted |
| Between ticks | No interpolation. Tracks jump |

## 5. Link state

| State | Set when |
|---|---|
| white | Device equipped less than 10 s ago |
| green | Normal |
| amber | Partial jam |
| red | Fully jammed, or no device |

Set by the EW side through one call. With no EW mod loaded it is green after start-up.

## 6. Mode and view

```mermaid
stateDiagram-v2
  [*] --> Full: default mode = Full
  [*] --> BftOnly: default mode = BFT only
  Full --> BftOnly: button / keybind
  BftOnly --> Full: Show all / F4
  BftOnly --> Peek: F3 held or handle
  Peek --> BftOnly: release / timeout
  BftOnly --> BreakThrough: FLASH or TIC
  BreakThrough --> BftOnly: acknowledged
```

| Rule | Behaviour |
|---|---|
| Mission start | Each device class opens in its default mode and default view |
| "Last used" | Opens in the mode and view stored in the profile |
| Device swap | The new device opens in its own class's current mode and view |
| Respawn | Unchanged |
| View change | Does not change mode. Mode change does not change view |
| Role gate | A view the player may not use is left out of the bar and the cycle |

## 7. Functions

| Function | In | Out | Does |
|---|---|---|---|
| sampleTracks | tick class | — | Updates sampled records that pass the section 3 test |
| ageTracks | — | — | Moves records through live, stale, dropped. Expires drone contacts and target numbers |
| getTracks | view, filters | list | The only way the map layer and tile read tracks |
| getCounts | — | live, stale | Tile value |
| setLinkState | state, reason | — | Called by the EW side |
| addReportedTrack | kind, pos, type, source | id | Person reports and SPOT-type templates. Synced to all |
| editTrack | id, fields | — | Marker action |
| clearTrack | id | — | Manual clear. Synced |
| registerLayer | layer name, provider | — | Lets another addon supply rows for a layer |
| droneScan | drone | — | Finds enemies in the cone with line of sight. Creates, updates, clusters and identifies contacts |
| droneMark | drone, pos | id | Operator mark. Creates a permanent reported track |
| assignTargetNumber | track id | label | Lowest free 1-9 for the caller's squad. Recycles the oldest at nine. Synced |
| squadAbbrev | group | string | README decision D8 |
| scanAirfields | — | — | Builds runway rows from terrain and dynamic airports |
| scanHelipads | — | — | Builds helipad rows and clusters |
| openMenu | track id | — | Icon action menu for that kind |
| actMessage | track id | — | Calls the messaging interface |
| actTuneRadio | track id | — | Calls the radio interface |
| actWaypoint | track id or pos | — | Sets a waypoint |
| actPath | track id | — | Draws a straight route |
| actRangeLine | track id or none | — | Pins or clears |
| actLock | track id or none | — | Map follows |
| actFires | track id, cff or cas | — | Ensures a target number, then calls the messaging interface with grid and number |
| setMode | device class, mode | — | Saves to profile, raises the event |
| toggleMode | — | — | Button and keybind |
| peek | on or off | — | Tile row over the map |
| setView | device class, view | — | Saves to profile, raises the event |
| cycleView | +1 or -1 | — | Within the quick-view set |
| viewAllowed | view | bool | Role gate |
| regionVisible | region, device class | bool | Single source for the mode table in the UI spec. Renderers ask this |
| breakThrough | reason, on or off | — | Forces the notification row in BFT only |
| airPanelOpen / Close | panel 1 or 2 | — | Aircraft display |
| airSetPage | panel, page | — | Enforces "different data" |
| airSoftKey | F1-F4 | — | Dispatches by the active panel's page |
| airFullScreen | on or off | — | |
| airInstruments | — | values | Heading, speed, altitude, climb, pitch, bank, fuel, wind |
| hatchetFeed | — | — | DESIGN_HATCHET_BRIDGE.md section 5 |
| hatchetSend / hatchetReceive | message | — | DESIGN_HATCHET_BRIDGE.md section 3 |

## 8. Events

| Event | Raised when |
|---|---|
| tracksChanged | A sample, age or edit pass changed anything |
| linkChanged | Link state changes |
| modeChanged | Mode changes |
| viewChanged | View changes |
| peekChanged | Peek opens or closes |
| breakThroughChanged | Break-through starts or ends |
| targetNumberAssigned / Expired | |
| airPageChanged | An aircraft display panel changes page |

## 9. CBA settings

Client:

| Key | Type | Default |
|---|---|---|
| defaultMode_full, _phone, _side | list: full, bftOnly, last | full |
| defaultView_full | list of views, or last | TAC |
| defaultView_phone, _side | list | Ground |
| defaultView_vehicle | list | Vehicle |
| quickViews | up to four views | Ground, TAC, Vehicle, Commander |
| keepNetChipsFull | bool | false |
| flashBreaksThrough | bool | true |
| peekTimeout | seconds | 5 |
| trackLabels | list: callsign, callsignAge, off | callsign |
| staleFade | percent | 40 |
| colour_self, _friendly, _hostile, _neutral, _unknown, _targetNumber, _selected, _flashBar | colour | DESIGN_BFT_UI.md section 10 |
| showRunways, showApproachCones, showHelipads | bool | true |
| air_instrumentMode | list: off, strip, split, full | strip |
| air_speedUnits, air_altUnits | list | knots, feet |
| air_lowAltWarning | height, 0 = off | 0 |
| air_secondPanel | bool | false |
| air_frame | list: auto, left, right | auto |
| air_inHatchet | bool | false |
| One toggle per instrument | bool | true |

Server:

| Key | Type | Default |
|---|---|---|
| staleAfter | seconds | 60 |
| dropAfter | minutes, 0 = never | 10 |
| tickSquad, tickOther | seconds | 2, 5 |
| nearbyRadius | metres | 2000 |
| targetNumberLife | minutes | 5 |
| roleGates | bool | true |
| firesGate | bool | true |
| droneContacts | bool | true |
| droneIdentifyRange | metres | 600 |
| droneClusterSize | metres | 50 |
| droneContactLife | minutes | 10 |
| helipadsInvisible | bool | true |
| helipadClusterSize | metres | 100 |
| maxTracksDrawn | number | 150 |
| Hatchet settings | | DESIGN_HATCHET_BRIDGE.md section 7 |

Keybinds, all unbound: toggle BFT only, next view, previous view, peek tiles, flip active air panel, drone operator mark.

## 10. Draw budget

Drawing many markers every frame on the Arma map is expensive. This design adds rings, cones and labels.

- Hard cap on drawn tracks per view (`maxTracksDrawn`). Over the cap, drop the farthest non-squad tracks first.
- Labels off below a zoom level.
- Roll-up in Commander view is a draw saving as well as a display choice.
- The artificial horizon is the only thing that must redraw every frame. Everything else follows the tick.
- Measure frame cost in phase 1 with 100 tracks before adding more layers.

## 11. Optional interfaces

Each is detected at load. Each has a fallback.

| Interface | Used for | Fallback when absent |
|---|---|---|
| Notifications | Break-through, alerts | Own minimal banner |
| Role flags `isJFO`, `isISR` | View gates, fires gate | Everything open |
| Messaging | Message, CFF, CAS actions. MSG, STAT, LOAD pages. Address list | Actions hidden. Pages left out |
| Live tile row | BFT tile, peek | No tile row. Mode toggle still works from the map button |
| Net chips | Bottom row, tune radio | Row hidden. Tune radio hidden |
| EW zones | Link state, jamming | Always green |
| Support engine | Messageable AI assets | AI aircraft not messageable |
| ACE | MicroDAGR waypoints | Engine waypoints only |
| Hatchet H-60 | Bridge | Bridge off |

## 12. Acceptance checks

Phase 1:

1. Phone in Full, press the button: tile row and notification row go, net chips stay, map grows.
2. Large tablet in Full, press the button: net chips go too.
3. Phone default mode set to BFT only, restart: phone opens in BFT only, tablet in Full.
4. In BFT only, hold F3: tile row slides over the map. Release: it goes.
5. In BFT only, receive a FLASH: notification row appears, tile row does not. Acknowledge: row goes.
6. In BFT only, receive a ROUTINE: nothing appears except the peek handle count.
7. A squadmate drops his device: his marker stops moving, fades to 40% in his team colour with an age label after 60 s, disappears after 10 min.
8. He picks it up: marker goes full strength at his real position on the next tick.
9. Walk into a jammer: dot goes red, tracks freeze and get the slash, then fade at 60 s. Map stays up.
10. Change the Hostile colour setting: every hostile marker changes.
11. Tap a friendly, Tune radio: the active net chip changes.
12. Tap an enemy, Target number: label reads squad abbreviation and 1. Do it nine more times: the first number is recycled.
13. Wait out the target number life: label fades and goes, marker stays.
14. Tile count matches the live and stale markers on the map.

Phase 2:

15. Tap the view chip: bar shows the quick views. Pick Commander: squads roll up.
16. F1 and F2 in BFT only cycle the quick views.
17. A player without the role does not see STRIKE in the bar.
18. On Altis, Airspace view shows every airfield with runway numbers. Helipads show as "H", clustered until zoomed.
19. Fly a drone over enemies: an unknown marker appears, turns hostile inside 600 m, follows them. Fly away: dashed, fading, gone at 10 min.
20. Operator mark: the marker is still there after 30 min.

Phase 3:

21. Take a pilot seat: the floating panel opens where it was last left, on MAP.
22. Drag and resize it. Leave and re-enter: it is where it was.
23. Turn on the second panel. Set both to MAP: they swap instead.
24. Numpad 5-8 act on the active panel only.
25. Full screen shows one page, the flight strip and the scratchpad. Closing restores both panels.
26. Drag a panel across the screen centre: the frame mirrors.
27. Instrument mode Strip shows heading, speed, altitude and climb on a vanilla helicopter.

Phase 4: DESIGN_HATCHET_BRIDGE.md section 8.
