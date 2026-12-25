#include "script_component.hpp"
/*
 * Author: YonV
 * MY MAP: saves, changes or deletes one of this player's own items, kept on
 * his machine under the mission's key (FUNC(missionKey), STORE_KEY_MINE).
 *
 * Arguments:
 * 0: The item as [key, value] pairs, with ["id", ...] to change one, or the
 *    id alone to delete it <ARRAY, STRING>
 *
 * Return Value:
 * The item id, "" when refused or deleted <STRING>
 *
 * Example:
 * [[["kind", "marker"], ["channel", "mine"], ["points", [_pos]], ["icon", "mil_dot"]]] call tacbft_draw_fnc_mineSave
 *
 * Public: No
 */

params [["_what", [], [[], ""]]];

private _fnc_store = {
    profileNamespace setVariable [[STORE_KEY_MINE] call FUNC(missionKey), (values GVAR(mine)) apply {_x toArray false}];
    saveProfileNamespace;
    GVAR(mineSerial) = GVAR(mineSerial) + 1;
};
if (_what isEqualType "") exitWith {
    private _gone = GVAR(mine) deleteAt _what;
    call _fnc_store;
    if (!isNil "_gone") then {[[UNDO_MINE, _what, _gone, []]] call FUNC(undoPush)};
    ""
};

private _data = createHashMapFromArray (_what select {_x isEqualType [] && {count _x isEqualTo 2}});
([_data] call FUNC(itemCheck)) params ["_item", "_why"];
if (_why isNotEqualTo "") exitWith {
    [NOTE_TITLE, format ["Not placed: %1.", _why], NOTE_WARN] call EFUNC(notify,notify);
    ""
};
private _id = _data getOrDefault ["id", ""];
if !(_id in GVAR(mine)) then {
    _id = format [ITEM_ID_LOCAL, round (diag_tickTime * 1000)];
};
_item set ["id", _id];
_item set ["side", side group player];
_item set ["by", [getPlayerUID player, name player, groupId group player, [player] call FUNC(leads)]];
_item set ["edited", [getPlayerUID player, name player, [] call FUNC(dtg)]];
_item set ["measure", ""];
_item set ["tag", ""];
private _before = GVAR(mine) getOrDefault [_id, []];
GVAR(mine) set [_id, _item];
call _fnc_store;
[[UNDO_MINE, _id, _before, _item]] call FUNC(undoPush);
_id
