#include "script_component.hpp"
/*
 * Author: YonV
 * THE ONE TEXT SIZE (user, 2026-12-13: "set one font size for the whole ui on
 * all devices"): the font height every word of the suite is set at - the tablet,
 * the phone, the side devices, the key labels - so they cannot drift apart. The
 * player's Text size (tacbft_tacpad_textScale) and UI size move all of it
 * together. A tablet drawn smaller than full size (tacbft_devices_tabletFill)
 * has its text smaller by the same share, or its rows would not hold it.
 *
 * Arguments:
 * 0: For the tablet or the map screen, not a small device <BOOL> (optional, default true)
 *
 * Return Value:
 * Font height, in safe-zone Y units <NUMBER>
 *
 * Example:
 * _ctrl ctrlSetFontHeight ([] call tacbft_tacpad_fnc_fontH)
 *
 * Public: Yes
 */

params [["_host", true, [true]]];

private _fill = [1, missionNamespace getVariable [QEGVAR(devices,tabletFill), 1]] select (_host && HOST_DEVICE);
UI_FONT_K * safeZoneH * GVAR(textScale) / TEXT_SCALE_DEFAULT * GVAR(uiScale) * _fill
