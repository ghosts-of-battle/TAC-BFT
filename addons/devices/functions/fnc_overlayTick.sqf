#include "script_component.hpp"
/*
 * Author: YonV
 * The walking view's one loop: decides whether the view should be up, raises
 * or cuts the layer to match, re-lays it out when something about it has
 * changed, and redraws the rows.
 *
 * UP ONLY WHEN ALL OF THIS IS TRUE: there is a player; the display mode is
 * TABLET (in native mode the suite is on the map and there is no device);
 * the toggle key has not hidden it; one of the items is assigned, or he is
 * in an aircraft's crew (the flying view, FUNC(overlayDevices)); no
 * dialog is open and the map is not up; he is alive, not in an arsenal and
 * not spectating (FUNC(overlayHidden)). A title layer draws over every
 * dialog in the game, including the tablet, and over the map - so rather
 * than fight the z-order it simply is not there while a screen is.
 *
 * Runs off a per-frame handler every OVERLAY_TICK seconds, and directly from
 * the key, the edge and the frame buttons so they land at once.
 *
 * ONE DRAW PER FRAME (code review R8). The first ask in a frame draws at once;
 * every further ask in that frame - a ring, a call's state and the nets
 * changing together, a key on top of the tick - is answered by one more
 * tick next frame (EFUNC(tacpad,nextFrameOnce)), which reads the state as it
 * is by then. Raising or cutting the layer, and a new placement, are never
 * held back.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * The view is up <BOOL>
 *
 * Example:
 * [] call tacbft_devices_fnc_overlayTick
 *
 * Public: No
 */

if (!hasInterface) exitWith {false};

// The display mode is read with a default rather than through HOST_DEVICE:
// the setting is declared at the shell's preInit, but a default costs nothing
// and spares a lazy guard.
// ONE OR TWO DEVICES (FUNC(overlayDevices)): the one carried, or the two
// flight panels - each slot its own layer.
private _up = [];
private _mode = missionNamespace getVariable [QEGVAR(tacpad,displayMode), "native"];
if (!isNull player && GVAR(overlayShown) && _mode isNotEqualTo "native") then {
    _up = [] call FUNC(overlayDevices);
    // A FLAT DEVICE stays down (tacbft_power_fnc_flat; user, 2026-12-24). In
    // an aircraft's crew the aircraft powers it.
    if (_up isNotEqualTo [] && {!([] call FUNC(overlayFlying))} && {POWER_FLAT([] call FUNC(overlayItem),false)}) then {_up = []};
};

private _wanted = _up isNotEqualTo [] && {!dialog} && {!visibleMap} && {!([] call FUNC(overlayHidden))};
if (!_wanted) then {_up = []};
GVAR(overlayUp) = _up;
// The screen notifications pop up on (tacbft_notify_fnc_layout, user 2026-12-24):
// the first device's, set at its placement below; none while the view is down.
// The ATAK up keeps the place it published (tacbft_atak).
if (_up isEqualTo [] && {!(missionNamespace getVariable [QEGVAR(atak,up), false])}) then {GVAR(notifyRect) = []};
// A slot no longer wanted goes.
for "_i" from (count _up) to (OVERLAY_SLOTS - 1) do {
    [_i] call FUNC(overlayClose);
};
if (_up isEqualTo []) exitWith {false};

