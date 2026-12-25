#include "script_component.hpp"
/*
 * Author: YonV
 * The tablet's notification line: how many notifications have come in since
 * the log was last opened, the newest one, and its time. Clicking it opens the
 * reader's LOG view (FUNC(tabletLog)).
 *
 * A MIRROR, NOT A ROUTE (user, 2026-10-18). The popups pop up on the carried
 * device's screen while its walking view is up (2026-12-24), else in their
 * corner, and in their corner while the tablet is open; this line shows the newest entry of the notify addon's
 * own history - the same thing that just popped up - and nothing else.
 *
 * DRAWN AS THE DESIGN DRAWS IT (art/images/tablet_screen.png): the unseen
 * count is a solid accent cell with the number in it, nothing while there is
 * nothing new; the newest entry's title in the accent, its text in ink.
 *
 * THE WEATHER stands at its right (user, 2026-12-12): the WEATHER tile's own
 * words - cloud, wind, visibility - and the temperature. A press opens WEATHER.
 *
 * Redrawn only when the history, the unseen count or the weather has changed, so the
 * button under it is not pulled out from under a press.
 *
 * Arguments:
 * 0: The line's body <CONTROL>
 * 1: The rows' last drawn keys <HASHMAP>
 *
 * Return Value:
 * Redrawn <BOOL>
 *
 * Example:
 * [_body, _keys] call tacbft_devices_fnc_tabletNotify
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_keys", createHashMap, [createHashMap]]];
if (isNull _body) exitWith {false};

private _history = missionNamespace getVariable [QEGVAR(notify,history), []];
if !(_history isEqualType []) then {_history = []};
private _unseen = {(_x param [3, 0]) > GVAR(notifySeen)} count _history;
private _newest = _history param [count _history - 1, []];

private _wxTile = ([] call (EGVAR(tacpad_apps,tileProviders) getOrDefault [WEATHER_APP, {[]}])) param [0, []];
private _weather = if (_wxTile isEqualTo []) then {""} else {
    format [WEATHER_LINE, _wxTile # 3, toUpper (_wxTile # 4), round (ambientTemperature # 0)]
};

private _key = str [count _history, _newest, _unseen, _weather];
if (_key isEqualTo (_keys getOrDefault ["notify", ""])) exitWith {false};
_keys set ["notify", _key];

{ctrlDelete _x} forEach (allControls (ctrlParent _body) select {(ctrlParentControlsGroup _x) isEqualTo _body});

(ctrlPosition _body) params ["", "", "_w", "_h"];
private _pad = _w * TABLET_GAP / TABLET_DESIGN_W;
private _countW = _w * TABLET_NOTIFY_COUNT_W;
private _timeW = _w * TABLET_NOTIFY_TIME_W;
private _wxW = [_w * TABLET_NOTIFY_WX_W, 0] select (_weather isEqualTo "");
private _noticeW = _w - _wxW;
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _muted = ["muted"] call EFUNC(tacpad,theme);
private _ground = +(["ground"] call EFUNC(tacpad,theme));
_ground set [3, 1];

// The count: the row's left edge, flush, as the design's red block is.
if (_unseen > 0) then {
    [_body, [0, 0, _countW, _h], ["accent"] call EFUNC(tacpad,theme)] call EFUNC(tacpad,drawFill);
    [_body, [0, 0, _countW, _h], str _unseen, _ground, TEXT_BODY, true, "center"] call EFUNC(tacpad,drawText);
};

private _lineRect = [_countW + _pad, 0, _noticeW - _countW - _timeW - 3 * _pad, _h];
private _when = "";
if (_newest isEqualTo []) then {
    [_body, _lineRect, "NO MESSAGES", _muted, TEXT_BODY] call EFUNC(tacpad,drawText);
} else {
    _newest params [["_title", "", [""]], ["_text", "", [""]], "", ["_time", 0, [0]]];
    // drawText sizes and centres the line; the two colours are structured
    // text, set on it once it is placed. One line: the text is cut where the line ends, or its rest would wrap out of
    // sight. The whole of it is in the log, one press away.
    private _ctrl = [_body, _lineRect, "", _ink, TEXT_BODY] call EFUNC(tacpad,drawText);
    private _room = (_lineRect # 2) * HINT_FIT_K - ((toUpper _title + NOTIFY_AIR) getTextWidth [FONT_LABEL_BOLD, ctrlFontHeight _ctrl]);
    if ((_text getTextWidth [FONT_LABEL, ctrlFontHeight _ctrl]) > _room) then {
        while {_text isNotEqualTo "" && {((_text + NOTIFY_CUT) getTextWidth [FONT_LABEL, ctrlFontHeight _ctrl]) > _room}} do {
            _text = _text select [0, count _text - 1];
        };
        _text = _text + NOTIFY_CUT;
    };
    _ctrl ctrlSetStructuredText parseText format [
        "<t font='RobotoCondensedBold' color='%1'>%2</t>%5<t font='RobotoCondensed' color='%3'>%4</t>",
        (["accentText"] call EFUNC(tacpad,theme)) call BIS_fnc_colorRGBAtoHTML,
        [toUpper _title] call EFUNC(tacpad,xmlSafe),
        _ink call BIS_fnc_colorRGBAtoHTML,
        [_text] call EFUNC(tacpad,xmlSafe),
        NOTIFY_AIR
    ];
    // The history is stamped with `time`, which starts at zero on a client
    // that joined late; the clock wants CBA_missionTime. The age carries over.
    _when = [CBA_missionTime - (time - _time)] call EFUNC(tacpad,clock);
};
[_body, [_noticeW - _timeW - _pad, 0, _timeW, _h], _when, _muted, TEXT_BODY, false, "right"] call EFUNC(tacpad,drawText);

[_body, [0, 0, _noticeW, _h], {[] call FUNC(tabletLog)}] call EFUNC(tacpad,drawHit);

if (_weather isNotEqualTo "") then {
    private _rect = [_noticeW + _pad, 0, _wxW - 2 * _pad, _h];
    [_body, _rect, _weather, _ink, TEXT_BODY, true, "right", false, "", true] call EFUNC(tacpad,drawText);
    [_body, _rect, {[WEATHER_APP, [], true] call EFUNC(tacpad,openApp)}] call EFUNC(tacpad,drawHit);
};

true
