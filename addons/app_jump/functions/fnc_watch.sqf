#include "script_component.hpp"
/*
 * Author: YonV
 * The player's JUMP tick, every JUMP_TICK s: JUMP open is drawn again when
 * the aircraft's light changes. No JUMP? question (user, 2026-12-24: "it goes
 * away too quickly, so make it a jump app"): JUMP is an app on the keys.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_app_jump_fnc_watch
 *
 * Public: No
 */

private _unit = call CBA_fnc_currentUnit;
private _vehicle = objectParent _unit;

private _light = if (isNull _vehicle) then {LIGHT_OFF} else {_vehicle getVariable [QGVAR(light), LIGHT_OFF]};
if (_light isNotEqualTo GVAR(drawn)) then {
    GVAR(drawn) = _light;
    if ((uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""]) isEqualTo APP_ID) then {[APP_ID] call EFUNC(tacpad,openApp)};
};
