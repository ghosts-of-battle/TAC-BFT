#include "script_component.hpp"

if (!hasInterface) exitWith {};

// THE WALKING VIEW: one loop decides whether it should be up and keeps it
// drawn (FUNC(walkTick)).
[{[] call FUNC(walkTick)}, TICK, []] call CBA_fnc_addPerFrameHandler;

// SWITCH DEVICE (user, 2026-12-24: "the option to bring up their ATAK device
// or their battle management device"): a key - no default, bind your own -
// for a player carrying both.
[
    TACBFT_CATEGORY,
    QGVAR(switchKey),
    ["Switch ATAK / battle management", "With an ATAK and a battle management device both carried, brings up the other one. No default key - bind your own."],
    {[] call FUNC(switch); true},
    {false},
    [0, [false, false, false]]
] call CBA_fnc_addKeybind;

// No switch on ACE's self menu: OPEN ATAK and BMS TABLET are there (user,
// 2026-12-24: "I have a battle management switch too, which doesn't do
// anything").

// OPEN ATAK (owner, 2026-12-24: "if a person has an ATAK, they still need the
// option to have the large battle management tablet"): with a BMS tablet
// carried the tablet key opens the tablet, so the ATAK's full screen has its
// own key - no default, bind your own - and an ACE self action.
[
    TACBFT_CATEGORY,
    QGVAR(openKey),
    ["Open ATAK", "Brings the ATAK's full screen up, or puts it down. For a player carrying an ATAK and a battle management tablet. No default key - bind your own."],
    {[] call FUNC(toggle); true},
    {false},
    [0, [false, false, false]]
] call CBA_fnc_addKeybind;
if (!isNil "ace_interact_menu_fnc_createAction") then {
    private _open = [
        QGVAR(open), "Open ATAK", "",
        {[] call FUNC(toggle)},
        {([] call FUNC(carried)) isNotEqualTo "" && {!dialog}}
    ] call ace_interact_menu_fnc_createAction;
    ["CAManBase", 1, ["ACE_SelfActions"], _open, true] call ace_interact_menu_fnc_addActionToClass;
};

// THE DEVICE KEYS on the walking view (FUNC(walkKey)); the full screen's are
// its own dialog's (FUNC(keyDown)).
[{!isNull findDisplay 46}, {
    (findDisplay 46) displayAddEventHandler ["KeyDown", {_this call FUNC(walkKey)}];
}] call CBA_fnc_waitUntilAndExecute;

// ONE WINDOW AT A TIME on the full screen: an app opening closes the ATAK's
// panel, and slides in from the right the first time it shows.
[QEGVAR(tacpad,appOpened), {
    params [["_app", "", [""]]];
    private _display = uiNamespace getVariable [QGVAR(screen), displayNull];
    if (isNull _display) exitWith {};
    if (GVAR(panel) isNotEqualTo "") then {[_display, ""] call FUNC(panel)};
    private _group = uiNamespace getVariable [QEGVAR(tacpad,appGroup), controlNull];
    if (_app isNotEqualTo GVAR(slidApp)) then {
        GVAR(slidApp) = _app;
        [_group] call FUNC(slideIn);
    };
    // The MENU tile that opened it went with the menu, and a redraw takes the
    // pressed button with it: the focus to the app, not left where the engine
    // put it (FUNC(focusIn); user, 2026-12-24: "it just goes to a blank screen").
    [_display, _group] call FUNC(focusIn);
}] call CBA_fnc_addEventHandler;

// An app closing: the full screen's ESC answers for it (FUNC(keyDown)); C2's
// squad view and the colour page alone end with it.
[QEGVAR(tacpad,appClosed), {
    params [["_app", "", [""]]];
    GVAR(appClosedFrame) = diag_frameNo;
    GVAR(slidApp) = "";
    GVAR(appOpen) = "";
    if (_app isEqualTo APP_C2) then {missionNamespace setVariable [QEGVAR(c2,viewForced), ""]};
    if (_app isEqualTo APP_SETTINGS) then {missionNamespace setVariable [QEGVAR(tacpad_apps,settingsAlone), false]};
}] call CBA_fnc_addEventHandler;

// THE RADIAL'S DRAW ITEMS (user, 2026-12-24: "How can it be a control measure
// if I have no tools to draw anything?"): ADD MEASURE HERE, CONTROL and EDIT
// want the draw card (tacbft_draw_fnc_barOpenWith), DROP HERE the DROP MARK
// pane on its point (tacbft_draw_fnc_radialItems) - on the full screen each
// opens its pane, which the item then fills.
{
    _x params ["_event", "_pane"];
    [_event, {
        private _display = uiNamespace getVariable [QGVAR(screen), displayNull];
        if (isNull _display) exitWith {};
        // Open, or drawn again in place when it already is.
        [_display, _thisArgs, GVAR(panel) isNotEqualTo _thisArgs] call FUNC(panel);
    }, _pane] call CBA_fnc_addEventHandlerArgs;
} forEach [[QEGVAR(draw,barWanted), "draw"], [QEGVAR(draw,dropWanted), "marks"]];

// A pick in a reused tool panel (DROP MARK, DRAW, ROUTES, LAYERS, MAP TOOLS) draws
// that panel again in place.
{
    [_x, {
        private _display = uiNamespace getVariable [QGVAR(screen), displayNull];
        if (isNull _display || {!(GVAR(panel) in ((TOOL_PANELS) apply {_x # 0}))}) exitWith {};
        [{[_this, GVAR(panel), false] call FUNC(panel)}, _display] call CBA_fnc_execNextFrame;
    }] call CBA_fnc_addEventHandler;
} forEach [QEGVAR(draw,barChanged), QEGVAR(bft,layersChanged), QEGVAR(tacpad_apps,toolsChanged), LIST_REDRAW_EVENT];

// MARKS done with DROP HERE's point (tacbft_draw_fnc_quickList): the mark is
// on the map where the radial was opened, so the panel goes.
[QEGVAR(draw,quickDropped), {
    private _display = uiNamespace getVariable [QGVAR(screen), displayNull];
    if (isNull _display || GVAR(panel) isNotEqualTo "marks") exitWith {};
    [{[_this, ""] call FUNC(panel)}, _display] call CBA_fnc_execNextFrame;
}] call CBA_fnc_addEventHandler;
