# KEYS_BY_VIEW

What each F key does in each view. F-row layout (the default). Changed 2026-12-04.
Read from the code. Not tested in game.

## Always

| Key | Does |
|---|---|
| F5, F6 | The device arrows, left and right |
| F7 | Yes: answer / hang up a call |
| F8 | No: decline a call |
| F9 | Action key (Watch HUD context action) |
| F10 | Troops in contact. While a call rings: answers it |
| F11 | Voice activation on / off |
| Shift + F1-F8 | Select net 1-8 |
| Ctrl + F1-F8 | Mute net 1-8 |
| Ctrl + End | Hide / show the phone or side device |

An incoming call puts a notice on screen naming the keys as bound: "Incoming from NAME - F7 to answer, F8 to decline."

## F1-F6 by view

When more than one row applies, the higher row has the keys.

| View | F1 | F2 | F3 | F4 | F5 | F6 |
|---|---|---|---|---|---|---|
| Wrist watch up | Screen option | Pin screen | As the view below | Backlight | Previous screen | Next screen |
| RADIO app on phone / side device, contacts | ADD | CALL | GROUP + | BACK / HANG UP | Cursor up | Cursor down |
| RADIO app on phone / side device, nets | MUTE | EAR | SET ACTIVE | BACK | Cursor up | Cursor down |
| RADIO app, a call ringing | ACCEPT | As above | As above | DECLINE | Cursor up | Cursor down |
| Question on the strip | Answer 1 | Answer 2 | Answer 3 | Answer 4 | Answers page back (if more than one page) | Answers page on |
| Watch HUD profile on | Report | Share | All off | Squad view | Previous slot | Next slot |
| Walking view (phone, side device) | Net chip 1 | Net chip 2 | Net chip 3 | Net chip 4 | Net page back | Net page on |
| Tablet open | TAC//MSG | Squad | Radio | Settings | Live tiles page back, or scroll up | Live tiles page on, or scroll down |
| Tablet open, call window up | As above | As above | As above | As above | Call window to the previous corner | Call window to the next corner |

- Net chip 1-4 are the four chips of the net page shown. With ACRE or TFAR and no suite voice, the number is the radio channel.
- Walking view F1-F4, F5 and F6 can each be set to another job: Addon Options, or the tablet's SETTINGS > DEVICE KEYS.
- Tablet F1-F4 open the app set for that key (same two places).
- Aircraft display: designed (DESIGN_AIR_DISPLAY.md), not built. Key plans for its dual screen (second device) are in DESIGN_LOCAL_DEVICES.md section 3a, not decided.

## Other layouts

| Layout | Differences |
|---|---|
| Numpad | F1-F4 are numpad 5-8. Arrows are numpad 0 and . Nets 1-4 are numpad 1-4, Ctrl to mute. Action 9, TIC -, answer *, decline /, voice activation + |
| TFAR-like | As the F row, but select net is numpad 1-8 and mute net is Ctrl + numpad 1-8 (with TFAR: SR channel, LR channel) |

Keys you bound yourself in Configure Addons are kept.
