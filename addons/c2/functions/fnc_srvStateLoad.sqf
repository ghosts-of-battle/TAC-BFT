#include "script_component.hpp"
/*
 * Author: YonV
 * At mission start, the mission's C2 as it was last written to the database
 * (FUNC(srvStateSave)): its measures, in their old order and before any drawn
 * now, and each side's board. Until it is in, no measure is saved
 * (FUNC(srvMeasureSave)): a new id could be one of the saved ones. With no
 * database, or nothing saved for this mission, the C2 starts empty as before.
 * Server only.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Asked <BOOL>
 *
 * Example:
 * [] call tacbft_c2_fnc_srvStateLoad
 *
 * Public: No
 */

if (!isServer || {isNil QEFUNC(db,get)}) exitWith {false};
GVAR(stateLoaded) = false;
private _asked = [format [STATE_DB_KEY, STATE_MISSION_KEY], {
    params ["", "_text", "_state"];
    private _saved = if (_state isEqualTo DB_OK) then {parseSimpleArray _text} else {[]};
    if !(_saved isEqualType []) then {_saved = []};
    _saved params [["_serial", 0, [0]], ["_measures", [], [[]]], ["_boards", [], [[]]]];

    private _rows = (_measures select {_x isEqualType []}) apply {createHashMapFromArray _x};
    private _last = 0;
    {_last = _last max (_x getOrDefault ["created", 0])} forEach _rows;
    private _loaded = 0;
    {
        private _id = _x getOrDefault ["id", ""];
        private _side = [_x getOrDefault ["side", ""], sideUnknown] call EFUNC(common,sideFromText);
        if (!(_id isEqualType "") || _id isEqualTo "" || _side isEqualTo sideUnknown) then {continue};
        _x set ["side", _side];
        // Their order kept, all before the ones drawn this mission.
        _x set ["created", (_x getOrDefault ["created", 0]) - _last - 1];
        GVAR(measures) set [_id, _x];
        _loaded = _loaded + 1;
    } forEach _rows;
    GVAR(serial) = GVAR(serial) max _serial;

    {
        _x params [["_sideText", "", [""]], ["_pairs", [], [[]]]];
        private _side = [_sideText, sideUnknown] call EFUNC(common,sideFromText);
        if (_side isEqualTo sideUnknown) then {continue};
        private _saved = createHashMapFromArray _pairs;
        private _board = [_side] call FUNC(srvBoard);
        private _columns = +(_saved getOrDefault ["columns", []]);
        _columns resize [BOARD_COLUMNS, ""];
        _board set ["columns", _columns];
        {
            _board set [_x, createHashMapFromArray (_saved getOrDefault [_x, []])];
        } forEach ["status", "override", "orders", "tracks"];
        _board set ["last", _saved getOrDefault ["last", ["", ""]]];
        [_side] call FUNC(srvBoardPublish);
    } forEach _boards;

    GVAR(stateLoaded) = true;
    [] call FUNC(publish);
    if (_state isEqualTo DB_OK) then {
        INFO_2("c2: %1 measure(s) and %2 board(s) from the database",_loaded,count _boards);
    };
}, []] call OPTFUNC(db,get);
if (!_asked) then {GVAR(stateLoaded) = true};
_asked
