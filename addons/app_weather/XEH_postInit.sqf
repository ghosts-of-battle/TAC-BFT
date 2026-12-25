#include "script_component.hpp"

// THE APP'S SWITCH (the CBA setting tacbft_app_weather_on, TAC-BFT Server: 2 Apps;
// read once the settings are in, so a change waits for a restart): off, the
// app is not registered, so no menu row, key, tile or background work.
[{
    if (!GVAR(on)) exitWith {INFO("app_weather: off (setting tacbft_app_weather_on)")};

    // THE WEATHER TILE on the band (FUNC(tile)), the provider tacbft_tacpad_apps
    // asks. The walking page is that tile drawn large (DESIGN_OS.md 7.3).
    if (!isNil QEGVAR(tacpad_apps,tileProviders)) then {
        EGVAR(tacpad_apps,tileProviders) set [APP_ID, FUNC(tile)];
    };

    // WEATHER, full size (DESIGN_OS.md 7.4 step 11: its own addon, O29).
    if (!hasInterface) exitWith {};
    [APP_ID, FUNC(app)] call EFUNC(tacpad,registerApp);
}] call EFUNC(common,runAfterSettingsInit);
