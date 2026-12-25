#include "script_component.hpp"
/*
 * Author: YonV
 * What the tablet key and the ACE Tablet action bring up (user, 2026-12-24):
 * "if you have phone and tablet, when you go full screen, you get the tablet.
 * But if you just have the phone, you only get the phone view" - the walking
 * device, enlarged ("an exploded phone view").
 *
 * In this order: in an aircraft's crew, the aircraft's vehicle tablet (as
 * before); in another vehicle's crew seat with no tablet carried, its vehicle tablet; a carried tablet, the tablet; a walking device up: a
 * handheld or a panel as a clickable full screen in its own frame, two
 * panels in the keys panel's (tacbft_atak_fnc_bmsOpen); without the ATAK
 * addon enlarged or back to its size;
 * nothing carried, a notification.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Something was brought up or put back <BOOL>
 *
 * Example:
 * [] call tacbft_devices_fnc_fullScreen
 *
 * Public: No
 */

// The aircraft's system for its pilot and co-pilot only (FUNC(crewSeat)); a
// passenger or door gunner gets what he carries.
if ([] call FUNC(overlayFlying) && {[] call FUNC(crewSeat)}) exitWith {
    [VEHICLE_DEVICE] call FUNC(toggle);
    true
};
// IN ANY OTHER VEHICLE, ITS SYSTEM unless you carry your own tablet (user,
// 2026-12-24: "When I got in the vehicle and I went to tablet, what it did is
// it made my infantry handheld bigger"). Crew seats only (FUNC(crewSeat)).
if (!GVAR(overlayFull)
    && {!([TABLET_ITEM] call FUNC(carries))}
    && {[] call FUNC(crewSeat)}) exitWith {
    [VEHICLE_DEVICE] call FUNC(toggle);
    true
};
// AN ENLARGED WALKING DEVICE SHRINKS FIRST (user, 2026-12-24: "I can't close
// it"): the same key puts it back, whatever else is carried.
if (GVAR(overlayFull)) exitWith {
    GVAR(overlayFull) = false;
    [] call FUNC(overlayTick);
    true
};
// A FLAT TABLET (tacbft_power_fnc_flat; user, 2026-12-24) says so, and the
// walking device comes up big instead if there is one. A flat walking device
// says so too.
private _tablet = [TABLET_ITEM] call FUNC(carries);
private _tabletFlat = _tablet
    && {isNull (uiNamespace getVariable [QGVAR(display), displayNull])}
    && {POWER_FLAT(TABLET_ITEM,true)};
if (_tablet && !_tabletFlat) exitWith {
    ["large"] call FUNC(toggle);
    true
};
// THE ATAK, when it is the device up and no tablet is carried (tacbft_atak;
// user, 2026-12-24: "if a person has an ATAK, they still need the option to
// have the large battle management tablet" - the tablet comes first).
if (!isNil QEFUNC(atak,active) && {[] call OPTFUNC(atak,active)}) exitWith {
    [] call OPTFUNC(atak,toggle);
    true
};
// A HANDHELD OR PANEL: its big screen (FUNC(handheldFull)).
if (([] call FUNC(overlayItem)) isNotEqualTo "") exitWith {[] call FUNC(handheldFull)};
if (_tabletFlat) exitWith {false};
if (!isNil QEFUNC(notify,notify)) then {
    ["DEVICE", NO_DEVICE_NOTE] call EFUNC(notify,notify);
};
false
