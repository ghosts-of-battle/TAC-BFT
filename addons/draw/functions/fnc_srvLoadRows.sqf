#include "script_component.hpp"
/*
 * Author: YonV
 * Puts saved items in the store and publishes them, side by side
 * (FUNC(srvLoad)). Until then nothing is placed (FUNC(srvItemSave)) or
 * written (FUNC(srvSave)).
 *
 * Arguments:
 * 0: Saved [serial, rows] <ARRAY>
 * 1: Where they came from, for the RPT <STRING>
 *
 * Return Value:
 * Items in the store <NUMBER>
 *
 * Example:
 * [[3, _rows], "the database"] call tacbft_draw_fnc_srvLoadRows
 *
 * Public: No
 */

params [["_saved", [], [[]]], ["_from", "", [""]]];

if (!isServer) exitWith {0};
_saved params [["_serial", 0, [0]], ["_rows", [], [[]]]];
private _sides = createHashMapFromArray [["WEST", west], ["EAST", east], ["GUER", independent], ["CIV", civilian]];
{
    private _item = createHashMapFromArray _x;
    private _sideText = _item getOrDefault ["side", ""];
    private _side = _sides getOrDefault [[_sideText, ""] select !(_sideText isEqualType ""), sideUnknown];
    private _id = _item getOrDefault ["id", ""];
    if (_side isNotEqualTo sideUnknown && _id isNotEqualTo "") then {
        _item set ["side", _side];
        GVAR(store) set [_id, _item];
    };
} forEach (_rows select {_x isEqualType []});
GVAR(serial) = _serial max GVAR(serial);
GVAR(loaded) = true;
{[_x] call FUNC(srvPublish)} forEach [west, east, independent, civilian];
GVAR(dirty) = false;
INFO_3("draw: %1 items for %2, from %3",count GVAR(store),[STORE_KEY] call FUNC(missionKey),_from);
count GVAR(store)
