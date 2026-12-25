#include "script_component.hpp"
/*
 * Author: YonV
 * The BFT page (DESIGN_BFT_UI.md section 11), opened from the BFT tile.
 *
 *   layers     one toggle per layer, a row per group (FUNC(layerGroups)), for
 *              the device that is open
 *   FRIENDLY   all / squad only / none
 *   ENEMY      enemy and unknown: all / none
 *   GROUPS     every man, or one icon per group
 *   RANGE      tracks at any range, or inside the Nearby radius
 *   MAX AGE    reported tracks older than this are left off
 *   LABELS     the Track labels setting, call sign, call sign and age, off
 *
 * The fratricide warning is always on the page. Choices are kept in the
 * profile (FUNC(setFilter), FUNC(setLayer)).
 *
 * Arguments (app handler):
 * 0: Map display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["bft", [], true] call tacbft_tacpad_fnc_openApp
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

if (isNull _display) exitWith {};

([_display, APP_TITLE, APP_W, APP_H] call EFUNC(tacpad,appFrame)) params ["", "_body"];
if (isNull _body) exitWith {};

private _rowH = ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H;
private _w = (ctrlPosition _body) select 2;
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _labelW = _w * APP_LABEL_W;
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _rowY = _padY;
private _class = [] call FUNC(viewClass);

private _lw = (_w - _labelW - _pad) / LAYER_COLUMNS;
{
    _x params ["_title", "_layers"];
    [_body, [_pad, _rowY, _labelW - _pad, _rowH], _title, _ink, TEXT_LABEL, true, "left", true] call EFUNC(tacpad,drawText);
    {
        _x params ["_layer", "_name"];
        private _col = _forEachIndex % LAYER_COLUMNS;
        private _row = floor (_forEachIndex / LAYER_COLUMNS);
        private _on = ([_class, _layer] call FUNC(layerShow)) isNotEqualTo SHOW_NO;
        [_body, [_labelW + _col * _lw, _rowY + _row * (_rowH + _padY), _lw - _pad, _rowH], _name, _on, {
            params ["_ctrl"];
            (_ctrl getVariable [QGVAR(data), []]) call FUNC(setLayer);
            {[APP_ID] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
        }, [_class, _layer, !_on]] call FUNC(appButton);
    } forEach _layers;
    _rowY = _rowY + (ceil (count _layers / LAYER_COLUMNS) max 1) * (_rowH + _padY) + _padY;
} forEach ([] call FUNC(layerGroups));

{
    _x params ["_label", "_key", "_choices"];
    [_body, [_pad, _rowY, _labelW - _pad, _rowH], _label, _ink, TEXT_LABEL, true, "left", true] call EFUNC(tacpad,drawText);
    private _now = [_key] call FUNC(filter);
    private _bw = (_w - _labelW - _pad) / count _choices;
    {
        _x params ["_value", "_text"];
        [_body, [_labelW + _forEachIndex * _bw, _rowY, _bw - _pad, _rowH], _text, _value isEqualTo _now, {
            params ["_ctrl"];
            (_ctrl getVariable [QGVAR(data), []]) params ["_key", "_value"];
            [_key, _value] call FUNC(setFilter);
            {[APP_ID] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
        }, [_key, _value]] call FUNC(appButton);
    } forEach _choices;
    _rowY = _rowY + _rowH + _padY * 2;
} forEach [
    ["FRIENDLY", FILTER_FRIENDLY, [[FRIENDLY_ALL, "ALL"], [FRIENDLY_SQUAD, "SQUAD"], [FRIENDLY_NONE, "NONE"]]],
    ["ENEMY", FILTER_ENEMY, [[ENEMY_ALL, "ALL"], [ENEMY_NONE, "NONE"]]],
    ["GROUPS", FILTER_GROUPS, [[GROUPS_EACH, "EACH MAN"], [GROUPS_ROLLED, "ONE ICON"]]],
    ["RANGE", FILTER_RANGE, [[RANGE_ALL, "ALL"], [RANGE_NEARBY, "NEARBY"]]],
    ["MAX AGE", FILTER_MAX_AGE, MAX_AGES apply {[_x, ["ANY", format ["%1M", _x]] select (_x > 0)]}],
    ["LABELS", FILTER_LABELS, [[LABELS_SETTING, "SETTING"], [LABEL_CALLSIGN, "CALLSIGN"], [LABEL_CALLSIGN_AGE, "+ AGE"], [LABEL_OFF, "OFF"]]]
];

// Always visible (section 11).
[_body, [_pad, _rowY + _padY, _w - 2 * _pad, _rowH], FRATRICIDE_WARNING, ["accentText"] call EFUNC(tacpad,theme), TEXT_LABEL, true, "center", true] call EFUNC(tacpad,drawText);

// No taller than its rows: the map shows under it.
[_body, _rowY + _rowH + 2 * _padY] call EFUNC(tacpad,appFit);
