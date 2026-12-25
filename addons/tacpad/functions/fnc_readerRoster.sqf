#include "script_component.hpp"
/*
 * Author: YonV
 * ON NET: every player under their own squad, own squad first and the rest
 * alphabetical. In the reader dialog it is the rail's foot (FUNC(readerRail));
 * in MAP FIRST it is the lower part of the traffic column (user, 2026-12-13:
 * "i would love to see the contacs list back in here").
 *
 * A press on a squad folds it (remembered in QGVAR(readerNetFold)), MSG on it
 * writes to the whole squad, and a press on a man writes to him. A list longer
 * than its place scrolls; FUNC(readerDraw) keeps where it was.
 *
 * With ACRE or TFAR each other man has his reach by radio left of his role,
 * three bars (FUNC(reachBars)); without them, nothing.
 *
 * Arguments:
 * 0: Content group <CONTROL>
 * 1: Position [x, y, w, h], relative to the group <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_root, [0, _y, _listW, _h - _y]] call tacbft_tacpad_fnc_readerRoster
 *
 * Public: No
 */

params [["_root", controlNull, [controlNull]], ["_rect", [0, 0, 0, 0], [[]], 4]];

if (isNull _root) exitWith {};
_rect params ["_x0", "_y0", "_w", "_h"];

([] call FUNC(theme)) params ["", "_ink", "_accent"];
private _muted = ["muted"] call FUNC(theme);
private _dim = ["dim"] call FUNC(theme);

private _pad = PAD * HOST_W;
private _rowH = ROW_H * GVAR(textScale) * GVAR(uiScale) * HOST_H;
private _side = READER_INSET * _pad;

[_root, [_x0 + _side, _y0, _w - 2 * _side, _rowH * 0.8], format ["ON NET - %1", count allPlayers], _muted, READER_K_SIZE, true, "left", true] call FUNC(drawText);

private _bodyH = _h - _rowH;
if (_bodyH <= _rowH) exitWith {};

private _body = (ctrlParent _root) ctrlCreate [QGVAR(body), IDC_RD_ROSTER, _root];
_body ctrlSetPosition [_x0, _y0 + _rowH, _w, _bodyH];
_body ctrlSetBackgroundColor [0, 0, 0, 0];
_body ctrlCommit 0;

private _fold = uiNamespace getVariable [QGVAR(readerNetFold), []];
private _mySquad = groupId (group player);

private _bySquad = createHashMap;
{
    private _sq = groupId (group _x);
    (_bySquad getOrDefault [_sq, [], true]) pushBack _x;
} forEach (allPlayers select {!isNull _x});

private _order = (keys _bySquad) - [_mySquad];
_order sort true;
if (_mySquad in _bySquad) then {_order = [_mySquad] + _order};

private _lineH = _rowH * 0.95;
private _markW = READER_MARK_PX * pixelW;
private _markH = READER_MARK_PX * pixelH;
// His reach by radio, left of his role, when ACRE or TFAR gives one
// (FUNC(reachBars); user, 2026-12-24).
private _hasReach = "reach" in GVAR(radioSpec);
private _reachW = REACH_W_PX * pixelW;
private _reachH = _lineH * REACH_H_SHARE;

// The scroll bar's room, only when there is one.
private _lines = count _order;
{
    if !(_x in _fold) then {_lines = _lines + count (_bySquad get _x)};
} forEach _order;
if (_lines * _lineH > _bodyH) then {_w = _w - ([] call FUNC(scrollW))};

