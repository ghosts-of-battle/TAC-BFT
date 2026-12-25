#include "script_component.hpp"

// THE APP'S SWITCH (the CBA setting tacbft_app_adminpanel_on, TAC-BMS Server: 2 Apps;
// read once the settings are in, so a change waits for a restart): off, the
// app is not registered, so no menu row, key, tile or background work.
[{
    if (!GVAR(on)) exitWith {INFO("app_adminpanel: off (setting tacbft_app_adminpanel_on)")};

    // THE SERVER: its readings for the admins, every few seconds.
    if (isServer) then {
        [FUNC(srvStats), STATS_PERIOD, []] call CBA_fnc_addPerFrameHandler;
    };

    if (!hasInterface) exitWith {};

    [APP_ID, FUNC(app)] call EFUNC(tacpad,registerApp);

    // THE SKILLS AN ADMIN GAVE HIM THIS MISSION (FUNC(skillsSet)) go to each new
    // body after a respawn.
    ["unit", {
        params ["_unit"];
        if (isNil QGVAR(mySkills) || {!alive _unit}) exitWith {};
        [_unit, GVAR(mySkills)] call FUNC(skillsSet);
    }] call CBA_fnc_addPlayerEventHandler;

    // The camera goes with the panel.
    [QEGVAR(tacpad,appClosed), {
        params [["_app", "", [""]]];
        if (_app isEqualTo APP_ID) then {[] call FUNC(cameraStop)};
    }] call CBA_fnc_addEventHandler;

    // THE KEYS (the old console's): Pause opens the panel for an admin; Shift +
    // Pause opens the message box for anyone.
    [
        TACBFT_CATEGORY,
        QGVAR(openKey),
        ["Admin panel", "Admins: opens the admin panel in the BFT."],
        {[] call FUNC(openPanel)},
        {false},
        [KEY_PAUSE, [false, false, false]]
    ] call CBA_fnc_addKeybind;
    [
        TACBFT_CATEGORY,
        QGVAR(messageKey),
        ["Message the admins", "Opens a message box to the server's admins."],
        {[] call FUNC(msgOpen)},
        {false},
        [KEY_PAUSE, [true, false, false]]
    ] call CBA_fnc_addKeybind;

    // THE SHOT LOG, when the server has it on: what this player fires, counted
    // and sent in one line every few seconds.
    ["CAManBase", "Fired", {_this call FUNC(shotFired)}] call CBA_fnc_addClassEventHandler;
    [FUNC(shotsSend), SHOTS_PERIOD, []] call CBA_fnc_addPerFrameHandler;
}] call EFUNC(common,runAfterSettingsInit);
