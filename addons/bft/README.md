# BFT

`tacbft_bft`

Blue Force Tracking. Every group that has its tracker on draws a marker on the
map for everyone entitled to see it, updated on a server-time tick so two people
looking at the same map see the same picture.

Entitlement is a NETWORK, not a side. A group transmits on a list of codes and
listens on another; a marker is drawn when one of the viewer's codes appears in
the target's transmit list. A group nobody has configured transmits on its own
side's name, so out of the box it behaves like a side tracker - and the moment a
mission calls `tacbft_bft_fnc_networkAdd`, that group is off the side net and on
whatever nets it was given. Faded markers are the other half of that contract:
they mean you can see them and they cannot see you.

Position is deliberately not the truth. Tracking picks where the group is - the
leader, or an average pulled towards the rest of the group - and trailing decides
how far behind that the marker is allowed to lag, so a tracker reads like a radio
report rather than a live feed. All of it is drawn locally off group variables:
the update rate costs nothing on the network.

**The tracker switch is a property of the group, not of the man**, and that is
right — a group is what gets a marker — but it means the answer follows the group
you are in. Move into another group, get given your own team, slot somewhere
else, and you arrive in a group nobody has switched on: your marker vanishes and
the tracker looks broken while doing exactly what it was told. `autoEnable` runs
on CBA's `group` and `unit` player events as well as at start, so a group with no
answer gets the default one. A group whose visibility somebody *has* set — a
mission init field, its leader through the map menu, an admin — keeps it.

Group leaders own their own marker through ACE self interaction with the map
open - name, icon, colour, tracker on or off. A logged-in admin sees every group
regardless of nets, tracker state or side obfuscation, and drives the whole
system from chat with `#tacbft bft.*`; `#tacbft help` lists them.

Not tacbft's design. This is **Jacco Douma's** BFT, ported over from Team
Collaboration Aides - see Credits.

## Buddy

A man picks his buddy by ACE interaction on a man of his own group (user,
2026-11-05): **Buddy up** pairs them, **End buddy pair** on his buddy ends it.
A pair is both ways and a man is in one pair at most - pairing with someone
else lets the old buddy go (`buddySet`). It lasts while both are alive and in
the same group (`buddyOf`, public). Your buddy gets a yellow star over the
upper left of his member icon on every map (`drawMembers`) and after his name
in the phone and side devices' squad list (tacbft_devices). The star is a
texture (`data\member_buddy_ca.paa`, source `art/images/member_buddy_ca.png`),
not a font glyph.

## Admin commands

| Command | What it does |
|---|---|
| `#tacbft bft.list [group\|side\|all]` | Tracker state, icon, colour and nets of every matching group |
| `#tacbft bft.on <group>` / `bft.off <group>` | Force a group's tracker on or off |
| `#tacbft bft.name <group> <new name>` | Rename a group |
| `#tacbft bft.icon <group> <icon>` | Set its marker icon |
| `#tacbft bft.color <group> <class>` | Set its marker colour, a `CfgMarkerColors` class |
| `#tacbft bft.net add\|remove\|clear <group> [net]` | Nets the group transmits on |
| `#tacbft bft.obs add\|remove\|clear <group> [net]` | Nets the group only listens to |
| `#tacbft bft.view` | Toggle your own god view, to see what the players see |

The group token is a fragment of a call sign - `alpha` finds `B Alpha 1-1` - or
a side name (`west`, `east`, `guer`, `civ`), or `all`.

## Mission maker

Group variables, all public, all safe to set from an init field:

- `tacbft_bft_visible` BOOL - tracker on
- `tacbft_bft_type` STRING - `CfgMarkers` icon suffix, e.g. `"recon"`
- `tacbft_bft_color` STRING - `CfgMarkerColors` class
- `tacbft_bft_encryptCodes` ARRAY - nets it transmits on
- `tacbft_bft_decryptCodes` ARRAY - nets it only listens to

The TCA names (`BFT_groupMarker_visible`, `_type`, `_color`) are NOT read here -
a mission written against TCA has to be renamed to these.

## Credits

**Jacco Douma** wrote this. The original is the `TCA_bft` addon of
[Team Collaboration Aides](https://github.com/Jaccodouma/TCA-A3) (TCA, by Jacco
& Hightower) - the tracker loop, the weighted-average and trailing position
model, the encrypt/decrypt network idea, the ACE map settings menu and every icon
in [ui/icons/](ui/icons/) are all theirs, carried over as they were.

TCA ships no licence file. It is here with attribution and nothing more: ask
before redistributing it further.

