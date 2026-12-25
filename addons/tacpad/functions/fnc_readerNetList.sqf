#include "script_component.hpp"
/*
 * Author: YonV
 * The picked channel as one conversation, in a list host's third column
 * (FUNC(readerPhone)) - the tablet's net view (FUNC(readerNetView)) at the one
 * text size, with the line to type in that the ATAK's CHAT had:
 *
 *     the count     how many messages, and how many are still being fetched
 *     the traffic   two lines a message, oldest first so the newest is at the
 *                   foot: the sender, his squad, job, precedence, who he
 *                   called out and the report's state, and the time; then a
 *                   typed message's words, else the thread's subject. Your own
 *                   on the right. A press on another man's line writes to him
 *                   alone (the composer, to P:uid).
 *     quick replies REPLY ON <channel>: the player's Quick replies the newest
 *                   thread will take (FUNC(threadLegal)), up to PHONE_QUICK_MAX,
 *                   each as wide as its words, one press sends into it
 *     the line      a message line and SEND: a new message on the channel
 *                   (FUNC(phoneLine)); ALL NETS is a view and says to pick one
 *
 * Short traffic sits at the column's foot, so the line is always at the
 * bottom; long traffic scrolls (FUNC(readerPhone) opens it at the foot).
 * Reading the channel marks its threads read, each asked once.
 *
 * Arguments:
 * 0: [x, width] of the column, in the content group's coordinates <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [[0, _detailW]] call tacbft_tacpad_fnc_readerNetList
 *
 * Public: No
 */

params [["_pane", [0, 0], [[]], 2]];

_pane params ["_dx", "_dw"];
private _display = uiNamespace getVariable [QGVAR(reader), displayNull];
if (isNull _display) exitWith {};
private _root = (_display displayCtrl IDC_RD_ROOT) controlsGroupCtrl IDC_RD_CONTENT;
if (isNull _root) exitWith {};

private _ink = ["ink"] call FUNC(theme);
private _dim = ["dim"] call FUNC(theme);
private _accent = ["accent"] call FUNC(theme);
private _line = ["line"] call FUNC(theme);
private _lineH = [TEXT_BODY] call FUNC(textH);
private _padX = LIST_PAD_X;
private _gapY = LIST_GAP_Y;
private _oneH = LIST_ROW_ONE;
private _twoH = LIST_ROW_TWO;
private _ruleH = RULE_THIN * pixelH;
private _x0 = _dx + _padX;
private _innerW = _dw - 2 * _padX;
private _h = (ctrlPosition _root) # 3;

if (isNil QEFUNC(messaging,netStream)) exitWith {
    [_root, [_x0, 0, _innerW, _oneH], CHAT_WORD_NO_MSG, _dim, TEXT_BODY, false, "left", false, "", false] call FUNC(drawText);
};

private _net = GVAR(readerNet);
private _all = _net isEqualTo READER_NET_ALL;
([[_net] call FUNC(netBox)] call EFUNC(messaging,netStream)) params ["_stream", "_pending"];

// The newest thread is what a quick reply answers; reading the channel marks
// its threads read, each asked once.
private _replyTo = "";
private _replyThread = createHashMap;
{
    _x params ["", ["_thread", createHashMap]];
    private _id = _thread getOrDefault ["id", ""];
    if (_id isEqualType "" && _id isNotEqualTo "") then {
        _replyTo = _id;
        _replyThread = _thread;
        if ((_thread getOrDefault ["unread", 0]) > 0 && {!(_id in GVAR(chatMarked))}) then {
            GVAR(chatMarked) set [_id, true];
            [_id, {true}] call EFUNC(messaging,open);
        };
    };
} forEach _stream;

