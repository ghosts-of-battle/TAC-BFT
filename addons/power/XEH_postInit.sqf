#include "script_component.hpp"

if (!hasInterface) exitWith {};

// THE DRAIN. One loop on the player's machine: every device whose screen is
// up loses its share of Battery time (FUNC(tick)).
GVAR(tickLast) = CBA_missionTime;
[{[] call FUNC(tick)}, DRAIN_TICK, []] call CBA_fnc_addPerFrameHandler;

// THE KEY, with or without ACE. No default - each player binds his own in
// Configure Addons. Again while a charge runs (without ACE) stops it.
[
    TACBFT_CATEGORY,
    QGVAR(chargeKey),
    [ACTION_TEXT, "Charges every device you carry from a charging pack. One charge a use. Again to stop. No default key - bind your own."],
    {
        [] call FUNC(charge);
        true
    },
    {false},
    [KEY_NONE, [false, false, false]]
] call CBA_fnc_addKeybind;

// ACE self-interaction > Connect charging pack, at the top level beside
// Tablet. Shown only while it can charge (FUNC(chargeBlock)). ACE is not
// required: the key above is the way without it.
if (!isNil "ace_interact_menu_fnc_createAction") then {
    private _action = [
        QGVAR(charge), ACTION_TEXT, PACK_ICON,
        {[] call FUNC(charge)},
        {([] call FUNC(chargeBlock)) isEqualTo ""}
    ] call ace_interact_menu_fnc_createAction;
    // With inheritance: every player is a faction class, not a bare CAManBase.
    ["CAManBase", 1, ["ACE_SelfActions"], _action, true] call ace_interact_menu_fnc_addActionToClass;
};
