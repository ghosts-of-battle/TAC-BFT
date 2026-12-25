#include "script_component.hpp"
/*
 * Author: YonV
 * Server: UNDO or REDO a player's last change to the shared drawings
 * (FUNC(srvHistory)). The item goes back to how it was before the change
 * (UNDO) or after it (REDO): put back with its own id, changed back, or taken
 * off again, its C2 control linked or unlinked as a save or a delete does.
 * Refused, and dropped from the list, when the item was changed by anyone
 * since. His machine is told either way (FUNC(undoDone)).
 *
 * Arguments:
 * 0: The player <OBJECT>
 * 1: REDO <BOOL>
 *
 * Return Value:
 * Done <BOOL>
 *
 * Example:
 * [player, false] remoteExecCall ["tacbft_draw_fnc_srvUndo", 2]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_redo", false, [false]]];

if (!isServer || {!([_unit] call EFUNC(common,senderIs))} || {isNull _unit}) exitWith {false};

private _lists = GVAR(history) getOrDefault [getPlayerUID _unit, [[], []], true];
private _from = _lists select ([0, 1] select _redo);
private _to = _lists select ([1, 0] select _redo);

private _fnc_answer = {
    params ["_ok", ["_why", ""]];
    if (_why isNotEqualTo "") then {
        [NOTE_TITLE, _why, NOTE_WARN] remoteExecCall [QEFUNC(notify,notify), _unit];
    };
    [_redo, _ok] remoteExecCall [QFUNC(undoDone), _unit];
    _ok
};

if (_from isEqualTo []) exitWith {[false, UNDO_NOTHING] call _fnc_answer};
(_from deleteAt (count _from - 1)) params ["_id", "_before", "_after"];

// Undo goes from after to before; redo from before to after.
private _now = [_after, _before] select _redo;
private _goal = [_before, _after] select _redo;
private _current = GVAR(store) getOrDefault [_id, []];
private _unchanged = if (_now isEqualTo []) then {_current isEqualTo []} else {_current isEqualRef _now};
if (!_unchanged) exitWith {[false, UNDO_CHANGED] call _fnc_answer};

private _side = if (_goal isEqualTo []) then {_now get "side"} else {_goal get "side"};
if (_goal isEqualTo []) then {
    [_unit, _now, true] call FUNC(srvC2);
    GVAR(store) deleteAt _id;
} else {
    GVAR(store) set [_id, _goal];
    private _measure = [_unit, _goal] call FUNC(srvC2);
    if (_measure isNotEqualTo C2_REFUSED) then {_goal set ["measure", _measure]};
};
[_side] call FUNC(srvPublish);

_to pushBack [_id, _before, _after];
[true] call _fnc_answer
