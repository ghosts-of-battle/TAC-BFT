#include "script_component.hpp"
/*
 * Author: YonV
 * Rings the selection on MAP FIRST's map (step 9) - the thing the details
 * drawer is open for - in the accent, following a unit.
 *
 * Arguments (Draw event):
 * 0: The map <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * _map ctrlAddEventHandler ["Draw", {_this call tacbft_devices_fnc_mfSelectDraw}]
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

private _context = (ctrlParent _map) getVariable [QGVAR(mfSelected), createHashMap];
if (count _context == 0 || {isNil QEFUNC(draw,radialEnd)}) exitWith {};
private _at = [[_context] call EFUNC(draw,radialEnd)] call EFUNC(draw,rbPos);
if (_at isEqualTo []) exitWith {};
private _r = MF_SELECT_PX * ([_map] call EFUNC(draw,mapScale));
_map drawEllipse [_at, _r, _r, 0, [] call FUNC(mfAccent), ""];
