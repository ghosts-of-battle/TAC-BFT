#include "script_component.hpp"
/*
 * Author: YonV
 * Keeps the tablet's rows current: the device bar, the notification line, the
 * net row and the readout whenever what they say has
 * changed, and every ground recoloured when the scheme changes.
 *
 * DRAWN ON CHANGE, NOT ON THE TICK. A row with a button on it that is
 * redrawn every half second is a row whose button loses a press now and then
 * - a control deleted between the press and the release never raises the
 * click. Each row says what it would draw as a key; only a new key redraws it.
 *
 * THE VEHICLE TABLET IS THE VEHICLE'S. Out of the seat, it closes.
 *
 * Arguments:
 * 0: The tablet dialog <DISPLAY>
 * 1: Per-frame handler id, -1 for a direct call <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display, -1] call tacbft_devices_fnc_tabletTick
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_handle", -1, [0]]];

if (isNull _display) exitWith {
    if (_handle isNotEqualTo -1) then {
        [_handle] call CBA_fnc_removePerFrameHandler;
    };
    GVAR(tabletPFH) = -1;
};

if (GVAR(device) isEqualTo VEHICLE_DEVICE && {isNull GVAR(vehicle) || {!((call CBA_fnc_currentUnit) in crew GVAR(vehicle))}}) exitWith {
    [] call FUNC(close);
};

private _bodies = _display getVariable [QGVAR(rowBodies), createHashMap];
private _keys = _display getVariable [QGVAR(rowKeys), createHashMap];

// A NEW SCHEME OR TYPE SIZE REDRAWS EVERYTHING. The theme's whole set is its
// own key; the grounds are recoloured in place and every row forgets what it
// last drew.
private _themeKey = str [[] call EFUNC(tacpad,theme), EGVAR(tacpad,textScale), EGVAR(tacpad,uiScale)];
if (_themeKey isNotEqualTo (_keys getOrDefault ["theme", ""])) then {
    _keys set ["theme", _themeKey];
    {
        _x params ["_fill", "_token"];
        private _colour = +([_token] call EFUNC(tacpad,theme));
        _colour set [3, 1];
        _fill ctrlSetBackgroundColor _colour;
    } forEach (_display getVariable [QGVAR(rowFills), []]);
    {
        _keys deleteAt _x;
    } forEach ["bar", "notify", "nets", "cursor"];
    // Everything over the map carries the scheme's colours too.
    [_display] call FUNC(mfBuild);
};
// THE NIGHT FRAME at dusk and dawn (FUNC(frameTexture)): the frame's art
// swapped in place - the day and night copies are the same shape.
private _frameCtrl = _display displayCtrl IDC_TABLET_FRAME;
private _frameTexture = [configFile >> "CfgTacbftDevices" >> ((_display getVariable [QGVAR(hintArgs), [""]]) # 0)] call FUNC(frameTexture);
if (_frameTexture isNotEqualTo "" && {_frameTexture isNotEqualTo (_keys getOrDefault ["frame", ""])}) then {
    _keys set ["frame", _frameTexture];
    _frameCtrl ctrlSetText _frameTexture;
};

// The F keys' alerts and the pages MORE turns to (FUNC(mfLive)).
[_display] call FUNC(mfLive);

// RF's summary, rebuilt only after RF said a link changed - the same summary
// the walking view reads (FUNC(overlayRf)); the walking view is down while
// this dialog is up, so nothing else is keeping it.
// A change of radio silence (FUNC(radioSilent)) changes its receive-only flags.
private _silent = [] call FUNC(radioSilent);
if (_silent isNotEqualTo GVAR(silentSeen)) then {
    GVAR(silentSeen) = _silent;
    GVAR(overlayRfDirty) = true;
};
if (GVAR(overlayRfDirty)) then {
    GVAR(overlayRfDirty) = false;
    GVAR(overlayRf) = [] call FUNC(overlayRf);
};

[_bodies getOrDefault ["bar", controlNull], _keys] call FUNC(tabletBar);
[_bodies getOrDefault ["notify", controlNull], _keys] call FUNC(tabletNotify);
[_bodies getOrDefault ["nets", controlNull], _keys] call FUNC(tabletNets);
// The live tiles: a refresh writes the new values into the tiles already there
// (tacbft_tacpad_apps_fnc_panelTiles builds again only when the band's shape
// changes); a press opens the tile's app.
private _tilesBody = _bodies getOrDefault ["tiles", controlNull];
if (!isNull _tilesBody && {CBA_missionTime >= (_keys getOrDefault ["tilesAt", 0])}) then {
    _keys set ["tilesAt", CBA_missionTime + TABLET_TILES_PERIOD];
    [_tilesBody, "", true] call EFUNC(tacpad_apps,panelTiles);
};
// The key hints (FUNC(hintPlace)): what each frame key does now. An app opened
// since builds its controls over them, so they are laid again on top.
private _hintApp = uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""];
if (_hintApp isNotEqualTo (_keys getOrDefault ["hintApp", ""])) then {
    _keys set ["hintApp", _hintApp];
    ([_display] + (_display getVariable [QGVAR(hintArgs), []])) call FUNC(hintPlace);
};
[_display, [true] call FUNC(hintWords)] call FUNC(hintDraw);

// The readout over the map's foot (FUNC(tabletCursor)).
[_display] call FUNC(tabletCursor);

// The call's window, when a mod added calling (the "tabletWindow" call hook,
// tacbft_tacpad_callHooks - TAC-VOIP), drawn last so it is on top of any row
// or panel rebuilt this tick; it has no buttons, so drawing it every tick
// loses no press.
[_display] call (EGVAR(tacpad,callHooks) getOrDefault ["tabletWindow", {false}]);
