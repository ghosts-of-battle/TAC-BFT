#include "script_component.hpp"
/*
 * Author: YonV
 * The ATAK's walking view, the size of the phone's (user, 2026-12-24: "a version
 * that's the same size as the phone displays that we have"), bigger or smaller
 * on SETTINGS: decides whether it is up, raises or cuts the title layer, lays it
 * out again when its frame, size, place or look changed, and draws the live
 * parts.
 *
 * UP WHEN: the ATAK is the device up (FUNC(active)); the devices' Toggle
 * Device key has not hidden the walking view (tacbft_devices_overlayShown);
 * no dialog is open and the map is not up; nothing hides the devices' view
 * (tacbft_devices_fnc_overlayHidden: dead, an arsenal, a spectator, a sight).
 *
 * NOTIFICATIONS POP UP ON IT (user, 2026-12-24): its screen, less the buttons
 * and the tool row, is published as tacbft_devices_notifyRect, where the
 * notify addon stacks them; GVAR(up) tells the devices' tick to leave it be.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * The walking view is up <BOOL>
 *
 * Example:
 * [] call tacbft_atak_fnc_walkTick
 *
 * Public: No
 */

if (!hasInterface) exitWith {false};

private _screen = uiNamespace getVariable [QGVAR(screen), displayNull];
private _frame = [] call FUNC(carried);
private _wanted = _frame isNotEqualTo ""
    && {[] call FUNC(active)}
    && {!([_frame] call FUNC(flat))}
    && {missionNamespace getVariable [QEGVAR(devices,overlayShown), true]}
    && {!dialog}
    && {!visibleMap}
    && {!([] call EFUNC(devices,overlayHidden))};
if (!_wanted) exitWith {
    [] call FUNC(walkClose);
    GVAR(up) = !isNull _screen;
    false
};

private _display = uiNamespace getVariable [QGVAR(walkDisplay), displayNull];
if (isNull _display) then {
    WALK_LAYER cutRsc [WALK_LAYER, "PLAIN", 0, false];
    _display = uiNamespace getVariable [QGVAR(walkDisplay), displayNull];
    if (isNull _display) exitWith {};
    _display setVariable [QGVAR(walking), true];
    [_display displayCtrl IDC_WALK_MAP, false] call FUNC(mapPrepare);
    GVAR(walkKey) = "";
};
// The case on top (screen.hpp GVAR(walkTop)); the squad's names go there too
// (tacbft_bft_fnc_drawMemberKey reads memberKeyDisplay).
private _top = uiNamespace getVariable [QGVAR(walkTopDisplay), displayNull];
if (isNull _top && {!isNull _display}) then {
    WALK_TOP_LAYER cutRsc [QGVAR(walkTop), "PLAIN", 0, false];
    _top = uiNamespace getVariable [QGVAR(walkTopDisplay), displayNull];
    GVAR(walkKey) = "";
};
if (isNull _display) exitWith {
    WARNING("walkTick: the title layer did not come up");
    false
};
GVAR(up) = true;

// Laid out again only when what it is laid out for changed.
private _key = str [_frame, SIZE_NOW, POSITION_NOW, [] call FUNC(chromeKey)];
if (_key isNotEqualTo GVAR(walkKey)) then {
    GVAR(walkKey) = _key;
    ([_frame, false] call FUNC(layout)) params ["_framePos", "_screenPos", "", "_holePos"];
    private _frameCtrl = _display displayCtrl IDC_WALK_FRAME;
    _frameCtrl ctrlSetPosition _framePos;
    _frameCtrl ctrlCommit 0;
    _frameCtrl setVariable [QGVAR(texture), ""];
    private _map = _display displayCtrl IDC_WALK_MAP;
    if (isNull _top) then {
        // No layer on top: the opening, not past it (FUNC(onLoad)).
        _map ctrlMapSetPosition _holePos;
    } else {
        // The case on top hides the map's corners: the map runs a little past
        // the opening, so nothing shows between the two.
        private _topFrame = _top displayCtrl IDC_WALK_TOP_FRAME;
        _topFrame ctrlSetPosition _framePos;
        _topFrame ctrlCommit 0;
        _topFrame setVariable [QGVAR(texture), ""];
        _holePos params ["_hx", "_hy", "_hw", "_hh"];
        private _bleedX = WALK_MAP_BLEED_PX * pixelW;
        private _bleedY = WALK_MAP_BLEED_PX * pixelH;
        _map ctrlMapSetPosition [_hx - _bleedX, _hy - _bleedY, _hw + 2 * _bleedX, _hh + 2 * _bleedY];
        _map setVariable [QEGVAR(bft,memberKeyDisplay), _top];
    };
    // Where it stands, for the number key (tacbft_bft_fnc_drawMemberKey), at
    // the player's Squad names size as on the handheld (user, 2026-12-24,
    // the held ATAK: "the names taking up way too much of the screen"); the
    // key keeps itself to a share of the map, "+N" for the rest.
    _map setVariable [QEGVAR(bft,mapRect), _holePos];
    // THE ONE TEXT SIZE, as the top bar, the readout and the radio chip (user,
    // 2026-12-24, S20: "All same font and font size").
    _map setVariable [QEGVAR(bft,memberKeySize), ATAK_LIST_U * ATAK_TEXT_K * (([_screenPos] call FUNC(unit)) # 1)];
    // THE CHROME ON THE LAYER OVER THE MAP (user, 2026-12-24, the held S20 /
    // S23: "no compass ... There should also be some kind of menu bar up top
    // with time and header"): drawn on the map's own layer, the map covered
    // it, as it did the names.
    GVAR(walkNotify) = [[_top, _display] select (isNull _top), _screenPos, false, _frame, _holePos] call FUNC(chrome);
};
missionNamespace setVariable [QEGVAR(devices,notifyRect), GVAR(walkNotify)];

// The night frame at dusk and dawn, swapped in place.
private _frameCtrl = _display displayCtrl IDC_WALK_FRAME;
private _texture = [configFile >> "CfgTacbftDevices" >> _frame] call EFUNC(devices,frameTexture);
{
    if (!isNull _x && {_texture isNotEqualTo (_x getVariable [QGVAR(texture), ""])}) then {
        _x setVariable [QGVAR(texture), _texture];
        _x ctrlSetText _texture;
    };
} forEach [_frameCtrl, _top displayCtrl IDC_WALK_TOP_FRAME];

[[_top, _display] select (isNull _top)] call FUNC(chromeTick);
(_display displayCtrl IDC_WALK_MAP) setVariable [QEGVAR(bft,kindFills), MARK_FILLS_NOW];
true
