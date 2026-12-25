# Apps from other mods

How another mod puts an app on the TAC-BFT tablet and walking devices.
TAC-BFT's own app addons (`app_weather`, `app_timer`, `app_arty`, `app_rangecard`, ...) use the same hooks.

## 1. Load order

`requiredAddons[]` in your `CfgPatches`:

- `tacbft_tacpad`: always.
- `tacbft_tacpad_apps`: if the app has a tile on the band.
- `tacbft_devices`: if the app has a walking page or page keys.

## 2. Declare it (config)

```cpp
class CfgTacbftApps {
    class myapp {                 // the app id
        displayName = "MY APP";
        menu = 1;                 // a row in the tablet's MENU
        pane = "side";            // "side", "small" (as tall as it asks) or "wide" (the default)
        key = 1;                  // offered on the device app keys (Addon Options, SETTINGS > KEYS)
    };
};
```

- Read by `tacbft_tacpad_fnc_appConfig`.
- Config is read at preInit, before the key settings are declared, so the app keys can offer the app.
- `displayName` is also what the key hints call the app.
- An app with a tile is in the MENU through its tile; it needs `menu = 1` only to stay listed when it has no tile.

## 3. Register it (postInit)

```sqf
if (!hasInterface) exitWith {};
["myapp", {
    params ["_display", "_appId", "_args"];
    // draw the full-size app
}] call tacbft_tacpad_fnc_registerApp;
```

- Open it from code: `["myapp", [], true] call tacbft_tacpad_fnc_openApp`.
- Frame and drawing kit: `tacbft_tacpad_fnc_appFrame`, `drawText`, `drawFill`, `drawHit`. The page kit: `tacbft_tacpad_apps_fnc_appPagePanel`, `appPageTabs`, `appPageButton`, `appPageBar`.

## 4. A tile on the band (optional, preInit)

```sqf
if (!isNil "tacbft_tacpad_apps_tileProviders") then {
    tacbft_tacpad_apps_tileProviders set ["myapp", {
        // [[appId, kicker, qualifier, value, detail, state], ...]
        [["myapp", "MY APP", "", "42", "detail", "ok"]]
    }];
};
```

- The tile shows in SETTINGS > LIVE TILES and in the MENU.
- state: `"ok"`, `"warn"`, `"alert"`, `"rest"` or `"stale"`.
- A press on it opens the app.

## 5. The walking devices (optional, postInit)

All are on `tacbft_devices`. Each is nil without that addon, so check with `isNil` first.

| Hook | Type | What |
|---|---|---|
| `tacbft_devices_pageProviders` | id -> code | Page entry, tile-shaped, for an app with a page but no tile |
| `tacbft_devices_pageViews` | id -> code | The app's own small view. Called with `[entry, lines, slot, ink, dim]`; returns the lines as structured text |
| `tacbft_devices_pageNone` | array of ids | The tile stays on the band, but the app has no walking page |
| `tacbft_devices_pageKeys` | id -> code | Called with `[slot]`. Returns `[[key, hint word, code], ...]`, where key is `"UP"` or `"DOWN"` |

Without any of these, the walking page is the tile drawn large.

## 6. Other hooks

| Hook | What |
|---|---|
| `tacbft_devices_overlayProviders` / `tacbft_devices_overlayOrder` | Add a cell to the walking view's status row. The row has room for 7 |
| `tacbft_voice_blocked` (voice mod) | Radio silence. Radio nets read receive-only (grey R) |
| `tacbft_tacpad_callHooks` | Calling (TAC-VOIP uses these) |

Not checked in game.
