# description.ext

It is in the mission folder, beside `mission.sqm`. It turns the other files on.

```cpp
#include "tac\bft\bft.hpp"
cba_settings_hasSettingsFile = 1;
```

| Line | Does | Leave it out when |
|---|---|---|
| `#include "tac\bft\bft.hpp"` | Loads the radio, message template, reply and vehicle files | You use none of them |
| `cba_settings_hasSettingsFile = 1;` | Makes CBA read the mission's `cba_settings.sqf` | You have no `cba_settings.sqf` |

- Put them on their own lines, outside any `class { }`.
- The `#include` line has no `;` at its end. The other one does.
- If CBA's line is there already, do not add it twice.

## bft.hpp

`tac\bft\bft.hpp` only lists the files:

```cpp
#include "radio.hpp"
#include "cards.hpp"
#include "vehicles.hpp"
#include "replies.hpp"
```

Change it only to add [themes.hpp](File-themes), or to take a file out.

## CfgRemoteExec

If your `description.ext` limits remote calls (`CfgRemoteExec` with `mode = 1`), allow the mod's functions or nothing is sent. For messages:

`tacbft_messaging_fnc_` + `srvSubmit`, `srvRequestIndex`, `srvRequestThread`, `srvMarkRead`, `srvClaim`, `cltReceive`, `cltIndex`, `cltThread`, `cltMarker`, `cltReject`, `cltCacheClear`

Other parts of the mod use remote calls too. If you can, leave the limit off.
