#include "script_component.hpp"
/*
 * Author: YonV
 * THE LINK TO C2 (TODO_BFT_DRAW_BAR.md "For Code" 3): an item with a control is
 * also a C2 measure, so the board, the triggers and the reports see it. The
 * server hands it to tacbft_c2_fnc_srvMeasureSave (a new measure, or the same
 * one again); a cleared control or a deleted item takes the measure away
 * (tacbft_c2_fnc_srvMeasureDelete). Without C2 nothing happens.
 *
 *     MARKER        a point, drawn by C2 with the marker's own icon (O21)
 *     LINE, FREE    a line (a corridor or an arrow for a type that is one; S M L
 *                   a corridor's width)
 *     SQUARE        a rectangle where the type takes one, else a four-point area
 *     CIRCLE        a circle: the centre and the radius to the edge
 *
 * The owner follows the channel: SQUAD the squad, PLATOON the platoon, the
 * rest shared. The name is the item's text - a name or a number, typed over the
 * one given - else the squad in four letters, the control's short and the id
 * ("NOMA LZ7"; user, 2026-12-13).
 * (The item keeps the control under its old key, "tag", so saved missions load.)
 *
 * Arguments:
 * 0: Who placed or changed it <OBJECT>
 * 1: Item <HASHMAP>
 * 2: Delete the measure <BOOL> (optional, default false)
 *
 * Return Value:
 * The measure id, "" for none, C2_REFUSED when C2 refused the control <STRING>
 *
 * Example:
 * _item set ["measure", [_unit, _item] call tacbft_draw_fnc_srvC2]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_item", createHashMap, [createHashMap]], ["_delete", false, [false]]];

if (!isServer || {!(missionNamespace getVariable [QEGVAR(c2,on), false])} || {isNil QEFUNC(c2,srvMeasureSave)}) exitWith {""};
// Only a link that still holds (FUNC(measureOf)): an old id can name another
// item's measure after a restart, and must not edit or delete it.
private _measure = [_item] call FUNC(measureOf);
private _tag = _item getOrDefault ["tag", ""];
if (_delete || _tag isEqualTo "") exitWith {
    if (_measure isNotEqualTo "") then {[_unit, _measure, _item get "id"] call OPTFUNC(c2,srvMeasureDelete)};
    ""
};

private _type = [_tag] call EFUNC(bft,measureType);
private _shapes = _type getOrDefault ["shapes", []];
private _points = _item get "points";
private _shape = "";
private _size = 0;
switch (_item get "kind") do {
    case KIND_LINE;
    case KIND_FREE: {
        _shape = switch (true) do {
            case ("line" in _shapes): {"line"};
            case ("corridor" in _shapes): {"corridor"};
            case ("arrow" in _shapes): {"arrow"};
            default {""};
        };
        if (_shape isEqualTo "corridor") then {_size = (CORRIDOR_WIDTHS) getOrDefault [_item get "width", 1000]};
        // C2 takes fewer points than a free-hand line can hold: every nth, the end kept.
        if (count _points > C2_POINTS_MAX) then {
            private _step = ceil (count _points / (C2_POINTS_MAX - 1));
            private _thin = [];
            for "_i" from 0 to (count _points - 1) step _step do {_thin pushBack (_points # _i)};
            if ((_thin select -1) isNotEqualTo (_points select -1)) then {_thin pushBack (_points select -1)};
            _points = _thin;
        };
    };
    case KIND_MARKER: {
        _shape = "point";
        _points = [_points # 0];
    };
    case KIND_RECT: {
        (_points # 0) params ["_x1", "_y1"];
        (_points # 1) params ["_x2", "_y2"];
        if ("rectangle" in _shapes) then {
            _shape = "rectangle";
            _size = [abs (_x2 - _x1) / 2, abs (_y2 - _y1) / 2, 0];
            _points = [[(_x1 + _x2) / 2, (_y1 + _y2) / 2]];
        } else {
            _shape = "area";
            _points = [[_x1, _y1], [_x2, _y1], [_x2, _y2], [_x1, _y2]];
        };
    };
    case KIND_CIRCLE: {
        _shape = "circle";
        _size = (_points # 0) distance2D (_points # 1);
        _points = [_points # 0];
    };
};
if !(_shape in _shapes) exitWith {
    if (_measure isNotEqualTo "") then {[_unit, _measure, _item get "id"] call OPTFUNC(c2,srvMeasureDelete)};
    ""
};

(_item getOrDefault ["by", []]) params ["", "", ["_squad", ""]];
private _owner = switch (_item get "channel") do {
    case "squad": {["squad", _squad]};
    case "platoon": {
        private _platoon = if (isNil QEFUNC(players,platoonOf)) then {""} else {[_squad] call OPTFUNC(players,platoonOf)};
        [["shared", ""], ["platoon", _platoon]] select (_platoon isNotEqualTo "")
    };
    default {["shared", ""]};
};
private _name = _item getOrDefault ["text", ""];
if (_name isEqualTo "") then {
    private _short = _type getOrDefault ["short", ""];
    if (_short isEqualTo "") then {_short = (_type getOrDefault ["displayname", toUpper _tag]) + " "};
    _name = trim format ["%1 %2%3", [_squad] call EFUNC(bft,squadShort), _short, (_item get "id") select [1]];
};
private _pairs = [
    ["type", _tag],
    ["name", _name],
    ["shape", _shape],
    ["points", _points],
    ["size", _size],
    ["owner", _owner],
    ["alt", _item getOrDefault ["alt", []]],
    // A marker's own icon, which C2 draws it with.
    ["icon", _item getOrDefault ["icon", ""]]
];
if (_measure isNotEqualTo "") then {
    _pairs pushBack ["id", _measure];
};
private _id = [_unit, _pairs, _item get "id"] call OPTFUNC(c2,srvMeasureSave);
if (isNil "_id") exitWith {""};
// C2 said no (and told him why): the caller refuses the change whole, or the
// item would lose its link and the old control stay on the map.
[_id, C2_REFUSED] select (_id isEqualTo "")