private _rowY = 0;
{
    private _sq = _x;
    private _men = _bySquad get _sq;
    private _open = !(_sq in _fold);
    private _up = {alive _x} count _men;

    [_body, [_side, _rowY, _w * 0.1, _lineH], ["+", "-"] select _open, _muted, READER_K_SIZE, true] call FUNC(drawText);
    // A squad's call sign and its count are a name and a value: untracked
    // (tablet review 2026-11-01, 2.3).
    [
        _body, [_side + _w * 0.1, _rowY, _w * 0.55, _lineH], toUpper _sq,
        [_muted, _ink] select (_sq isEqualTo _mySquad), READER_K_SIZE, true
    ] call FUNC(drawText);
    [_body, [_w * 0.55, _rowY, _w * 0.22, _lineH], format ["%1/%2", _up, count _men], _muted, READER_K_SIZE, true, "right"] call FUNC(drawText);

    // MSG on the squad's row writes to the whole squad - its G: box (user,
    // 2026-10-24: "or the group/squad"); the name and the count still fold it.
    [_body, [_w * 0.78, _rowY, _w * 0.22 - _side, _lineH], "MSG", _accent, READER_K_SIZE, true, "right", true] call FUNC(drawText);
    private _msgHit = [_body, [_w * 0.78, _rowY, _w * 0.22, _lineH], {
        params ["_ctrl"];
        private _sq = _ctrl getVariable [QGVAR(squad), ""];
        if (_sq isEqualTo "") exitWith {};
        ["", "", false, format ["G:%1", _sq]] call FUNC(composeOpen);
    }] call FUNC(drawHit);
    _msgHit setVariable [QGVAR(squad), _sq];

    private _hit = [_body, [0, _rowY, _w * 0.78, _lineH], {
        params ["_ctrl"];
        private _sq = _ctrl getVariable [QGVAR(squad), ""];
        private _fold = uiNamespace getVariable [QGVAR(readerNetFold), []];
        if (_sq in _fold) then {_fold = _fold - [_sq]} else {_fold pushBack _sq};
        uiNamespace setVariable [QGVAR(readerNetFold), _fold];
        [QGVAR(readerDraw), {[] call FUNC(readerDraw)}] call FUNC(nextFrameOnce);
    }] call FUNC(drawHit);
    _hit setVariable [QGVAR(squad), _sq];
    _rowY = _rowY + _lineH;

    if (!_open) then {continue};
    {
        // Filled ink = up; an outline and the dim tone = down.
        private _alive = alive _x;
        private _markY = _rowY + (_lineH - _markH) * 0.5;
        if (_alive) then {
            [_body, [_side, _markY, _markW, _markH], _ink] call FUNC(drawFill);
        } else {
            [_body, [_side, _markY, _markW, _markH], _dim, RULE_THIN] call FUNC(drawFrame);
        };
        [_body, [_side + _markW + _pad * 2, _rowY, _w * 0.55, _lineH], name _x, [_dim, _ink] select _alive, READER_ROSTER_SIZE] call FUNC(drawText);
        private _roleX = _w * 0.65;
        if (_hasReach && {_x isNotEqualTo player}) then {
            [_body, [_roleX, _rowY + (_lineH - _reachH) * 0.5, _reachW, _reachH], _x] call FUNC(reachBars);
            _roleX = _roleX + _reachW + _pad;
        };
        [_body, [_roleX, _rowY, _w - _roleX - _side, _lineH], [_x] call FUNC(roleShort), _muted, READER_K_SIZE, true, "right", true] call FUNC(drawText);
        // A MAN IS A NET OF ONE: pressing him opens a message to him
        // (user, 2026-10-24: "click on a player to send them a message").
        if (_x isNotEqualTo player) then {
            private _manHit = [_body, [0, _rowY, _w, _lineH], {
                params ["_ctrl"];
                private _uid = _ctrl getVariable [QGVAR(uid), ""];
                if (_uid isEqualTo "") exitWith {};
                ["", "", false, format ["P:%1", _uid]] call FUNC(composeOpen);
            }] call FUNC(drawHit);
            _manHit setVariable [QGVAR(uid), getPlayerUID _x];
        };
        _rowY = _rowY + _lineH;
    } forEach _men;
} forEach _order;

// Where it was scrolled to, after a redraw (FUNC(readerDraw)); a fresh group
// takes it only once it has been drawn, so next frame again.
if (GVAR(readerRosterScroll) > 0) then {
    _body ctrlSetScrollValues [GVAR(readerRosterScroll), -1];
    [{
        params ["_body", "_at"];
        if (!isNull _body) then {_body ctrlSetScrollValues [_at, -1]};
    }, [_body, GVAR(readerRosterScroll)]] call CBA_fnc_execNextFrame;
};
