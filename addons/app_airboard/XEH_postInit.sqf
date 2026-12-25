#include "script_component.hpp"

// THE APP'S SWITCH (the CBA setting tacbft_app_airboard_on, TAC-BMS Server: 2 Apps;
// read once the settings are in, so a change waits for a restart): off, the
// app is not registered, so no menu row, key, tile or background work.
[{
    if (!GVAR(on)) exitWith {INFO("app_airboard: off (setting tacbft_app_airboard_on)")};

    // AIR BOARD, every aircraft of the side (docs/new/DESIGN_FLIGHT_APPS.md).
    if (!hasInterface) exitWith {};
    [BOARD_APP, FUNC(app)] call EFUNC(tacpad,registerApp);
    // The picked aircraft and its task on the strip of map beside the board.
    [BOARD_APP, FUNC(paneLayer)] call EFUNC(tacpad,registerPaneLayer);
}] call EFUNC(common,runAfterSettingsInit);
