#include "script_component.hpp"
/*
 * Author: YonV
 * One marker a board column can track ("mk:<name>"): a marker placed from the
 * BFT bar (a tacbft_draw item of kind marker, by its id) or a game map marker
 * (by its name). On the server the draw store, on a client the items it reads.
 *
 * Arguments:
 * 0: Marker name or draw item id <STRING>
 *
 * Return Value:
 * [label, [x, y]], [] when there is no such marker <ARRAY>
 *
 * Example:
 * ["D12"] call tacbft_c2_fnc_markerGet
 *
 * Public: No
 */

params [["_name", "", [""]]];

if (_name isEqualTo "") exitWith {[]};

private _item = createHashMap;
if (isServer && {!isNil QEGVAR(draw,store)}) then {
    _item = EGVAR(draw,store) getOrDefault [_name, createHashMap];
} else {
    if (!isNil QEFUNC(draw,itemGet)) then {_item = [_name] call OPTFUNC(draw,itemGet)};
};
if ((_item getOrDefault ["kind", ""]) isEqualTo DRAW_KIND_MARKER) exitWith {
    private _pos = (_item get "points") # 0;
    private _label = toUpper (_item getOrDefault ["text", ""]);
    if (_label isEqualTo "") then {
        private _icon = _item getOrDefault ["icon", ""];
        private _iconName = getText (configFile >> "CfgMarkers" >> _icon >> "name");
        _label = format ["%1 %2", toUpper ([_iconName, _icon] select (_iconName isEqualTo "")), mapGridPosition [_pos # 0, _pos # 1, 0]];
    };
    [_label, [_pos # 0, _pos # 1]]
};

if (markerShape _name isEqualTo "") exitWith {[]};
private _pos = markerPos _name;
private _label = toUpper markerText _name;
if (_label isEqualTo "") then {_label = format ["%1 %2", toUpper _name, mapGridPosition _pos]};
[_label, [_pos # 0, _pos # 1]]
