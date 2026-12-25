# radio.hpp

The channels on each radio at the start, and setups players can load. Needs ACRE2 or TFAR.

It names and sets channels only. It gives nobody a radio, and sets no volume, ear or power.

## Example

```cpp
class CfgTacbftRadio {
    class Default {
        tfarSr = "PLT 100, SQD 1 111, SQD 2 121, SQD 3 131";
        tfarLr = "COY 50, FIRES 60";
        acre343 = "PLT 1, SQD 1 2, SQD 2 3, SQD 3 4";
        acre152 = "COY 50, FIRES 60";
        acre117 = "COY 50, FIRES 60";
    };
    class Presaves {
        class Squad1 {
            name = "SQUAD 1";
            tfarSr = "SQD 1 111, FT A 112, FT B 113, PLT 100";
            acre343 = "SQD 1 2, PLT 1";
        };
        class Squad2 {
            name = "SQUAD 2";
            tfarSr = "SQD 2 121, FT A 122, FT B 123, PLT 100";
        };
    };
};
```

## The lines

| Line | Radio | The number is |
|---|---|---|
| `tfarSr` | TFAR short range. Up to 8 channels | MHz, 30 - 512 |
| `tfarLr` | TFAR long range. Up to 9 channels | MHz, 30 - 87 |
| `acre343` | ACRE PRC-343 | The channel |
| `acre152` | ACRE PRC-152 and PRC-148 | MHz |
| `acre117` | ACRE PRC-117F | MHz |

Only the lines for the radio mod in use are read. Fill in one mod's lines, or both.

## How a line is read

`"PLT 100, SQD 1 111"`

- A comma goes between channels.
- In each channel the **last** word is the number. Everything before it is the name.
- So `SQD 1 111` is SQD 1 on 111 MHz.
- The order is the channel number. The first is channel 1. On the PRC-343 the number itself is the channel.
- A name is optional: `"100, 101, 102"`.

**Watch for this:** `SQD 1` with no frequency reads as SQD on 1 MHz. Always end with the number.

## Default

What every player has at the start. A line you leave out keeps the mod's, which has eight channels with no names.

## Presaves

Whole setups a player loads on the RADIO app: SETUP > pick it > LOAD.

- Add as many as you like, each its own class.
- `name` is what players see. Without it, the class name is used.
- Two presaves cannot share a name, and none can be called `default`.
- A radio with no line in the presave is not changed by it.

## Give a squad its presave at the start

In Eden, in the init box of each player's unit:

```sqf
[this, "SQUAD 1"] call tacbft_common_fnc_radioPresaveSet;
```

Or once, in the group's init box. The line is the same there: `this` is the group.

Use the presave's `name`. Capitals do not matter. A setup the player loads himself comes first.

## If it does not work

| Problem | Cause |
|---|---|
| RPT: `ends in no number - skipped` | That channel has no number at its end |
| Channels have no names | The names are not in the line, or the line is for the other radio mod |
| The init line does nothing | The name does not match a presave. The RPT names it |
| No presaves in SETUP | `class Presaves` is still switched off with `//`, or has no line for this radio mod |
