# Common

`tacbft_common`

The shared floor everything else stands on.

Three things here matter more than the rest. The THREAT BOARD is where every
tacbft sensor files what it saw, as a belief carrying its own doubt - position,
error, and confidence that decays - so N sensors and M shooters cost N+M wires
instead of N times M. The ALERT BUS is how any system tells players what it just
did to them, because a system you cannot perceive is indistinguishable from bad
luck. And findSite is the placement service every auto-sited asset goes through,
so "radar in a lake" is solved once.

Also hosts TAC-BFT - Core and TAC-BFT - Enemy, the two module classes that are facts
about a mission rather than about one feature.

## The admin surface

`#tacbft <command>` in any chat channel. Every addon registers its own commands
through `addDebugCommand`; `#tacbft help` lists what is loaded. The message is
swallowed — it is never broadcast, and a non-admin typing the same thing gets no
reply and no hint that the surface is there.

**Who is an admin - the server decides (2026-10-31, code review S1-S7).** The
server alone answers it, from its own records (`adminCheck`): the machine running
the server (a host or a single player has nothing to log in to), anyone logged in
with `#login`, and the Steam ids on the server's admin list. That list lives in
the server's `localNamespace`, which is not networked, and is built from sources
(`adminSource`): the mod's list and the console's grants (adminpanel), TAC//PAC's
admins (pac). The admin panel's testing switch is read once when the server
loads.

The public flag `tacbft_common_isAdmin` is the server's copy for screens. A
client asks for it at start, after `#login` / `#logout` and on a change of unit
(`adminClaim`); the server sets it (`adminFlags`). No server check reads it: a
client can still set it on himself.

**Who sent a request.** CBA events carry no sender. A request that needs trust
comes by `remoteExec`, and the server function checks at its top, before any
`spawn`:

- `sender` - the sending machine, its player and Steam id, from
  `remoteExecutedOwner`, never from the arguments;
- `senderIs [unit]` - the unit a request names is the sender's own;
- `senderIsAdmin` - the sender is an admin by the server's records;
- `fromServer` - on a client, the call came from the server (the server checks,
  then forwards by `remoteExec`).

The ALERT BUS follows it too: the server's `alert` sends `onAlert` by
`remoteExec` to the players it concerns, and `onAlert` takes a remote call only
from the server - a machine's own alert (the tacpad's TIMER) is a plain local
call. It was the `alert` CBA event, which any client could raise to put a red
danger popup on every screen.

The `#tacbft` surface follows the same rule: only the typer's machine runs a
command, and a server command goes by `remoteExec` to `debugRunServer`, which
checks the sender.

## The pre-spawn gate

`taorGate` answers one question — *may this side put something at this
position?* — for every system that spawns at a computed position, because
wrong-side sightings kept coming back one addon at a time and the answer belongs
in one place.

The rule has two halves, and which half applies depends on whether the side
declared any ground of its own:

| | |
|---|---|
| **has a TAOR** | inside it, minus its own blacklist markers. Overlaps with
 other sides' TAORs are *kept* — an insurgency draws the insurgents' ground over
 the players' on purpose, and subtracting it leaves them nowhere to operate |
| **has none** | the whole map, minus everybody else's hostile ground. This is
 the hole the gate was written to close: an undeclared side — usually the
 players' — used to be waved through anywhere, red TAOR included |

A refusal names the caller in the RPT, so the log says which system held its
fire and where. Bulk callers filtering a whole list pass `_quiet` and report a
count instead.

`sideOfFaction` is the other half of `sideFromText`: a faction CLASS
(`OPF_T_F`) turned back into a side, read from `CfgFactionClasses`. ALiVE's
modules hold factions where this mod's modules hold side names, and telling
whose ground is whose starts there.

**With or without ALiVE (2026-11-02).** `aliveLoaded` is the one test and
writes `<feature>: ALiVE not loaded - <what instead>` to the RPT once per
feature. ALiVE is loaded when ALiVE's own main PBOs are - every CfgPatches
class in `PATCHES_ALIVE` (`ALiVE_main`, `ALiVE_x_lib`, script_component.hpp;
user: "use the alive main pbo names") - and the adapter's class with them, so
a yes means the adapter's functions exist. ALiVE loaded with no commanders is
not loaded (user: "same as not loaded"): once the adapter gives up on them
(`tacbft_adapter_alive_absent`) `aliveLoaded` says no, and its line reads
`ALiVE loaded with no commanders - treated as not loaded`. With ALiVE the next
four are ALiVE's answers unchanged; without it - or once ALiVE is declared
absent - they are the mission's own:

