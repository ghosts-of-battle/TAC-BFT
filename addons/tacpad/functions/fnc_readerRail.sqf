#include "script_component.hpp"
/*
 * Author: YonV
 * The reader's left rail (handoff 1a, pane 1): the brand block, the nets with
 * their unread counts, the ON NET roster and the self block pinned to the foot.
 *
 * A RESTYLE OF WHAT WAS IN FUNC(readerDraw), NOT A NEW RAIL. Which nets a man
 * may see is still EFUNC(messaging,railNets)'s answer, a net press still
 * retargets an open message, and the roster still folds per squad - only the
 * look moved to the design: the rail on the surface tone, the selected net a
 * solid accent row, the roster's online state a 7 px square.
 *
 * ONE REDRAW PER FRAME (code review R8). A net press and a squad fold ask for
 * the reader's redraw through FUNC(nextFrameOnce), so any number of them in
 * one frame draw the reader once, next frame. The rail itself
 * is drawn whole with the reader (FUNC(readerDraw) throws its content group
 * away), so it has no controls to keep between draws.
 *
 * Arguments:
 * 0: Content group <CONTROL>
 * 1: Rail width <NUMBER>
 * 2: Rail height <NUMBER>
 * 3: With the ON NET roster <BOOL> (optional, default true)
 *
 * Return Value:
 * None
 *
 * Example:
 * [_root, _railW, _h] call tacbft_tacpad_fnc_readerRail
 *
 * Public: No
 */

params [["_root", controlNull, [controlNull]], ["_railW", 0, [0]], ["_h", 0, [0]], ["_roster", true, [true]]];

if (isNull _root) exitWith {};

([] call FUNC(theme)) params ["_ground", "_ink", "_accent"];
private _surface = ["surface"] call FUNC(theme);
private _muted = ["muted"] call FUNC(theme);
private _dim = ["dim"] call FUNC(theme);

private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _rowH = ROW_H * GVAR(textScale) * GVAR(uiScale) * HOST_H;
private _side = READER_INSET * _pad;
private _innerW = _railW - 2 * _side;
private _ruleH = RULE_THICK * pixelH;

[_root, [0, 0, _railW, _h], _surface] call FUNC(drawFill);

// ----------------------------------------------------------------- brand ---
private _rowY = READER_INSET * _padY;
[_root, [_side, _rowY, _innerW, _rowH * 1.2], "TAC//MSG", _ink, READER_BRAND_SIZE, true] call FUNC(drawText);
_rowY = _rowY + _rowH * 1.3;
// THE GROUP'S CALL SIGN ONLY, untracked (tablet review 2026-11-01, 2.1 / 2.3):
// it was "<call sign> - <briefingName>", and the mission's briefing name is an
// internal value (TASK_FOR...), not something a player reads.
[
    _root, [_side, _rowY, _innerW, _rowH * 0.8],
    toUpper groupId (group player),
    _muted, READER_K_SIZE, true
] call FUNC(drawText);
_rowY = _rowY + _rowH + _padY;

[_root, [0, _rowY, _railW, _ruleH], _dim] call FUNC(drawFill);
_rowY = _rowY + _ruleH + READER_INSET * _padY;

// ------------------------------------------------------------------ nets ---
[_root, [_side, _rowY, _innerW, _rowH * 0.8], "NETS", _muted, READER_K_SIZE, true, "left", true] call FUNC(drawText);
_rowY = _rowY + _rowH;

private _index = EGVAR(messaging,index);

// Kept for the legacy SQUAD key, which older state may still hold.
private _squadBox = format ["G:%1", groupId (group player)];

// WHAT THIS MAN MAY SEE, AND NOTHING ELSE - EFUNC(messaging,railNets), shared
// with the compose target list. A box the index knows about
// that nothing declared still gets a row; the server only indexes what it
// would deliver, so that cannot leak another squad's net back in.
private _nets = +([player] call EFUNC(messaging,railNets));
{
    if !(_x isEqualType createHashMap) then {continue};
    private _box = _x getOrDefault ["boxId", ""];
    if (_box isEqualType "" && {(_box select [0, 2]) == "B:"}) then {
        private _boxNet = _box select [2];
        if (isNil QEFUNC(messaging,netSeen) || {[player, _boxNet] call EFUNC(messaging,netSeen)}) then {
            _nets pushBackUnique _boxNet;
        };
    };
} forEach _index;
_nets pushBack "ALL";

