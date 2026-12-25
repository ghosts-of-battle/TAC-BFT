#include "script_component.hpp"
/*
 * Author: YonV
 * The number key: a small panel in the map's lower left corner, one line per
 * squad member drawn by number, "2  NAME", in his team colour, so a number on
 * the map says who it is (user, 2026-12-24: "the window that says 2 is this
 * person, 3 is that person ... whether it's AI or human players"). A screen
 * control over the map, not drawn on it, so its text is one size at every
 * zoom and the panel is as big as its names (user, 2026-12-24: "as I zoom out,
 * they just disappear ... as I zoom in, they just get bigger ... That font
 * should just stay one size"). Called every frame by FUNC(drawMembers); the
 * panel is rebuilt only when its lines change.
 *
 * Where: a host that moves its map with ctrlMapSetPosition says where in the
 * map's QGVAR(mapRect) (ctrlPosition is the declared one there); the panel
 * sits in the same group as the map. A display that keeps the map's left edge
 * for its own buttons (the ATAK) puts the panel's left edge in its
 * QGVAR(memberKeyLeft).
 *
 * Arguments:
 * 0: Map control <CONTROL>
 * 1: Lines, [[number, name, colour RGBA], ...] <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map, [[2, "Miller", [1, 1, 1, 1]]]] call tacbft_bft_fnc_drawMemberKey
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_lines", [], [[]]]];

if (isNull _map) exitWith {};
private _panel = _map getVariable [QGVAR(memberKeyCtrl), controlNull];
// A host may turn it off on its map (QGVAR(memberKeyOff): the flight panels;
// user, 2026-12-24: "not needed for flight").
// NONE IN A VEHICLE (user, 2026-12-24: "I do not need to know where my squad
// is in the aircraft"; "I probably don't need it in the vehicle either"; "That
// window is for tracking players on the map"): every device, every vehicle.
if (_lines isEqualTo [] || {_map getVariable [QGVAR(memberKeyOff), false]} || {!isNull objectParent ACE_player}) exitWith {
    if (!isNull _panel) then {_panel ctrlShow false};
};
_lines sort true;
// At most MEMBER_KEY_MAX_LINES names, standing on the map's foot (user,
// 2026-12-24: "Give it a maximum height of 16").
if (count _lines > MEMBER_KEY_MAX_LINES) then {_lines resize MEMBER_KEY_MAX_LINES};

private _size = if (isNil QEFUNC(tacpad,fontH)) then {LABEL_SIZE_ALONE} else {([] call EFUNC(tacpad,fontH)) max LABEL_SIZE_MIN};
// A host with its own text size gives it (the walking view, FUNC(overlayPlace)).
_size = _map getVariable [QGVAR(memberKeySize), _size];
private _rect = _map getVariable [QGVAR(mapRect), ctrlPosition _map];
// NO MORE THAN MEMBER_KEY_MAX_SHARE OF THE MAP (user, 2026-12-24, ATAK: "the
// people in the squad are taking up the entire screen"): the names past it
// fold into a last line, "+N".
private _fit = floor ((_rect # 3) * MEMBER_KEY_MAX_SHARE / (_size max pixelH)) max 1;
if (count _lines > _fit) then {
    private _more = count _lines - _fit + 1;
    _lines resize (_fit - 1);
    _lines pushBack ["", format [MEMBER_KEY_MORE, _more], [1, 1, 1, 1]];
};
private _key = [_lines apply {[_x # 0, _x # 1, _x # 2 select [0, 3]]}, _rect, _size];
if (!isNull _panel && {(_map getVariable [QGVAR(memberKeyDrawn), []]) isEqualTo _key}) exitWith {
    _panel ctrlShow true;
};
_map setVariable [QGVAR(memberKeyDrawn), _key];

// A host may give a display over its map for the panel (the ATAK's walking
// view: its map draws over its own layer, so the names went under it).
private _host = _map getVariable [QGVAR(memberKeyDisplay), displayNull];
if (!isNull _panel && {!isNull _host} && {ctrlParent _panel isNotEqualTo _host}) then {
    ctrlDelete _panel;
    _panel = controlNull;
};
if (isNull _panel) then {
    private _group = ctrlParentControlsGroup _map;
    _panel = switch (true) do {
        case (!isNull _host): {_host ctrlCreate [MEMBER_KEY_CLASS, -1]};
        case (isNull _group): {(ctrlParent _map) ctrlCreate [MEMBER_KEY_CLASS, -1]};
        default {(ctrlParent _map) ctrlCreate [MEMBER_KEY_CLASS, -1, _group]};
    };
    _panel ctrlSetBackgroundColor MEMBER_KEY_RGBA;
    _map setVariable [QGVAR(memberKeyCtrl), _panel];
};

private _texts = _lines apply {[format ["%1  %2", _x # 0, toUpper (_x # 1)], _x # 1] select ((_x # 0) isEqualTo "")};
private _wide = 0;
{_wide = _wide max (_x getTextWidth [LABEL_FONT, _size])} forEach _texts;
private _padX = MEMBER_KEY_PAD_PX * pixelW;
private _w = _wide * MEMBER_KEY_SLACK + 2 * _padX;

_rect params ["_mx", "_my", "", "_mh"];
_mx = _mx max ((ctrlParent _map) getVariable [QGVAR(memberKeyLeft), _mx]);
_panel ctrlSetFontHeight _size;
_panel ctrlSetPosition [_mx + MEMBER_KEY_INSET_PX * pixelW, _my, _w, _mh];
_panel ctrlCommit 0;
private _parts = [];
{
    private _safe = if (isNil QEFUNC(tacpad,xmlSafe)) then {_x} else {[_x] call EFUNC(tacpad,xmlSafe)};
    _parts pushBack format ["<t font='%1' color='%2'>%3</t>", LABEL_FONT, (_lines # _forEachIndex # 2) call BIS_fnc_colorRGBAtoHTML, _safe];
} forEach _texts;
_panel ctrlSetStructuredText parseText (_parts joinString "<br/>");
// A line a font height at least, with air under the last one: as tall as
// measured, the last names were cut on the tablets (user, 2026-12-24,
// screenshots).
private _h = (((ctrlTextHeight _panel) max (count _texts * _size)) + 2 * MEMBER_KEY_PAD_PX * pixelH) min _mh;
_panel ctrlSetPosition [_mx + MEMBER_KEY_INSET_PX * pixelW, _my + _mh - _h - MEMBER_KEY_INSET_PX * pixelH, _w, _h];
_panel ctrlCommit 0;
_panel ctrlShow true;
