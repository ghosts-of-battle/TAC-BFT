# Common

`tacbft_common`

The shared floor everything else stands on: the mission config loader, the
radio set-up, admins and senders, the alert bus, the `#tacbft` admin surface.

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
(`adminSource`): the CBA setting **Admins** (`tacbft_common_admins`, Steam IDs
with a comma between; `adminsLoad`) and TAC//PAC's admins (pac). The setting is
read once at mission start, so a change needs a restart. A player with a Zeus is
an admin too, but not through a Zeus the admin panel's ZEUS button made: a
revoked TEMP ADMIN or a `#logout` would stay an admin through it. `adminFlags`
takes that Zeus away once its holder is no longer an admin (a revoke at once,
a `#logout` within 5 s). `adminCheck` with strict set (`senderIsAdmin [true]`)
counts only the host, `#login` and the listed sources other than "grants": the
admin panel's code box uses it.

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

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_main`

## Ships

39 functions.

## Server settings

Every single mission or server value of TAC-BFT is a CBA setting, global: the server's value goes to every player (docs/new/SETTINGS_CONFIG.md). Each addon adds its own in its `initSettings.inc.sqf`; the variable is `tacbft_<addon>_<name>`. The mission's `tac\bft\` files hold only the big data: the radio set-up (below) and the message cards. The mod no longer reads a `CfgTacbft` class.

| Name | Tab, heading | Default | What |
|---|---|---|---|
| `perfLog` | 7 Tuning, Debug | on | Timings in the RPT: once a minute, the costly ticks' timings. For load tests. |

## CBA settings

| Setting | Type | Tab | Name |
|---|---|---|---|
| `tacbft_common_admins` | EDITBOX | TAC-BMS Server: Admins | Admins (restart). Steam IDs, a comma between. |

## The radio set-up

`tacbft_common_fnc_radioPlan`: the PAC's, else a `tacbft_db_web` set-up, else the mission's `tac\bft\radio.hpp` (`description.ext` `CfgTacbftRadio`). Only the loaded radio mod's lines are read.

```
class CfgTacbftRadio {
    class Default {
        tfarSr = "PLT 100, SQD 1 111, SQD 2 121";
        tfarLr = "COY 50, FIRES 60";
        acre343 = "PLT 1, SQD 1 2";     // PRC-343: its channels, in chip order
        acre152 = "COY 50, FIRES 60";     // PRC-152 and PRC-148
        acre117 = "COY 50, FIRES 60";     // PRC-117F
    };
    class Presaves {
        class Squad1 {
            name = "SQUAD 1";
            tfarSr = "SQD 1 111, PLT 100";
        };
    };
};
```

- A line: channels in order, a comma between, each a name and a number - `PLT 100, SQD 1 111, SQD 2 121`. The last word is the number (`fnc_radioLine`).
- The number is the frequency in MHz, the channel its place in the line. On the PRC-343 it is the channel: `PLT 1, SQD 1 2`.
- The mod's own `Default` names nothing: eight channels a radio, numbers only. A chip with no name shows its frequency; on the PRC-343 its bank and channel (`B1 CH1`); on another ACRE radio its preset's name, if it has one.
- No power, ear, volume or start channel.
- `Default` is what every player gets at start. A line it leaves out is the mod's (`CfgTacbftRadio.hpp`); `""` sets nothing on that radio.
- `Presaves`: any number. A presave's `name` (empty: its class name; not "default") is shown on the RADIO app. A line it leaves out: nothing on that radio. The mod has no presaves.
- A presave is found by its name, not case sensitive: `[this, "SQUAD 1"] call tacbft_common_fnc_radioPresaveSet;` in the unit's init field. A name no presave has is named in the RPT once the settings are in.
- Read once and kept. Not checked in game.

## Functions

<details><summary>97</summary>

- `tacbft_common_fnc_addDebugCommand`
- `tacbft_common_fnc_adminCheck`
- `tacbft_common_fnc_adminClaim`
- `tacbft_common_fnc_adminFlags`
- `tacbft_common_fnc_adminsLoad`
- `tacbft_common_fnc_adminSource`
- `tacbft_common_fnc_alert`
- `tacbft_common_fnc_artyGroups`
- `tacbft_common_fnc_bloodType`
- `tacbft_common_fnc_canSetRadio`
- `tacbft_common_fnc_debugCommand`
- `tacbft_common_fnc_debugReply`
- `tacbft_common_fnc_debugRunServer`
- `tacbft_common_fnc_fromServer`
- `tacbft_common_fnc_isUnconscious`
- `tacbft_common_fnc_netRadios`
- `tacbft_common_fnc_netState`
- `tacbft_common_fnc_netSystem`
- `tacbft_common_fnc_netTalkers`
- `tacbft_common_fnc_onAlert`
- `tacbft_common_fnc_perfAdd`
- `tacbft_common_fnc_perfReport`
- `tacbft_common_fnc_radioLayout`
- `tacbft_common_fnc_radioLayoutPick`
- `tacbft_common_fnc_radioLine`
- `tacbft_common_fnc_radioPlan`
- `tacbft_common_fnc_radioPlanEntry`
- `tacbft_common_fnc_radioPlanName`
- `tacbft_common_fnc_radioPlanRun`
- `tacbft_common_fnc_radioPlanSet`
- `tacbft_common_fnc_radioPresaveSet`
- `tacbft_common_fnc_radioSetChannel`
- `tacbft_common_fnc_radioShort`
- `tacbft_common_fnc_runAfterSettingsInit`
- `tacbft_common_fnc_sender`
- `tacbft_common_fnc_senderIs`
- `tacbft_common_fnc_senderIsAdmin`
- `tacbft_common_fnc_sideFromText`
- `tacbft_common_fnc_sideToText`

</details>