private _netH = _rowH * 1.25;
// The named nets, the ones a player can subscribe to (EFUNC(messaging,subscribe)).
private _namedNets = if (isNil QEFUNC(messaging,subscribe)) then {[]} else {([] call EFUNC(messaging,netNames)) apply {toUpper _x}};

// SUB-NETS UNDER THEIR PARENT (tablet review 2026-11-01, 3.1): FIRES, then
// cas, arty and trans indented beneath it, by the name the sub-net carries
// after the parent's. A sub-net whose parent is not on this rail keeps its
// full name in its own place. The design's three-letter code column (C2.,
// FIR, MED) is gone - it repeated the name it stood beside.
// A SUPPORT ASSET'S BOX IS NAMED BY ITS CALL SIGN (2026-11-01, design D1): the
// net SUPPORT:cas:0 a thread to HOG lives in reads HOG (EFUNC(support,boxName)).
private _supportNames = !isNil QEFUNC(support,boxName);
private _rows = [];
{
    private _net = _x;
    private _dot = _net find READER_SUBNET_SEP;
    private _asset = "";
    if (_supportNames) then {_asset = [_net] call OPTFUNC(support,boxName)};
    if (_asset isNotEqualTo "") then {
        _rows pushBack [_net, _asset, false];
        continue;
    };
    if (_dot < 0) then {
        _rows pushBack [_net, _net, false];
        private _head = _net + READER_SUBNET_SEP;
        {
            if ((_x find _head) isEqualTo 0) then {
                _rows pushBack [_x, _x select [count _head], true];
            };
        } forEach _nets;
    } else {
        // Under a parent he does not see, by its own name (MEDEVAC for a
        // man who is not a medic).
        if !((_net select [0, _dot]) in _nets) then {
            _rows pushBack [_net, toUpper (_net select [_dot + 1]), false];
        };
    };
} forEach _nets;

