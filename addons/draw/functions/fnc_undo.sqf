#include "script_component.hpp"
/*
 * Author: YonV
 * UNDO or REDO this player's last drawing change, a whole shape at a time
 * (user, 2026-12-24): a mark or drawing placed, changed or deleted. Pressed on
 * the draw bar, or Ctrl+Z / Ctrl+Y over it (FUNC(keyDown)).
 *
 * A shared one is the server's to do (FUNC(srvUndo)); the press waits for its
 * answer (FUNC(undoDone)). A MY MAP one is done here: the item put back as it
 * was, unless it was changed since.
 *
 * Arguments:
 * 0: REDO <BOOL>
 *
 * Return Value:
 * Sent or done <BOOL>
 *
 * Example:
 * [false] call tacbft_draw_fnc_undo
 *
 * Public: No
 */

params [["_redo", false, [false]]];

if (GVAR(undoWait)) exitWith {false};
private _from = [GVAR(undo), GVAR(redo)] select _redo;
if (_from isEqualTo []) exitWith {false};
private _entry = _from select -1;

if ((_entry select 0) isEqualTo UNDO_SERVER) exitWith {
    GVAR(undoWait) = true;
    [player, _redo] remoteExecCall [QFUNC(srvUndo), SERVER_OWNER];
    true
};

_from deleteAt (count _from - 1);
_entry params ["", "_id", "_before", "_after"];
private _now = [_after, _before] select _redo;
private _goal = [_before, _after] select _redo;
private _current = GVAR(mine) getOrDefault [_id, []];
private _unchanged = if (_now isEqualTo []) then {_current isEqualTo []} else {_current isEqualRef _now};
if (!_unchanged) exitWith {
    [NOTE_TITLE, UNDO_CHANGED, NOTE_WARN] call EFUNC(notify,notify);
    [] call FUNC(barRedraw);
    false
};

[_id, _goal] call FUNC(mineRestore);
([GVAR(redo), GVAR(undo)] select _redo) pushBack _entry;
[] call FUNC(barRedraw);
true
