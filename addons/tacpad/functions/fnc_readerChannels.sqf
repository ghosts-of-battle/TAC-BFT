#include "script_component.hpp"
/*
 * Author: YonV
 * The CHANNELS column of a list host's reader (FUNC(readerPhone)) - the
 * tablet's nets column (FUNC(readerRail)) at the one text size, one list row a
 * channel: the subscribe box on a named channel, in one column at the left
 * (ticked, a new message there notifies you; a parent's tick takes its
 * sub-nets, EFUNC(messaging,subscribe)), the name - a sub-net's indented - and
 * its unread count. ALL NETS last. The picked channel is filled in the accent.
 * A press picks the channel: its conversation in the third column, its threads
 * in MESSAGES; while a message is written it is the addressee instead, as on
 * the tablet. Which channels: FUNC(chatRows), the rail's own rule.
 *
 * Arguments:
 * 0: The column's group <CONTROL>
 * 1: Width <NUMBER>
 * 2: Measure only - return the width it needs and draw nothing <BOOL> (optional, default false)
 *
 * Return Value:
 * Measured: the width the longest name needs; drawn: the height it took <NUMBER>
 *
 * Example:
 * private _w = [controlNull, 0, true] call tacbft_tacpad_fnc_readerChannels
 *
 * Public: No
 */

params [["_group", controlNull, [controlNull]], ["_w", 0, [0]], ["_measure", false, [false]]];

private _rows = [] call FUNC(chatRows);
private _all = 0;
{_all = _all + (_x # 4)} forEach _rows;
_rows pushBack [READER_NET_ALL, PHONE_WORD_ALL, false, false, _all];

private _padX = LIST_PAD_X;
private _lineH = [TEXT_BODY] call FUNC(textH);
private _oneH = LIST_ROW_ONE;
private _boxW = _lineH * pixelW / pixelH;
private _indent = CHAT_INDENT * _padX;
private _countW = [str (selectMax (_rows apply {_x # 4})), true] call FUNC(textWidth);

if (_measure) exitWith {
    private _widest = [CHAT_WORD_CHANNELS, true] call FUNC(textWidth);
    {
        _x params ["", "_label", "_sub"];
        _widest = _widest max (([_label, true] call FUNC(textWidth)) + ([0, _indent] select _sub));
    } forEach _rows;
    _padX + _boxW + _padX + _widest + _padX + _countW + _padX + ([] call FUNC(scrollW))
};
if (isNull _group) exitWith {0};

private _ink = ["ink"] call FUNC(theme);
private _dim = ["dim"] call FUNC(theme);
private _accent = ["accent"] call FUNC(theme);
private _line = ["line"] call FUNC(theme);
private _ground = +(["ground"] call FUNC(theme));
_ground set [3, 1];
private _ruleH = RULE_THIN * pixelH;
private _innerW = _w - ([] call FUNC(scrollW));
private _subs = missionNamespace getVariable [QEGVAR(messaging,netSubs), []];

[_group, [_padX, 0, _innerW - 2 * _padX, _oneH], CHAT_WORD_CHANNELS, _dim, TEXT_BODY, true, "left", false, "", false] call FUNC(drawText);
[_group, [_padX, _oneH - _ruleH, _innerW - 2 * _padX, _ruleH], _line] call FUNC(drawFill);

private _nameX = _padX + _boxW + _padX;
private _y = _oneH;
{
    _x params ["_net", "_label", "_sub", "_named", "_unread"];
    private _on = _net isEqualTo GVAR(readerNet);
    private _text = [_ink, _ground] select _on;
    if (_on) then {[_group, [0, _y, _innerW, _oneH], _accent] call FUNC(drawFill)};
    private _x0 = _nameX + ([0, _indent] select _sub);
    [_group, [_x0, _y, _innerW - _x0 - _countW - 2 * _padX, _oneH], _label, _text, TEXT_BODY, _on || _unread > 0, "left", false, "", false] call FUNC(drawText);
    if (_unread > 0) then {
        [_group, [_innerW - _padX - _countW, _y, _countW, _oneH], str _unread, [_accent, _ground] select _on, TEXT_BODY, true, "right", false, FONT_MONO, false] call FUNC(drawText);
    };

    // The row picks the channel (the tablet rail's press, FUNC(readerRail)).
    private _hit = [_group, [0, _y, _innerW, _oneH], {
        params ["_ctrl"];
        private _pressed = _ctrl getVariable [QGVAR(net), READER_NET_ALL];
        if (GVAR(composeOn)) then {
            [] call FUNC(composeHarvest);
            if (GVAR(composeThread) isEqualTo "") then {
                GVAR(composeTo) = [_pressed, true] call FUNC(netBox);
                GVAR(composeToPick) = false;
            };
        } else {
            GVAR(readerThread) = "";
            GVAR(chatDraft) = "";
        };
        GVAR(readerNet) = _pressed;
        [QGVAR(readerDraw), {[] call FUNC(readerDraw)}] call FUNC(nextFrameOnce);
    }] call FUNC(drawHit);
    _hit setVariable [QGVAR(net), _net];

    // The box over the row's own press, so a tick does not pick the channel.
    if (_named) then {
        private _by = _y + (_oneH - _lineH) / 2;
        [_group, [_padX, _by, _boxW, _lineH], _text, RULE_THICK] call FUNC(drawFrame);
        if ((toUpper _net) in _subs) then {
            [_group, [_padX + _boxW * READER_SUB_TICK_K, _by + _lineH * READER_SUB_TICK_K, _boxW * (1 - 2 * READER_SUB_TICK_K), _lineH * (1 - 2 * READER_SUB_TICK_K)], _text] call FUNC(drawFill);
        };
        private _head = _net + READER_SUBNET_SEP;
        private _children = (_rows select {(_x # 3) && {((_x # 0) find _head) isEqualTo 0}}) apply {_x # 0};
        private _tick = [_group, [0, _y, _nameX, _oneH], {
            params ["_ctrl"];
            private _now = [_ctrl getVariable [QGVAR(net), ""]] call EFUNC(messaging,subscribe);
            {[_x, _now] call EFUNC(messaging,subscribe)} forEach (_ctrl getVariable [QGVAR(netChildren), []]);
            [QGVAR(readerDraw), {[] call FUNC(readerDraw)}] call FUNC(nextFrameOnce);
        }] call FUNC(drawHit);
        _tick setVariable [QGVAR(net), _net];
        _tick setVariable [QGVAR(netChildren), _children];
    };
    _y = _y + _oneH;
    [_group, [_padX, _y - _ruleH, _innerW - 2 * _padX, _ruleH], _line] call FUNC(drawFill);
} forEach _rows;
_y
