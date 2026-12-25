#include "script_component.hpp"
/*
 * Author: YonV
 * The server's answer to a shared UNDO or REDO (FUNC(srvUndo)): done, the
 * entry moves to the other list; refused, it is dropped. Either way the next
 * press may go.
 *
 * Arguments:
 * 0: REDO <BOOL>
 * 1: Done <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [false, true] remoteExecCall ["tacbft_draw_fnc_undoDone", _unit]
 *
 * Public: No
 */

params [["_redo", false, [false]], ["_ok", false, [false]]];

if (!hasInterface || {!([] call EFUNC(common,fromServer))}) exitWith {};

GVAR(undoWait) = false;
private _from = [GVAR(undo), GVAR(redo)] select _redo;
if (_from isEqualTo []) exitWith {};
private _entry = _from deleteAt (count _from - 1);
if (_ok) then {([GVAR(redo), GVAR(undo)] select _redo) pushBack _entry};
[] call FUNC(barRedraw);
