#include "script_component.hpp"
/*
 * Author: YonV
 * One tablet net or channel cell's transmit-risk bar (owner, 2026-12-24;
 * FUNC(netRisk)): along the cell's inside bottom, inside its outline,
 * NET_RISK_PX screen pixels high, green clear, yellow risky, red dangerous.
 *
 * Arguments:
 * 0: The net row's body <CONTROL>
 * 1: The cell [x, y, w, h], in the body <ARRAY>
 * 2: Level 0-2 <NUMBER>
 *
 * Return Value:
 * The bar <CONTROL>
 *
 * Example:
 * [_body, _rect, 0] call tacbft_devices_fnc_tabletRiskBar
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_rect", [0, 0, 0, 0], [[]], 4], ["_level", NET_RISK_CLEAR, [0]]];

if (isNull _body) exitWith {controlNull};
_rect params ["_cx", "_cy", "_cw", "_ch"];
private _edgeW = NET_EDGE_PX * pixelW;
private _edgeH = NET_EDGE_PX * pixelH;
private _barH = NET_RISK_PX * pixelH;
private _bar = [_body, [_cx + _edgeW, _cy + _ch - _edgeH - _barH, _cw - 2 * _edgeW, _barH],
    NET_RISK_COLOURS select (_level max NET_RISK_CLEAR min NET_RISK_DANGER)] call EFUNC(tacpad,drawFill);
_bar ctrlSetTooltip TABLET_NET_LEGEND;
_bar
