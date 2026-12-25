#include "script_component.hpp"
/*
 * Author: YonV
 * MAP FIRST's contacts drawer (docs/new/PLAN_ATAK_STYLE.md step 11): your own
 * group's men first, then every other friendly group's players, under their
 * callsigns, each with range and bearing from you. A press puts the map on
 * NORTH UP, centres it on him and opens his details drawer (FUNC(mfDetails)),
 * whose actions include MESSAGE; held on his mark the radial adds CALL when
 * TAC-VOIP is loaded (tacbft_bft_fnc_radialItems).
 *
 * Arguments:
 * 0: Body to draw in <CONTROL>
 * 1: Width <NUMBER>
 * 2: Height <NUMBER>
 *
 * Return Value:
 * Height used <NUMBER>
 *
 * Example:
 * [_body, _w, _h] call tacbft_devices_fnc_mfContacts
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_h", 0, [0]]];

private _display = ctrlParent _body;
([_display] call FUNC(mfUnit)) params ["_uw", "_uh"];
private _rowH = MF_FLY_ROW_U * _uh;
private _pad = MF_GAP_U * _uw;
private _rbW = MF_CONTACT_RB_W_U * _uw;
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _me = call CBA_fnc_currentUnit;
private _mine = group _me;
private _side = side _mine;
private _canRb = !isNil QEFUNC(draw,rbText);

// Own group, all of it; the rest, players only, by callsign.
private _others = (allGroups select {side _x isEqualTo _side && _x isNotEqualTo _mine}) apply {
    [_x, (units _x) select {alive _x && isPlayer _x}]
};
_others = [_others, [], {groupId (_x # 0)}] call BIS_fnc_sortBy;
private _groups = [[_mine, (units _mine) select {alive _x && _x isNotEqualTo _me}]] + _others;
_groups = _groups select {(_x # 1) isNotEqualTo []};

[_body, [_pad, 0, _w - 2 * _pad, _rowH], "CONTACTS", _dim, TEXT_LABEL, true, "left", true] call EFUNC(tacpad,drawText);
private _rowY = _rowH;
{
    _x params ["_group", "_men"];
    [_body, [_pad, _rowY, _w - 2 * _pad, _rowH], groupId _group, _dim, TEXT_LABEL, true, "left", true, "", true] call EFUNC(tacpad,drawText);
    _rowY = _rowY + _rowH;
    {
        [_body, [2 * _pad, _rowY, _w - _rbW - 3 * _pad, _rowH], name _x, _ink, MF_TEXT, true, "left", false, "", true] call EFUNC(tacpad,drawText);
        if (_canRb) then {
            [_body, [_w - _rbW - _pad, _rowY, _rbW, _rowH], [getPosASL _me, getPosASL _x] call EFUNC(draw,rbText), _dim, TEXT_LABEL, false, "right", false, FONT_MONO, true] call EFUNC(tacpad,drawText);
        };
        private _hit = [_body, [0, _rowY, _w, _rowH], {
            params ["_ctrl"];
            [ctrlParent _ctrl, _ctrl getVariable [QGVAR(mfContact), objNull]] call FUNC(mfContactShow);
        }] call EFUNC(tacpad,drawHit);
        _hit setVariable [QGVAR(mfContact), _x];
        _rowY = _rowY + _rowH;
    } forEach _men;
} forEach _groups;

if (_rowY <= _rowH) then {
    [_body, [_pad, _rowY, _w - 2 * _pad, _rowH], "NOBODY", _dim, MF_TEXT, true, "left", true] call EFUNC(tacpad,drawText);
    _rowY = _rowY + _rowH;
};

_rowY + _pad
