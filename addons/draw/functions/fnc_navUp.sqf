#include "script_component.hpp"
/*
 * Author: YonV
 * The release of a dragged nav point (FUNC(navMove)): the route is kept as it
 * now lies and the pane shows its legs again.
 *
 * Arguments:
 * Map MouseButtonUp: [control, button, x, y] <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * _map ctrlAddEventHandler ["MouseButtonUp", {_this call tacbft_draw_fnc_navUp}]
 *
 * Public: No
 */

params ["", "_button"];

if (_button isNotEqualTo MOUSE_LEFT || {GVAR(navGrab) isEqualTo []}) exitWith {};
GVAR(navGrab) = [];
if !(uiNamespace getVariable [QGVAR(navDragged), false]) exitWith {};
[GVAR(navRoute)] call FUNC(navStore);
[QGVAR(navChanged), [GVAR(navTo)]] call CBA_fnc_localEvent;
