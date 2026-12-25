#include "script_component.hpp"
/*
 * Author: YonV
 * The picked measure on the map while AIRSPACE is open, at its nearest side; a
 * conflict's way out with none picked. The measures themselves are the map's.
 *
 * Arguments:
 * 0: The map <CONTROL>
 *
 * Return Value:
 * Things to draw, as tacbft_tacpad_fnc_registerPaneLayer has them <ARRAY>
 *
 * Example:
 * [_map] call tacbft_app_airspace_fnc_paneLayer
 *
 * Public: No
 */

private _rows = [[] call EFUNC(flight,aircraft)] call FUNC(rows);
private _at = _rows findIf {(_x # ROW_ID) isEqualTo GVAR(picked)};
if (_at < 0) then {_at = _rows findIf {_x # ROW_CONFLICT}};
if (_at < 0) exitWith {[]};
private _row = _rows select _at;
[["pick", _row # ROW_EDGE, _row # ROW_LABEL]]
