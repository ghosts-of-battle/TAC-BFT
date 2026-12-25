#include "script_component.hpp"

// THE APP'S SWITCH (the CBA setting tacbft_app_squad_on, TAC-BFT Server: 2 Apps;
// read once the settings are in, so a change waits for a restart): off, the
// app is not registered, so no menu row, key, tile or background work.
[{
    if (!GVAR(on)) exitWith {INFO("app_squad: off (setting tacbft_app_squad_on)")};

    // SQUAD STATUS, full size (DESIGN_OS.md 7.4 step 11: its own addon, O29). The
    // squad rail (tacbft_tacpad_apps' panelSquad) opens it.
    if (!hasInterface) exitWith {};
    [APP_ID, FUNC(app)] call EFUNC(tacpad,registerApp);
    // MY STATUS, your own ACE report and note: the tablet bar's button.
    [STATUS_APP, FUNC(status)] call EFUNC(tacpad,registerApp);
    // MAP FIRST (docs/new/PLAN_ATAK_STYLE.md step 15): the squad on the map while
    // SQUAD is open - each man marked, the squad's spread as a ring round its
    // middle - and the picked man ringed.
    [APP_ID, FUNC(paneLayer)] call EFUNC(tacpad,registerPaneLayer);
    // And on the radial: SQUAD on a man of your squad (step 17).
    [APP_ID, FUNC(radialItems), "items", RADIAL_APP_ORDER] call EFUNC(tacpad,registerRadial);

    // The walking page (DESIGN_OS.md 7.1 / 7.3: "a quick view-only version",
    // filters all / squad / platoon). SQUAD has no tile, so it gives the page
    // itself (FUNC(page)), draws it (FUNC(pageView)) and steps the filter on
    // Shift + UP / DOWN (FUNC(pageKeys)).
    if (!isNil QEGVAR(devices,pageViews)) then {
        EGVAR(devices,pageProviders) set [APP_ID, FUNC(page)];
        EGVAR(devices,pageViews) set [APP_ID, {_this call FUNC(pageView)}];
        EGVAR(devices,pageKeys) set [APP_ID, {_this call FUNC(pageKeys)}];
    };
}] call EFUNC(common,runAfterSettingsInit);
