#include "script_component.hpp"
/*
 * Author: YonV
 * DROP HERE's drop (FUNC(quickList)): the mark picked last, with the label
 * typed in DROP MARK's box, on the point the radial was opened on (uiNamespace
 * QGVAR(quickAt), FUNC(radialItems)). The point and the label are used up;
 * QUICK_DROPPED_EVENT tells the host (the ATAK closes its MARKS panel).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Dropped <BOOL>
 *
 * Example:
 * [] call tacbft_draw_fnc_quickHere
 *
 * Public: No
 */

private _at = uiNamespace getVariable [QGVAR(quickAt), []];
if !(_at isEqualType [] && {count _at >= 2}) exitWith {false};
private _state = [] call FUNC(barState);
private _dropped = [_at, ([] call FUNC(quickState)) # 0, _state getOrDefault [QUICK_KEY_TEXT, ""]] call FUNC(quickDrop);
_state set [QUICK_KEY_TEXT, ""];
uiNamespace setVariable [QGVAR(quickAt), []];
uiNamespace setVariable [QGVAR(quickArmed), 0];
[QUICK_DROPPED_EVENT, [_at]] call CBA_fnc_localEvent;
[] call FUNC(barRedraw);
_dropped
