#include "script_component.hpp"
/*
 * Author: YonV
 * The ATAK's CONTACTS (user, 2026-12-24: "a little contacts thing so I can
 * send a message"): your own group first, then every other player on your
 * side, one ruled row each - his group and name, his range and bearing from
 * you, and MSG, which opens a message to him alone (TAC//MSG,
 * tacbft_tacpad_fnc_composeOpen). A press on the row puts the map on him.
 *
 * Arguments:
 * 0: The panel's body <CONTROL>
 * 1: Width <NUMBER>
 *
 * Return Value:
 * Height used (tacbft_atak_fnc_panelFit) <NUMBER>
 *
 * Example:
 * [_body, _w] call tacbft_atak_fnc_contactsDraw
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]]];

if (isNull _body) exitWith {0};
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _line = ["line"] call EFUNC(tacpad,theme);
private _lineH = [TEXT_BODY] call EFUNC(tacpad,textH);
// Layout A, LIST: a two-line row a man, MSG as wide as its word.
private _padX = LIST_PAD_X;
private _rowH = LIST_ROW_TWO;
private _msgW = (WORD_MSG getTextWidth [FONT_LABEL_BOLD, [] call EFUNC(tacpad,fontH)]) + 4 * _padX;

private _me = call CBA_fnc_currentUnit;
private _mine = (units group _me) select {isPlayer _x && _x isNotEqualTo _me};
private _others = (allPlayers select {side group _x isEqualTo side group _me && {group _x isNotEqualTo group _me} && {alive _x}}) apply {[groupId group _x, name _x, _x]};
_others sort true;
private _rows = _mine + (_others apply {_x # 2});

if (_rows isEqualTo []) exitWith {
    [_body, [_padX, 0, _w - 2 * _padX, _rowH], WORD_NOBODY, _dim, TEXT_BODY] call EFUNC(tacpad,drawText);
    _rowH
};

private _messaging = !isNil QEFUNC(tacpad,composeOpen) && {!isNil QEFUNC(messaging,templateIds)};
private _from = getPosASL _me;
{
    private _y = _forEachIndex * _rowH;
    private _textW = _w - 2 * _padX - ([0, _msgW + _padX] select _messaging);
    private _where = if (isNil QEFUNC(draw,rbText)) then {
        format ["%1 M", round (_from distance2D _x)]
    } else {
        [_from, getPosASL _x] call EFUNC(draw,rbText)
    };
    [_body, [_padX, _y + (_rowH - 2 * _lineH) / 2, _textW, _lineH], format ["%1  %2", groupId group _x, name _x], _ink, TEXT_BODY, true, "left", false] call EFUNC(tacpad,drawText);
    [_body, [_padX, _y + _rowH / 2, _textW, _lineH], _where, _dim, TEXT_BODY, false, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
    // The row: the map on him, no longer following you.
    private _hit = [_body, [0, _y, _w - ([0, _msgW + 2 * _padX] select _messaging), _rowH], {
        params ["_ctrl"];
        private _display = ctrlParent _ctrl;
        private _unit = _ctrl getVariable [QGVAR(unit), objNull];
        if (isNull _unit) exitWith {};
        _display setVariable [QGVAR(follow), false];
        private _map = _display displayCtrl IDC_HOST_MAP;
        _map ctrlMapAnimAdd [0, ctrlMapScale _map, getPosASL _unit];
        ctrlMapAnimCommit _map;
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(unit), _x];
    if (_messaging) then {
        private _msg = [_body, [_w - _padX - _msgW, _y + (_rowH - _lineH * 1.5) / 2, _msgW, _lineH * 1.5], WORD_MSG, "line", {
            params ["_ctrl"];
            // Next frame: closing the panel deletes this button.
            [{
                params ["_display", "_uid"];
                [_display, ""] call FUNC(panel);
                ["", "", false, format ["P:%1", _uid]] call EFUNC(tacpad,composeOpen);
            }, [ctrlParent _ctrl, _ctrl getVariable [QGVAR(uid), ""]]] call CBA_fnc_execNextFrame;
        }] call EFUNC(tacpad_apps,appPageButton);
        _msg setVariable [QGVAR(uid), getPlayerUID _x];
    };
    [_body, [_padX, _y + _rowH - RULE_THIN * pixelH, _w - 2 * _padX, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);
} forEach _rows;
count _rows * _rowH
