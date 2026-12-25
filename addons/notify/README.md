# Notify

`tacbft_notify`

The notification widget every tacbft system talks through, so a warning
from the EW net looks like a warning from the medical page.

**Who may post (review R1).** `notify` shows a line on this machine. A
remote call is taken only from the server. `broadcast` posts to other
players - everyone, a side, one player, a machine id or a list of players -
and the server works out who is told and sends `notify` to them by
`remoteExec`. On a client, `broadcast` goes to `srvBroadcast` on the server,
which posts only for an admin by the server's records or a headless client.
The old
`tacbft_notify_post` CBA event is gone: any client could raise it to put any
text on every screen. A client telling itself something calls `notify`.

**On the carried device (2026-12-24).** While the walking view of a phone or
side device is up, the stack pops up inside that device's screen, from its
top down, and fades after Duration (default 8 s, the player's setting). A row
that does not fit the screen waits its turn. The devices addon publishes the
screen as `tacbft_devices_notifyRect`. With no device up, or with the tablet
open, the stack stays in its Corner.

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_main`
- `tacbft_common`

## Ships

7 functions.

## CBA settings

The player's own, in Addon Options.

| Setting | Type | Name |
|---|---|---|
| `tacbft_notify_enabled` | CHECKBOX | Enable stacked notifications |
| `tacbft_notify_hidden` | CHECKBOX | Hide notifications |
| `tacbft_notify_corner` | LIST | Corner |
| `tacbft_notify_maxVisible` | SLIDER | Max on screen |
| `tacbft_notify_duration` | SLIDER | Duration (sec) |
| `tacbft_notify_width` | SLIDER | Width |
| `tacbft_notify_fontSize` | SLIDER | Text size |
| `tacbft_notify_font` | LIST | Font |

## Functions

<details><summary>7</summary>

- `tacbft_notify_fnc_broadcast`
- `tacbft_notify_fnc_layout`
- `tacbft_notify_fnc_notify`
- `tacbft_notify_fnc_place`
- `tacbft_notify_fnc_show`
- `tacbft_notify_fnc_srvBroadcast`
- `tacbft_notify_fnc_tick`

</details>
