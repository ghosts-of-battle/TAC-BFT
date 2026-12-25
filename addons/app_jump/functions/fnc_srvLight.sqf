#include "script_component.hpp"
/*
 * Author: YonV
 * The server sets an aircraft's JUMP light (FUNC(press)) and tells everyone
 * aboard (user, 2026-12-24): RED with a warning's seconds sends "RED LIGHT -
 * 60 SECONDS" (the caution colour: a warning, not a failure); GREEN sends
 * "GREEN LIGHT - GO". Only a player who may work the light (FUNC(allowed))
 * moves it.
 *
 * Arguments:
 * 0: Who pressed <OBJECT>
 * 1: LIGHT_RED or LIGHT_GREEN <STRING>
 * 2: The warning's seconds, one of RED_SECONDS (RED only) <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, "red", 60] remoteExecCall ["tacbft_app_jump_fnc_srvLight", 2]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_light", "", [""]], ["_seconds", 0, [0]]];

if (!isServer) exitWith {};
if !([_unit] call EFUNC(common,senderIs)) exitWith {};
if (!alive _unit || {!([_unit] call FUNC(allowed))}) exitWith {};
if !(_light in [LIGHT_RED, LIGHT_GREEN]) exitWith {};
if (_light isEqualTo LIGHT_RED && {!(_seconds in RED_SECONDS)}) exitWith {};

private _vehicle = objectParent _unit;
_vehicle setVariable [QGVAR(light), _light, true];
_vehicle setVariable [QGVAR(seconds), _seconds, true];
GVAR(lit) pushBackUnique _vehicle;

private _aboard = (crew _vehicle) select {isPlayer _x};
if (_light isEqualTo LIGHT_GREEN) exitWith {
    [GREEN_TITLE, GREEN_TEXT, GREEN_NOTE] remoteExecCall [QEFUNC(notify,notify), _aboard];
};
[RED_TITLE, format [RED_TEXT, _seconds], RED_NOTE] remoteExecCall [QEFUNC(notify,notify), _aboard];
