#include "script_component.hpp"
/*
 * Author: YonV
 * Tells the walking view's map which members to mark (docs/
 * DESIGN_PHONE_WALKING.md, "Map": "red + wounded ... Dashed icon = no link to
 * him"): a table hashValue of the man -> [wounded, no link], left on the map
 * control as tacbft_bft_memberMarks, where tacbft_bft_fnc_drawMembers reads it
 * every frame. The tests are FUNC(overlayMemberFlags)', the squad list's own.
 *
 * ON THIS MAP ONLY. The table rides on the control, as drawSelf does, so the
 * tablet's map and the map screen - which carry none - draw as they always
 * did. Covers the player's group and every man BFT draws as a member.
 *
 * Arguments:
 * 0: The walking view's map control <CONTROL>
 * 1: RF summary from FUNC(overlayRf) <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display displayCtrl IDC_OVERLAY_MAP, tacbft_devices_overlayRf] call tacbft_devices_fnc_overlayMarks
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_rf", createHashMap, [createHashMap]]];

if (isNull _map) exitWith {};

private _marks = createHashMap;
{
    if (isNull _x || {!alive _x}) then {continue};
    private _flags = [_x, _rf] call FUNC(overlayMemberFlags);
    if (true in _flags) then {_marks set [hashValue _x, _flags]};
} forEach ((units group (call CBA_fnc_currentUnit)) + (missionNamespace getVariable [QEGVAR(bft,memberUnits), []]));

_map setVariable [QEGVAR(bft,memberMarks), _marks];
