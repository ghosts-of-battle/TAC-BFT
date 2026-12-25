#include "script_component.hpp"

// THE TFAR APP is there only when TFAR is loaded (DESIGN_OS.md 7.0b) - the
// TeamSpeak one or Task Force Radio Standalone, which keeps the same script
// side. It is the RADIO app: one voice mod is ever loaded, so the RADIO key,
// tile and hints open whichever one is.
// And only when the part is on (the server's CBA setting tacbft_radio_tfar_on).
// Once the settings are in: the player's own are CBA's.
if (!hasInterface || {isNil "TFAR_fnc_activeSwRadio"}) exitWith {};

[{
    if (!GVAR(on)) exitWith {};

    // The standalone has its own microphone and speaker mute; the function that
    // shows them on its HUD is in no other TFAR.
    GVAR(standalone) = !isNil "TFAR_fnc_updateMuteIndicatorUI";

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
