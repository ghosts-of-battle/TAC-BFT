#include "script_component.hpp"
/*
 * Author: YonV
 * Saves a new measure or plain drawing, or an edit of one (TAC-BFT
 * docs/DESIGN_C2_APP.md, Network). A client sends it by remoteExecCall to the
 * server; the unit must be the sending machine's own
 * (tacbft_common_fnc_senderIs), checked first.
 *
 *   new         FUNC(canPlace): a typed measure the leaders (air types
 *               too); a plain drawing anyone; a BFT bar
 *               record (argument 2) holding this tag always
 *   an edit     the same side; a typed measure as for new, a plain drawing
 *               its creator or a leader; id, by, source and created are kept
 *   the shape   FUNC(measureCheck): the shape the type allows, the points
 *               it needs, the name trimmed and not empty
 *
 * A measure from a bar record keeps that record's id ("item"); others "".
 *
 * A plain drawing's owner is its audience: the sender's squad, his platoon,
 * or the side. Published to every client (FUNC(publish)); a refusal is said
 * to the sender.
 *
 * Arguments:
 * 0: The sender <OBJECT>
 * 1: The drawing as [key, value] pairs: id ("" for new), type ("" for a
 *    plain drawing), name, owner, shape, points, size, alt, board; a plain
 *    drawing also colour, dash, audience <ARRAY>
 * 2: The tacbft_draw item id it comes from, "" for none <STRING> (optional, default "")
 *
 * Return Value:
 * The measure id, "" when refused (the draw bar keeps it, tacbft_draw) <STRING>
 *
 * Example:
 * [player, [["type", "phase_line"], ["name", "BLUE"], ["shape", "line"], ["points", _points]]] remoteExecCall ["tacbft_c2_fnc_srvMeasureSave", 2]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_pairs", [], [[]]], ["_barItem", "", [""]]];

if (!isServer) exitWith {""};
if !([_unit] call EFUNC(common,senderIs)) exitWith {
    WARNING_2("c2 srvMeasureSave: refused - machine %1 tried to save as %2",remoteExecutedOwner,_unit);
    ""
};
if (isNull _unit) exitWith {""};
private _fnc_refuse = {
    params ["_why"];
    [NOTE_TITLE, format ["Not saved: %1.", _why], NOTE_WARN] remoteExecCall [QEFUNC(notify,notify), _unit];
};

// The saved ones first (FUNC(srvStateLoad)): a new id could be one of theirs.
if (!GVAR(stateLoaded)) exitWith {["the C2 measures are still loading, try again"] call _fnc_refuse; ""};

private _data = createHashMapFromArray (_pairs select {_x isEqualType [] && {count _x isEqualTo 2} && {(_x # 0) isEqualType ""}});
([_data] call FUNC(measureCheck)) params ["_measure", "_why"];
if (_why isNotEqualTo "") exitWith {[_why] call _fnc_refuse; ""};

private _type = _measure get "type";
private _side = side group _unit;
private _uid = getPlayerUID _unit;
private _id = _data getOrDefault ["id", ""];
if !(_id isEqualType "") then {_id = ""};
private _old = GVAR(measures) getOrDefault [_id, createHashMap];
if (_id isNotEqualTo "" && {_old isEqualTo createHashMap || {(_old get "side") isNotEqualTo _side}}) exitWith {["no such measure"] call _fnc_refuse; ""};

// A BFT bar record with this tag is a C2 measure (TAC-BFT TODO_BFT_DRAW_BAR.md,
// For Code 3): the bar's channel rules already let it be placed.
private _fromBar = _type isNotEqualTo "" && _barItem isNotEqualTo "" && {!isNil QEGVAR(draw,store)}
    && {((EGVAR(draw,store) getOrDefault [_barItem, createHashMap]) getOrDefault ["tag", ""]) isEqualTo _type};
private _allowed = switch (true) do {
    case _fromBar: {true};
    case (_type isEqualTo "" && {_old isNotEqualTo createHashMap}): {
        ((_old get "by") param [0, ""]) isEqualTo _uid || {[_unit] call FUNC(canEdit)}
    };
    default {[_unit, _type, _measure get "shape"] call FUNC(canPlace)};
};
if (!_allowed) exitWith {["you may not draw that"] call _fnc_refuse; ""};

// A plain drawing's owner is its audience.
if (_type isEqualTo "") then {
    private _squad = groupId group _unit;
    private _platoon = if (isNil QEFUNC(players,platoonOf)) then {""} else {[_squad] call OPTFUNC(players,platoonOf)};
    _measure set ["owner", switch (_measure get "audience") do {
        case OWNER_SQUAD: {[OWNER_SQUAD, _squad]};
        case OWNER_PLATOON: {[[OWNER_SHARED, ""], [OWNER_PLATOON, _platoon]] select (_platoon isNotEqualTo "")};
        default {[OWNER_SHARED, ""]};
    }];
};

// "item": the bar record it belongs to, "" for none. tacbft_draw_fnc_measureOf
// checks it against the item's own link, so an item whose old id names this
// measure after a restart cannot edit or delete it.
private _item = ["", _barItem] select _fromBar;
if (_old isEqualTo createHashMap) then {
    GVAR(serial) = GVAR(serial) + 1;
    _id = format [MEASURE_ID, GVAR(serial)];
    _measure set ["by", [_uid, name _unit]];
    _measure set ["source", SOURCE_GAME];
    _measure set ["created", serverTime];
    _measure set ["item", _item];
} else {
    {_measure set [_x, _old get _x]} forEach ["by", "source", "created"];
    _measure set ["item", _old getOrDefault ["item", _item]];
};
_measure set ["id", _id];
_measure set ["side", _side];
GVAR(measures) set [_id, _measure];
[] call FUNC(publish);
INFO_4("c2: %1 saved %2 %3 %4",name _unit,_id,_type,_measure get "name");
_id
