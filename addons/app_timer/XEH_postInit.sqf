#include "script_component.hpp"

// THE APP'S SWITCH (the CBA setting tacbft_app_timer_on, TAC-BFT Server: 2 Apps;
// read once the settings are in, so a change waits for a restart): off, the
// app is not registered, so no menu row, key, tile or background work.
[{
    if (!GVAR(on)) exitWith {INFO("app_timer: off (setting tacbft_app_timer_on)")};

    // THE TIMER TILE on the band (FUNC(tile)), the provider tacbft_tacpad_apps
    // asks. The walking page is that tile drawn large, with a stop / start key
    // (FUNC(pageKeys), DESIGN_OS.md 7.3).
    if (!isNil QEGVAR(tacpad_apps,tileProviders)) then {
        EGVAR(tacpad_apps,tileProviders) set [APP_ID, FUNC(tile)];
    };

    // TIMER, the player's own clock, off the band (DESIGN_OS.md 7.4 step 11: its
    // own addon, O29).
    if (!hasInterface) exitWith {};
    [APP_ID, FUNC(app)] call EFUNC(tacpad,registerApp);

    // The walking page: the tile, and Shift + UP starts or stops the stopwatch
    // (DESIGN_OS.md 7.1 / 7.3: "read-only, with a stop / start").
    if (!isNil QEGVAR(devices,pageKeys)) then {
        EGVAR(devices,pageKeys) set [APP_ID, {_this call FUNC(pageKeys)}];
    };
}] call EFUNC(common,runAfterSettingsInit);
