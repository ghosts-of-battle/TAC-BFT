#include "script_component.hpp"
/*
 * Author: YonV
 * The ATAK's SETTINGS (user, 2026-12-24: "All ATAK settings should be in an
 * ATAK screen"; the mock-up's GENERAL and COLOUR tabs). GENERAL is drawn here,
 * in layout A, LIST: a setting is its name on one line and its choices
 * across the pane on the next, the one it holds filled, a rule under them:
 *
 *     DEVICE UP       BMS / ATAK (FUNC(switch); with both carried)
 *     WALKING SIZE    - / + and its share of the screen
 *     POSITION        LEFT / CENTRE / RIGHT
 *     WALKING ZOOM    CLOSER / WIDER
 *     HEADING LINE    OFF / ON
 *     MARK COLOURS    2525 / BMS
 *
 * COLOUR is the battle management system's own colour page (tacbft_tacpad_apps
 * SETTINGS, section "colour", opened alone in the ATAK's pane): one scheme for
 * both devices (user, 2026-12-24: "the same colors set up ... like there is on
 * the battle management system").
 *
 * Arguments:
 * 0: The panel's body <CONTROL>
 * 1: Width <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _w] call tacbft_atak_fnc_settingsDraw
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]]];

if (isNull _body) exitWith {};
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _line = ["line"] call EFUNC(tacpad,theme);
private _padX = LIST_PAD_X;
private _padY = LIST_GAP_Y;
private _rowH = LIST_ROW_ONE;
private _btnH = _rowH;

// A press writes, then the panel is drawn again next frame (the redraw deletes
// the button whose handler is running).
private _fnc_redraw = {
    [{[_this, "settings", false] call FUNC(panel)}, _this] call CBA_fnc_execNextFrame;
};

// THE TABS.
private _tabW = (_w - 3 * _padX) / 2;
// GENERAL is the one showing: filled, nothing to press.
[_body, [_padX, _padY, _tabW, _btnH], _ink] call EFUNC(tacpad,drawFill);
[_body, [_padX, _padY, _tabW, _btnH], TAB_GENERAL, ["ground"] call EFUNC(tacpad,theme), TEXT_LABEL, true, "center", true] call EFUNC(tacpad,drawText);
[_body, [2 * _padX + _tabW, _padY, _tabW, _btnH], TAB_COLOUR, "line", {
    [{
        [APP_SETTINGS, [SETTINGS_COLOUR, true], true] call EFUNC(tacpad,openApp);
    }] call CBA_fnc_execNextFrame;
}] call EFUNC(tacpad_apps,appPageButton);

// THE ROWS: [name, [[choice, picked, press code, its data]]].
private _size = SIZE_NOW;
private _zoom = ZOOM_NOW;
private _rows = [
    ["DEVICE UP", [
        ["BMS", PICK_NOW isEqualTo PICK_BMS, {[PICK_BMS] call FUNC(switch)}],
        ["ATAK", PICK_NOW isEqualTo PICK_ATAK, {[PICK_ATAK] call FUNC(switch)}]
    ]],
    [format ["WALKING SIZE %1%2", round (_size * PERCENT), "%"], [
        ["-", false, {[SIZE_SETTING, (SIZE_NOW - SIZE_STEP) max SIZE_MIN] call FUNC(setting)}],
        ["+", false, {[SIZE_SETTING, (SIZE_NOW + SIZE_STEP) min SIZE_MAX] call FUNC(setting)}]
    ]],
    ["POSITION", POSITIONS apply {
        _x params ["_key", "_label"];
        [_label, POSITION_NOW isEqualTo _key, compile format ["[%1, %2] call %3", str POSITION_SETTING, str _key, QFUNC(setting)]]
    }],
    ["WALKING ZOOM", [
        ["CLOSER", _zoom <= ZOOM_MIN, {[ZOOM_SETTING, (ZOOM_NOW * ZOOM_STEP) max ZOOM_MIN] call FUNC(setting)}],
        ["WIDER", _zoom >= ZOOM_MAX, {[ZOOM_SETTING, (ZOOM_NOW / ZOOM_STEP) min ZOOM_MAX] call FUNC(setting)}]
    ]],
    ["HEADING LINE", [
        ["OFF", !HEADING_NOW, {[HEADING_SETTING, false] call FUNC(setting)}],
        ["ON", HEADING_NOW, {[HEADING_SETTING, true] call FUNC(setting)}]
    ]],
    ["MARK COLOURS", [
        ["2525", MARKS_NOW, {[MARKS_SETTING, true] call FUNC(setting)}],
        ["BMS", !MARKS_NOW, {[MARKS_SETTING, false] call FUNC(setting)}]
    ]]
];

private _y = _padY + _btnH + _padY;
{
    _x params ["_label", "_choices"];
    [_body, [_padX, _y, _w - 2 * _padX, _rowH], _label, _ink, TEXT_BODY, true, "left", false, "", false] call EFUNC(tacpad,drawText);
    _y = _y + _rowH;
    private _count = count _choices;
    private _areaW = _w - 2 * _padX;
    private _choiceW = (_areaW - (_count - 1) * _padX) / _count;
    {
        _x params ["_word", "_picked", "_code"];
        private _hit = [_body, [_padX + _forEachIndex * (_choiceW + _padX), _y, _choiceW, _btnH], _word, ["line", "fill"] select _picked, {
            params ["_ctrl"];
            [] call (_ctrl getVariable [QGVAR(code), {}]);
            (ctrlParent _ctrl) call (_ctrl getVariable [QGVAR(redraw), {}]);
        }] call EFUNC(tacpad_apps,appPageButton);
        _hit setVariable [QGVAR(code), _code];
        _hit setVariable [QGVAR(redraw), _fnc_redraw];
    } forEach _choices;
    _y = _y + _btnH + 2 * _padY;
    [_body, [_padX, _y - RULE_THIN * pixelH, _w - 2 * _padX, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);
} forEach _rows;
