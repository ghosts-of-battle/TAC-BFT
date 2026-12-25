#include "script_component.hpp"
/*
 * Author: YonV
 * The tablet's pop-up hint (user, 2026-12-12: "hints that pop up on screen till
 * disabled"): a card at the bottom of the map, over the readout - in the middle, or on the
 * left with an app open beside it - that
 * says what just opened and what to press (GVAR(tips), tips.inc.sqf). Once for
 * each thing, one card at a time, the newest. GOT IT keeps that card closed for
 * good; HINTS OFF stops them all (SETTINGS > SETUP brings them back).
 *
 * Arguments:
 * 0: The tablet dialog <DISPLAY>
 * 1: What opened: TIP_MAP, a map tool's id or an app's <STRING> (optional,
 *    default the card already up, drawn again)
 *
 * Return Value:
 * A card is up <BOOL>
 *
 * Example:
 * [_display, "draw"] call tacbft_devices_fnc_tipShow
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_id", "", [""]]];

if (isNull _display || {!(_display getVariable [QGVAR(mapFirst), false])}) exitWith {false};
private _floats = _display getVariable [QGVAR(mfFloats), createHashMap];
// Nothing new to say: the card already up stays, drawn again in its place.
if (!([_id] call FUNC(tipDue))) then {_id = _display getVariable [QGVAR(tip), ""]};
ctrlDelete ((_floats getOrDefault ["tip", [controlNull]]) # 0);
_floats deleteAt "tip";
_display setVariable [QGVAR(tip), ""];
if (!([_id] call FUNC(tipDue))) exitWith {false};
_display setVariable [QGVAR(tip), _id];
(GVAR(tips) get _id) params ["_title", "_lines"];

([_display] call FUNC(mfUnit)) params ["_uw", "_uh"];
private _rows = _display getVariable [QGVAR(rows), createHashMap];
(_rows getOrDefault ["map", [0, 0, 0, 0]]) params ["_mx", "_my", "_mw", "_mh"];
private _cursorH = (_rows getOrDefault ["cursor", [0, 0, 0, 0]]) # 3;
private _w = TIP_W_U * _uw;
private _rowH = TIP_ROW_U * _uh;
private _padX = TIP_PAD_U * _uw;
private _padY = TIP_PAD_U * _uh;
private _buttonH = TIP_BUTTON_H_U * _uh;
private _h = (1 + count _lines) * _rowH + _buttonH + 3 * _padY;
private _body = [_display, "tip", [
    [_mx + MF_GAP_U * _uw, _mx + (_mw - _w) / 2] select ((uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""]) isEqualTo ""),
    _my + _mh - _cursorH - MF_GAP_U * _uh - _h,
    _w,
    _h
]] call FUNC(mfFloat);

private _ground = +(["ground"] call EFUNC(tacpad,theme));
_ground set [3, 1];
private _ink = ["ink"] call EFUNC(tacpad,theme);
[_body, [0, 0, _w, _h], _ground] call EFUNC(tacpad,drawFill);
[_body, [0, 0, _w, _h], _ink, RULE_THICK] call EFUNC(tacpad,drawFrame);
private _textW = _w - 2 * _padX;
[_body, [_padX, _padY, _textW, _rowH], _title, _ink, TEXT_TITLE, true, "left", false, "", true] call EFUNC(tacpad,drawText);
{
    [_body, [_padX, _padY + (_forEachIndex + 1) * _rowH, _textW, _rowH], _x, _ink, TEXT_BODY, false, "left", false, "", true] call EFUNC(tacpad,drawText);
} forEach _lines;

private _buttonW = (_textW - _padX) / 2;
{
    _x params ["_word", "_fill", "_text", "_code"];
    private _rect = [_padX + _forEachIndex * (_buttonW + _padX), _h - _padY - _buttonH, _buttonW, _buttonH];
    [_body, _rect, _fill] call EFUNC(tacpad,drawFill);
    [_body, _rect, _ink, RULE_THIN] call EFUNC(tacpad,drawFrame);
    [_body, _rect, _word, _text, TEXT_BODY, true, "center", true, "", true] call EFUNC(tacpad,drawText);
    [_body, _rect, _code] call EFUNC(tacpad,drawHit);
} forEach [
    [TIP_GOT_IT, _ink, _ground, {[{_this call FUNC(tipClose)}, [false]] call CBA_fnc_execNextFrame}],
    [TIP_OFF, _ground, _ink, {[{_this call FUNC(tipClose)}, [true]] call CBA_fnc_execNextFrame}]
];
true
