#include "script_component.hpp"

// THE APP'S SWITCH (the CBA setting tacbft_app_threat_on, TAC-BMS Server: 2 Apps;
// read once the settings are in, so a change waits for a restart): off, the
// app is not registered, so no menu row, key, tile or background work.
[{
    if (!GVAR(on)) exitWith {INFO("app_threat: off (setting tacbft_app_threat_on)")};

    // A MISSILE AT AN AIRCRAFT, told to the players who crew it (FUNC(launched), which
    // takes the same launch once). The engine's own event, sent on from the machine that
    // has the shooter or the aircraft (not checked in game: which weapons raise it).
    ["Air", "IncomingMissile", {
        params ["_target", "_ammo", "_source"];
        if (isNull _source || {!local _source && {!local _target}}) exitWith {};
        private _crew = (crew _target) select {isPlayer _x};
        if (_crew isEqualTo []) exitWith {};
        [EVENT_LAUNCH, [_target, _ammo, getPosASL _source], _crew] call CBA_fnc_targetEvent;
    }] call CBA_fnc_addClassEventHandler;

    // THE THREAT TILE (FUNC(tile)): only while the player crews an aircraft.
    EGVAR(tacpad_apps,tileProviders) set [THREAT_APP, FUNC(tile)];

    if (!hasInterface) exitWith {};
    [EVENT_LAUNCH, {_this call FUNC(launched)}] call CBA_fnc_addEventHandler;

    // THREAT, what can hurt the aircraft (docs/new/DESIGN_FLIGHT_APPS.md).
    [THREAT_APP, FUNC(app)] call EFUNC(tacpad,registerApp);
    // The rings and the launches on the map while it is open.
    [THREAT_APP, FUNC(paneLayer)] call EFUNC(tacpad,registerPaneLayer);
    // Its page on the phone, the side devices and the flying panels.
    EGVAR(devices,pageViews) set [THREAT_APP, {_this call FUNC(pageView)}];
}] call EFUNC(common,runAfterSettingsInit);
