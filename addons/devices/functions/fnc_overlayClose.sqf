#include "script_component.hpp"
/*
 * Author: YonV
 * Takes a walking-view layer down, if it is up - one slot's, or both
 * (OVERLAY_SLOTS: the second device's is its own layer).
 *
 * DOWN, NOT HIDDEN. A named title layer is not cleared by leaving a mission -
 * tacbft_hud learned that over eight builds with its readouts sitting on the
 * main menu - so whenever the view is not wanted the layer is cut away
 * entirely, and the mission's Ended event cuts it too. Raising it again is
 * one cutRsc; there is nothing to save by keeping an empty layer around.
 *
 * Arguments:
 * 0: Slot, 0 or 1; -1 for both <NUMBER> (optional, default -1)
 *
 * Return Value:
 * One was up <BOOL>
 *
 * Example:
 * [] call tacbft_devices_fnc_overlayClose
 *
 * Public: No
 */

params [["_slot", -1, [0]]];

private _was = false;
for "_i" from 0 to (OVERLAY_SLOTS - 1) do {
    if (_slot >= 0 && _i isNotEqualTo _slot) then {continue};
    private _var = OVERLAY_DISPLAY_VARS select _i;
    if (isNull (uiNamespace getVariable [_var, displayNull])) then {continue};
    (OVERLAY_LAYERS select _i) cutText ["", "PLAIN", 0, false];
    uiNamespace setVariable [_var, displayNull];
    GVAR(overlayKeys) set [_i, ""];
    _was = true;
};

_was
