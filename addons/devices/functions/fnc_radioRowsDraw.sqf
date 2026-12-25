#include "script_component.hpp"
/*
 * Author: YonV
 * The tablet's net band with TFAR or ACRE: one row per radio carried (user,
 * 2026-12-20: "a second chip row if there is a second radio, 3rd if 3 radios
 * make the chips a little less wide need to say what the radio is in a short
 * form"; FUNC(netChannels)). The row starts with the radio's short name, then a
 * chip per channel of the player's radio layout, RADIO_TABLET_CHIPS places a
 * row. The band is a row high per radio (FUNC(tabletRows)); radios picked up
 * while the tablet is open share the band until it is opened again.
 *
 * As FUNC(tabletNets) draws a chip: the lit one is the radio's channel, its ear
 * after the name; TX red while sending on it. A press puts that radio on that
 * channel (FUNC(radioChip)).
 *
 * Arguments:
 * 0: The net band's group <CONTROL>
 * 1: The tablet's redraw keys <HASHMAP>
 * 2: The rows, FUNC(netChannels)'s <ARRAY>
 *
 * Return Value:
 * Redrawn <BOOL>
 *
 * Example:
 * [_body, _keys, _rows] call tacbft_devices_fnc_radioRowsDraw
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_keys", createHashMap, [createHashMap]], ["_rows", [], [[]]]];
if (isNull _body) exitWith {false};

// The transmit risk's stamp too (FUNC(setNetRisk)).
private _key = str [_rows apply {[_x # 0, _x # 2]}, GVAR(netRiskStamp)];
if (_key isEqualTo (_keys getOrDefault ["nets", ""])) exitWith {false};
_keys set ["nets", _key];

{ctrlDelete _x} forEach (allControls (ctrlParent _body) select {(ctrlParentControlsGroup _x) isEqualTo _body});

private _ink = ["bar"] call EFUNC(tacpad,theme);
private _solid = ["barText"] call EFUNC(tacpad,theme);
private _activeFill = ["barActive"] call EFUNC(tacpad,theme);
private _activeText = ["barActiveText"] call EFUNC(tacpad,theme);
(ctrlPosition _body) params ["", "", "_w", "_h"];
private _unitW = _w / TABLET_DESIGN_W;
private _gapX = TABLET_GAP * _unitW;
private _rowH = _h / count _rows;
private _gapY = _rowH * TABLET_NET_GAP_Y / TABLET_ROW_NETS;
// The name cell takes the widest name shown (PRC152, user 2026-12-22), never
// less than RADIO_LABEL_U.
private _labelW = RADIO_LABEL_U * _unitW;
{_labelW = _labelW max (([_x # 0, true] call EFUNC(tacpad,textWidth)) + 2 * _gapX)} forEach _rows;
private _cellW = (_w - _labelW - (RADIO_TABLET_CHIPS + 2) * _gapX) / RADIO_TABLET_CHIPS;
private _cellH = _rowH - 2 * _gapY;
private _tagW = _cellH * pixelW / pixelH;

{
    _x params ["_short", "", "_chips"];
    private _row = _forEachIndex;
    private _cellY = _row * _rowH + _gapY;
    ([_body, [_gapX, _cellY, _labelW, _cellH], _short, _solid, TEXT_BODY, true, "center"] call EFUNC(tacpad,drawText)) ctrlSetTooltip TABLET_NET_LEGEND;
    {
        if (_forEachIndex >= RADIO_TABLET_CHIPS) then {break};
        _x params ["_name", "_on", "_ear", "_tx"];
        private _rect = [2 * _gapX + _labelW + _forEachIndex * (_cellW + _gapX), _cellY, _cellW, _cellH];
        private _fill = [[_ink, _activeFill] select _on, COLOUR_TX] select _tx;
        private _text = [[_solid, _activeText] select _on, COLOUR_TEXT] select _tx;
        private _outline = switch (true) do {
            case (_tx): {COLOUR_TX};
            case (_on): {COLOUR_NET_OK};
            default {COLOUR_DIM};
        };
        ([_body, _rect, _fill] call EFUNC(tacpad,drawFill)) ctrlSetTooltip TABLET_NET_LEGEND;
        [_body, _rect, _outline, NET_EDGE_PX] call EFUNC(tacpad,drawFrame);
        _rect params ["_cx", "_cy", "_cw", "_ch"];
        private _label = [_name, format ["%1 %2", NET_TX_TAG, _name]] select _tx;
        private _nameW = _cw - ([0, _tagW] select (_ear isNotEqualTo ""));
        [_body, [_cx, _cy, _nameW, _ch], _label, _text, TEXT_BODY, true, "center", false, "", true] call EFUNC(tacpad,drawText);
        if (_ear isNotEqualTo "") then {
            [_body, [_cx + _cw - _tagW, _cy, _tagW, _ch], _ear, COLOUR_DIM, TEXT_BODY, true, "center"] call EFUNC(tacpad,drawText);
        };
        // The transmit risk (FUNC(setNetRisk)): the channel by its name.
        [_body, _rect, [_name] call FUNC(netRisk)] call FUNC(tabletRiskBar);
        private _hit = [_body, _rect, {
            params ["_ctrl"];
            (_ctrl getVariable [QGVAR(radioChip), []]) call FUNC(radioChip);
        }] call EFUNC(tacpad,drawHit);
        _hit setVariable [QGVAR(radioChip), [_row, _forEachIndex + 1]];
        _hit ctrlSetTooltip TABLET_NET_LEGEND;
    } forEach _chips;
} forEach _rows;

true
