# themes.hpp

Up to two colour themes for the mission. Players pick one in SETTINGS > THEME, under THIS MISSION'S.

This file is not in the template. Without it players have the mod's two, EMBER and COAST.

## Add it

1. Make `tac\bft\themes.hpp` with the example below.
2. Add this line to `tac\bft\bft.hpp`:

   ```cpp
   #include "themes.hpp"
   ```

## Example

```cpp
class CfgTacbftThemes {
    class Theme1 {
        name = "DESERT";
        ground[] = {0.20, 0.17, 0.12};
        ink[] = {0.95, 0.92, 0.85};
        accent[] = {0.85, 0.55, 0.20};
        button[] = {0.28, 0.24, 0.18};
        buttonText[] = {0.95, 0.92, 0.85};
    };
    class Theme2 {
        name = "";
    };
};
```

This one adds DESERT and takes the second theme away.

| Field | Colours |
|---|---|
| `name` | The name players see. `""`: no such theme |
| `ground` | The background |
| `ink` | Text and lines |
| `accent` | The selection and alerts |
| `button` | Buttons |
| `buttonText` | Text on the buttons |

- The classes must be named `Theme1` and `Theme2`. No others are read.
- A colour is `{red, green, blue}`, each from 0 to 1. Or as text: `ground = "#332B1F";`.
- A field you leave out keeps the mod's.
- Keep `ground` and `ink` far apart, or the text cannot be read.
