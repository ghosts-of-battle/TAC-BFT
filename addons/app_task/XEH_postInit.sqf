#include "script_component.hpp"

// THE APP'S SWITCH (the CBA setting tacbft_app_task_on, TAC-BMS Server: 2 Apps;
// read once the settings are in, so a change waits for a restart): off, the
// app is not registered, so no menu row, key, tile or background work.
[{
    if (!GVAR(on)) exitWith {INFO("app_task: off (setting tacbft_app_task_on)")};

    // THE TASK TILE (FUNC(tile)): only while the player crews an aircraft.
    EGVAR(tacpad_apps,tileProviders) set [TASK_APP, FUNC(tile)];

    // TASK, the aircraft's tasking to fly by (docs/new/DESIGN_FLIGHT_APPS.md).
    if (!hasInterface) exitWith {};
    [TASK_APP, FUNC(app)] call EFUNC(tacpad,registerApp);
    // Its points on the map while it is open.
    [TASK_APP, FUNC(paneLayer)] call EFUNC(tacpad,registerPaneLayer);
    // Its page on the phone, the side devices and the flying panels.
    EGVAR(devices,pageViews) set [TASK_APP, {_this call FUNC(pageView)}];
}] call EFUNC(common,runAfterSettingsInit);
