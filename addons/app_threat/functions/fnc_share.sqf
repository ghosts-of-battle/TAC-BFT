#include "script_component.hpp"
/*
 * Author: YonV
 * SHARE: says a threat on the AIR net, in the aircraft's own thread
 * (tacbft_flight_fnc_report): a launch by its bearing and where the aircraft was,
 * anything else by its grid.
 *
 * Arguments:
 * 0: Aircraft <OBJECT>
 * 1: The row (FUNC(contacts)) <ARRAY>
 *
 * Return Value:
 * Sent <BOOL>
 *
 * Example:
 * [_vehicle, _row] call tacbft_app_threat_fnc_share
 *
 * Public: No
 */

params [["_vehicle", objNull, [objNull]], ["_row", [], [[]]]];
if (isNull _vehicle || _row isEqualTo []) exitWith {false};

private _grid = [_row # ROW_POS] call EFUNC(devices,overlayGrid);
if ((_row # ROW_KIND) isEqualTo KIND_LAUNCH) exitWith {
    [_vehicle, "", KIND_LAUNCH, format ["BEARING %1 FROM %2 AT %3", [_row # ROW_BEARING] call FUNC(bearing), _grid, _row # ROW_WHEN]] call EFUNC(flight,report)
};
private _label = _row # ROW_LABEL;
[_vehicle, "", _row # ROW_KIND, [format ["%1 AT %2", _label, _grid], format ["AT %1", _grid]] select (_label isEqualTo (_row # ROW_KIND))] call EFUNC(flight,report)
