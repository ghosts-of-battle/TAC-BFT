#include "script_component.hpp"

if (!hasInterface) exitWith {};

// THE PART'S SWITCH (the server's CBA setting tacbft_flight_on), read once the settings are in.
[{
    if (!GVAR(on)) exitWith {INFO("flight: off (setting tacbft_flight_on)")};

    // The watch on the aircraft the player crews (FUNC(tick)), and the thread its
    // reports are filed in (FUNC(filed)).
    [{[] call FUNC(tick)}, TICK, []] call CBA_fnc_addPerFrameHandler;
    [{_this call FUNC(filed)}] call EFUNC(messaging,onReceive);
    // FLIGHT, the aircraft's status page on the walking devices and the flight
    // panels (FUNC(pageView)), while the player crews an aircraft.
    EGVAR(devices,pageProviders) set [FLIGHT_STATUS_APP, {[] call FUNC(pageEntry)}];
    EGVAR(devices,pageViews) set [FLIGHT_STATUS_APP, {_this call FUNC(pageView)}];
}] call EFUNC(common,runAfterSettingsInit);
