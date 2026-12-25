#include "script_component.hpp"
/*
 * Author: YonV
 * Opens or closes the RADIO app full screen on the carried phone or side device
 * (docs/DESIGN_VOICE.md, "Phone and side RADIO app"; numpad 6 by default).
 *
 * It is drawn on the walking view itself (FUNC(radioDraw)), over the map, the
 * squad list and the net row, so the player keeps walking while he works it:
 * numpad 0 / . move the cursor, the device keys F1-F4 are its soft keys,
 * numpad 7 / 8 step its tabs: NETS, then the tabs other addons add
 * (GVAR(radioPages) - TAC-VOIP's CALLS and MANAGE). It opens on NETS, or where
 * the "radioOpen" call hook says. Only while the walking view is up; the voice
 * addon must be loaded.
 *
 * Arguments:
 * 0: Open - true, false, or nil to toggle <BOOL> (optional)
 *
 * Return Value:
 * Now open <BOOL>
 *
 * Example:
 * [] call tacbft_devices_fnc_radioApp
 *
 * Public: No
 */

params [["_open", nil, [true]]];

if (isNil "_open") then {_open = !GVAR(radioOpen)};
if (_open && {isNull (uiNamespace getVariable [QGVAR(overlayDisplay), displayNull]) || {isNil QEFUNC(voice,netState)}}) exitWith {false};

GVAR(radioOpen) = _open;
GVAR(radioCursor) = 0;
GVAR(radioGroupMode) = false;

// NETS, unless the mod that added calling opens it on another of its tabs
// (the "radioOpen" call hook - TAC-VOIP: CALLS while a call is up or ringing).
if (_open) then {
    private _tab = [] call (EGVAR(tacpad,callHooks) getOrDefault ["radioOpen", {""}]);
    GVAR(radioTab) = [RADIO_TAB_NETS, _tab] select (_tab in RADIO_TABS_ALL);
};

[] call FUNC(overlayTick);
_open
