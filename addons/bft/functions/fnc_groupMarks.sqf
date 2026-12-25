#include "script_component.hpp"
/*
 * Author: YonV
 * One mark per group (the groupMarkers setting; off by default, the track table
 * draws the map then). A group keeps its mark for as long as it shows: this
 * moves and restyles the marks there are, adds the missing ones and deletes
 * those of groups that no longer show. The marks are local.
 *
 * Who shows is FUNC(canRead)'s answer.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_bft_fnc_groupMarks
 *
 * Public: No
 */

private _own = group ACE_player;
private _all = GVAR(adminGodView) && GVAR(adminView) && {[ACE_player] call FUNC(isAdmin)};

private _groups = [];
if (GVAR(groupMarkers)) then {
    // Your own mark sits on top of you, so it can be hidden on your map only.
    private _skipOwn = !_all && {GVAR(hideOwnGroup) || {!(_own getVariable [QGVAR(visible), GVAR(autoEnable) > 0])}};
    _groups = allGroups select {
        units _x isNotEqualTo []
        && {!(_skipOwn && (_x isEqualTo _own))}
        && {[_x, _all] call FUNC(canRead)}
    };
};

GVAR(groupMarks) = GVAR(groupMarks) select {
    _x params ["_group", "_mark"];
    private _stays = _group in _groups;
    if (!_stays) then {
        deleteMarkerLocal _mark;
        if (!isNull _group) then {
            _group setVariable [QGVAR(mark), nil];
            _group setVariable [QGVAR(trail), nil];
        };
    };
    _stays
};

{
    private _group = _x;
    private _spot = [_group] call FUNC(groupSpot);

    private _mark = _group getVariable [QGVAR(mark), ""];
    if (_mark isEqualTo "") then {
        // A running number, never used twice: groups can share a call sign.
        GVAR(markSerial) = GVAR(markSerial) + 1;
        _mark = createMarkerLocal [format ["%1_%2", QGVAR(mark), GVAR(markSerial)], _spot];
        _mark setMarkerShapeLocal "ICON";
        _group setVariable [QGVAR(mark), _mark];
        GVAR(groupMarks) pushBack [_group, _mark];
    };

    _mark setMarkerPosLocal _spot;
    _mark setMarkerTypeLocal format ["%1_%2", [_group] call FUNC(groupAffil), _group getVariable [QGVAR(type), GROUP_ICON_DEFAULT]];
    _mark setMarkerColorLocal (_group getVariable [QGVAR(color), [side _group, true] call BIS_fnc_sideColor]);
    _mark setMarkerTextLocal groupId _group;
} forEach _groups;
