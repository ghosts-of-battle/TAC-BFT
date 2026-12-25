#include "script_component.hpp"
/*
 * Author: YonV
 * Opens the radial wheel on a press (docs/new/PLAN_ATAK_STYLE.md, step 2;
 * user, 2026-12-24: the ATAK tap wheel, "our goal here is usability and
 * playability in game"): a dark ring centred on the press, one segment an
 * item, one white line icon a segment and no words. The map is not dimmed:
 * the ring is dark enough to read on any map, and the map round it stays
 * readable.
 *
 * The segment under the mouse is lit, and its name shows in the last row of
 * the tapped-point box, top right of the map (top left when the ring would
 * cover it): what was pressed, its grid, its height MSL, range and bearing
 * from me, and the provider's own lines (FUNC(radialHover)). A disabled item
 * is faded and does nothing; a destructive one has its icon in the bad colour.
 * A press anywhere off the ring, or ESC, closes it; an action closes it and
 * runs.
 *
 * At most RADIAL_RING_MAX segments; with more, the last is MORE, which turns
 * to the next page and from the last page back to the first.
 *
 * An item's icon is its 5th element, else RADIAL_ICONS by its label, else
 * RADIAL_ICON_GENERIC. An item with choices (its 6th element) opens them in a
 * short list beside its segment when the mouse is on it or it is pressed
 * (FUNC(radialSub)). Nothing opens when no provider has an item for what was
 * pressed.
 *
 * Arguments:
 * 0: The map <CONTROL>
 * 1: The press, in screen coordinates [x, y] <ARRAY>
 * 2: Context, from FUNC(radialContext) <HASHMAP> (optional, default worked out here)
 * 3: Page <NUMBER> (optional, default 0)
 *
 * Return Value:
 * The radial's group, or a null control when nothing opened <CONTROL>
 *
 * Example:
 * [_map, [_mx, _my]] call tacbft_tacpad_fnc_radialOpen
 *
 * Public: Yes
 */

params [["_map", controlNull, [controlNull]], ["_screen", [0, 0], [[]], 2], ["_context", createHashMap, [createHashMap]], ["_page", 0, [0]]];

[] call FUNC(radialClose);
// The box under the mouse goes: the radial has its own (FUNC(pointBox)).
[_map, []] call FUNC(pointBox);
if (isNull _map) exitWith {controlNull};
if (count _context == 0) then {_context = [_map, _screen] call FUNC(radialContext)};
private _items = [_context] call FUNC(radialItems);
if (_items isEqualTo []) exitWith {controlNull};

