#include "script_component.hpp"
/*
 * Author: YonV
 * One walking-view chip's transmit-risk bar (FUNC(netRisk)): along the chip's
 * inside bottom, NET_RISK_PX screen pixels high, in the level's colour; made
 * on first use, over the chip. Hidden for a chip that is not shown.
 *
 * Arguments:
 * 0: The walking view <DISPLAY>
 * 1: Net cell index (0 to OVERLAY_RADIO_CELLS - 1) <NUMBER>
 * 2: The chip's inside [x, y, w, h], [] to hide the bar <ARRAY>
 * 3: Level 0-2 <NUMBER> (optional, default 0)
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display, 0, [_bx, _by, _bw, _bh], 1] call tacbft_devices_fnc_netRiskBar
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_index", 0, [0]], ["_rect", [], [[]]], ["_level", NET_RISK_CLEAR, [0]]];

if (isNull _display) exitWith {};
private _bars = _display getVariable [QGVAR(riskBars), []];
private _bar = _bars param [_index, controlNull];
if (_rect isEqualTo []) exitWith {
    if (!isNull _bar) then {_bar ctrlShow false};
};
if (isNull _bar) then {
    _bar = _display ctrlCreate ["RscText", -1];
    _bars set [_index, _bar];
    _display setVariable [QGVAR(riskBars), _bars];
};
_rect params ["_x0", "_y0", "_w", "_h"];
private _barH = NET_RISK_PX * pixelH;
_bar ctrlSetPosition [_x0, _y0 + _h - _barH, _w, _barH];
_bar ctrlSetBackgroundColor (NET_RISK_COLOURS select (_level max NET_RISK_CLEAR min NET_RISK_DANGER));
_bar ctrlSetFade (1 - (GVAR(overlayOpacity) max 0 min 1));
_bar ctrlCommit 0;
_bar ctrlShow true;
