#include "script_component.hpp"
/*
 * Author: YonV
 * The texture a frame wears now: its day art, or its night copy - the body
 * dark and the keys lit from behind (CfgTacbftDevices frameNight, written by
 * tools/gen_devices.py). Which one is the player's setting
 * (tacbft_devices_frameLight): Auto follows the sun, as the watch's backlight
 * does; Day and Night hold one.
 *
 * A frame without a night copy wears its day art.
 *
 * Arguments:
 * 0: The frame's CfgTacbftDevices class <CONFIG>
 *
 * Return Value:
 * Texture path, "" when the class has none <STRING>
 *
 * Example:
 * [configFile >> "CfgTacbftDevices" >> "large"] call tacbft_devices_fnc_frameTexture
 *
 * Public: No
 */

params [["_cfg", configNull, [configNull]]];

private _day = getText (_cfg >> "frame");
private _night = getText (_cfg >> "frameNight");
if (_night isEqualTo "") exitWith {_day};

private _dark = switch (GVAR(frameLight)) do {
    case FRAME_LIGHT_DAY: {false};
    case FRAME_LIGHT_NIGHT: {true};
    default {sunOrMoon < FRAME_NIGHT_SUN};
};

[_day, _night] select _dark
