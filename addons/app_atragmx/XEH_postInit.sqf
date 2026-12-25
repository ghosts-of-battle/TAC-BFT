#include "script_component.hpp"

// THE APP'S SWITCH (the CBA setting tacbft_app_atragmx_on, TAC-BFT Server: 2 Apps;
// read once the settings are in, so a change waits for a restart): off, the
// app is not registered, so no menu row, key, tile or background work.
[{
    if (!GVAR(on)) exitWith {INFO("app_atragmx: off (setting tacbft_app_atragmx_on)")};

    // ATRAGMX is there when ACE's ATragMX and the range card it shares its
    // weapon reader with are (DESIGN_OS.md 7.0, O35).
    if (!hasInterface || {isNil "ace_atragmx_fnc_calculate_solution"} || {isNil QEFUNC(app_rangecard,gunData)} || {isNil "ace_scopes_fnc_getBoreHeight"} || {isNil "ace_advanced_ballistics_fnc_readAmmoDataFromConfig"}) exitWith {};
    [APP_ID, FUNC(app)] call EFUNC(tacpad,registerApp);
}] call EFUNC(common,runAfterSettingsInit);