TAC-BFT's part is the port and the plumbing around it:

- re-prefixed to `tacbft_bft` on tacbft's macros, settings categories and the
  `initSettings.inc.sqf` layout
- group variables renamed `BFT_groupMarker_*` -> `tacbft_bft_*`
- `TCA_BFT_Interact_Icons` config class dropped; the icons are addressed
  directly with `QPATHTOF`
- the menu moved off the player object onto `CAManBase` with inheritance, so it
  survives respawn and unit switching
- markers named by index rather than by call sign - two groups can share a
  `groupId`, and `createMarkerLocal` returns `""` on a name already taken
- `mapSettings` was declared but never read upstream; it gates the menu here
- the unreachable `projected` trailing mode dropped
- the admin surface: god view, `#tacbft bft.*`, gated on `tacbft_common_isAdmin`
- **positions are GPS positions** (`tacbft_ew_fnc_gpsOf`, when `tacbft_ew` is
  loaded): a member dot is drawn where the man's GPS says he is - the false
  fix when spoofed, nothing when his GPS is denied, and your own dot reads
  "- GPS SUSPECT" while an anti-spoof set flags it; group markers are built
  from the members' GPS positions (a denied man counts at his true one)

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_main`
- `tacbft_common`
- `ace_interact_menu` _(external)_
- `ace_common` _(external)_
- `cba_xeh` _(external)_

## Ships

26 functions.

## CBA settings

| Setting | Type | Name |
|---|---|---|
| `tacbft_bft_enabled` | CHECKBOX | Enable group markers |
| `tacbft_bft_autoEnable` | LIST | Auto enable for |
| `tacbft_bft_memberMarkers` | LIST | Member markers |
| `tacbft_bft_memberVoiceRings` | CHECKBOX | Member voice rings |
| `tacbft_bft_hideOwnGroup` | CHECKBOX | Hide own group marker |
| `tacbft_bft_showVirtual` | CHECKBOX | Show virtual friendlies |
| `tacbft_bft_updateDelay` | SLIDER | Update delay |
| `tacbft_bft_markerShape` | LIST | Marker shape |
| `tacbft_bft_trackingMode` | LIST | Position: tracking mode |
| `tacbft_bft_trailingMode` | LIST | Position: trailing mode |
| `tacbft_bft_trailingCount` | SLIDER | Position: trailing count |
| `tacbft_bft_trailingWeight` | SLIDER | Position: trailing weight |
| `tacbft_bft_mapSettings` | CHECKBOX | Map settings menu |
| `tacbft_bft_nameOptions` | EDITBOX | Group name options |
| `tacbft_bft_preferredIcons` | EDITBOX | Preferred icons |
| `tacbft_bft_iconsBlacklist` | EDITBOX | Icons blacklist |
| `tacbft_bft_preferredColors` | EDITBOX | Preferred colors |
| `tacbft_bft_colorsBlacklist` | EDITBOX | Colors blacklist |
| `tacbft_bft_fuzzOtherSides` | CHECKBOX | Obfuscate other sides |
| `tacbft_bft_adminGodView` | CHECKBOX | Admin sees everything |

## Functions

<details><summary>26</summary>

- `tacbft_bft_fnc_autoEnable`
- `tacbft_bft_fnc_buddyAdd`
- `tacbft_bft_fnc_buddyOf`
- `tacbft_bft_fnc_buddySet`
- `tacbft_bft_fnc_describeGroup`
- `tacbft_bft_fnc_draw`
- `tacbft_bft_fnc_drawMembers`
- `tacbft_bft_fnc_findGroups`
- `tacbft_bft_fnc_friendlies`
- `tacbft_bft_fnc_getGroupMarkerShape`
- `tacbft_bft_fnc_getGroupPosition`
- `tacbft_bft_fnc_init`
- `tacbft_bft_fnc_isAdmin`
- `tacbft_bft_fnc_loop`
- `tacbft_bft_fnc_memberNumber`
- `tacbft_bft_fnc_networkAdd`
- `tacbft_bft_fnc_networkAddObserver`
- `tacbft_bft_fnc_networkClear`
- `tacbft_bft_fnc_networkClearObserved`
- `tacbft_bft_fnc_networkRemove`
- `tacbft_bft_fnc_networkRemoveObserver`
- `tacbft_bft_fnc_remove`
- `tacbft_bft_fnc_settingsAdd`
- `tacbft_bft_fnc_settingsColors`
- `tacbft_bft_fnc_settingsIcons`
- `tacbft_bft_fnc_settingsNames`

</details>
