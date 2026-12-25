#include "script_component.hpp"

// THE APP'S SWITCH (the CBA setting tacbft_app_rangecard_on, TAC-BFT Server: 2 Apps;
// read once the settings are in, so a change waits for a restart): off, the
// app is not registered, so no menu row, key, tile or background work.
[{
    if (!GVAR(on)) exitWith {INFO("app_rangecard: off (setting tacbft_app_rangecard_on)")};

    // RANGE CARD is there when ACE's range card and scopes are (DESIGN_OS.md 7.0,
    // O35): our own workspace on ACE's solver.
    if (!hasInterface || {isNil "ace_rangecard_fnc_calculateRangeCard"} || {isNil "ace_scopes_fnc_getBoreHeight"} || {isNil "ace_advanced_ballistics_fnc_readAmmoDataFromConfig"}) exitWith {};
    [APP_ID, FUNC(app)] call EFUNC(tacpad,registerApp);
    // Not on the radial menu (user, 2026-12-24: "On the wheel, the range card
    // is not needed"; "Why do I need a range card on a radio[radial] menu?").
}] call EFUNC(common,runAfterSettingsInit);
