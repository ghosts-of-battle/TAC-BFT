#include "script_component.hpp"

// THE APP'S SWITCH (the CBA setting tacbft_app_arty_on, TAC-BFT Server: 2 Apps;
// read once the settings are in, so a change waits for a restart): off, the
// app is not registered, so no menu row, key, tile or background work.
[{
    if (!GVAR(on)) exitWith {INFO("app_arty: off (setting tacbft_app_arty_on)")};

    // THE ARTY TILE on the band (FUNC(tile)), the provider tacbft_tacpad_apps
    // asks. It gates itself on the artillery team.
    if (!isNil QEGVAR(tacpad_apps,tileProviders)) then {
        EGVAR(tacpad_apps,tileProviders) set [APP_ID, FUNC(tile)];
    };

    if (!hasInterface) exitWith {};

    // ARTY, the artillery team's calculator (user, 2026-10-25; DESIGN_OS.md 7.4
    // step 11: its own addon, O29), and the counter-battery radar's last fix,
    // which tacbft_reaction sends the team with its TAC//MSG report: kept here
    // for the tile and the calculator's RADAR FIX.
    [APP_ID, FUNC(app)] call EFUNC(tacpad,registerApp);
    // MAP FIRST (docs/new/PLAN_ATAK_STYLE.md step 15): gun, target, gun-target
    // line and impact ring while ARTY is open.
    [APP_ID, FUNC(paneLayer)] call EFUNC(tacpad,registerPaneLayer);
    // And on the radial: FIRE MISSION HERE (step 17).
    [APP_ID, FUNC(radialItems), "items", RADIAL_APP_ORDER] call EFUNC(tacpad,registerRadial);
    [QEGVAR(reaction,cbFix), {
        params [["_pos", [], [[]]], ["_at", 0, [0]], ["_what", "", [""]]];
        if (_pos isEqualTo []) exitWith {};
        GVAR(artyFix) = [_pos, _at, _what];
    }] call CBA_fnc_addEventHandler;

    // No walking page (DESIGN_OS.md 7.1 / 7.3: "no view"): the tile stays on the
    // band, the small devices skip it.
    if (!isNil QEGVAR(devices,pageNone)) then {
        EGVAR(devices,pageNone) pushBackUnique APP_ID;
    };
}] call EFUNC(common,runAfterSettingsInit);
