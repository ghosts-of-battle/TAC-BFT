#include "script_component.hpp"
/*
 * Author: YonV
 * MY STATUS: your own ACE report - ammunition, casualties, equipment - three rows
 * of buttons (user, 2026-12-13: "add a button for personal status and remove it
 * from this screen", of SQUAD).
 *
 * A press is published on the player at once. SQUAD, the squad rail and the ACE
 * card read it from there, so there is nothing to send. Under the rows NOTES
 * (user, 2026-12-13: "ad a notes fireld"), sent with its button and read on the
 * man's page in SQUAD (FUNC(member)). The pane is as tall as this (PANE_SMALL).
 *
 * Arguments (app handler):
 * 0: Map display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["mystatus"] call tacbft_tacpad_fnc_openApp
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];
if (isNull _display) exitWith {};

([] call EFUNC(tacpad,theme)) params ["_ground", "_ink", "_accent", "_line"];
private _muted = ["muted"] call EFUNC(tacpad,theme);

// Measured, then opened: a label and a row of buttons per line, the notes with
// their button, then who sees it.
private _rowH = ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H;
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _buttonH = ([TEXT_LABEL] call EFUNC(tacpad,textH)) + 2 * _padY;
private _lines = STATUS_LINES;
private _boxH = _buttonH * NOTE_BOX_K;
private _headerH = (HEADER_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H) max ([TEXT_TITLE] call EFUNC(tacpad,textH));
private _needed = _headerH + 2 * RULE_THICK * pixelH + count _lines * (_rowH + _buttonH + _padY) + _rowH + _boxH + _buttonH + _rowH + 5 * _padY;
([_display, STATUS_TITLE, STATUS_W, _needed / HOST_H] call EFUNC(tacpad,appFrame)) params ["", "_body"];
if (isNull _body) exitWith {};
private _w = (ctrlPosition _body) # 2 - 2 * _pad;

private _report = player getVariable [QEGVAR(tacpad_apps,ace), STATUS_DEFAULT];
private _colours = [HEALTH_OK, HEALTH_WIA, HEALTH_RED, HEALTH_KIA];
private _y = _padY;
{
    _x params ["_at", "_label", "_answers"];
    [_body, [_pad, _y, _w, _rowH], _label, _muted, TEXT_LABEL, true, "left", true] call EFUNC(tacpad,drawText);
    _y = _y + _rowH;

    private _step = _w / count _answers;
    private _dotH = _buttonH * STATUS_DOT_K;
    private _dotW = _dotH * pixelW / pixelH;
    {
        private _on = (_report param [_at, 0]) isEqualTo _forEachIndex;
        private _rect = [_pad + _forEachIndex * _step, _y, _step - _pad * 0.5, _buttonH];
        _rect params ["_left", "", "_width"];
        if (_on) then {
            [_body, _rect, _accent] call EFUNC(tacpad,drawFill);
        } else {
            [_body, _rect, _line, RULE_THIN] call EFUNC(tacpad,drawFrame);
        };
        [_body, [_left + _pad * 0.5, _y + (_buttonH - _dotH) * 0.5, _dotW, _dotH], _colours select _forEachIndex] call EFUNC(tacpad,drawFill);
        [_body, [_left + _pad + _dotW, _y, _width - _dotW - 1.5 * _pad, _buttonH], _x, [_ink, _ground] select _on, TEXT_LABEL, true] call EFUNC(tacpad,drawText);

        private _hit = [_body, _rect, {
            params ["_ctrl"];
            private _report = +(player getVariable [QEGVAR(tacpad_apps,ace), STATUS_DEFAULT]);
            _report set (_ctrl getVariable [QGVAR(answer), [0, 0]]);
            player setVariable [QEGVAR(tacpad_apps,ace), _report, true];
            {[STATUS_APP] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
        }] call EFUNC(tacpad,drawHit);
        _hit setVariable [QGVAR(answer), [_at, _forEachIndex]];
    } forEach _answers;
    _y = _y + _buttonH + _padY;
} forEach _lines;

// The notes. What is typed is kept as it is typed, so a press above loses nothing.
[_body, [_pad, _y, _w, _rowH], NOTE_HEAD, _muted, TEXT_LABEL, true, "left", true] call EFUNC(tacpad,drawText);
_y = _y + _rowH;
private _box = _display ctrlCreate [QEGVAR(tacpad,inputMulti), -1, _body];
_box ctrlSetPosition [_pad, _y, _w, _boxH];
_box ctrlSetFontHeight ([] call EFUNC(tacpad,fontH));
_box ctrlSetTextColor _ink;
_box ctrlSetText GVAR(noteDraft);
_box ctrlCommit 0;
[_body, [_pad, _y, _w, _boxH], _line, RULE_THIN] call EFUNC(tacpad,drawFrame);
_y = _y + _boxH + _padY;

private _send = [_pad, _y, _w, _buttonH];
private _sent = GVAR(noteDraft) isNotEqualTo "" && {GVAR(noteDraft) isEqualTo (player getVariable [NOTE_VAR, ""])};
[_body, _send, _ink, RULE_THIN] call EFUNC(tacpad,drawFrame);
private _word = [_body, _send, [NOTE_SEND, NOTE_SENT] select _sent, _ink, TEXT_BODY, true, "center"] call EFUNC(tacpad,drawText);
[_body, _send, {
    player setVariable [NOTE_VAR, GVAR(noteDraft), true];
    {[STATUS_APP] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
}] call EFUNC(tacpad,drawHit);
_box setVariable [QGVAR(word), [_word, _ink]];
_box ctrlAddEventHandler ["KeyUp", {
    params ["_box"];
    // One paragraph: a new line in the box is a space in the note.
    private _text = ((ctrlText _box) splitString toString [10, 13]) joinString " ";
    GVAR(noteDraft) = _text select [0, NOTE_MAX];
    (_box getVariable [QGVAR(word), []]) params [["_word", controlNull], "_ink"];
    if (!isNull _word) then {[_word, NOTE_SEND, _ink, TEXT_BODY, true, "center"] call EFUNC(tacpad,retext)};
}];
_y = _y + _buttonH + _padY;

[_body, [_pad, _y, _w, _rowH], STATUS_SEEN, _muted, TEXT_LABEL] call EFUNC(tacpad,drawText);
