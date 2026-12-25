#include "script_component.hpp"

// THE APP'S SWITCH (the CBA setting tacbft_app_medic_on, TAC-BFT Server: 2 Apps;
// read once the settings are in, so a change waits for a restart): off, the
// app is not registered, so no menu row, key, tile or background work.
[{
    if (!GVAR(on)) exitWith {INFO("app_medic: off (setting tacbft_app_medic_on)")};

    // THE MEDIC TILE on the band (FUNC(tile)), the provider tacbft_tacpad_apps
    // asks.
    if (!isNil QEGVAR(tacpad_apps,tileProviders)) then {
        EGVAR(tacpad_apps,tileProviders) set [APP_ID, FUNC(tile)];
    };

    if (!hasInterface) exitWith {};

    ["ace_treatmentSucceded", LINKFUNC(recordCheck)] call CBA_fnc_addEventHandler;

    [APP_ID, FUNC(app)] call EFUNC(tacpad,registerApp);
    // MAP FIRST (docs/new/PLAN_ATAK_STYLE.md step 15): the casualties by state
    // and the picked patient ringed, while MEDIC is open.
    [APP_ID, FUNC(paneLayer)] call EFUNC(tacpad,registerPaneLayer);
    // And on the radial: MEDIC on a man (step 17).
    [APP_ID, FUNC(radialItems), "items", RADIAL_APP_ORDER] call EFUNC(tacpad,registerRadial);

    // THE HOST MOD'S WATCH HUD, when it has one (tacbft_watch - not part of
    // TAC-BFT): a medical profile for anyone in AiTR goggles.
    if (!isNil QEFUNC(watch,register)) then {
        [WATCH_PROFILE, createHashMapFromArray [
            ["name", "Medical"], ["icon", AITR_ICON], ["slots", WATCH_SLOTS], ["order", WATCH_ORDER],
            ["gate", {[] call FUNC(aitrOn)}],
            ["accepts", {params ["_target"]; _target isKindOf "CAManBase" && {(player distance _target) <= WATCH_REACH}}],
            ["row", FUNC(watchRow)],
            ["trace", FUNC(watchTrace)],
            ["hud", true], ["hudOn", {[] call FUNC(aitrOn)}],
            ["report", FUNC(watchReport)],
            ["share", {params ["_target"]; [WATCH_PROFILE, _target, {params ["_unit"]; [_unit] call FUNC(isMedic)}] call OPTFUNC(watch,slotShare)}],
            ["alert", FUNC(watchAlerts)],
            ["actions", [
                ["Triage T1 immediate", {params ["_t"]; [_t, 1] call ace_medical_treatment_fnc_setTriageStatus}],
                ["Triage T2 delayed", {params ["_t"]; [_t, 2] call ace_medical_treatment_fnc_setTriageStatus}],
                ["Triage T3 minimal", {params ["_t"]; [_t, 3] call ace_medical_treatment_fnc_setTriageStatus}],
                ["Triage T4 expectant", {params ["_t"]; [_t, 4] call ace_medical_treatment_fnc_setTriageStatus}],
                ["Triage clear", {params ["_t"]; [_t, 0] call ace_medical_treatment_fnc_setTriageStatus}]
            ]]
        ]] call OPTFUNC(watch,register);

        if (isClass (configFile >> "CfgPatches" >> "ace_interact_menu")) then {
            private _action = [
                QGVAR(watchShow), "Show vitals (AiTR)", AITR_ICON,
                {[WATCH_PROFILE, _target] call OPTFUNC(watch,toggle)},
                {_target isNotEqualTo _player && {[] call FUNC(aitrOn)}},
                {}, [], [0, 0, 0], WATCH_REACH, [false, false, false, false, false],
                {
                    params ["_target", "", "", "_actionData"];
                    private _slots = missionNamespace getVariable [QEGVAR(watch,slots), createHashMap];
                    private _on = ((_slots getOrDefault [WATCH_PROFILE, []]) findIf {(_x # 0) isEqualTo _target}) >= 0;
                    _actionData set [1, ["Show vitals (AiTR)", "Hide vitals (AiTR)"] select _on];
                }
            ] call ace_interact_menu_fnc_createAction;
            ["CAManBase", 0, ["ACE_MainActions"], _action, true] call ace_interact_menu_fnc_addActionToClass;
        };
    };
}] call EFUNC(common,runAfterSettingsInit);
