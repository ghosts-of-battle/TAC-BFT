#include "script_component.hpp"

// THE APP'S SWITCH (the CBA setting tacbft_app_jump_on, TAC-BMS Server: 2 Apps;
// read once the settings are in, so a change waits for a restart): off, the
// app is not registered and nothing is asked.
[{
    if (!GVAR(on)) exitWith {INFO("app_jump: off (setting tacbft_app_jump_on)")};

    if (isServer) then {
        [FUNC(srvTick), JUMP_TICK] call CBA_fnc_addPerFrameHandler;
    };
    if (!hasInterface) exitWith {};
    [APP_ID, FUNC(app)] call EFUNC(tacpad,registerApp);
    [FUNC(watch), JUMP_TICK] call CBA_fnc_addPerFrameHandler;
    // The walking devices and the flight panels: the light, UP RED, DOWN GREEN.
    if (!isNil QEGVAR(devices,pageKeys)) then {
        EGVAR(devices,pageProviders) set [APP_ID, FUNC(page)];
        EGVAR(devices,pageKeys) set [APP_ID, {_this call FUNC(pageKeys)}];
    };
}] call EFUNC(common,runAfterSettingsInit);