// The quick replies (FUNC(readerComposer)'s rule): only on a channel, only
// what the newest thread takes.
private _legal = [];
if (!_all && _replyTo isNotEqualTo "") then {_legal = [_replyTo, _replyThread] call FUNC(threadLegal)};
private _known = missionNamespace getVariable [QEGVAR(messaging,templateIds), []];
private _quick = [];
{
    private _entry = trim _x;
    private _id = toLower _entry;
    if (_entry isEqualTo "") then {continue};
    if (_id in _known) then {
        if (_id in _legal) then {_quick pushBack [_id, _entry]};
        continue;
    };
    if ("freetext" in _legal) then {_quick pushBack ["", _entry]};
} forEach ((missionNamespace getVariable [QGVAR(quickReplies), ""]) splitString ",");
_quick = _quick select [0, PHONE_QUICK_MAX];
private _answering = !_all && _replyTo isNotEqualTo "" && _legal isNotEqualTo [];

// The tiles laid out first, each as wide as its words, as many to a row as fit.
private _places = [];
private _tx = _x0;
private _tileRows = parseNumber (_quick isNotEqualTo []);
{
    private _tw = ([controlNull, [0, 0, 0], toUpper (_x # 1)] call FUNC(phoneButton)) # 1;
    if (_tx > _x0 && {_tx + _tw > _x0 + _innerW}) then {
        _tx = _x0;
        _tileRows = _tileRows + 1;
    };
    _places pushBack [_tx, _tileRows - 1];
    _tx = _tx + _tw + _padX;
} forEach _quick;

// Heights: the count line, the traffic, REPLY ON and its tiles, the line.
private _quickH = [0, _oneH + (_tileRows max 1) * (_oneH + _gapY)] select _answering;
private _total = _oneH + (count _stream) * _twoH + _gapY + _quickH + _oneH + _gapY;
private _y = (_h - _total) max 0;

// THE COUNT.
private _count = count _stream;
private _words = format [PHONE_WORD_MESSAGES, _count, ["S", ""] select (_count isEqualTo 1)];
if (_pending > 0) then {_words = _words + format [PHONE_WORD_MORE, _pending]};
[_root, [_x0, _y, _innerW, _oneH], _words, _dim, TEXT_BODY, true, "left", false, "", false] call FUNC(drawText);
_y = _y + _oneH;
[_root, [_x0, _y - _ruleH, _innerW, _ruleH], _line] call FUNC(drawFill);

// THE TRAFFIC.
private _me = getPlayerUID player;
{
    _x params ["_msg", ["_thread", createHashMap]];
    private _mine = (_msg getOrDefault ["fromUid", ""]) isEqualTo _me;
    private _align = ["left", "right"] select _mine;

    // Who, his squad, job, precedence, callouts and the report's state.
    private _tags = [[toUpper (_msg getOrDefault ["fromCallsign", "?"]), CHAT_WORD_YOU] select _mine];
    private _squad = _msg getOrDefault ["fromGroup", ""];
    if (_squad isEqualType "" && _squad isNotEqualTo "") then {_tags pushBack toUpper _squad};
    private _role = _msg getOrDefault ["fromRole", ""];
    if (_role isEqualType "" && _role isNotEqualTo "") then {_tags pushBack _role};
    private _priority = toUpper (_msg getOrDefault ["priority", ""]);
    private _urgent = _priority in ["FLASH", "IMMEDIATE", "HIGH"];
    if !(_priority in ["", "ROUTINE", "NORMAL"]) then {_tags pushBack _priority};
    private _called = _msg getOrDefault ["tags", []];
    if (_called isEqualType []) then {
        {
            if (_x isEqualType "") then {
                _tags pushBack (">" + _x);
                if ([player, _x] call EFUNC(messaging,tagMatch)) then {_urgent = true};
            };
        } forEach _called;
    };
    private _status = toUpper (_thread getOrDefault ["status", ""]);
    if !(_status in ["", "OPEN"]) then {_tags pushBack _status};

    private _said = "";
    if ((_msg getOrDefault ["templateId", ""]) isEqualTo "freetext" && {!isNil QEFUNC(messaging,render)}) then {
        _said = [_msg getOrDefault ["templateId", ""], _msg getOrDefault ["payload", []], false] call EFUNC(messaging,render);
    };
    if !(_said isEqualType "" && _said isNotEqualTo "") then {_said = _thread getOrDefault ["subject", ""]};
    if !(_said isEqualType "" && _said isNotEqualTo "") then {
        _said = ([_msg getOrDefault ["templateId", ""]] call EFUNC(messaging,template)) getOrDefault ["title", ""];
    };
    _said = (_said splitString toString [13, 10]) param [0, ""];

    private _textY = _y + (_twoH - 2 * _lineH) / 2;
    private _clock = [_msg getOrDefault ["sentTime", 0]] call FUNC(clock);
    [_root, [_x0, _textY, _innerW, _lineH], format ["%1  %2", _tags joinString "  ", _clock], [_dim, _accent] select _urgent, TEXT_BODY, false, _align, false, "", false] call FUNC(drawText);
    [_root, [_x0, _textY + _lineH, _innerW, _lineH], toUpper _said, [_ink, _accent] select _urgent, TEXT_BODY, true, _align, false, "", false] call FUNC(drawText);

    // Another man's line writes to him alone (the tablet's net view).
    private _fromUid = _msg getOrDefault ["fromUid", ""];
    if (!_mine && _fromUid isEqualType "" && _fromUid isNotEqualTo "") then {
        private _hit = [_root, [_dx, _y, _dw, _twoH], {
            params ["_ctrl"];
            private _uid = _ctrl getVariable [QGVAR(uid), ""];
            if (_uid isEqualTo "") exitWith {};
            ["", "", false, format ["P:%1", _uid]] call FUNC(composeOpen);
        }] call FUNC(drawHit);
        _hit setVariable [QGVAR(uid), _fromUid];
    };
    _y = _y + _twoH;
    [_root, [_x0, _y - _ruleH, _innerW, _ruleH], _line] call FUNC(drawFill);
} forEach _stream;
if (_stream isEqualTo [] && _pending > 0) then {
    [_root, [_x0, _y, _innerW, _oneH], CHAT_WORD_FETCHING, _dim, TEXT_BODY, false, "left", false, "", false] call FUNC(drawText);
};
_y = _y + _gapY;

// THE QUICK REPLIES, into the newest thread.
if (_answering) then {
    [_root, [_x0, _y, _innerW, _oneH], format [PHONE_WORD_REPLY_ON, toUpper (([_net, true] call FUNC(netBox)) select [2])], _dim, TEXT_BODY, true, "left", false, "", false] call FUNC(drawText);
    _y = _y + _oneH;
    if (_quick isEqualTo []) then {
        [_root, [_x0, _y, _innerW, _oneH], PHONE_WORD_NO_QUICK, _dim, TEXT_BODY, false, "left", false, "", false] call FUNC(drawText);
    };
    private _freeKey = ((["freetext"] call EFUNC(messaging,template)) getOrDefault ["order", []]) param [0, CHAT_FREE_KEY];
    {
        _x params ["_id", "_word"];
        (_places # _forEachIndex) params ["_qx", "_row"];
        private _hit = ([_root, [_qx, _y + _row * (_oneH + _gapY), _oneH], toUpper _word, "line", {
            params ["_ctrl"];
            (_ctrl getVariable [QGVAR(chatQuick), []]) params [["_id", ""], ["_word", ""], ["_key", ""], ["_into", ""]];
            if (_into isEqualTo "") exitWith {};
            if (_id isEqualTo "") then {
                ["freetext", [[_key, _word]], [], _into] call EFUNC(messaging,submit);
            } else {
                [_id, [], [], _into] call EFUNC(messaging,submit);
            };
        }] call FUNC(phoneButton)) # 0;
        _hit setVariable [QGVAR(chatQuick), [_id, _word, _freeKey, _replyTo]];
    } forEach _quick;
    _y = _y + (_tileRows max 1) * (_oneH + _gapY);
};

// THE LINE: a new message on the channel.
if (_all) exitWith {
    [_root, [_x0, _y, _innerW, _oneH], PHONE_WORD_NO_SEND, _dim, TEXT_BODY, false, "left", false, "", false] call FUNC(drawText);
};
[_root, [_x0, _y, _innerW]] call FUNC(phoneLine);
