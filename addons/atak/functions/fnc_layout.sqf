#include "script_component.hpp"
/*
 * Author: YonV
 * Where an ATAK and its screen land on this monitor - the devices' own rules
 * (tacbft_devices_fnc_overlayLayout): the body, not the square canvas round it,
 * is fitted; the canvas side is found in pixels so the texture is drawn at its
 * shape.
 *
 * WALKING: the body's height is the player's WALKING SIZE (the phone's size
 * until he changes it), along the bottom at his POSITION. FULL SCREEN: the
 * body FULL_FILL of the safe zone's height, centred (user, 2026-12-24: "a full
 * screen view ... they can bring it up to a larger screen size").
 *
 * The screen covers the case's opening (tools/gen_devices.py COVER: no gap
 * between case and screen), so its edges lie under the case; the opening
 * itself (the frame's hole[]) is where anything drawn over the map goes.
 *
 * Arguments:
 * 0: Frame class in CfgTacbftDevices <STRING>
 * 1: Full screen <BOOL> (optional, default false)
 *
 * Return Value:
 * 0: Frame position [x, y, w, h] <ARRAY>
 * 1: Screen position [x, y, w, h] <ARRAY>
 * 2: Frame texture, "" when the frame is unknown <STRING>
 * 3: The opening's position [x, y, w, h] <ARRAY>
 *
 * Example:
 * (["atakS20"] call tacbft_atak_fnc_layout) params ["_framePos", "_screenPos", "_texture", "_holePos"]
 *
 * Public: No
 */

params [["_frame", "", [""]], ["_full", false, [false]]];

private _cfg = configFile >> "CfgTacbftDevices" >> _frame;
if (!isClass _cfg) exitWith {[[0, 0, 0, 0], [0, 0, 0, 0], "", [0, 0, 0, 0]]};

(getArray (_cfg >> "body")) params ["_bx", "_by", "_bw", "_bh"];
(getArray (_cfg >> "screen")) params ["_sx", "_sy", "_sw", "_sh"];
private _hole = getArray (_cfg >> "hole");
if (count _hole != 4) then {_hole = [_sx, _sy, _sw, _sh]};
_hole params ["_hx", "_hy", "_hw", "_hh"];
private _aspect = [_cfg] call EFUNC(devices,frameAspect);

private _fill = [SIZE_NOW, FULL_FILL] select _full;
private _availW = safeZoneW / pixelW;
private _availH = (safeZoneH / pixelH) * _fill;
// THE PHONES' SCREENS ONE SIZE (user, 2026-12-24: "the same font size on both
// devices. They also should have the same screen resolutions"): a phone is
// sized by its screen, as tall as the S20's (ATAK_SCREEN_SHARE of the room),
// not by its case; the S23's taller case drew its screen smaller.
private _byScreen = _frame in (ATAK_ITEMS apply {_x # 1});
private _side = ([_availH / _bh, _availH * ATAK_SCREEN_SHARE / _sh] select _byScreen) min (_availW / (_bw * _aspect));
private _cw = _side * pixelW * _aspect;
private _ch = _side * pixelH;

private _x0 = 0;
private _y0 = 0;
if (_full) then {
    _x0 = safeZoneX + safeZoneW / 2 - (_bx + _bw / 2) * _cw;
    _y0 = safeZoneY + safeZoneH / 2 - (_by + _bh / 2) * _ch;
} else {
    private _margin = WALK_MARGIN * safeZoneW;
    _x0 = switch (POSITION_NOW) do {
        case "left": {safeZoneX + _margin - _bx * _cw};
        case "right": {safeZoneX + safeZoneW - _margin - (_bx + _bw) * _cw};
        default {safeZoneX + safeZoneW / 2 - (_bx + _bw / 2) * _cw};
    };
    _y0 = safeZoneY + safeZoneH - WALK_BOTTOM_PX * pixelH - (_by + _bh) * _ch;
};

[
    [_x0, _y0, _cw, _ch],
    [_x0 + _sx * _cw, _y0 + _sy * _ch, _sw * _cw, _sh * _ch],
    [_cfg] call EFUNC(devices,frameTexture),
    [_x0 + _hx * _cw, _y0 + _hy * _ch, _hw * _cw, _hh * _ch]
]
