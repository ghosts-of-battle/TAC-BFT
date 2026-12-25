#include "script_component.hpp"

// THE APP'S SWITCH (the CBA setting tacbft_app_airspace_on, TAC-BFT Server: 2 Apps;
// read once the settings are in, so a change waits for a restart): off, the
// app is not registered, so no menu row, key, tile or background work.
[{
    if (!GVAR(on)) exitWith {INFO("app_airspace: off (setting tacbft_app_airspace_on)")};

    // THE AIRSPACE TILE (FUNC(tile)): only while the player crews an aircraft.
    EGVAR(tacpad_apps,tileProviders) set [AIRSPACE_APP, FUNC(tile)];

    // AIRSPACE, the measures against your height (docs/new/DESIGN_FLIGHT_APPS.md).
    if (!hasInterface) exitWith {};
    [AIRSPACE_APP, FUNC(app)] call EFUNC(tacpad,registerApp);
    // The picked measure on the map while it is open.
    [AIRSPACE_APP, FUNC(paneLayer)] call EFUNC(tacpad,registerPaneLayer);
    // Its page on the phone, the side devices and the flying panels.
    EGVAR(devices,pageViews) set [AIRSPACE_APP, {_this call FUNC(pageView)}];
}] call EFUNC(common,runAfterSettingsInit);
