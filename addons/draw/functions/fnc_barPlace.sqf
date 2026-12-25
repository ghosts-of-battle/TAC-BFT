#include "script_component.hpp"
/*
 * Author: YonV
 * PLACE: sends the bar's item - to the server (FUNC(srvItemSave)), or keeps it
 * on this machine for MY MAP (FUNC(mineSave)) - and puts the bar back to
 * MARKER. A changed item keeps its id; one moved between MY MAP and a shared
 * channel is taken off the one and placed on the other.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Sent <BOOL>
 *
 * Example:
 * [] call tacbft_draw_fnc_barPlace
 *
 * Public: No
 */

private _state = [] call FUNC(barState);
private _item = [false] call FUNC(barItem);
private _need = switch (_item getOrDefault ["kind", ""]) do {
    case KIND_MARKER: {1};
    case "": {1};
    default {2};
};
if (count (_item getOrDefault ["points", []]) < _need) exitWith {
    [NOTE_TITLE, "Draw it on the map first.", NOTE_WARN] call EFUNC(notify,notify);
    false
};

private _edit = _state get "edit";
private _mine = (_item get "channel") isEqualTo CHANNEL_MINE;
private _wasMine = (_edit select [0, 1]) isEqualTo (ITEM_ID_LOCAL select [0, 1]);
if (_edit isNotEqualTo "" && _mine isNotEqualTo _wasMine) then {
    if (_wasMine) then {
        [_edit] call FUNC(mineSave);
    } else {
        [player, _edit] remoteExecCall [QFUNC(srvItemDelete), SERVER_OWNER];
    };
    _item set ["id", ""];
};
if ((_item get "id") isEqualTo "") then {_item deleteAt "id"};
if (_mine) then {
    [_item toArray false] call FUNC(mineSave);
} else {
    [player, _item toArray false] remoteExecCall [QFUNC(srvItemSave), SERVER_OWNER];
};
[] call FUNC(barReset);
[] call FUNC(barRedraw);
true
