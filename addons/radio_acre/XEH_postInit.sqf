#include "script_component.hpp"

// Everything here once the settings are in: the part's switch
// (tacbft_radio_acre_on) and the player's own are CBA settings.
[{
    if (!GVAR(on)) exitWith {};

    // The first radio layout as ACRE's preset, on every machine, before the
    // radios carried get their ids (user, 2026-12-20; ACRE: "change the default
    // preset before giving the radio"; FUNC(presets)). The ones carried are set
    // by FUNC(planSet).
    if (!isNil "acre_api_fnc_setPreset") then {
        [] call FUNC(presets);
    };

    // THE ACRE APP is there only when ACRE is loaded (DESIGN_OS.md 7.0b). It is
    // the RADIO app: one voice mod is ever loaded, so the RADIO key, tile and
    // hints open whichever one is.
    if (!hasInterface || {isNil "acre_api_fnc_getCurrentRadioList"}) exitWith {};
    [createHashMapFromArray [
        ["app", RADIO_APP],
        ["title", APP_TITLE],
        ["none", NO_RADIO],
        ["store", QGVAR(setups)],
        ["read", FUNC(read)],
        ["act", FUNC(act)],
        ["snapshot", FUNC(snapshot)],
        ["restore", FUNC(restore)],
        ["reach", FUNC(reach)]
    ]] call EFUNC(tacpad,radioRegister);

    // The player's radio layout (the mission's radio.hpp, tacbft_common_fnc_radioPlan),
    // on each radio once; again when it changes.
    [FUNC(planRadios), FUNC(planSet)] call EFUNC(common,radioPlanRun);
}] call EFUNC(common,runAfterSettingsInit);