{
    _x params ["_net", "_label", "_sub"];
    private _on = _net == GVAR(readerNet);
    private _ny = _rowY + _forEachIndex * _netH;

    private _unread = 0;
    {
        if (_x isEqualType createHashMap) then {
            if (_net == "ALL"
                || {(_x getOrDefault ["boxId", ""]) in [format ["B:%1", _net], format ["G:%1", _net]]}
                || {_net == "SQUAD" && {(_x getOrDefault ["boxId", ""]) == _squadBox}}) then {
                _unread = _unread + (_x getOrDefault ["unread", 0]);
            };
        };
    } forEach _index;

    if (_on) then {
        [_root, [0, _ny, _railW, _netH], _accent] call FUNC(drawFill);
    };

    // THE SUBSCRIBE BOX (user, 2026-12-24: "a checkbox field next to each
    // channel where a player can come in and check what they receive messages
    // from"): on a named net only; ticked, a new message there notifies him
    // (EFUNC(messaging,subscribe)). Your squad and messages to you always do.
    private _named = (toUpper _net) in _namedNets;
    private _boxH = _netH * READER_SUB_BOX_K;
    private _boxW = _boxH / pixelH * pixelW;
    // The boxes in one column at the left, not indented with the sub-nets
    // (user, 2026-12-24: "don't indent the checkbox"); the names keep theirs.
    private _nameX = _side + ([0, _boxW + _pad * 2] select _named) + ([0, READER_SUBNET_INDENT * _pad] select _sub);
    [_root, [_nameX, _ny, _railW * 0.78 - _nameX, _netH], _label, [_ink, _ground] select _on, READER_NET_SIZE, _on] call FUNC(drawText);

    if (_unread > 0) then {
        [_root, [_railW * 0.78, _ny, _railW * 0.22 - _side, _netH], str _unread, [_accent, _ground] select _on, READER_K_SIZE, true, "right"] call FUNC(drawText);
    };

    // THE RAIL IS THE ADDRESSEE SELECTOR WHILE A MESSAGE IS OPEN - harvest
    // first, because the redraw throws every edit away; and a reply does not
    // retarget, because its addressees belong to the thread.
    private _hit = [_root, [0, _ny, _railW, _netH], {
        params ["_ctrl"];
        private _pressed = _ctrl getVariable [QGVAR(net), "ALL"];

        if (GVAR(composeOn)) then {
            [] call FUNC(composeHarvest);
            if (GVAR(composeThread) isEqualTo "") then {
                GVAR(composeTo) = [_pressed, true] call FUNC(netBox);
                GVAR(composeToPick) = false;
            };
        } else {
            GVAR(readerThread) = "";
        };

        GVAR(readerNet) = _pressed;
        [QGVAR(readerDraw), {[] call FUNC(readerDraw)}] call FUNC(nextFrameOnce);
    }] call FUNC(drawHit);
    _hit setVariable [QGVAR(net), _net];

    // The box over the row's own press, so a tick does not open the net.
    if (_named) then {
        private _boxX = _side;
        private _boxY = _ny + (_netH - _boxH) / 2;
        private _ticked = (toUpper _net) in (missionNamespace getVariable [QEGVAR(messaging,netSubs), []]);
        private _boxInk = [_ink, _ground] select _on;
        [_root, [_boxX, _boxY, _boxW, _boxH], _boxInk, RULE_THICK] call FUNC(drawFrame);
        if (_ticked) then {
            [_root, [_boxX + _boxW * READER_SUB_TICK_K, _boxY + _boxH * READER_SUB_TICK_K, _boxW * (1 - 2 * READER_SUB_TICK_K), _boxH * (1 - 2 * READER_SUB_TICK_K)], _boxInk] call FUNC(drawFill);
        };
        // A parent's tick takes its sub-nets with it (user, 2026-12-24: "If I
        // click medic, I should get MIST and MEDEVAC").
        private _head = _net + READER_SUBNET_SEP;
        private _children = (_rows apply {_x # 0}) select {(_x find _head) isEqualTo 0 && {(toUpper _x) in _namedNets}};
        private _tick = [_root, [_boxX - _pad, _ny, _boxW + _pad * 2, _netH], {
            params ["_ctrl"];
            private _on = [_ctrl getVariable [QGVAR(net), ""]] call EFUNC(messaging,subscribe);
            {
                [_x, _on] call EFUNC(messaging,subscribe);
            } forEach (_ctrl getVariable [QGVAR(netChildren), []]);
            [QGVAR(readerDraw), {[] call FUNC(readerDraw)}] call FUNC(nextFrameOnce);
        }] call FUNC(drawHit);
        _tick setVariable [QGVAR(net), _net];
        _tick setVariable [QGVAR(netChildren), _children];
    };
} forEach _rows;

_rowY = _rowY + (count _rows) * _netH + _padY * 2;
[_root, [0, _rowY, _railW, _ruleH], _dim] call FUNC(drawFill);
_rowY = _rowY + _ruleH + READER_INSET * _padY;

// ---------------------------------------------------------------- self ----
// Pinned to the foot: an initials square, then rank and name over role and squad.
private _selfH = _rowH * 2.2;
private _selfTop = _h - _selfH;
[_root, [0, _selfTop, _railW, _ruleH], _dim] call FUNC(drawFill);

private _tileH = _rowH * 1.4;
private _tileW = _tileH / pixelH * pixelW;
private _tileY = _selfTop + (_selfH - _tileH) * 0.5;
private _initials = ((((name player) splitString " ") apply {_x select [0, 1]}) joinString "") select [0, 2];

[_root, [_side, _tileY, _tileW, _tileH], _ink] call FUNC(drawFill);
[_root, [_side, _tileY, _tileW, _tileH], toUpper _initials, _ground, READER_K_SIZE, true, "center"] call FUNC(drawText);

private _nameX = _side + _tileW + _pad * 2;
private _nameW = _railW - _nameX - _side;
[
    _root, [_nameX, _tileY, _nameW, _tileH * 0.55],
    format ["%1 %2", [rank player] call FUNC(rankShort), name player], _ink, READER_ROSTER_SIZE, true
] call FUNC(drawText);
[
    _root, [_nameX, _tileY + _tileH * 0.55, _nameW, _tileH * 0.45],
    toUpper format ["%1 - %2", [player] call FUNC(roleShort), groupId (group player)], _muted, READER_K_SIZE, true
] call FUNC(drawText);

// --------------------------------------------------------------- on net ---
// In MAP FIRST it stands in the traffic column instead (FUNC(readerDraw)).
if (_roster) then {
    [_root, [0, _rowY, _railW, _selfTop - _rowY]] call FUNC(readerRoster);
};
