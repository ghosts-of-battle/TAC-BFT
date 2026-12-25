#include "script_component.hpp"

// Everything once the settings are in: the part's switch is a CBA setting
// (TAC-BFT Server: 1 Parts), the server's value for every player, and is
// not known before (docs/new/SETTINGS_CONFIG.md).
[{
    // THE SWITCH (the setting tacbft_c2_on): off, nothing of C2 starts - the
    // measures stay empty, so every reader draws none.
    if (!GVAR(on)) exitWith {INFO("c2: off (setting tacbft_c2_on)")};

    // THE C2 TILE, for team leads and ATLs (FUNC(tile) is its gate). It was in
    // preInit; it waits for the setting now.
    if (!isNil QEGVAR(tacpad_apps,tileProviders)) then {
        EGVAR(tacpad_apps,tileProviders) set [APP_ID, FUNC(tile)];
    };

    // MOVE TO and HOLD AT, on every machine, after messaging's own cards.
    [] call FUNC(registerTemplates);

    // THE SERVER: the squads against the board once a second, the messages that
    // move the board (TIC, WILCO, CANTCO), and the order's measures once TAC//PAC
    // is up. Every client request is a remoteExecCall to a srv function.
    if (isServer) then {
        [FUNC(srvTick), SERVER_TICK] call CBA_fnc_addPerFrameHandler;
        // The mission's C2 kept in the database when the server has one.
        if ([] call FUNC(srvStateLoad)) then {
            [{[] call FUNC(srvStateSave)}, STATE_EVERY] call CBA_fnc_addPerFrameHandler;
            addMissionEventHandler ["MPEnded", {[true] call FUNC(srvStateSave)}];
            addMissionEventHandler ["Ended", {[true] call FUNC(srvStateSave)}];
        };
        if (!isNil QEFUNC(messaging,onFiled)) then {
            [FUNC(srvFiled)] call EFUNC(messaging,onFiled);
        };
        if (isNil QEFUNC(pac,whenReady)) then {
            INFO("c2: no TAC//PAC - the measures start empty");
        } else {
            [{[] call FUNC(srvOrderLoad)}, ORDER_WAIT] call OPTFUNC(pac,whenReady);
        };
    };

    if (!hasInterface) exitWith {};

    // The small devices' C2 page shows the measures, filtered (FUNC(pageView),
    // DESIGN_OS.md 7.3), not the tile drawn large.
    if (!isNil QEGVAR(devices,pageViews)) then {
        EGVAR(devices,pageViews) set [APP_ID, {_this call FUNC(pageView)}];
    };

    [APP_ID, FUNC(app)] call EFUNC(tacpad,registerApp);

    // THE VIEW KEY (user, 2026-12-24): flips C2 between PLATOON and SQUAD view.
    // Unbound until the player sets it.
    [
        TACBFT_CATEGORY,
        QGVAR(viewKey),
        ["C2 view: platoon / squad", "Flips the C2 app between platoon view and squad view (your squad only)."],
        {[] call FUNC(viewToggle); true},
        {false},
        [VIEW_KEY_NONE, [false, false, false]]
    ] call CBA_fnc_addKeybind;
    // MAP FIRST (docs/new/PLAN_ATAK_STYLE.md step 15): the measure picked in
    // the LIST tab drawn in the accent and ringed, while C2 is open.
    [APP_ID, FUNC(paneLayer)] call EFUNC(tacpad,registerPaneLayer);
    addMissionEventHandler ["Draw3D", {[] call FUNC(draw)}];
    [FUNC(tick), TICK_SECONDS] call CBA_fnc_addPerFrameHandler;

    // The measures on every map, through the BFT draw: one provider per layer.
    [LAYER_MEASURES, {[LAYER_MEASURES] call FUNC(layerRows)}] call EFUNC(bft,registerLayer);
    [LAYER_AIRSPACE, {[LAYER_AIRSPACE] call FUNC(layerRows)}] call EFUNC(bft,registerLayer);
    [LAYER_IMPACT, {[LAYER_IMPACT] call FUNC(layerRows)}] call EFUNC(bft,registerLayer);
    [LAYER_THREAT, {[LAYER_THREAT] call FUNC(layerRows)}] call EFUNC(bft,registerLayer);
    [LAYER_RUNWAYS, {[LAYER_RUNWAYS] call FUNC(layerRows)}] call EFUNC(bft,registerLayer);
    [LAYER_SUSTAIN, {[LAYER_SUSTAIN] call FUNC(layerRows)}] call EFUNC(bft,registerLayer);

    // The action key near a measure sends the prompted report (tacbft_watch).
    if (!isNil QEGVAR(watch,fallbacks)) then {
        EGVAR(watch,fallbacks) set [QUOTE(COMPONENT), FUNC(report)];
    };
}] call EFUNC(common,runAfterSettingsInit);
