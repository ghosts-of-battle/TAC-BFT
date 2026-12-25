# RESEARCH

What real systems do, what was checked, and where it came from. Dec 3 2026.

How to read this: "read" means the source was opened and read through a summarising reader, or as source code. Anything else came from search result excerpts. Nothing here was tested in game.

## 1. Three generations of BFT

| | FBCB2 (2000s) | JBC-P (2015+) | Nett Warrior / ATAK |
|---|---|---|---|
| Where | Vehicle mount | Vehicle mount | Chest-mounted phone |
| Look | 1990s drop-down menus | Google Earth-style map with chat rooms | Android map app with a toolbar and radial menus |
| Input | Touch plus hardware keys | Touch-to-zoom, drag-and-drop | Touch. Tap a marker for a radial menu |
| Messaging | Free text and fixed formats | Chat groups plus fixed formats | Chat filtered by team |

## 2. FBCB2 JCR screen

From the operator quick reference handbook (read, about 80%). Positions are approximate: the handbook's callouts were scrambled in text extraction.

- Own grid and cursor grid always on screen, as MGRS strings. Date-time group in local or Zulu.
- Comms and GPS health as coloured dots: green, amber, red. White means unknown.
- A classification banner on every window. Chat rooms are always unclassified.
- A FIPR button with a count of queued messages. Folders for Inbox, Flash, Immediate, Priority, Routine.
- Map scale as a ratio with a North Up label. Auto Center snaps to the own vehicle.
- A Windows-style bottom bar: Start, Ops, active task count, the role name.
- A filter dialog with four panes (Labels, Friendly, Enemy, Georef) and a printed warning that filtering off friendly data raises fratricide risk.
- Quick-send reports: IED, VBIED and dismount SPOT reports, MEDEVAC, call for fire, obstacle, NBC1, MAYDAY. Sending a SPOT report drops an icon at the reported location.
- Chat with a buddy list and rooms. A tab flashes on a new message.

Not in the handbook: how icons and labels are drawn, how stale positions look.

## 3. ATAK screen

From the ATAK 4.5 user guide (read, about 95%).

- One toolbar across the top. North arrow upper left: tap for north-up / track-up.
- Self marker is a blue arrowhead. A padlock locks the map to it.
- Other users are coloured circles. Colour is the team. A letter is the role: TL, HQ, S, +, FO, R, K9.
- A diagonal line through a marker means no GPS.
- An offline contact's list entry turns yellow and its marker turns gray. No timer is given.
- Radial menu on another user: range and bearing line, GPS lock, contact, threat rings, breadcrumbs, details.
- Chat has canned-message menus. Read and delivered are shown by filled and unfilled checkmarks.
- Alerts and notifications sit lower left.

Not confirmed: the lower-right self block (callsign, grid, speed). It is from memory.

## 4. Behaviour worth copying

- Original BFT could take minutes to update a position. BFT 2 cut that to seconds. One vendor figure was as often as every two seconds.
- A human-factors study found a 10-second position delay produced significantly more friendly engagements, even when users knew about it.
- FBCB2 icons fade as their data ages and then disappear, at a rate set by unit SOP.
- Operational testers flagged stale red icons nobody removed as a JBC-P problem.
- One account says troops lost trust after meeting roadside bombs that were on the map and not on the road.
- JBC-P users grab ("hook") a friendly icon to address a message to it.
- Symbology: blue rectangle friendly, red diamond hostile, green square neutral, yellow quatrefoil unknown. Dashed frame for suspected.

## 5. Arma findings

### 5.1 Hatchet H-60 (public source, read)

See DESIGN_HATCHET_BRIDGE.md. Main points: JVMF runs on global CBA events, friendlies are drawn from sensor targets and only when cTab is loaded, the licence is no-derivatives.

### 5.2 Hatchet Interaction Framework (public source, read)

Click points can be placed three ways: a named point on the model, an animated point, or plain model coordinates. So buttons can go anywhere in any cockpit. Project Hatchet also publishes clickable interiors for vanilla land vehicles.

### 5.3 Vanilla aircraft screens (unpacked base game, searched)

No aircraft exposes a cockpit screen as a swappable texture. Every config lists only paint selections.

| Aircraft | Drawable display anchors | Live camera surfaces |
|---|---|---|
| AH-99 Blackfoot | 11 | 2 |
| WY-55 Hellcat | 1 | 1 |
| Y-32 Xi'an | 2 | 1 |
| A-149 Gryphon | 1-2 | 3 |
| To-201 Shikra | 1 | 3 |
| F/A-181 Black Wasp | 1-2 | 0 |
| A-164 Wipeout, To-199 Neophron | 1 each | 0 |
| V-44 Blackfish | HUD only | 3 |
| CH-67 Huron | none | 1 |
| MH-9 / AH-9 | none | 1 |
| UH-80 Ghost Hawk, PO-30 Orca, Mi-48 Kajman, A-143 Buzzard | HUD only | 0 |
| CH-49 Mohawk, Mi-290 Taru | none found | 0 |

