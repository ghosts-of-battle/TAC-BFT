# Message templates

A message template is a fill-in form for a standard report or request, such as a 9-line CASEVAC. You fill in the lines and send it, so nothing gets left out and everyone reads it in the same order.

The mod has 25, plus the replies. A mission maker can add, change or remove them.

![Pick a template](images/msg_threads.jpg)

## Use one

1. Open TAC//MSG and pick who gets it: a net, a squad or a player.
2. Press NEW and pick a template.
3. Fill in the lines. REQ marks the ones it needs. CUR LOC puts in your grid, MARKER picks a mark.
4. Press SEND.

REAL WORLD shows every line. SIMPLE shows only the main ones.

![A 9-line CASEVAC](images/msg_casevac.jpg)

## The templates

The id is the name you use in the files.

### Reports

| Template | What it is for | id |
|---|---|---|
| SALUTE | Enemy you have seen: size, activity, location, unit, time, equipment | `contactrep` |
| TIC | You are in contact | `tic` |
| SITREP | How your squad is doing now | `sitrep` |
| MIST | Hands a patient over: injury and treatment | `mist` |
| DEFREP | Damage to your vehicle | `defrep` |
| UXO | A bomb or IED you found | `uxo9` |
| BDA | What a strike did to the target | `bda` |
| CHECK-IN | An aircraft arriving: call sign, type and what it carries | `checkin` |
| MESSAGE | Plain text, for anything else | `freetext` |

### Requests

| Template | What it asks for | id |
|---|---|---|
| CASEVAC | Pick up casualties, 9-line | `casevac` |
| RESUPPLY | Ammo and supplies | `resupply` |
| QRF | A reaction force to link up with you | `qrf` |
| PICKUP | A ride for people or a load | `pickup` |
| INSERT | A helicopter to drop you at an LZ | `hlz` |
| EXTRACT | A helicopter to take you out | `extract` |
| PARADROP | People or a load dropped by parachute | `airdrop` |
| JUMP | A HALO or other parachute jump | `jump` |
| CAS | An air strike, 9-line | `cas` |
| ON STATION | An aircraft to stay over an area | `onstation` |
| CALL FOR FIRE, GRID | Artillery on a grid | `callforfire` |
| CALL FOR FIRE, POLAR | Artillery by direction and distance from you | `cffpolar` |
| CALL FOR FIRE, SHIFT | Artillery measured from a known point | `cffshift` |

### Orders

| Template | What it is for | id |
|---|---|---|
| OPORD | The full order for the mission | `opord` |
| METT-TC | Planning notes: mission, enemy, terrain, troops, time, civilians | `mettc` |
| FRAGO | A change to an order already sent | `frago` |

### Replies

These answer a message: `roger`, `wilco`, `inprogress` (ON TASK), `cantco`, `readback`, `in`, `clearedhot`, `abort`, `close`.

## Edit them

> **The file is `tac\bft\cards.hpp` in your mission.** The file's name says "cards". It means templates.

1. Put your template in `tac\bft\cards.hpp`.
2. Set Addon Options > TAC-BMS Server: 4 Messages > **Message templates** (older versions: Message cards) to **Mission's own**. Or in [cba_settings.sqf](File-cba-settings):

   ```sqf
   force tacbft_messaging_templateSet = "custom";
   ```

Without step 2 your templates are not used. The mod's others stay.

