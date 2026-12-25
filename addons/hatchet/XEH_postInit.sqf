#include "script_component.hpp"

// HATCHET H-60 (docs/new/DESIGN_HATCHET_BRIDGE.md). Nothing is added without it.
if (!hasInterface) exitWith {};

// THE PART'S SWITCH (the server's CBA setting tacbft_hatchet_on), read once the settings are in.
[{
    if (!GVAR(on)) exitWith {};
    if !([] call FUNC(detect)) exitWith {};

    // The pilot's answers and messages, from Hatchet's own events.
    [GVAR(prefix) + EVENT_REPLY, {_this call FUNC(answered)}] call CBA_fnc_addEventHandler;
    [GVAR(prefix) + EVENT_MESSAGE, {_this call FUNC(composed)}] call CBA_fnc_addEventHandler;

    // A message that goes to the cockpit does not pop up on the screen.
    EGVAR(messaging,elsewhere) = {_this call FUNC(cross)};
    // The cockpit has its own screens.
    EGVAR(devices,overlayHiders) pushBack {!GVAR(showDevices) && {!isNull ([] call FUNC(aircraft))}};
    // NAV's route to the flight computer, and the camera onto a track.
    EGVAR(draw,navSends) pushBack ["TO COCKPIT", {!isNull ([] call FUNC(aircraft))}, {[] call FUNC(route)}];
    [QUOTE(COMPONENT), FUNC(radialItems), "items", RADIAL_APP_ORDER] call EFUNC(tacpad,registerRadial);
    // The laser spots of the side's H-60s, on everybody's map.
    [LASER_LAYER, {[] call FUNC(lasers)}] call EFUNC(bft,registerLayer);

    [{[] call FUNC(tick)}, TICK, []] call CBA_fnc_addPerFrameHandler;
}] call EFUNC(common,runAfterSettingsInit);
