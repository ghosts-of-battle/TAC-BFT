#include "script_component.hpp"
/*
 * Author: YonV
 * The walking devices that should be up, one per slot, the frame each wears
 * and the edge each sits on (OVERLAY_SLOTS; docs/new/DESIGN_DEVICES.md
 * section 1). The item carried decides, on foot and in an aircraft alike
 * (user, 2026-12-24: nothing carried, nothing up; a ground device stays
 * itself in an aircraft; "if I pick the flight device as my object, it should
 * be what I get"):
 *
 *     handheld, RDC         itself, bottom centre
 *     BMS Flight Handheld   the flight phone, bottom centre (DESIGN_OS O34)
 *     BMS Flight Panel      one flight panel on its edge (FUNC(overlayEdge)),
 *                           the keys facing the middle
 *     BMS Flight Panels     one flight panel each lower corner, keys facing
 *     (Left) / (Right)      the middle: F1-F4 and the arrows on the panel on
 *                           the item's side (FUNC(overlayKeysEdge)), arrows
 *                           only on the other (views 7a, 7b). The F-key panel
 *                           is slot 0
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [[frame class, edge], ...], empty when none <ARRAY>
 *
 * Example:
 * private _up = [] call tacbft_devices_fnc_overlayDevices
 *
 * Public: No
 */

// THE ATAK UP (tacbft_atak) draws its own walking view: none here.
if (!isNil QEFUNC(atak,active) && {[] call OPTFUNC(atak,active)}) exitWith {[]};
private _item = [] call FUNC(overlayItem);
private _carried = [] call FUNC(overlayDevice);
// NOTHING CARRIED, NOTHING UP, in an aircraft too (user, 2026-12-24: "I need
// to have it in the first place").
if (_carried isEqualTo "") exitWith {[]};

if (_item isEqualTo DEVICE_ITEM_FLY_PHONE) exitWith {[[FLIGHT_PHONE_FRAME, ""]]};
if (_carried isNotEqualTo PANEL_DEVICE) exitWith {[[_carried, [_carried] call FUNC(overlayEdge)]]};

private _keysEdge = [] call FUNC(overlayKeysEdge);
private _keysPanel = [(createHashMapFromArray FLY_FRAMES_KEYS) get _keysEdge, _keysEdge];
if (_item isEqualTo DEVICE_ITEM_FLY_SIDE) exitWith {[_keysPanel]};
private _other = (EDGES - [_keysEdge]) select 0;
[_keysPanel, [(createHashMapFromArray FLY_FRAMES_ARROWS) get _other, _other]]
