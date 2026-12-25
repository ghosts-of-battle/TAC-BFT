#include "script_component.hpp"
/*
 * Author: YonV
 * Puts an app into the Left / Right workspace cycle or takes it out
 * (tacbft_devices_cycleOff; DESIGN_OS O33: "the player picks the apps, in
 * settings"). SETTINGS > KEYS calls it from each app's row.
 *
 * Arguments:
 * 0: App id <STRING>
 *
 * Return Value:
 * Now in the cycle <BOOL>
 *
 * Example:
 * ["weather"] call tacbft_devices_fnc_cycleToggle
 *
 * Public: No
 */

params [["_app", "", [""]]];
if (_app isEqualTo "") exitWith {false};

private _off = CYCLE_OFF;
private _in = _app in _off;
if (_in) then {_off = _off - [_app]} else {_off pushBackUnique _app};
[QGVAR(cycleOff), _off joinString ","] call EFUNC(tacpad_apps,setSetting);
_in
