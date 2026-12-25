#include "script_component.hpp"
/*
 * Author: YonV
 * Where one device and its screen land on this monitor.
 *
 * THE DEVICE FILLS THE SCREEN, NOT THE TEXTURE. A frame texture is a canvas
 * with transparent padding round the device - the large tablet is 54% of its
 * canvas tall - so fitting the canvas to the monitor would draw the device
 * at half the height it could have. The body rectangle from CfgTacbftDevices
 * is what is fitted, on whichever axis runs out first, and the canvas lands
 * wherever that puts it, padding off the edges of the monitor.
 *
 * AT THE TEXTURE'S SHAPE ON SCREEN. A texture is drawn at its own shape -
 * square, or 2:1 for the 4096 x 2048 ones (CfgTacbftDevices aspect) - or the
 * device shears, and a UI unit is not the same length across as down. The
 * canvas height is found in pixels and converted with pixelW and pixelH, the
 * one way to get the same number of pixels each way.
 *
 * Arguments:
 * 0: Frame class in CfgTacbftDevices (FUNC(frameClass)) <STRING>
 * 1: Fraction of the monitor the device body may fill <NUMBER> (optional, default 1)
 *
 * Return Value:
 * 0: Frame position [x, y, w, h] <ARRAY>
 * 1: Screen position [x, y, w, h] <ARRAY>
 * 2: Frame texture path, "" when the device is unknown <STRING>
 * 3: The screen's corner radius [w, h] (the frame's `corner`, scaled; 0 on the square-cornered frames) <ARRAY>
 *
 * Example:
 * (["large", 1] call tacbft_devices_fnc_layout) params ["_framePos", "_screenPos", "_texture"]
 *
 * Public: Yes
 */

params [["_device", "large", [""]], ["_fill", 1, [0]]];

private _cfg = configFile >> "CfgTacbftDevices" >> _device;
if (!isClass _cfg) exitWith {
    WARNING_1("layout: no device '%1' in CfgTacbftDevices",_device);
    [[0, 0, 0, 0], [0, 0, 0, 0], "", [0, 0]]
};

(getArray (_cfg >> "body")) params ["_bx", "_by", "_bw", "_bh"];
(getArray (_cfg >> "screen")) params ["_sx", "_sy", "_sw", "_sh"];
private _aspect = [_cfg] call FUNC(frameAspect);

// The monitor in pixels, and the canvas height that puts the body exactly on
// it along whichever axis the body meets first.
private _availW = (safeZoneW / pixelW) * (_fill max 0.1);
private _availH = (safeZoneH / pixelH) * (_fill max 0.1);
private _side = (_availW / (_bw * _aspect)) min (_availH / _bh);

// ONE SCREEN SIZE FOR THE MATCHED DEVICES (user, 2026-10-21: "two different
// frames but the screen in the center is the same size"; owner 2026-12-06:
// tablet, vehicle and flight the same size). Every SCREEN_MATCH frame is
// fitted by its own body, and each takes the smallest screen that gives - so
// the screens are pixel for pixel the same and the largest frame still fits.
if (_device in SCREEN_MATCH) then {
    private _screenPx = _side * _sh;
    {
        private _mCfg = configFile >> "CfgTacbftDevices" >> _x;
        if (!isClass _mCfg) then {continue};
        (getArray (_mCfg >> "body")) params ["", "", "_mbw", "_mbh"];
        (getArray (_mCfg >> "screen")) params ["", "", "", "_msh"];
        private _mAspect = [_mCfg] call FUNC(frameAspect);
        _screenPx = _screenPx min (((_availW / (_mbw * _mAspect)) min (_availH / _mbh)) * _msh);
    } forEach SCREEN_MATCH;
    _side = _screenPx / _sh;
};
private _cw = _side * pixelW * _aspect;
private _ch = _side * pixelH;

// The body centred on the monitor; the canvas placed so its body lands there.
private _x0 = safeZoneX + safeZoneW / 2 - (_bx + _bw / 2) * _cw;
private _y0 = safeZoneY + safeZoneH / 2 - (_by + _bh / 2) * _ch;

private _corner = getNumber (_cfg >> "corner");

[
    [_x0, _y0, _cw, _ch],
    [_x0 + _sx * _cw, _y0 + _sy * _ch, _sw * _cw, _sh * _ch],
    [_cfg] call FUNC(frameTexture),
    [_corner * _cw, _corner * _ch]
]
