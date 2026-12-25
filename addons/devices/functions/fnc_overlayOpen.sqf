#include "script_component.hpp"
/*
 * Author: YonV
 * Puts the walking-view layer up, if it is not already, and answers its
 * display. Nothing is placed or drawn here: FUNC(overlayTick) places the
 * controls on its next pass, because it is the one that knows which device
 * and which edge.
 *
 * THE MAP DRAWS THE BFT. tacbft_bft hangs its member icons on the vanilla
 * map's Draw event; the same handler is hung on this map, so everyone round
 * the player is on the device the way he is on the map screen. tacbft_pointman's
 * route is hung the same way (user, 2026-11-01: "no line no direction no distance" - the route
 * was on the tablet's map and the paper one, never here). Guarded, not
 * required: the suite is assembled from whatever a mission has.
 *
 * THE SECOND DEVICE IS ITS OWN LAYER (OVERLAY_SLOTS): slot 1 raises
 * GVAR(overlay2), the same screen under its own idd, with the same layers on
 * its map.
 *
 * Arguments:
 * 0: Slot, 0 or 1 <NUMBER> (optional, default 0)
 *
 * Return Value:
 * The layer's display, displayNull when it could not be raised <DISPLAY>
 *
 * Example:
 * private _display = [0] call tacbft_devices_fnc_overlayOpen
 *
 * Public: No
 */

params [["_slot", 0, [0]]];

private _var = OVERLAY_DISPLAY_VARS select _slot;
private _layer = OVERLAY_LAYERS select _slot;
private _display = uiNamespace getVariable [_var, displayNull];
if (!isNull _display) exitWith {_display};

_layer cutRsc [_layer, "PLAIN", 0, false];
_display = uiNamespace getVariable [_var, displayNull];
if (isNull _display) exitWith {
    WARNING("overlayOpen: the title layer did not come up");
    displayNull
};

// The view's map (OVERLAY_MAP_IDCS): it carries the layers below.
{
    private _map = _display displayCtrl _x;
    // Follow first, so the icons below are drawn on the map as it now stands.
    _map ctrlAddEventHandler ["Draw", {_this call FUNC(overlayFollow)}];
    _map ctrlAddEventHandler ["Draw", {_this call FUNC(overlayDrawRings)}];
    // POINT MAN'S ROUTE, under the members (user, 2026-11-01): the numbered dots
    // and legs, and while navigating the leg from the player to the next waypoint
    // in the accent - its own attach, as on the tablet's map and the paper one.
    if (!isNil QEFUNC(pointman,attach)) then {
        [_map] call OPTFUNC(pointman,attach);
    };
    // The draw bar's items (tacbft_draw): what the view shows of the channels
    // this man reads.
    if ((missionNamespace getVariable [QEGVAR(draw,on), false]) && {!isNil QEFUNC(draw,attach)}) then {
        [_map] call EFUNC(draw,attach);
    };
    if (!isNil QEFUNC(bft,drawMembers)) then {
        // The player is always on his own phone's map (the design: centre icon).
        _map setVariable [QEGVAR(bft,drawSelf), true];
        // A track holding a target number is the design's mark here: a small
        // orange diamond and TGT, not the NATO frame and its number.
        _map setVariable [QEGVAR(bft,targetMark), TGT_MARK];
        // ON THIS MAP ONLY he is the large icon with the dark pointer (the design:
        // "Player: large icon, centre, dark pointer = facing") - BFT's one icon
        // drawn larger, never a second one over it (user, 2026-10-22).
        _map setVariable [QEGVAR(bft,selfLarge), true];
        _map ctrlAddEventHandler ["Draw", {_this call EFUNC(bft,drawMembers)}];
    };
} forEach OVERLAY_MAP_IDCS;

// A fresh layer has never been placed, whatever the last one was placed for,
// and RF's summary is read afresh for it.
GVAR(overlayKeys) set [_slot, ""];
GVAR(overlayRfDirty) = true;

_display
