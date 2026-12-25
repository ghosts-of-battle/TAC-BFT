#include "script_component.hpp"
/*
 * Author: YonV
 * A contact pressed in MAP FIRST's contacts drawer (FUNC(mfContacts)): the map
 * goes to NORTH UP and centres on him; next frame, with the map moved, his
 * mark is picked at the centre and his details drawer opens (FUNC(mfDetails)).
 *
 * Arguments:
 * 0: The tablet dialog <DISPLAY>
 * 1: The contact <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display, _unit] call tacbft_devices_fnc_mfContactShow
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_unit", objNull, [objNull]]];

if (isNull _display || {isNull _unit}) exitWith {};
private _map = _display displayCtrl IDC_TABLET_MAP;
[false] call FUNC(mfFollowSet);
_map ctrlMapAnimAdd [0, ctrlMapScale _map, getPosASL _unit];
ctrlMapAnimCommit _map;
[{
    params ["_display", "_map", "_unit"];
    if (isNull _display || {isNull _map}) exitWith {};
    private _context = [_map, _map ctrlMapWorldToScreen (getPosASL _unit)] call EFUNC(tacpad,radialContext);
    if ((_context getOrDefault ["kind", ""]) isEqualTo MF_KIND_POINT) exitWith {};
    [_display, _context] call FUNC(mfDetails);
}, [_display, _map, _unit]] call CBA_fnc_execNextFrame;
