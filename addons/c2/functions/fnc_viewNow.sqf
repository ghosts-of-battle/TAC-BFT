#include "script_component.hpp"
/*
 * Author: YonV
 * TAC//C2's view now (user, 2026-12-24: "platoon view, squad view"): one an
 * addon forces (tacbft_c2_viewForced, e.g. the ATAK's squad only), else the
 * player's pick in the profile, PLATOON by default.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * "platoon" or "squad" <STRING>
 *
 * Example:
 * [] call tacbft_c2_fnc_viewNow
 *
 * Public: Yes
 */

private _forced = missionNamespace getVariable [QGVAR(viewForced), ""];
if (_forced in [VIEW_PLATOON, VIEW_SQUAD]) exitWith {_forced};
private _pick = profileNamespace getVariable [QGVAR(view), VIEW_PLATOON];
[VIEW_PLATOON, _pick] select (_pick in [VIEW_PLATOON, VIEW_SQUAD])
