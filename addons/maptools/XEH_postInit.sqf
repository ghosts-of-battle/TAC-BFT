#include "script_component.hpp"

if (!hasInterface) exitWith {};

// THE PART'S SWITCH (the server's CBA setting tacbft_maptools_on), read once the settings are in.
[{
    if (!GVAR(on)) exitWith {INFO("maptools: off (setting tacbft_maptools_on)")};

    // A press on the map that closes an open app belongs to the app - see
    // FUNC(hasInput). Stamped here whichever of the two handlers runs first.
    [QEGVAR(tacpad,appClosed), {
        GVAR(closedFrame) = diag_frameNo;
    }] call CBA_fnc_addEventHandler;

    // THE VANILLA MAP CARRIES THE DRAWINGS too, so what was measured on the tablet
    // is still there on the paper map. Closing the map stops the tool; the drawings
    // stay.
    addMissionEventHandler ["Map", {
        params ["_opened"];
        if (_opened) then {
            [(findDisplay IDD_MAP) displayCtrl IDC_HOST_MAP] call FUNC(attach);
        } else {
            [] call FUNC(stop);
        };
    }];
}] call EFUNC(common,runAfterSettingsInit);
