# EW

`tacbft_ew`

Electronic warfare on top of the RF core (docs/DESIGN_EW.md): direction
finding, tracks, jamming in three domains, GPS spoofing and decoys, and the
TAC//EW app. Rules, not a second engine: emitters are RF nodes, jamming is RF
noise, decoys are RF nodes marked `intent = "decoy"`. EW reads RF only through
its hooks (`addListener`, `addNoiseSource`) and public calls. NOT RUN IN GAME.

## Emitters

Every DF tick (setting, 3 s) the server collects what radiates:

| Source | What |
|---|---|
| `rf` | every emitting RF node (RF's listener) - radios, relays, drone links, decoys |
| `jammer` | this addon's jammers and spoofers while they transmit |
| `ext` | emitters other addons register with `fnc_addEmitter` - the Drone40 Jammer |
| `zone` | the jamming addon's sites (`tacbft_jamming_fnc_emitters`) |

A set carrying traffic is always heard; an idle one beacons at its EMCON duty
(0.5 / 0.25 / 0.1 per tick); SILENT never. From EMCON 1 its power is capped
at 2 W.

## ES - DF and tracks

A sensor is an emitting RF node of a DF-capable profile: handheld 15 deg,
manpack and relay 10, vehicle 5, satcom 10. An **EW Receiver** carried (or in
the vehicle's cargo) makes it the dedicated 2 deg set that hears every band;
an ISR operator (`tacbft_common_fnc_isISR`) is one class better. Drone links
and legacy sets cannot DF.

Each emitter is heard by up to three sensors of every other side, nearest
first. Received power is RF's budget run one way - `pathLossFree` on the band,
RF's terrain samples and terrain dB, the emitter's spread gain off unless the
sensor holds its key (`tacbft_rf_fnc_sharedNets`) - against RF's noise at the
sensor (a jammer against the band floor). A cut is the true bearing plus an
error that grows as SNR drops (x1 at 20 dB, up to x3).

Cuts build a **track** per side and emitter: band, strength, class, cuts,
fix, confidence, first and last heard. Two cuts inside the fix window (30 s)
from sensors 50 m apart, crossing at 10 deg or more, make a **fix**; its
error is the best pair's (the ellipse is carried as a circle). A track
nobody heard for the lifetime (300 s) is dropped. Tracks are the side's: one
sensor's intercept is every man's picture.

**Identify:** a key held names the track (net / set). Otherwise the class:
JAM, SPOOF, VIDEO (drone link), DATA (data net only), DECOY? (no traffic for
120 s since first heard), COMMS. Non-ISR players see only JAM / SPOOF / VIDEO
and UNKNOWN for the rest.

**Threat warnings** (notify rail and the OVERVIEW tab): DF ON YOU (to the
cut set's players, every 30 s), JAMMER / SPOOFER / ENEMY DRONE (new track of
that class, to the side), NEW FIX (to the side), SPOT JAM (to players holding
the jammed net in reach), SPOOFER (anti-spoof set in a spoofer's field).

## EA - jamming, spoofing, decoys

The **EW Jammer Module** (`tacbft_ew_jammerPack`) in a vehicle's cargo lets the
crew jam from the vehicle (VHF / UHF / SAT / VIDEO, 1 / 5 / 20 / 50 W). Worn it
does nothing: there are no man packs (user, 2026-10-21). One jammer per operator, server-owned
(`fnc_jamSet`), checked against his kit every tick.

| Mode | Domain | Effect |
|---|---|---|
| barrage | voice or data | RF noise on one band; spread gain applies |
| spot (ISR) | one net | RF noise on the net of an ES track's emitter only, +10 dB, half the spread back |
| sweep | all its bands | each band in turn, 5 s each |
| gps | GPS | a jamming-addon GPS zone on the host (200-1000 m by power) |
| spoof (ISR) | GPS | unprotected GPS in reach drifts up to the drift setting (SPOOFED); an EW Receiver reads SUSPECT |

Noise is power + 3 dBi - `pathLossFree`, times the duty cycle as average power,
out to the reach setting. The three domains: voice is the VHF/UHF nets, data
the DATA net's band (UHF), GPS the jamming addon's GPS denial plus spoofing.
A jammer on air is itself an emitter and gets DF'd.

**Hacked spoof:** the hacking addon's SPOOF action (HACK app, on a unit's
net - a handset, or a vehicle RF says carries a set) lands in
`fnc_spoofNode`: every man of that group is walked off true by the same
engine for the "Hacked GPS spoof" setting's length, then walks back. Gated
as a TAP on that net is (range, clock, fail and detection rolls). Server
only: hacking's `srvHackComplete` calls it after checking the hack; the
`spoofNode` CBA event a client could raise for any group is gone (review S7).

**Who may ask (review R1).** No CBA events: any client could raise one.
`jamSet` and `decoyPlace` on a client go to the server by `remoteExec`, which
takes them only for the sender's own unit. The server sends the AI alert
(`aiAlert`, where the group is local) and threat warnings (`onThreat`, to the
man) by `remoteExec`, and both take a remote call only from the server. The
reaction ladder on a fix is called on the server, not raised.

**Decoys (ISR):** a ground antenna registered in RF with a handheld, manpack
or legacy profile, claiming his first voice net under a key nobody holds:
no traffic, no relay, `intent = "decoy"` (the Drone40 decoy's mark). Two per
man; the battery is the decoy setting.

## GPS readers

The spoof engine (`fnc_spoof`) runs for players (every DF tick, from
`fnc_publish`) and for the AI men it has to keep (`fnc_spoofTick`: a hacked
net's men, the enemy's DF sensors while a spoofer is on air, anyone still off
true). Each man's state and offset are hung on him (`tacbft_ew_gps`, 10 m
grid, on change) - public for a player, server-only for an AI man (review
P8: the only client readers are the BFT dots, which never draw the spoofed
enemy AI; an admin's god view shows those at their true place); his own client reports GPS denial on the edge
(`tacbft_ew_gpsDenied`, from the jamming addon's `tacbft_jamming_gpsDenied`,
`fnc_gpsWatch`). Four states: GOOD, SPOOFED (the false position, nothing
said), SUSPECT (an EW Receiver holds the fix and flags it), NO FIX (denied:
no position shown).

| Reader | What it shows |
|---|---|
| BFT member dots (`tacbft_bft`) | every man at his GPS position; a denied man not drawn; your own dot "- GPS SUSPECT" |
| BFT group markers | built from the members' GPS positions (a denied man counts at his true one) |
| Map tools CENTRE | the GPS position; NO FIX: the map stays and the rail says so |
| Map tools GRID | a line under the cursor's grid: `GPS <ten digits>`, `SUSPECT`, or `GPS NO FIX` |
| CUR LOC (report cards), CURRENT LOC (compose pin), + GRID (reply) | the GPS position; NO FIX: nothing filled, the rail says so; SUSPECT: filled, the rail warns |
| TIC (one-key contact report) | Location = the GPS position; NO FIX: refused, send the card with a typed grid |
| DF cuts | measured from where the sensor stands, plotted from where its GPS says: a spoofed sensor's fixes land off target |
| TAC//EW OVERVIEW | GPS GOOD / SPOOFED / SUSPECT / NO FIX |
| devices' tablet bar | not yet - `fnc_gpsGrid` is its getter (docs/TODO_DEVICES.md) |

## AI EW (D17)

Setting "Enemy AI EW skill" (OFF / BASIC / ACTIVE / SMART, default BASIC)
for the enemy side, which is worked out from the mission
(`tacbft_common_fnc_enemySide`, D59) - never typed. RF counts no AI sets
(`tacbft_rf_aiNodes` off, no adapter registers them), so the AI hears through
the same rules rather than through RF's listener:

- **Sensors** (`fnc_aiSensors`, BASIC and up): each enemy AI group whose
  radio (`fnc_aiSet`: the best set any man carries, by its RF profile through
  `tacbft_rf_fnc_carriedSets`, cached 30 s) is DF-capable is one sensor at
  that man, priced like a player's set - the class's bearing error, the
  profile's bands, RX sensitivity and gain; an EW Receiver in his kit makes
  it the 2 deg all-band set. A vanilla radio is a handheld (15 deg). At most
  six AI sensors are tried per emitter per tick, nearest first. Cuts and
  fixes are the side's tracks as for players, and DF ON YOU reaches the
  player cut.
- **On a fix** (`fnc_aiReact`), within "Enemy AI fix reaction range" of one
  of its groups, once per track per 120 s:
  - BASIC: the groups in range that the report reaches go AWARE and watch
    the fix for 60 s (`fnc_aiAlert`, where the group is local), and the
    player on the set goes through `tacbft_reaction`'s ladder (source `df`:
    a silent flag, MAJOR on a flagged man). Needs the Reaction module, as
    every source does.
  - ACTIVE: also a drone to look (`tacbft_uas_fnc_respondTo`, inside its
    ceiling); once per side per 300 s.
  - SMART: also a QRF to the fix (`tacbft_qrf_fnc_onCaptured`, through the
    adapter's commanders).
- **Comms gate** (`fnc_aiLink`): inside 50 m a report is shouted; beyond, one
  radio hop of 2 s that gets through with the chance of RF's link budget
  for the group's set at both ends over clear-ground path loss, against RF's
  noise at the group - so player jamming on the AI's band cuts its
  reporting. A group with no set hears only by voice. Nobody reached: no
  reaction.
- **Static jammers** (BASIC's EA) are the jamming addon's sites, unchanged.

## EP

The EP tab sets EMCON 0-3 per own set (`tacbft_rf_fnc_setState`) and shows how
far each is heard (`fnc_exposure`: a -115 dBm, 3 dBi receiver without the key).

## TAC//EW and the map

App `ew` (`tacbft_tacpad_fnc_registerApp`), opened from the EW tile (a tile
provider, like MEDIC). Laid out as the Military Container Systems EW / JAMMER
screens (user, 2026-11-27) - their layout and information, drawn in the
tacpad's own theme tokens, fonts and chrome:

| Tab | Shows | From |
|---|---|---|
| OVERVIEW | kit, the side's picture in numbers, map layer switch, threat warnings, recent alerts | slice, `tacbft_common_alerts` |
| CONTROL | TRANSMITTER: power switch ring (press = transmit on/off), state word, mode and target, device / host / AUTO, coverage dial (omni rings or sector wedge), output, duty, BATTERY / HEAT, power figures. SETTINGS: JAM MODE, FREQ FILTER, TARGET, TARGET FREQ, PATTERN, AZIMUTH, TX POWER, DUTY, OPERATION. Strip: decoys, jammed here, the side's jammers | slice (`fnc_jamView`), scanner |
| SPECTRUM | noise above floor per band, his jammer's bands, a tick per heard emitter's MHz, his tuned MHz; DETECTED list (press = aim spot / tune targeted, else map) | slice |
| INTERCEPT | every ES track: band chips, FREQUENCY, BAND, CLASS, ID, SIGNAL, LEVEL, STATUS (JAMMING / FIXED / BEARING). Press locks, press again = map. Bar: step, RELEASE, MAP, LOCKED, JAM | slice |
| RADAR | the MCS air picture: scope (north up, player centred, masts and their range, tracks friend / hostile / unknown, jammed ringed), TRACKS with tags, picked track's card, MASTS | `tacbft_compat_mcs_fnc_picture`; one line when MCS is not loaded |
| EP | EMCON per own set, how far each is heard | slice, RF |

Every CONTROL / SPECTRUM / INTERCEPT press is a `fnc_jamSet` change the old EA
tab already sent; JAM on INTERCEPT is mode barrage + filter targeted + freq on
the locked track + on, so it is ISR only (targeted is ISR's) and says so when
dead. INTERCEPT shows no friend / hostile count: a track is an emitter of
another side and the slice carries no IFF. The JAMMING app (`tacbft_tacpad_apps`)
draws CONTROL, SPECTRUM and INTERCEPT behind its own tab row.

The map layer draws fixes with their error circle and label, and the side's
own jammers, on the vanilla map and the device host's map - no DF bearing lines
(user, 2026-11-01: "remove them"; the locked track's bearing is in INTERCEPT).
Everything is drawn from the man's slice (`tacbft_ew_slice`, sent with
`publicVariableClient` on change - see `fnc_publish` for the layout).

## API

| Function | Where | Notes |
|---|---|---|
| `tacbft_ew_fnc_addEmitter` `[object, bands, dBm, intent, side, id]` -> id | server | an emitter that is not an RF node |
| `tacbft_ew_fnc_removeEmitter` `[id]` | server | |
| `tacbft_ew_fnc_jamSet` `[unit, changes]` | any (client forwards) | mode, band, track, power, duty, on |
| `tacbft_ew_fnc_decoyPlace` `[unit, profile, net]` | any (client forwards) | |
| `tacbft_ew_fnc_tracks` `[side]` | server: any side; client: his own | rf_tracks |
| `tacbft_ew_fnc_gpsState` -> `[state, offset, pos ASL]` | client | the player's GPS: GOOD / SPOOFED / SUSPECT / NO FIX |
| `tacbft_ew_fnc_gpsOf` `[unit]` -> `[state, offset, pos ASL]` | any | any man's GPS as the network carries it (the player: `gpsState`) |
| `tacbft_ew_fnc_gpsHere` `[loud]` -> pos ATL or `[]` | client | for "my position" fields; `[]` = NO FIX; loud warns on the rail |
| `tacbft_ew_fnc_gpsGrid` `[unit]` -> STRING | any | "041 116", "041 116 SUSPECT", "NO FIX" - for status bars |
| `tacbft_ew_fnc_spoofNode` `[group, hacker]` | any (client forwards) | spoof a net's GPS (the hacking addon's SPOOF) |
| `tacbft_ew_fnc_exposure` `[profile, emcon]` -> m | any | |
| `tacbft_ew_fnc_kit` `[unit]` | any | the equipment gate |

Server events (CBA local): `tacbft_ew_trackNew` `[side, track, class]`,
`tacbft_ew_trackLost`, `tacbft_ew_fix` `[side, track, pos, error, class]`,
`tacbft_ew_jamOn`, `tacbft_ew_dfOnYou`, `tacbft_ew_spoofed` `[group, hacker]`,
`tacbft_ew_aiReact` `[side, track, pos, groups told]`.

## Not built (docs/DESIGN_EW.md)

AI EW beyond BASIC's fix reaction: ACTIVE's drone jamming, EW teams that
hunt, EMCON 1 and moving after transmitting; SMART's spot jamming, spoofing,
decoys, hacking, EMCON 3, rekey, PACE, movement plotting, jammers as priority
targets. The comms gate's mesh (multi-hop, terrain), the path to an HQ node
for support (no AI RF nodes, no HQ node), sighting sharing between groups,
LAMBS, isolated-group behaviour. AI sensors' own GPS denial. INSPECT /
EXPLOIT / LOAD KEY, drone soft and hard kill, hardware (battery, heat,
damage, generators), sector antennas, PACE, the RF link budget's EMCON power
cap, drone navigation on the spoofed GPS, the devices' tablet bar grid,
support requests that take "my position" (support_air pickup), sharing fixes
over DATA (tracks reach the whole side at once).

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_main`
- `tacbft_common`
- `tacbft_notify`
- `tacbft_rf`
- `tacbft_tacpad`
- `tacbft_tacpad_apps`
- `cba_xeh` _(external)_
- `cba_settings` _(external)_
- `cba_jr` _(external)_
- `A3_Weapons_F` _(external)_
- `A3_Supplies_F_Enoch_Bags` _(external)_

Carries `skipWhenMissingDependencies` - the PBO is skipped rather than breaking the load order when something above is absent.

## Ships

1 unit class, 1 weapon/item class, 68 functions.

## CBA settings

| Setting | Type | Name |
|---|---|---|
| `tacbft_ew_dfTick` | SLIDER | DF tick (sec) |
| `tacbft_ew_fixWindow` | SLIDER | Fix window (sec) |
| `tacbft_ew_trackTtl` | SLIDER | Track lifetime (sec) |
| `tacbft_ew_decoyLife` | SLIDER | Decoy battery (sec) |
| `tacbft_ew_spoofRadius` | SLIDER | GPS spoof radius (m) |
| `tacbft_ew_spoofDrift` | SLIDER | GPS spoof max drift (m) |
| `tacbft_ew_jamRange` | SLIDER | Jammer reach (m) |
| `tacbft_ew_jamBatteryWh` | SLIDER | Jammer battery (Wh) |
| `tacbft_ew_jamChargeW` | SLIDER | Jammer charge with the engine running (W) |
| `tacbft_ew_jamHeatRise` | SLIDER | Jammer heating (% per sec at full output) |
| `tacbft_ew_jamHeatCool` | SLIDER | Jammer cooling (% per sec) |
| `tacbft_ew_spoofHackTime` | SLIDER | Hacked GPS spoof (sec) |
| `tacbft_ew_aiSkill` | LIST | Enemy AI EW skill |
| `tacbft_ew_aiReactRange` | SLIDER | Enemy AI fix reaction range (m) |

## Functions

<details><summary>68</summary>

- `tacbft_ew_fnc_addEmitter`
- `tacbft_ew_fnc_aiAlert`
- `tacbft_ew_fnc_aiLink`
- `tacbft_ew_fnc_aiReact`
- `tacbft_ew_fnc_aiSensors`
- `tacbft_ew_fnc_aiSet`
- `tacbft_ew_fnc_app`
- `tacbft_ew_fnc_appButton`
- `tacbft_ew_fnc_appControl`
- `tacbft_ew_fnc_appControlSettings`
- `tacbft_ew_fnc_appControlStrip`
- `tacbft_ew_fnc_appControlTx`
- `tacbft_ew_fnc_appEp`
- `tacbft_ew_fnc_appIntercept`
- `tacbft_ew_fnc_appInterceptBar`
- `tacbft_ew_fnc_appOverview`
- `tacbft_ew_fnc_appRadar`
- `tacbft_ew_fnc_appRadarScope`
- `tacbft_ew_fnc_appRedraw`
- `tacbft_ew_fnc_appSeen`
- `tacbft_ew_fnc_appSegments`
- `tacbft_ew_fnc_appSpectrum`
- `tacbft_ew_fnc_appStepper`
- `tacbft_ew_fnc_classShown`
- `tacbft_ew_fnc_classify`
- `tacbft_ew_fnc_collect`
- `tacbft_ew_fnc_cut`
- `tacbft_ew_fnc_decoyPlace`
- `tacbft_ew_fnc_detect`
- `tacbft_ew_fnc_drawRing`
- `tacbft_ew_fnc_exposure`
- `tacbft_ew_fnc_fix`
- `tacbft_ew_fnc_gpsGrid`
- `tacbft_ew_fnc_gpsHere`
- `tacbft_ew_fnc_gpsOf`
- `tacbft_ew_fnc_gpsState`
- `tacbft_ew_fnc_gpsWatch`
- `tacbft_ew_fnc_jamAuto`
- `tacbft_ew_fnc_jamHits`
- `tacbft_ew_fnc_jamOff`
- `tacbft_ew_fnc_jamPower`
- `tacbft_ew_fnc_jamSet`
- `tacbft_ew_fnc_jamUpdate`
- `tacbft_ew_fnc_jamView`
- `tacbft_ew_fnc_kit`
- `tacbft_ew_fnc_listener`
- `tacbft_ew_fnc_mapDraw`
- `tacbft_ew_fnc_mapHook`
- `tacbft_ew_fnc_mhzText`
- `tacbft_ew_fnc_noise`
- `tacbft_ew_fnc_onThreat`
- `tacbft_ew_fnc_publish`
- `tacbft_ew_fnc_radarKey`
- `tacbft_ew_fnc_receiveSlice`
- `tacbft_ew_fnc_removeEmitter`
- `tacbft_ew_fnc_sensor`
- `tacbft_ew_fnc_showOnMap`
- `tacbft_ew_fnc_spoof`
- `tacbft_ew_fnc_spoofNode`
- `tacbft_ew_fnc_spoofTick`
- `tacbft_ew_fnc_spotWarn`
- `tacbft_ew_fnc_tick`
- `tacbft_ew_fnc_tile`
- `tacbft_ew_fnc_trackMhz`
- `tacbft_ew_fnc_tracks`
- `tacbft_ew_fnc_upkeep`
- `tacbft_ew_fnc_warn`
- `tacbft_ew_fnc_warnSide`

</details>
