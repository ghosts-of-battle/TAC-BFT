#include "script_component.hpp"
/*
 * Author: YonV
 * The order's measures at mission start (TAC-BFT docs/DESIGN_C2_APP.md,
 * Measures in the order), once TAC//PAC is ready (tacbft_pac_fnc_whenReady):
 * the order named by currentOpord (TAC//PAC settings) in
 * tacbft_pac_structure, its measures field - each checked like a drawn one
 * (FUNC(measureCheck)), source "order", its side from the document - and its
 * boardColumns, which fill the ORBAT side's board. An order with no
 * boardColumns fills the columns from its measures' board numbers. The
 * serial goes on past the highest id loaded. Server only.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Measures loaded <NUMBER>
 *
 * Example:
 * [{[] call tacbft_c2_fnc_srvOrderLoad}] call tacbft_pac_fnc_whenReady
 *
 * Public: No
 */

if (!isServer) exitWith {0};
if !(missionNamespace getVariable [QEGVAR(pac,ready), false]) exitWith {
    INFO("c2: TAC//PAC never came up - no order measures");
    0
};
private _orderId = (missionNamespace getVariable [QEGVAR(pac,settings), createHashMap]) getOrDefault ["currentOpord", ""];
private _order = ((missionNamespace getVariable [QEGVAR(pac,structure), createHashMap]) getOrDefault ["opords", createHashMap]) getOrDefault [_orderId, createHashMap];
if (_orderId isEqualTo "" || {!(_order isEqualType createHashMap)} || {_order isEqualTo createHashMap}) exitWith {
    INFO_1("c2: no current order ('%1') - no order measures",_orderId);
    0
};

private _orbatSide = [] call FUNC(orbatSide);
private _list = _order getOrDefault ["measures", []];
if !(_list isEqualType []) then {_list = []};
private _loaded = [];
{
    if !(_x isEqualType createHashMap) then {continue};
    ([_x] call FUNC(measureCheck)) params ["_measure", "_why"];
    private _id = _x getOrDefault ["id", ""];
    if (_why isNotEqualTo "" || {(_measure get "type") isEqualTo ""}) then {
        WARNING_3("c2: order %1 measure '%2' skipped - %3",_orderId,_id,_why);
        continue;
    };
    if (!(_id isEqualType "") || _id isEqualTo "" || {_id in GVAR(measures)}) then {
        GVAR(serial) = GVAR(serial) + 1;
        _id = format [MEASURE_ID, GVAR(serial)];
    };
    if ((_id find MEASURE_ID_PREFIX) isEqualTo 0) then {
        GVAR(serial) = GVAR(serial) max (parseNumber (_id select [count MEASURE_ID_PREFIX]));
    };
    private _by = _x getOrDefault ["by", []];
    private _sideText = _x getOrDefault ["side", ""];
    _measure set ["id", _id];
    _measure set ["side", [[_sideText, ""] select !(_sideText isEqualType ""), _orbatSide] call EFUNC(common,sideFromText)];
    _measure set ["by", [["", ""], _by] select (_by isEqualType [] && {count _by isEqualTo 2})];
    _measure set ["source", SOURCE_ORDER];
    _measure set ["created", serverTime];
    GVAR(measures) set [_id, _measure];
    _loaded pushBack _measure;
} forEach _list;

// The ORBAT side's columns: the order's, else its measures by board number.
private _columns = ([_orbatSide] call FUNC(srvBoard)) get "columns";
private _saved = _order getOrDefault ["boardColumns", []];
if (_saved isEqualType [] && {_saved isNotEqualTo []}) then {
    {
        if (_forEachIndex >= BOARD_COLUMNS) then {break};
        private _key = [_x, ""] select !(_x isEqualType "");
        private _known = _key isEqualTo "" || {(_key find MARKER_KEY) isEqualTo 0} || {((GVAR(measures) getOrDefault [_key, createHashMap]) getOrDefault ["side", sideUnknown]) isEqualTo _orbatSide};
        _columns set [_forEachIndex, ["", _key] select _known];
    } forEach _saved;
} else {
    private _numbered = (_loaded select {(_x get "board") > 0 && {(_x get "side") isEqualTo _orbatSide}}) apply {[_x get "board", _x get "id"]};
    _numbered sort true;
    {
        if (_forEachIndex >= BOARD_COLUMNS) then {break};
        _columns set [_forEachIndex, _x # 1];
    } forEach _numbered;
};

[] call FUNC(publish);
[_orbatSide] call FUNC(srvBoardPublish);
INFO_2("c2: order %1 - %2 measure(s) loaded",_orderId,count _loaded);
count _loaded
