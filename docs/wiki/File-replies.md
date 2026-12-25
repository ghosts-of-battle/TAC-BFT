# replies.hpp

The quick replies under a message, for each template. One list for who sent it, one for everyone else.

## Example

```cpp
class CfgTacbftReplies {
    class casevac {
        sender[] = {"SMOKE OUT", "LZ SECURE", "abort", "close"};
        receiver[] = {{"ACCEPT", "inprogress"}, "EN ROUTE", "ON STATION"};
    };
    class sitrep {
        receiver[] = {{"COPY ALL", "roger"}, "SEND UPDATE"};
    };
};
```

- The class name is the template's id. The ids are on [Message templates](Message-Templates#the-templates).
- `sender[]`: the one who sent the template. On a support request, the people on the ground.
- `receiver[]`: everyone else. Aircraft crew always get this list.

## An entry

| You write | The button | It sends |
|---|---|---|
| `"roger"` | ROGER | The template with that id |
| `{"ACCEPT", "inprogress"}` | ACCEPT | The ON TASK template |
| `"EN ROUTE"` | EN ROUTE | Those words |

Text that is not a template's id is sent as words.

## Rules

- A list replaces the mod's for that side. A side you leave out keeps the mod's.
- `{}` means no list replies for that side. The sender still has MY GRID and his own phrases.
- The sender also gets MY GRID first, and his own phrases last. The receiver gets only the list.
- A template the thread cannot take at that moment is not shown. ABORT, for example, shows only when it can be sent.
- In `{"WORD", "templateid"}` the id must exist, or the button is not shown.

## Templates with no list

They have the general row: ROGER, WILCO, ON TASK, CANTCO, CLOSE and the player's own phrases.

The mod has lists for `cas`, `onstation`, `resupply`, `qrf`, `callforfire`, `cffpolar`, `cffshift`, `pickup`, `hlz`, `extract`, `casevac`, `airdrop` and `jump`.

## If it does not work

| Problem | Cause |
|---|---|
| The mod's replies still show | The class name is not the template's id, or you changed the other side's list |
| A button is missing | The thread cannot take that template now, or its id is wrong |
| A button sends words, not a template | The id is spelled wrong, so it was read as words |
