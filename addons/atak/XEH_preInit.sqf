#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

// The ATAK's own settings, the player's (CBA; shown on the ATAK's SETTINGS).
#include "initSettings.inc.sqf"

// An ATAK view is up - walking or full - so the devices addon keeps the
// notifications' place it published (tacbft_devices_fnc_overlayTick).
GVAR(up) = false;
// What the walking view was last laid out for, and where its notifications go.
GVAR(walkKey) = "";
GVAR(walkNotify) = [];
// The full screen's tick, the frame it shows, its open panel ("" none).
GVAR(screenPFH) = -1;
GVAR(screenFrame) = "";
// The full screen is the battle management handheld's, wearing its frame (FUNC(bmsOpen)).
GVAR(bms) = false;
// It wears a flight panel's frame: the flight panels' app keys (BMS_KEY_VARS).
GVAR(bmsPortrait) = false;
GVAR(panel) = "";
// The frame a shell app closed on: the full screen's ESC answers for it
// (FUNC(keyDown)).
GVAR(appClosedFrame) = -1;
// The app last slid in, so a redraw of the same app does not slide again.
GVAR(slidApp) = "";
// The ATAK button whose mod app is open ("" none), so a second press closes it (FUNC(press)).
GVAR(appOpen) = "";

ADDON = true;
