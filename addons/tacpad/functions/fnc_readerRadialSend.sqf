#include "script_component.hpp"
/*
 * Author: YonV
 * One of MSG ABOUT's choices on the radial wheel (FUNC(readerRadialItems)):
 * the composer on what was pressed - a point, or the man of a track where he
 * stands. A card opens with its location line (the card's anchor) on it, the
 * same composer the REPORTS key opens (FUNC(composeOpen)); "" opens the plain
 * message with its MAP PIN there (GVAR(composePin)); picking opens the card
 * picker, the card picked taking the point.
 *
 * Arguments:
 * 0: Context, from FUNC(radialContext) <HASHMAP>
 * 1: Card id, "" for the plain message <STRING> (optional, default "")
 * 2: Open on the card picker <BOOL> (optional, default false)
 *
 * Return Value:
 * Opened <BOOL>
 *
 * Example:
 * [_context, "callforfire"] call tacbft_tacpad_fnc_readerRadialSend
 *
 * Public: No
 */

params [["_context", createHashMap, [createHashMap]], ["_id", "", [""]], ["_pick", false, [false]]];

private _pos = _context getOrDefault ["pos", [0, 0]];
// A track's target is its hit, [id, kind, object, pos]: the point is the man.
private _target = _context getOrDefault ["target", []];
if ((_context getOrDefault ["kind", ""]) isEqualTo READER_KIND_TRACK && {_target isEqualType []}) then {
    private _unit = _target param [2, objNull];
    if (_unit isEqualType objNull && {!isNull _unit}) then {_pos = getPosATL _unit};
};
private _at = [_pos # 0, _pos # 1];

if (_pick) exitWith {["", "", true, "", [], _at] call FUNC(composeOpen)};
if (_id isNotEqualTo "") exitWith {
    private _anchor = ([_id] call EFUNC(messaging,template)) getOrDefault ["anchor", ""];
    ["", _id, false, "", [[[_anchor, _at]], []] select (_anchor isEqualTo "")] call FUNC(composeOpen)
};
if !(["", "", false] call FUNC(composeOpen)) exitWith {false};
GVAR(composePin) = [_at # 0, _at # 1, 0];
{[] call FUNC(readerDraw)} call CBA_fnc_execNextFrame;
true
