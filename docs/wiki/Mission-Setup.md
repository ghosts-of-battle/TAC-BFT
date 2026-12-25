# Mission Setup

A mission needs none of this. Without the files it has the mod's defaults. Add only what you want to change.

## Two places

| What you want to change | Where |
|---|---|
| An on/off, a number, a name, a list | CBA settings: in Eden, or in [cba_settings.sqf](File-cba-settings) on the server or in the mission |
| Radio channels, message templates, quick replies, vehicle seats, themes | The files in `tac\bft\` |

## The files

```
YourMission.Altis\
    description.ext          two lines added
    cba_settings.sqf         CBA settings (optional)
    tac\
        bft\
            bft.hpp          loads the files below
            radio.hpp        radio channels and presaves
            cards.hpp        message templates
            replies.hpp      quick replies
            vehicles.hpp     vehicles and seats
            themes.hpp       themes (optional, you make this one)
```

| File | Page |
|---|---|
| `description.ext` | [description.ext](File-description-ext) |
| `radio.hpp` | [radio.hpp](File-radio) |
| `cards.hpp` | [Message templates](Message-Templates) |
| `replies.hpp` | [replies.hpp](File-replies) |
| `vehicles.hpp` | [vehicles.hpp](File-vehicles) |
| `themes.hpp` | [themes.hpp](File-themes) |
| `cba_settings.sqf` | [cba_settings.sqf](File-cba-settings) |

## Add them

1. Open the mod's folder, `@tacbft\mission\`. It has a copy of every file except `themes.hpp`.
2. Copy its `tac` folder into your mission folder, beside `mission.sqm`.
3. Add these two lines to your `description.ext`. No `description.ext`? Copy the mod's.

   ```cpp
   #include "tac\bft\bft.hpp"
   cba_settings_hasSettingsFile = 1;
   ```

4. Copy `cba_settings.sqf` into your mission folder. If the mission has one already, add the lines you want to it.
5. Edit the files. Everything in them starts switched off with `//`. Take the `//` away from a line to use it.
6. In Eden, save the mission and load it again. Then preview.

`cba_settings_hasSettingsFile = 1;` needs a `cba_settings.sqf` in the mission. Leave the line out if you have no such file.

## Rules for every file

- Every `{` has a `}`. Every class ends in `};`. Every value ends in `;`.
- Text goes in `"quotes"`. A quote inside text is written twice: `""`.
- `//` at the start of a line switches the line off.
- They are read when the mission loads. A change needs the mission loaded again.
- A file you do not want can stay as it came. An empty class changes nothing.
- To take a file out, delete it **and** its `#include` line in `bft.hpp`. An `#include` with no file stops the game loading the mission.

## Which one wins

1. The mission's `tac\bft\` files.
2. The mod's defaults.

A line you leave out keeps the mod's value. When a PAC addon is loaded, its radios, message templates and themes come before both.

## Check it worked

1. Start the mission.
2. Open the RPT: `%localappdata%\Arma 3\`, the newest `.rpt`.
3. Search for `[TACBFT]`. A template or channel that does not read has a WARNING line there with its name.

## Old missions

`tac\bft\settings.hpp` is no longer read. Delete it and its `#include` in `bft.hpp`. Set those values in Addon Options.
