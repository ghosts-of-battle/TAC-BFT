#include "script_component.hpp"
/*
 * Author: YonV
 * Deletes a measure or plain drawing - its creator or a leader (FUNC(canEdit)),
 * on the same side (TAC-BFT docs/DESIGN_C2_APP.md, Network). The control of a
 * BFT bar record goes by the record's rules instead (tacbft_draw_fnc_canEdit).
 * A board column that tracked it is emptied. A client sends it by
 * remoteExecCall to the server; the unit must be the sending machine's own,
 * checked first.
 *
 * Arguments:
 * 0: The sender <OBJECT>
 * 1: Measure id <STRING>
 * 2: The bar record it belongs to, for a measure saved before it kept one <STRING> (optional, default "")
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, "M3"] remoteExecCall ["tacbft_c2_fnc_srvMeasureDelete", 2]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_id", "", [""]], ["_itemId", "", [""]]];

if (!isServer) exitWith {};
if !([_unit] call EFUNC(common,senderIs)) exitWith {
    WARNING_2("c2 srvMeasureDelete: refused - machine %1 tried to delete as %2",remoteExecutedOwner,_unit);
};
private _measure = GVAR(measures) getOrDefault [_id, createHashMap];
if (isNull _unit || {_measure isEqualTo createHashMap}) exitWith {};
private _side = _measure get "side";
// A bar record's control follows the record's rules (tacbft_draw_fnc_canEdit):
// whoever may delete the record - anyone on its side when it is unlocked, an
// admin on any side - takes its control with it. Only while the record still
// points at this measure; a measure saved before "item" was kept names its
// record by argument 2.
private _barId = _measure getOrDefault ["item", _itemId];
private _bar = if (_barId isEqualTo "" || {isNil QEGVAR(draw,store)}) then {createHashMap} else {EGVAR(draw,store) getOrDefault [_barId, createHashMap]};
private _viaBar = count _bar > 0
    && {(_bar getOrDefault ["measure", ""]) isEqualTo _id}
    && {!isNil QEFUNC(draw,canEdit)}
    && {([_unit, _bar] call OPTFUNC(draw,canEdit)) isEqualTo true};
if (!_viaBar && {_side isNotEqualTo side group _unit}) exitWith {};
if (!_viaBar && {((_measure get "by") param [0, ""]) isNotEqualTo getPlayerUID _unit} && {!([_unit] call FUNC(canEdit))}) exitWith {
    [NOTE_TITLE, "Not deleted: only its creator or a leader.", NOTE_WARN] remoteExecCall [QEFUNC(notify,notify), _unit];
};

GVAR(measures) deleteAt _id;
private _board = [_side] call FUNC(srvBoard);
private _columns = _board get "columns";
{
    if (_x isEqualTo _id) then {_columns set [_forEachIndex, ""]};
} forEach _columns;
// A squad's own pick of it goes too (FUNC(srvBoardTrack)).
private _tracks = _board get "tracks";
{
    if (_y isEqualTo _id) then {_tracks deleteAt _x};
} forEach +_tracks;
[] call FUNC(publish);
[_side] call FUNC(srvBoardPublish);
INFO_2("c2: %1 deleted %2",name _unit,_id);