| Function | With ALiVE | Without ALiVE |
|---|---|---|
| `groundFor` | the adapter's `taorFor` | area markers named `tacbft_taor_west` / `_east` / `_guer` (anything may follow), `tacbft_black_<side>` kept out |
| `settlements` | ALiVE's settlement clusters | the map's capital, city and village locations |
| `hostileCommander` | the first ALiVE commander hostile to a side | the mission's enemy (`enemySide`) when hostile, no control type |
| `sideFaction` | - | the most common faction among a side's AI, or a named unit's |

`taorGate` reads `groundFor`, so the pre-spawn gate holds without ALiVE too.

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_main`

## Ships

76 functions.

## CBA settings

| Setting | Type | Name |
|---|---|---|
| `tacbft_common_isrVariable` | EDITBOX | ISR unit variable |
| `tacbft_common_perfLog` | CHECKBOX | Log tick timings |
| `tacbft_common_boardDebug` | CHECKBOX | Threat Board Debug |

## Functions

<details><summary>76</summary>

- `tacbft_common_fnc_addDebugCommand`
- `tacbft_common_fnc_addItem`
- `tacbft_common_fnc_addMultipleParachutesToObject`
- `tacbft_common_fnc_addParachuteToObject`
- `tacbft_common_fnc_adminCheck`
- `tacbft_common_fnc_adminClaim`
- `tacbft_common_fnc_adminFlags`
- `tacbft_common_fnc_adminSource`
- `tacbft_common_fnc_alert`
- `tacbft_common_fnc_aliveLoaded`
- `tacbft_common_fnc_artyGroups`
- `tacbft_common_fnc_bloodType`
- `tacbft_common_fnc_conditionalPFEH`
- `tacbft_common_fnc_contactBest`
- `tacbft_common_fnc_contactGet`
- `tacbft_common_fnc_contactReport`
- `tacbft_common_fnc_createPlayerMarker`
- `tacbft_common_fnc_daysFromCivil`
- `tacbft_common_fnc_debugCommand`
- `tacbft_common_fnc_debugReply`
- `tacbft_common_fnc_debugRunServer`
- `tacbft_common_fnc_easterDate`
- `tacbft_common_fnc_edenClassPickLoad`
- `tacbft_common_fnc_edenClassPickSave`
- `tacbft_common_fnc_edenDroneFactionLoad`
- `tacbft_common_fnc_edenDroneFactionSave`
- `tacbft_common_fnc_enemySide`
- `tacbft_common_fnc_ensureSafeLanding`
- `tacbft_common_fnc_findSite`
- `tacbft_common_fnc_fireBarrage`
- `tacbft_common_fnc_fromServer`
- `tacbft_common_fnc_groundFor`
- `tacbft_common_fnc_hostileCommander`
- `tacbft_common_fnc_hudMove`
- `tacbft_common_fnc_hudPos`
- `tacbft_common_fnc_hudSetPos`
- `tacbft_common_fnc_isISR`
- `tacbft_common_fnc_isOverWater`
- `tacbft_common_fnc_isUnconscious`
- `tacbft_common_fnc_lambsOff`
- `tacbft_common_fnc_listClasses`
- `tacbft_common_fnc_listFactionDrones`
- `tacbft_common_fnc_listGroupsWithPlayers`
- `tacbft_common_fnc_modal`
- `tacbft_common_fnc_objectFromString`
- `tacbft_common_fnc_onAlert`
- `tacbft_common_fnc_onBarrage`
- `tacbft_common_fnc_onModalClose`
- `tacbft_common_fnc_onModalOpen`
- `tacbft_common_fnc_perfAdd`
- `tacbft_common_fnc_perfReport`
- `tacbft_common_fnc_playerSides`
- `tacbft_common_fnc_putContainerInVehicle`
- `tacbft_common_fnc_readConfigToNamespace`
- `tacbft_common_fnc_realisticGrid`
- `tacbft_common_fnc_renderIntelCircle`
- `tacbft_common_fnc_renderIntelIcons`
- `tacbft_common_fnc_returnDepth`
- `tacbft_common_fnc_runAfterSettingsInit`
- `tacbft_common_fnc_scatterPosition`
- `tacbft_common_fnc_secret`
- `tacbft_common_fnc_secretSet`
- `tacbft_common_fnc_secretStatus`
- `tacbft_common_fnc_sender`
- `tacbft_common_fnc_senderIs`
- `tacbft_common_fnc_senderIsAdmin`
- `tacbft_common_fnc_setCtrlHeightToText`
- `tacbft_common_fnc_setDatalink`
- `tacbft_common_fnc_settlements`
- `tacbft_common_fnc_sideFaction`
- `tacbft_common_fnc_sideFromText`
- `tacbft_common_fnc_sideOfFaction`
- `tacbft_common_fnc_sideToText`
- `tacbft_common_fnc_sortGroupsBySide`
- `tacbft_common_fnc_taorGate`
- `tacbft_common_fnc_uiSquare`

</details>
