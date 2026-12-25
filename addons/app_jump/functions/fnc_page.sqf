#include "script_component.hpp"
/*
 * Author: YonV
 * The walking devices' JUMP page entry (tacbft_devices_pageProviders): the
 * light now. Phones, handhelds and the flight panels show it; Shift + UP / DOWN
 * press it there (FUNC(pageKeys)).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [[app id, kicker, qualifier, value, detail, state]] <ARRAY>
 *
 * Example:
 * [] call tacbft_app_jump_fnc_page
 *
 * Public: No
 */

private _vehicle = objectParent (call CBA_fnc_currentUnit);
if (isNull _vehicle || {!(_vehicle isKindOf "Air")}) exitWith {[[APP_ID, APP_TITLE, "", WORD_OFF, WORD_NO_AIRCRAFT, "rest"]]};
private _light = _vehicle getVariable [QGVAR(light), LIGHT_OFF];
private _seconds = _vehicle getVariable [QGVAR(seconds), 0];
switch (_light) do {
    case LIGHT_RED: {[[APP_ID, APP_TITLE, "", format [WORD_RED_KEY, _seconds], "", "warn"]]};
    case LIGHT_GREEN: {[[APP_ID, APP_TITLE, "", WORD_GREEN, "", "ok"]]};
    default {[[APP_ID, APP_TITLE, "", WORD_OFF, "", "rest"]]};
}
