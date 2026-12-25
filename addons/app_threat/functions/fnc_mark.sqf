#include "script_component.hpp"
/*
 * Author: YonV
 * MARK: a launch's bearing as a line on the player's own map (MY MAP), from where the
 * aircraft was, as long as RANGE looks.
 *
 * Arguments:
 * 0: The launch's row (FUNC(contacts)) <ARRAY>
 *
 * Return Value:
 * Drawn <BOOL>
 *
 * Example:
 * [_row] call tacbft_app_threat_fnc_mark
 *
 * Public: No
 */

params [["_row", [], [[]]]];
if (_row isEqualTo [] || {(_row # ROW_KIND) isNotEqualTo KIND_LAUNCH}) exitWith {false};
// The line is a drawing: none when drawing is off (tacbft_draw_on).
if !(missionNamespace getVariable [QEGVAR(draw,on), false]) exitWith {false};

([] call FUNC(range)) params ["_reach"];
private _from = _row # ROW_POS;
private _to = _from getPos [_reach, _row # ROW_BEARING];
([[
    ["kind", DRAW_LINE],
    ["channel", DRAW_CHANNEL],
    ["points", [_from select [0, 2], _to select [0, 2]]],
    ["colour", FLIGHT_RED],
    ["text", format ["LAUNCH %1", _row # ROW_WHEN]]
]] call EFUNC(draw,mineSave)) isNotEqualTo ""
