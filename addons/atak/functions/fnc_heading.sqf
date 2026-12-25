#include "script_component.hpp"
/*
 * Author: YonV
 * The heading line (the COMPASS button, kept in the profile): a line from you
 * along your facing, HEADING_LINE_M long, in the map accent
 * (tacbft_devices_fnc_mfAccent) - the map stays north up, so the line is what
 * turns.
 *
 * Arguments:
 * 0: The map <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * _map ctrlAddEventHandler ["Draw", {_this call tacbft_atak_fnc_heading}]
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

// The ATAK's own setting: not on the battle management handheld's screen (FUNC(bmsOpen)).
if (!HEADING_NOW || GVAR(bms)) exitWith {};
private _unit = call CBA_fnc_currentUnit;
if (isNull _unit) exitWith {};
private _from = getPosVisual _unit;
_map drawLine [_from, _from getPos [HEADING_LINE_M, getDirVisual _unit], [] call EFUNC(devices,mfAccent)];