The easy way to make one is the card maker in [TAC-Web](https://github.com/ghosts-of-battle/TAC-Web): start from a built-in template, change it, and copy its code. Take only the code, not its whole zip. The zip has an old `settings.hpp`, and its `bft.hpp` leaves out your vehicles and replies.

## Add a template

A new class name adds a template. This one is a LACE report:

```cpp
class CfgTacbftCards {
    class lace {
        code = "[""LACE REPORT"",""LACE"",[[""Liquids"",""LIQUIDS"",[["""",""Water"",""choice"",[[""choices"",[""GREEN"",""AMBER"",""RED"",""BLACK""]],[""required"",true]]]]],[""Ammo"",""AMMO"",[["""",""Ammunition"",""choice"",[[""choices"",[""GREEN"",""AMBER"",""RED"",""BLACK""]],[""required"",true]]]]],[""Casualties"",""CASUALTIES"",[[""WIA "",""Wounded"",""number"",[[""min"",0],[""max"",99]]]]],[""Location"",""LOCATION"",[["""",""Your grid"",""grid"",[[""source"",""mapClick""]]]]],[""Remarks"",""REMARKS"",[["""",""Anything else"",""textarea"",[]]]]],[[""kind"",""root""],[""anchor"",""Location.A""],[""replyableWith"",[""roger"",""close""]],[""subject"",""LACE - AMMO {Ammo.A}""]]]";
    };
};
```

- The class name is the template's id: letters, numbers and `_`, starting with a letter, 32 at most. Write it in small letters.
- `code` is one long line of text. Every quote inside it is written twice.

## Change a template

Use the id of a template that exists. Yours replaces it.

```cpp
class CfgTacbftCards {
    class casevac {
        code = "...";
    };
};
```

## Take a template out

```cpp
class CfgTacbftCards {
    class uxo9 {
        code = "["""","""",[],[[""hidden"",true]]]";
    };
};
```

## Write the code by hand

The LACE template without the doubled quotes:

```
["LACE REPORT", "LACE", [
    ["Liquids", "LIQUIDS", [["", "Water", "choice", [["choices", ["GREEN","AMBER","RED","BLACK"]], ["required", true]]]]],
    ["Ammo", "AMMO", [["", "Ammunition", "choice", [["choices", ["GREEN","AMBER","RED","BLACK"]], ["required", true]]]]],
    ["Casualties", "CASUALTIES", [["WIA ", "Wounded", "number", [["min", 0], ["max", 99]]]]],
    ["Location", "LOCATION", [["", "Your grid", "grid", [["source", "mapClick"]]]]],
    ["Remarks", "REMARKS", [["", "Anything else", "textarea", []]]]
], [
    ["kind", "root"],
    ["anchor", "Location.A"],
    ["replyableWith", ["roger", "close"]],
    ["subject", "LACE - AMMO {Ammo.A}"]
]]
```

A template is `[title, short title, lines, options]`.

**A line** is `[name, label, fields]`. Up to 40 lines. Each name is different.

**A field** is `[text before it, hint, type, field options]`. Up to 12 on a line.

| Type | The player gives |
|---|---|
| `text` | One line of text |
| `textarea` | Longer text |
| `number` | A number |
| `choice` | One from a list |
| `bool` | A tick |
| `grid` | A place on the map |
| `callsign` | A call sign |
| `time` | A time |

| Field option | Does |
|---|---|
| `["required", true]` | The template is not sent without it |
| `["choices", ["A", "B"]]` | The list for a `choice` |
| `["min", 0]`, `["max", 99]` | Limits for a `number` |
| `["exclusive", "name"]` | Ticks with the same name: only one can be on |
| `["autoFill", "missionTime"]` | Fills in the time. `"ownCallsign"` fills in his group |
| `["source", "mapClick"]` | A `grid` picked on the map |

| Template option | Does |
|---|---|
| `["kind", "root"]` | `root` starts a thread, `reply` answers one, `both` does either |
| `["priority", "high"]` | A FLASH message. Leave it out for a normal one |
| `["subject", "LACE {Ammo.A}"]` | The thread's title. `{Ammo.A}` is the first field on the line named Ammo, `{Ammo.B}` the second |
| `["anchor", "Location.A"]` | The `grid` field that is the thread's place on the map |
| `["replyableWith", ["roger", "close"]]` | The templates that can answer it |
| `["shortLines", ["Location"]]` | The lines the short form keeps. Required fields always stay |
| `["hidden", true]` | Takes the template out |

If the name has a space, leave the space out in `{ }`: the line `Line 1` is `{Line1.A}`.

Only values are read. A template cannot run code.

To set the buttons under your template, add it to [replies.hpp](File-replies).

## If it does not work

A template that does not read is left out, with one line in the RPT: `cards.hpp <id>: <why> - skipped`.

| RPT or problem | Cause |
|---|---|
| Your templates are not there, and no RPT line says why | **Message templates** is not on Mission's own |
| `the code is empty or not a template` | The code does not start with `[` |
| `the code does not read as a template` | A bracket is missing, or a quote is not doubled |
| `LINE 3 IS NOT COMPLETE` | The third line has no field, or a wrong type |
| `TWO LINES HAVE THE SAME NAME` | Rename one |
| `THE TEMPLATE NEEDS A TITLE` / `A LINE` | It has none |
