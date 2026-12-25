#include "script_component.hpp"
/*
 * Author: YonV
 * The tablet dialog has opened. Dresses it in the frame FUNC(open) chose, sizes
 * the map to the screen, hands the dialog to the shell as its host and has the
 * shell build the suite into it.
 *
 * THE TABLET SCREEN IS MAP FIRST (docs/new/PLAN_ATAK_STYLE.md), the one tablet
 * design. The tablets - the only frames this dialog wears (FUNC(open)) - cut
 * the screen into rows (FUNC(tabletRows)): the device bar and the notification
 * line above the map, the net row under it, the hint strip on the key edge.
 * The map - and with it the shell's host - fills the rest; no shell panel is
 * built, and MAP FIRST's own pieces float over the map (FUNC(mfBuild)).
 *
 * Called by the dialog's own onLoad, so by the time it runs every declared
 * control exists and nothing created at runtime does - which is the order the
 * shell needs: its groups are created over the map and the frame, never under.
 *
 * Arguments:
 * 0: The dialog's display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];
if (isNull _display) exitWith {};

uiNamespace setVariable [QGVAR(display), _display];

// The vehicle tablet in an aircraft wears the flight frame (FUNC(frameClass)).
private _frameClass = [GVAR(device), GVAR(vehicle)] call FUNC(frameClass);
([_frameClass, GVAR(tabletFill)] call FUNC(layout)) params ["_framePos", "_screenPos", "_texture", "_corner"];

private _frame = _display displayCtrl IDC_TABLET_FRAME;
_frame ctrlSetText _texture;
_frame ctrlSetPosition _framePos;
_frame ctrlCommit 0;

// The keys printed on the frame become mouse buttons over the art.
[_display, _frameClass, _framePos] call FUNC(keyButtons);
// What each key does, beside it in the screen: laid after the panels below so
// they are on top (FUNC(hintPlace)); FUNC(tabletTick) fills them.
_display setVariable [QGVAR(hintArgs), [_frameClass, _framePos, _screenPos]];

// The rows round the map and the map area the suite is hosted in. MAP FIRST
// (docs/new/PLAN_ATAK_STYLE.md) is the tablet's one design: the map is the
// whole screen; its hint strip sits on the frame's key edge.
private _class = [GVAR(device)] call FUNC(deviceClass);
private _stripEdge = ["right", "bottom"] select ((getArray (configFile >> "CfgTacbftDevices" >> _frameClass >> "keys")) findIf {(_x param [1, ""]) isEqualTo "bottom"} != -1);
private _rows = [_screenPos, _corner, _stripEdge] call FUNC(tabletRows);
_display setVariable [QGVAR(mapFirst), true];
GVAR(keyPageNow) = 0;
_display setVariable [QGVAR(deviceClass), _class];
_display setVariable [QGVAR(rows), _rows];
// NO MODIFIER HELD AT OPENING (user, 2026-12-24: "as soon as I open it ... I
// see platoon, squad ... and not the icons. I hit control once and the icons
// show up"): the Ctrl of ACE's self menu went down before this display and
// came up where its KeyUp never reached FUNC(altTrack).
GVAR(modsHeld) = [false, false, false];
private _host = _rows get "map";

// The screen is the map, opened on the player and close in, the way a device
// in the hand would be. No animation: it is already there when the dialog is.
// ctrlMapSetPosition, not ctrlSetPosition: the control is declared 0 x 0 and a
// map moved with ctrlSetPosition keeps its declared viewport, so a centre put
// on it lands off the middle of the screen (FUNC(overlayPlace)).
private _map = _display displayCtrl IDC_TABLET_MAP;
_map ctrlMapSetPosition _host;
// Where it stands for the number key (tacbft_bft_fnc_drawMemberKey): above
// the cursor line that runs along the map's foot (user, 2026-12-24: "it's cut
// off. It's too low").
_host params ["_hostX", "_hostY", "_hostW", "_hostH"];
_map setVariable [QEGVAR(bft,mapRect), [_hostX, _hostY, _hostW, _hostH - ((_rows getOrDefault ["cursor", [0, 0, 0, 0]]) # 3)]];
_map ctrlMapAnimAdd [0, MAP_SCALE_OPEN, getPos (call CBA_fnc_currentUnit)];
ctrlMapAnimCommit _map;

// YOU AND YOUR TEAM ON THE TABLET'S MAP (user, 2026-11-05: "on the tablet bft
// i do not see my self, i should see myself and my team"). BFT hangs its
// member icons on the vanilla map only (and the phone's); this map got them
// only after a medic SHOW ON MAP. And the engine draws no own-position icon
// on a dialog's map, so BFT is told to draw you here too (drawSelf).
if (!isNil QEFUNC(bft,drawMembers) && {!(_map getVariable [QEGVAR(bft,memberDraw), false])}) then {
    _map setVariable [QEGVAR(bft,memberDraw), true];
    _map setVariable [QEGVAR(bft,drawSelf), true];
    _map ctrlAddEventHandler ["Draw", {_this call EFUNC(bft,drawMembers)}];
    // Tap a track: its icon menu (TAC-BFT docs/DESIGN_BFT_UI.md section 8).
    _map ctrlAddEventHandler ["MouseButtonClick", {_this call EFUNC(bft,mapClick)}];
};

// THE BAR'S ITEMS AND PRESSES (tacbft_draw, DESIGN_BFT_UI.md section 14): the
// drawings on this map, and the presses while the bar is up.
if ((missionNamespace getVariable [QEGVAR(draw,on), false]) && {!isNil QEFUNC(draw,attach)}) then {[_map] call EFUNC(draw,attach)};
// And the map tools: what was measured stays on the map.
if ((missionNamespace getVariable [QEGVAR(maptools,on), false]) && {!isNil QEFUNC(maptools,attach)}) then {[_map] call EFUNC(maptools,attach)};

// The radial menu: a held left press on the map or on what lies there
// (docs/new/PLAN_ATAK_STYLE.md step 2, A3).
// The own mark (step 3): the large own icon with your facing, and FOLLOW
// keeping you in the middle while it is on (FUNC(mfFollow)).
[_map] call EFUNC(tacpad,radialAttach);
[_map, {[false] call FUNC(mfFollowSet)}] call EFUNC(tacpad,mapDragBreak);
_map setVariable [QEGVAR(bft,selfLarge), true];
_display setVariable [QGVAR(mfFollowAt), []];
[FUNC(mfFollow), 0, _display] call CBA_fnc_addPerFrameHandler;
// The details drawer (step 9): a tap on a track or drawing opens it, in
// place of the BFT's tap menu; DETAILS on the radial opens it too; the
// selection is ringed.
_map setVariable [QEGVAR(tacpad,tapDetails), true];
_map ctrlAddEventHandler ["MouseButtonClick", {_this call FUNC(mfTap)}];
_map ctrlAddEventHandler ["Draw", {_this call FUNC(mfSelectDraw)}];
// The open pane app's layer and its ringed pick (step 15).
_map ctrlAddEventHandler ["Draw", {_this call FUNC(mfPaneDraw)}];
uiNamespace setVariable [QEGVAR(tacpad,detailsHandler), {
    params ["_context"];
    [uiNamespace getVariable [QGVAR(display), displayNull], _context] call FUNC(mfDetails);
}];
// Apps open as SIDE or WIDE panes beside the live map (step 13).
uiNamespace setVariable [QEGVAR(tacpad,paneHandler), {
    params ["_kind"];
    [uiNamespace getVariable [QGVAR(display), displayNull], _kind] call FUNC(mfPaneRect)
}];

// THE CURSOR STRIP FOLLOWS THE MOUSE (FUNC(tabletCursor)); the row tick keeps
// it between moves.
_map ctrlAddEventHandler ["MouseMoving", {[ctrlParent (_this select 0)] call FUNC(tabletCursor)}];

// VEHICLE STATUS IS THE VEHICLE TABLET'S. Registered with the shell for as
// long as this dialog wears the vehicle frame, and out of the registry on any
// other frame - so the arrows' ring, the F-keys and the tile band only ever
// find it here. FUNC(onUnload) takes it out again.
if (GVAR(device) isEqualTo VEHICLE_DEVICE) then {
    [VEHICLE_APP, FUNC(appVehicle)] call EFUNC(tacpad,registerApp);
} else {
    EGVAR(tacpad,appHandlers) deleteAt VEHICLE_APP;
};

// The keyboard's LEFT / RIGHT. Added before the shell wires its own ESC
// handler, and returning false for anything that is not ours, so both run.
_display displayAddEventHandler ["KeyDown", {_this call FUNC(keyDown)}];
// Alt + the mouse wheel scrolls the open workspace (FUNC(wheelScroll)), and the
// radio keys' labels follow theirs (FUNC(altTrack)): the keys are followed here, under the dialog, as on the mission display.
_display displayAddEventHandler ["KeyDown", {[_this, true] call FUNC(altTrack); false}];
_display displayAddEventHandler ["KeyUp", {[_this, false] call FUNC(altTrack); false}];
_display displayAddEventHandler ["MouseZChanged", {_this call FUNC(wheelScroll)}];

// THE HANDOVER. The shell draws wherever its host says; from here until
// FUNC(onUnload) that is this dialog and this rectangle, with this layout.
// NO APP IS OPEN ON A DIALOG THAT JUST OPENED. appCurrent lives in uiNamespace
// and outlives a mission; a stale one makes every panel build hidden.
uiNamespace setVariable [QEGVAR(tacpad,appCurrent), ""];
[_host, _display] call EFUNC(tacpad,setHost);

// BUILT ONE FRAME LATER, NOT INSIDE onLoad. The first tablet (user screenshot,
// 2026-10-19) showed the map in its frame and none of the eight panels the log
// said were built on it. A control created while the display's own onLoad is
// still running is the one thing this host does that the vanilla map never
// does, so the suite now goes up on the next frame, when the dialog is live;
// the frame below logs where every panel landed and whether it is shown, so
// the next report carries numbers instead of a screenshot.
[{
    params ["_display", "_screenPos"];
    if (isNull _display) exitWith {};
    [_display] call FUNC(tabletChrome);
    // The map alone: no shell panel (tacbft_tacpad mapOnly) - what floats over
    // the map is MAP FIRST's own.
    EGVAR(tacpad,mapOnly) = true;
    [] call EFUNC(tacpad,open);
    // The floating pieces, over the map (docs/new/PLAN_ATAK_STYLE.md).
    [_display] call FUNC(mfBuild);
    // The key hints over everything just built.
    ([_display] + (_display getVariable [QGVAR(hintArgs), []])) call FUNC(hintPlace);
    // The boot screen over all of it, the first time this device opens in a
    // life (FUNC(boot)).
    (_display getVariable [QGVAR(hintArgs), []]) params [["_bootFrame", ""], "", ["_bootScreen", [0, 0, 0, 0]]];
    [_display, _bootFrame, _bootScreen] call FUNC(boot);
    // VEHICLE STATUS IS NOT OPENED BY ITSELF (user, 2026-12-24: "don't default
    // open the vehicle status screen ... somebody has to click on the vehicle"):
    // the VEHICLE tile or its key opens it.
    // The first boot setup after it, until an answer is saved (FUNC(setup)).
    if (isNil {profileNamespace getVariable PRESET_PROFILE}) then {
        [{CBA_missionTime >= GVAR(bootUntil)}, {[_this] call FUNC(setup)}, _display] call CBA_fnc_waitUntilAndExecute;
    };
    // The map's hint once the boot screen and the setup are gone (FUNC(tipShow)).
    [{
        isNull _this || {
            CBA_missionTime >= GVAR(bootUntil)
            && {isNull (uiNamespace getVariable [QGVAR(setupDisplay), displayNull])}
            && {!isNil {profileNamespace getVariable PRESET_PROFILE}}
        }
    }, {[_this, TIP_MAP] call FUNC(tipShow)}, _display] call CBA_fnc_waitUntilAndExecute;
    INFO_3("tablet open: screen %1, host %2, %3 controls on the dialog",_screenPos,EGVAR(tacpad,host),count allControls _display);
    [{
        params ["_display"];
        if (isNull _display) exitWith {};
        {
            _y params [["_group", controlNull], ["_body", controlNull]];
            INFO_5("panel %1: group %2 shown %3, body shown %4, %5 controls in it",_x,ctrlPosition _group apply {round (_x * 1000) / 1000},ctrlShown _group,ctrlShown _body,count allControls _group);
        } forEach EGVAR(tacpad,open);
        private _map = _display displayCtrl IDC_TABLET_MAP;
        private _frame = _display displayCtrl IDC_TABLET_FRAME;
        INFO_2("map at %1, frame at %2",ctrlPosition _map apply {round (_x * 1000) / 1000},ctrlPosition _frame apply {round (_x * 1000) / 1000});
    }, [_display]] call CBA_fnc_execNextFrame;
}, [_display, _screenPos]] call CBA_fnc_execNextFrame;
