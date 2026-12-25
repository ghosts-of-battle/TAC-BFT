#include "script_component.hpp"
/*
 * Author: YonV
 * Server: places a new item, or changes one (same id - never deleted and
 * placed again; DESIGN_BFT_UI.md section 14, "Editable after placing"). A new
 * one needs the channel's who may place; a change needs FUNC(canEdit), and
 * the new channel's who may place when it moved channel. Stamps who edited
 * it and when, hands a C2 tag on to C2 (FUNC(srvC2)), and publishes the side.
 * When C2 refuses the control, the whole save is refused: the old item stays.
 *
 * Arguments:
 * 0: Who sent it <OBJECT>
 * 1: The item as [key, value] pairs; with ["id", ...] to change one <ARRAY>
 *
 * Return Value:
 * The item id, "" when refused <STRING>
 *
 * Example:
 * [player, [["kind", "line"], ["channel", "c2"], ["points", _points], ["tag", "phase_line"]]] remoteExecCall ["tacbft_draw_fnc_srvItemSave", 2]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_pairs", [], [[]]]];

if (!isServer) exitWith {""};
if !([_unit] call EFUNC(common,senderIs)) exitWith {
    WARNING_2("draw srvItemSave: refused - machine %1 tried to save as %2",remoteExecutedOwner,_unit);
    ""
};
if (isNull _unit) exitWith {""};
private _fnc_refuse = {
    params ["_why"];
    [NOTE_TITLE, format ["Not placed: %1.", _why], NOTE_WARN] remoteExecCall [QEFUNC(notify,notify), _unit];
    ""
};

// The saved ones first (FUNC(srvLoad)): a new id could be one of theirs.
if (!GVAR(loaded)) exitWith {["the map's drawings are still loading, try again"] call _fnc_refuse};

private _data = createHashMapFromArray (_pairs select {_x isEqualType [] && {count _x isEqualTo 2} && {(_x # 0) isEqualType ""}});
([_data] call FUNC(itemCheck)) params ["_item", "_why"];
if (_why isNotEqualTo "") exitWith {[_why] call _fnc_refuse};
if ((_item get "channel") isEqualTo CHANNEL_MINE) exitWith {["MY MAP stays on your machine"] call _fnc_refuse};

private _side = side group _unit;
private _id = _data getOrDefault ["id", ""];
if !(_id isEqualType "") then {_id = ""};
private _old = GVAR(store) getOrDefault [_id, createHashMap];
if (_id isNotEqualTo "" && {count _old isEqualTo 0}) exitWith {["it is gone"] call _fnc_refuse};
if (count _old > 0 && {!([_unit, _old] call FUNC(canEdit))}) exitWith {["it is not yours to change"] call _fnc_refuse};
if ((count _old isEqualTo 0 || {(_old get "channel") isNotEqualTo (_item get "channel")}) && {!([_unit, _item get "channel"] call FUNC(canPlace))}) exitWith {
    ["you may not place on that channel"] call _fnc_refuse
};

if (count _old isEqualTo 0) then {
    GVAR(serial) = GVAR(serial) + 1;
    _id = format [ITEM_ID, GVAR(serial)];
    _item set ["by", [getPlayerUID _unit, name _unit, groupId group _unit, [_unit] call FUNC(leads)]];
    _item set ["side", _side];
    _item set ["measure", ""];
} else {
    {_item set [_x, _old get _x]} forEach ["by", "side", "measure"];
};
_item set ["id", _id];
_item set ["edited", [getPlayerUID _unit, name _unit, [] call FUNC(dtg)]];
// Stored first: C2 checks the tag against the stored record.
GVAR(store) set [_id, _item];
private _measure = [_unit, _item] call FUNC(srvC2);
// C2 refused the control (an air control with no floor or ceiling, say; it
// said why): the whole save is refused, the old item stays, linked as it was.
if (_measure isEqualTo C2_REFUSED) exitWith {
    if (count _old > 0) then {GVAR(store) set [_id, _old]} else {GVAR(store) deleteAt _id};
    [_item get "side"] call FUNC(srvPublish);
    ""
};
_item set ["measure", _measure];
[_item get "side"] call FUNC(srvPublish);
[_unit, _id, [[], _old] select (count _old > 0), _item] call FUNC(srvHistory);
_id