// TWO FLIGHT PANELS: the F-key panel always shows an app (user, 2026-12-24:
// "the one with the F keys is an app"; FUNC(pairApp)), the other the map.
private _pair = [] call FUNC(overlayPair);
if (_pair isNotEqualTo [] && {(GVAR(pages) param [_pair # 0, PAGE_MAP]) isEqualTo PAGE_MAP}) then {
    if (GVAR(pageTiles) isEqualTo []) then {GVAR(pageTiles) = [] call FUNC(pageTiles)};
    GVAR(pages) set [_pair # 0, [] call FUNC(pairApp)];
};

private _displays = [];
{
    _displays pushBack ([_forEachIndex] call FUNC(overlayOpen));
} forEach _up;
if ((_displays findIf {isNull _x}) >= 0) exitWith {false};

// Re-laid out only when what it is laid out FOR has changed. The phone has no
// edge; one flight panel has the one the player last chose, two take both.
private _placed = false;
{
    _x params ["_device", "_edge"];
    // The radio rows' count too: the net band is a row high per radio (FUNC(overlayRows)).
    // And the slot's part in a pair of flight panels (FUNC(overlayRole)): the
    // radio rows split between them, and the map panel has no status row.
    GVAR(overlayRole) = [_forEachIndex] call FUNC(overlayRole);
    GVAR(overlayLeft) = _edge isEqualTo (EDGES # 0);
    private _key = GVAR(overlayRole) + str GVAR(overlayLeft) + "/" +format ["%1/%2/%3/%4/%5/%6/%7/%8/%9/%10", _device, _edge, GVAR(sideFill), GVAR(phoneFill), [] call EFUNC(tacpad,theme), GVAR(overlayOpacity), GVAR(phonePosition), EGVAR(tacpad,textScale), EGVAR(tacpad,uiScale), count ([] call FUNC(netChannels))] + (["", "/full"] select GVAR(overlayFull)) + "/" + str GVAR(squadNamesSize);
    if (_key isNotEqualTo (GVAR(overlayKeys) select _forEachIndex)) then {
        GVAR(overlayKeys) set [_forEachIndex, _key];
        [_displays select _forEachIndex, _device, _edge] call FUNC(overlayPlace);
        if (_forEachIndex isEqualTo 0) then {
            // UNDER THE STATUS BAR (user, 2026-12-24: "a little bit lower in
            // the device so that they clear the menu bar"): from the map's top.
            private _screen = ([_device, _edge] call FUNC(overlayLayout)) select 1;
            _screen params ["_nx", "_ny", "_nw", "_nh"];
            private _mapY = (([_screen] call FUNC(overlayRows)) getOrDefault ["map", _screen]) param [1, _ny];
            GVAR(notifyRect) = [_nx, _mapY, _nw, _ny + _nh - _mapY];
        };
        _placed = true;
    };
} forEach _up;

// THE NIGHT FRAME at dusk and dawn (FUNC(frameTexture)): the frame's art
// swapped in place, nothing re-laid - the day and night copies are the same
// shape.
{
    private _frame = (_displays select _forEachIndex) displayCtrl IDC_OVERLAY_FRAME;
    private _texture = [configFile >> "CfgTacbftDevices" >> (_x # 0)] call FUNC(frameTexture);
    if (_texture isNotEqualTo (_frame getVariable [QGVAR(frameTexture), ""])) then {
        _frame setVariable [QGVAR(frameTexture), _texture];
        _frame ctrlSetText _texture;
    };
} forEach _up;

// RF's summary is rebuilt only after RF said a link changed
// (tacbft_rf_linkChanged sets the flag, see XEH_postInit).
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

// The apps' tiles a device's page shows (FUNC(overlayPage)), re-read on a
// timer while one shows an app, not per frame.
if (CBA_missionTime >= GVAR(pageTilesNext)
    && {((GVAR(pages) select [0, count _up]) findIf {_x isNotEqualTo PAGE_MAP}) >= 0}) then {
    GVAR(pageTilesNext) = CBA_missionTime + PAGE_TILES_PERIOD;
    GVAR(pageTiles) = [] call FUNC(pageTiles);
};

// A new placement is drawn into at once, so the rows never stand a frame in
// the old layout.
if (!_placed && {(missionNamespace getVariable [QGVAR(overlayDrawFrame), -1]) isEqualTo diag_frameNo}) exitWith {
    [QGVAR(overlayTick), {[] call FUNC(overlayTick)}] call EFUNC(tacpad,nextFrameOnce);
    true
};
missionNamespace setVariable [QGVAR(overlayDrawFrame), diag_frameNo];

// Each slot drawn with its own device's rows (FUNC(overlayRows) reads the
// class).
{
    GVAR(overlayClass) = [_x # 0] call FUNC(deviceClass);
    GVAR(overlayRole) = [_forEachIndex] call FUNC(overlayRole);
    GVAR(overlayLeft) = (_x param [1, ""]) isEqualTo (EDGES # 0);
    [_displays select _forEachIndex, _forEachIndex] call FUNC(overlayDraw);
} forEach _up;
GVAR(overlayRole) = "";

true