- Display anchors: a config patch can draw lines, symbols and text there. No map image.
- Camera surfaces: show a camera feed.
- The Ghost Hawk, Hellcat and Huron models have `display_on` / `display_off` parts. Whether they can be re-textured is not known. It is a one-line test in game.

Limits: base game air folders only. Models were searched for names, not opened in a viewer.

## 6. Other military apps

| System | What it is | Idea for us |
|---|---|---|
| TAIS, Tactical Airspace Integration System | Army airspace management: aircraft tracks over airspace control measures | Airspace app |
| KRADOS | Air Force air tasking order suite | Air board |
| FAAD C2 | Short-range air defense and counter-drone picture, warns people affected, finds point of origin | Air defense app |
| AFATDS and AXS | Fires: pairs targets to weapons. AXS is built on TAK | Target list |
| CPCE | Army command-post common picture, with logistics, medical and engineer layers | Sustain layer |
| SitaWare | Three tiers: headquarters, vehicle, dismount, with one look across them | Same problem as our device classes |
| TAK | ATAK, WinTAK, WearTAK. UAS tool shares sensor field of view. DataSync catches up after a disconnect | Sensor footprint. Catch-up sync after a jam |
| Anduril Lattice | One operator supervising mixed autonomous assets | Drone team tasking |

## 7. Links

BFT:

- FBCB2 JCR operator handbook (third-party copy): https://recoons.org/files/Doctrine%20and%20Training/Misc/FBCB2-JCR%20Operator%20Quick%20Reference%20Handbook.pdf
- ATAK 4.5 user guide: https://toyon.github.io/LearnATAK/atak_resource/v4.5/ATAK_User_Guide.pdf
- Army, upgrading the force-tracking system: https://www.army.mil/article/48138/Army_to_upgrade_force_tracking_system
- Army, JBC-P overview: https://www.army.mil/article/168123/
- Army, JBC-P stand-to: https://www.army.mil/standto/2015-03-10
- Army, JBC-P chat in use: https://www.army.mil/article/151927/next_gen_mission_command_moves_to_the_field
- FBCB2 background, icon fade: https://www.globalsecurity.org/military/systems/ground/fbcb2.htm
- JBC-P operational test report: https://www.esd.whs.mil/Portals/54/Documents/FOID/Reading%20Room/Science_and_Technology/16-F-0250_(REPORT)_MOT&E_Report_on_the_Joint_Battle_Command_-_%20Platform_(JBC-P).pdf
- BFT 2 refresh rate: https://satnews.com/2009/01/28/black-and-blue-blue-force-tracking-2-on-blackhawk/
- Position delay study (abstract): https://api.crossref.org/works/10.1177%2F0018720812451595
- Trust in the picture: https://www.strategypage.com/htmw/htiw/articles/20170311.aspx
- Nett Warrior: https://www.army.mil/article/107811/nett_warrior_gets_new_end_user_device
- NATO symbology: https://en.wikipedia.org/wiki/NATO_Joint_Military_Symbology
- MIL-STD-2525D: https://www.jcs.mil/Portals/36/Documents/Doctrine/Other_Pubs/ms_2525d.pdf

Other systems:

- TAIS: https://gdmissionsystems.com/c4isr/tactical-airspace-integration-system-tais
- TAIS fact sheet: https://www.army.mil/article/239275
- KRADOS: https://kesselrun.af.mil/news/Kessel-Run-Deploys-KRADOS.html
- FAAD C2: https://www.northropgrumman.com/what-we-do/mission-solutions/forward-area-air-defense-faad
- AFATDS AXS: https://www.army.mil/article/283097
- CPCE: https://www.army.mil/article/168119
- SitaWare: https://systematic.com/us/industries/defense/products/sitaware-suite/
- TAK products: https://tak.gov/products
- Lattice (news): https://www.defensenews.com/industry/2023/05/03/anduril-unveils-software-to-manage-hordes-of-drones/

Arma:

- Hatchet H-60 source: https://github.com/Project-Hatchet/H-60
- Hatchet Interaction Framework: https://github.com/Project-Hatchet/Interaction-Framework
- Hatchet vanilla land vehicles: https://github.com/Project-Hatchet/vanilla-land-vehicles
- Hatchet MFD guide (could not be read by an automated reader): https://uh-60m.gitbook.io/workspace/guides/multi-functional-displays
- cTab: https://github.com/jetelain/cTab

## 8. Not known

- Exact FBCB2 and JBC-P colours, fonts and pixel layouts. The manuals are restricted.
- Default stale and fade timers on any real system.
- What JBC-P's screen layout is beyond "Google Earth-like with chat".
- The cTab TAD's actual layout.
