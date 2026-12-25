#include "script_component.hpp"
/*
 * Author: YonV
 * Sets one board cell. A status set by hand is never overwritten by an
 * automatic one; an automatic one that is already there is not set again.
 * "" clears the cell, and the distance shows again. Server only; the caller
 * publishes (FUNC(srvBoardPublish)).
 *
 * Arguments:
 * 0: Side <SIDE>
 * 1: Squad name, as the board's row spells it <STRING>
 * 2: Column key <STRING>
 * 3: Status, one of STATUSES, or "" to clear <STRING>
 * 4: Who set it, "" for the server <STRING>
 * 5: Set by hand <BOOL>
 *
 * Return Value:
 * Changed <BOOL>
 *
 * Example:
 * [west, "TACBFT 1-1", "M12", "at", "", false] call tacbft_c2_fnc_srvSetStatus
 *
 * Public: No
 */

params [
    ["_side", sideUnknown, [sideUnknown]],
    ["_squad", "", [""]],
    ["_key", "", [""]],
    ["_status", "", [""]],
    ["_uid", "", [""]],
    ["_manual", false, [false]]
];

private _cells = ([_side] call FUNC(srvBoard)) get "status";
private _cell = format [CELL_KEY, _squad, _key];
private _entry = _cells getOrDefault [_cell, []];
if (!_manual && {_entry param [3, false]}) exitWith {false};
if (_status isEqualTo "") exitWith {
    _cells deleteAt _cell;
    _entry isNotEqualTo []
};
if (!_manual && {(_entry param [0, ""]) isEqualTo _status}) exitWith {false};
_cells set [_cell, [_status, [] call FUNC(clock), _uid, _manual]];
true
