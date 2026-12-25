#include "script_component.hpp"
/*
 * Author: YonV
 * The INTERCEPT readout for a NAV target (FUNC(intercept)): range and bearing
 * from you to where you meet it, and the time, m:ss; NO INTERCEPT when you
 * cannot catch it; "" for a target that is not moving.
 *
 * Arguments:
 * 0: NAV target: unit or position <OBJECT, ARRAY>
 *
 * Return Value:
 * 0: The readout, "" for none <STRING>
 * 1: Where you meet, [x, y]; [] for none <ARRAY>
 *
 * Example:
 * ([GVAR(navTo)] call tacbft_draw_fnc_interceptText) params ["_text", "_meet"]
 *
 * Public: No
 */

params [["_target", [], [objNull, []]]];

private _answer = [_target] call FUNC(intercept);
if (_answer isEqualTo []) exitWith {["", []]};
_answer params ["_meet", "_secs"];
if (_meet isEqualTo []) exitWith {[INTERCEPT_NONE, []]};

private _me = getPosASL (call CBA_fnc_currentUnit);
private _time = [_secs, "MM:SS"] call BIS_fnc_secondsToString;
[format [INTERCEPT_LABEL, [[_me select 0, _me select 1], _meet] call FUNC(rbText), _time], _meet]
