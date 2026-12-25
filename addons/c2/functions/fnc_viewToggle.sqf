#include "script_component.hpp"
/*
 * Author: YonV
 * Flips TAC//C2's view, PLATOON <> SQUAD (user, 2026-12-24: a key for the
 * squad leader to flip views). Does nothing while an addon forces a view
 * (tacbft_c2_viewForced). Redraws C2 if it is the app on screen.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * The view now, "platoon" or "squad" <STRING>
 *
 * Example:
 * [] call tacbft_c2_fnc_viewToggle
 *
 * Public: Yes
 */

if ((missionNamespace getVariable [QGVAR(viewForced), ""]) isNotEqualTo "") exitWith {[] call FUNC(viewNow)};
private _view = [VIEW_SQUAD, VIEW_PLATOON] select (([] call FUNC(viewNow)) isEqualTo VIEW_SQUAD);
profileNamespace setVariable [QGVAR(view), _view];
if ((uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""]) isEqualTo APP_ID) then {
    [APP_ID, [], true] call EFUNC(tacpad,openApp);
};
_view
