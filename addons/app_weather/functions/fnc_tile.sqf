#include "script_component.hpp"
/*
 * Author: YonV
 * The WEATHER tile, off the engine - the provider
 * tacbft_tacpad_apps_fnc_tileData asks (tacbft_tacpad_apps_tileProviders,
 * registered in XEH_preInit). Moved out of tileData unchanged (DESIGN_OS.md
 * 7.4 step 11): the same id, words, state and glyph. The app reads its header
 * off this tile (FUNC(app)), so the two cannot disagree.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Tile entries, one [appId, kicker, qualifier, value, detail, state, icon] <ARRAY>
 *
 * Example:
 * [] call tacbft_app_weather_fnc_tile
 *
 * Public: No
 */

private _cloud = overcast;
private _cover = switch (true) do {
    case (_cloud < 0.2): {"CLR"};
    case (_cloud < 0.45): {"FEW"};
    case (_cloud < 0.7): {"SCT"};
    case (_cloud < 0.9): {"BKN"};
    default {"OVC"};
};

// The glyph is picked from the worst thing happening, not from the cloud cover:
// a storm over broken cloud is a storm. Day and night differ only where the
// artwork has a night form to differ with - a raincloud looks the same at 0200.
// The rain threshold is deliberately high. Arma runs a trace of rain under a
// heavy overcast most of the time, and at 0.05 the tile drew a raincloud beside
// the word OVC - a glyph disagreeing with the value right next to it. It has to
// be raining enough to notice before the glyph says so.
private _night = sunOrMoon < 0.5;
private _icon = switch (true) do {
    case (rain > 0.2 && {lightnings > 0.4}): {ICON_WX_STORM};
    case (rain > 0.2): {ICON_WX_RAIN};
    case (fog > 0.35): {ICON_WX_FOG};
    case (vectorMagnitude wind > 11): {ICON_WX_WIND};
    case (_cloud >= 0.7): {ICON_WX_CLOUD};
    case (_cloud >= 0.2): {[ICON_WX_FEW, ICON_WX_FEW_NIGHT] select _night};
    default {[ICON_WX_CLEAR, ICON_WX_CLEAR_NIGHT] select _night};
};

[[
    APP_ID,
    "WEATHER",
    ["DAY", "NIGHT"] select _night,
    _cover,
    format ["%1 AT %2 M/S - VIS %3 KM", round windDir, round (vectorMagnitude wind), (round (viewDistance / 100)) / 10],
    ["rest", "warn"] select (rain > 0.5),
    _icon
]]