// The page: all of them, or up to RADIAL_RING_MAX - 1 and MORE. MORE carries
// the page it turns to as a 7th element. A page never ends between the two of
// a RADIAL_TOGETHER pair (NAV TO, ADD TO NAV): the first goes over with its
// partner.
private _total = count _items;
private _idle = format [RADIAL_COUNT_FORMAT, _total];
if (_total > RADIAL_RING_MAX) then {
    private _per = RADIAL_RING_MAX - 1;
    private _together = createHashMapFromArray RADIAL_TOGETHER;
    private _starts = [0];
    private _from = 0;
    while {_from + _per < _total} do {
        private _next = _from + _per;
        if ((_together getOrDefault [(_items # (_next - 1)) # 0, ""]) isEqualTo ((_items # _next) # 0)) then {_next = _next - 1};
        _starts pushBack _next;
        _from = _next;
    };
    private _pages = count _starts;
    _page = _page mod _pages;
    _from = _starts # _page;
    private _to = _starts param [_page + 1, _total];
    _idle = format [RADIAL_PAGE_FORMAT, _total, _page + 1, _pages];
    _items = _items select [_from, _to - _from];
    _items pushBack [RADIAL_MORE, {}, true, false, "", [], _page + 1];
};

// The map's place on the screen: its own position, plus its groups' when it
// stands in one (a device's screen).
private _display = ctrlParent _map;
(ctrlPosition _map) params ["_mx", "_my", "_mw", "_mh"];
private _parent = ctrlParentControlsGroup _map;
while {!isNull _parent} do {
    (ctrlPosition _parent) params ["_gx", "_gy"];
    _mx = _mx + _gx;
    _my = _my + _gy;
    _parent = ctrlParentControlsGroup _parent;
};

private _scale = GVAR(uiScale);
private _rx = RADIAL_OUTER_PX * pixelW * _scale;
private _ry = RADIAL_OUTER_PX * pixelH * _scale;

// The ring round the press, kept inside the map; in the group's own
// coordinates from here on.
_screen params ["_px", "_py"];
private _cx = ((_px - _mx) max _rx) min (_mw - _rx);
private _cy = ((_py - _my) max _ry) min (_mh - _ry);

private _group = _display ctrlCreate [QGVAR(panel), -1];
_group ctrlSetPosition [_mx, _my, _mw, _mh];
_group ctrlCommit 0;
uiNamespace setVariable [QGVAR(radial), _group];
GVAR(radialChanged) = diag_tickTime;

// THE TAPPED-POINT BOX: what was pressed, its grid, height MSL, and range and
// bearing from me, measured to the provider's "at" (a unit, a drawing's first
// point), else the press; then the provider's lines, less a grid line of its
// own; then the name row FUNC(radialHover) writes.
private _at = _context getOrDefault ["at", []];
if (_at isEqualTo [] || {_at isEqualTo objNull}) then {_at = _context getOrDefault ["pos", [0, 0]]};
private _atPos = if (_at isEqualType objNull) then {getPosASL _at} else {[_at # 0, _at # 1, getTerrainHeightASL [_at # 0, _at # 1]]};
private _from = getPosASL (call CBA_fnc_currentUnit);
private _bearing = round (_from getDir _atPos) mod 360;
private _isPoint = (_context getOrDefault ["kind", RADIAL_KIND_POINT]) isEqualTo RADIAL_KIND_POINT;
private _rows = [
    format [RADIAL_GRID_FORMAT, mapGridPosition _atPos],
    format [RADIAL_MSL_FORMAT, round (_atPos # 2)],
    format [RADIAL_RB_FORMAT, round (_from distance2D _atPos), [_bearing, RADIAL_BEARING_DIGITS] call CBA_fnc_formatNumber, RADIAL_DEG]
];
{
    if (_x isEqualType "" && {(_x select [0, count RADIAL_LINE_GRID]) isNotEqualTo RADIAL_LINE_GRID}) then {_rows pushBack _x};
} forEach (_context getOrDefault ["lines", []]);

private _gapX = RADIAL_GAP_PX * pixelW * _scale;
private _gapY = RADIAL_GAP_PX * pixelH * _scale;
private _padX = _gapX / 2;
private _padY = _gapY / 2;
private _title = [toUpper (_context getOrDefault ["title", ""]), RADIAL_POINT_NAME] select _isPoint;
// ONE TEXT SIZE, THE BOX SIZED TO IT (user, 2026-12-24: the ATAK "there's
// some wrap text, so I don't know what it's saying"; the vehicle tablet "it's
// scrunched up ... The font goes from big to too big to too small to read"):
// every line at the one body size (FUNC(textH)), never set smaller to fit; the
// box as wide as the longest line it will show - the title, the rows, the
// idle line, every action's and choice's name - and one line high a row, kept
// inside the map less its gaps.
private _textNeed = ([_title, true] call FUNC(radialTextW)) max ([_idle] call FUNC(radialTextW));
{_textNeed = _textNeed max ([_x, false, FONT_MONO] call FUNC(radialTextW))} forEach _rows;
{
    _textNeed = _textNeed max ([_x # 0, true] call FUNC(radialTextW));
    {_textNeed = _textNeed max ([_x # 0, true] call FUNC(radialTextW))} forEach (_x param [5, []]);
} forEach _items;
private _boxW = (_textNeed + 2 * _padX) min (_mw - 2 * _gapX);
private _rowH = [RADIAL_TEXT] call FUNC(textH);
// Name, the rows, a rule's gap, the name row.
private _boxH = _rowH * (count _rows + 2) + _padY * 3;
// ON THE LEFT, ABOVE THE SQUAD'S NAMES (FUNC(pointBoxAt); user, 2026-12-24:
// "right now they're on the upper right ... put them on the left hand side
// of the screen, maybe right above the squad names").
([_map, [_mx, _my, _mw, _mh], _boxW, _boxH, [_gapX, _gapY]] call FUNC(pointBoxAt)) params ["_bx", "_by"];
// Top right instead when the ring would lie over it, under a host's top row
// (the ATAK's icons and MENU: user's screenshot, 2026-12-24, "a window ...
// covering up the menu button").
if (_cx - _rx < _bx + _boxW && {_cx + _rx > _bx} && {_cy - _ry < _by + _boxH} && {_cy + _ry > _by}) then {
    _bx = _mw - _gapX - _boxW;
    _by = _gapY;
    private _paneAt = [RADIAL_BOX_PANE] call (uiNamespace getVariable [QGVAR(paneHandler), {[]}]);
    if (!isNil "_paneAt" && {_paneAt isEqualType []} && {count _paneAt isEqualTo 4}) then {
        _by = ((_paneAt # 1) - _my) max _gapY;
    };
    _by = (_by min (_mh - _gapY - _boxH)) max 0;
};
[_group, [_bx, _by, _boxW, _boxH], RADIAL_BOX_COLOUR] call FUNC(drawFill);
private _textW = _boxW - 2 * _padX;
private _rowY = _by + _padY;
[_group, [_bx + _padX, _rowY, _textW, _rowH], _title, RADIAL_BOX_INK, RADIAL_TEXT, true, "left", false, "", false] call FUNC(drawText);
{
    _rowY = _rowY + _rowH;
    [_group, [_bx + _padX, _rowY, _textW, _rowH], _x, RADIAL_BOX_DIM, RADIAL_TEXT, false, "left", false, FONT_MONO, false] call FUNC(drawText);
} forEach _rows;
_rowY = _rowY + _rowH + _padY;
[_group, [_bx + _padX, _rowY, _textW, RULE_THIN * pixelH], RADIAL_BOX_RULE] call FUNC(drawFill);
private _name = [_group, [_bx + _padX, _rowY + _padY, _textW, _rowH], _idle, RADIAL_BOX_DIM, RADIAL_TEXT, false, "left", false, "", false] call FUNC(drawText);

// THE RING, cut in as many segments as there are items, and the lit segment
// over it, hidden until the mouse is on one.
private _count = count _items;
private _ringH = 2 * _ry;
[_group, [_cx - _rx, _cy - _ry, _ringH], format [RADIAL_RING_FILE, RADIAL_ART_DIR, _count]] call FUNC(drawIcon);
private _lit = [_group, [_cx - _rx, _cy - _ry, _ringH], format [RADIAL_LIT_FILE, RADIAL_ART_DIR, _count, 0]] call FUNC(drawIcon);
_lit ctrlShow false;

// One icon a segment, at the ring's middle radius.
private _icons = createHashMapFromArray RADIAL_ICONS;
private _mid = (RADIAL_OUTER_PX + RADIAL_INNER_PX) / 2 * _scale;
private _iconH = RADIAL_ICON_PX * pixelH * _scale;
private _iconW = RADIAL_ICON_PX * pixelW * _scale;
private _faded = +RADIAL_ICON_COLOUR;
_faded set [3, RADIAL_OFF_ALPHA];
{
    _x params ["_label", "", "_enabled", "_danger", ["_icon", ""]];
    if (_icon isEqualTo "") then {_icon = format [RADIAL_ICON_FILE, RADIAL_ART_DIR, _icons getOrDefault [_label, RADIAL_ICON_GENERIC]]};
    private _angle = -90 + _forEachIndex * 360 / _count;
    private _ix = _cx + _mid * pixelW * cos _angle - _iconW / 2;
    private _iy = _cy + _mid * pixelH * sin _angle - _iconH / 2;
    private _tint = [_faded, [RADIAL_ICON_COLOUR, RADIAL_BAD] select _danger] select _enabled;
    [_group, [_ix, _iy, _iconH], _icon, _tint] call FUNC(drawIcon);
} forEach _items;

// The press itself: a small square on the point.
private _markW = RADIAL_MARK_PX * pixelW * _scale;
private _markH = RADIAL_MARK_PX * pixelH * _scale;
[_group, [(_px - _mx) - _markW / 2, (_py - _my) - _markH / 2, _markW, _markH], RADIAL_ICON_COLOUR, RULE_THIN] call FUNC(drawFrame);

_group setVariable [QGVAR(radialCentre), [_mx + _cx, _my + _cy]];
_group setVariable [QGVAR(radialItems), _items];
_group setVariable [QGVAR(radialContext), _context];
_group setVariable [QGVAR(radialLit), _lit];
_group setVariable [QGVAR(radialName), _name];
_group setVariable [QGVAR(radialIdle), _idle];
_group setVariable [QGVAR(radialHover), -1];
_group setVariable [QGVAR(radialRowH), _rowH];

// THE ONE PRESS, over the whole map and last, so on top: on a segment it runs
// that item (FUNC(radialPick)), on a disabled one nothing, anywhere else it
// closes. The ring's segments are slices, not boxes, so this is one control
// that asks where the mouse is rather than a button a segment.
private _hit = _display ctrlCreate [QGVAR(radialHit), -1, _group];
_hit ctrlSetPosition [0, 0, _mw, _mh];
_hit ctrlCommit 0;
[_hit, {
    params ["_hit"];
    private _group = ctrlParentControlsGroup _hit;
    private _index = [_group] call FUNC(radialPick);
    if (_index < 0) exitWith {[{[] call FUNC(radialClose)}] call CBA_fnc_execNextFrame};
    ((_group getVariable [QGVAR(radialItems), []]) # _index) params ["", "_code", "_enabled", "", "", ["_choices", []], ["_next", -1]];
    if (!_enabled) exitWith {};
    // An item with choices opens them beside its segment (FUNC(radialSub));
    // the choice pressed runs.
    if (_choices isNotEqualTo []) exitWith {[_group, _index] call FUNC(radialSub)};
    [{
        params ["_code", "_context", "_next"];
        if (_next >= 0) exitWith {
            [_context get "map", _context get "screen", _context, _next] call FUNC(radialOpen);
        };
        [] call FUNC(radialClose);
        [_context] call _code;
    }, [_code, _group getVariable [QGVAR(radialContext), createHashMap], _next]] call CBA_fnc_execNextFrame;
}] call FUNC(hotspot);
_hit ctrlAddEventHandler ["MouseMoving", {[_this select 0] call FUNC(radialHover)}];
_hit ctrlAddEventHandler ["MouseHolding", {[_this select 0] call FUNC(radialHover)}];

_group
