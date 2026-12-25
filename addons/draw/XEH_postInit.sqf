#include "script_component.hpp"

// Everything once the settings are in: the part's switch (tacbft_draw_on) and
// the map layers' names are the server's CBA settings, the rest the player's.
[{
    // THE PART'S SWITCH: off, no drawings are loaded, kept, shown or made.
    if (!GVAR(on)) exitWith {INFO("draw: off (setting tacbft_draw_on)")};

    if (isServer) then {
        [] call FUNC(srvLoad);
        [{[] call FUNC(srvSave)}, SAVE_EVERY] call CBA_fnc_addPerFrameHandler;
        addMissionEventHandler ["MPEnded", {[true] call FUNC(srvSave)}];
        addMissionEventHandler ["Ended", {[true] call FUNC(srvSave)}];
    };

    if (!hasInterface) exitWith {};

    [] call FUNC(mineLoad);
    uiNamespace setVariable [QGVAR(state), createHashMap];

    // Each channel is a layer of the BFT (DESIGN_BFT_UI.md section 14).
    [] call FUNC(channelLayers);

    // The items on the vanilla map too.
    [{!isNull findDisplay 12}, {
        [(findDisplay 12) displayCtrl 51] call FUNC(attach);
    }] call CBA_fnc_waitUntilAndExecute;

    // THE RADIAL MENU (docs/new/PLAN_ATAK_STYLE.md step 2): a drawing under a held
    // press, and what can be done with it. After the BFT's tracks.
    ["draw", FUNC(radialTarget), "target", 20] call EFUNC(tacpad,registerRadial);
    ["draw", FUNC(radialItems), "items", 20] call EFUNC(tacpad,registerRadial);

    // THE MAP'S LAYER DROP-DOWN (FUNC(layerDrop)) on every host that has one,
    // drawn again when the layers ticked on or the layer drawn on change.
    {
        [_x, {
            {
                if (!isNull _x) then {[_x] call FUNC(layerDrop)};
            } forEach (uiNamespace getVariable [QGVAR(layerDropHosts), []]);
        }] call CBA_fnc_addEventHandler;
    } forEach [QEGVAR(bft,layersChanged), QGVAR(barChanged)];
}] call EFUNC(common,runAfterSettingsInit);
