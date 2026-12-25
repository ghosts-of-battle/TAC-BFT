#include "script_component.hpp"
/*
 * Author: YonV
 * The tablet's device bar (docs/DESIGN_TABLET.md, "Layout"; docs/
 * layout-cursor-strip): TAC//APP, the heading, "GRID <easting> <northing>" and
 * callsign . group on the left; the date-time group in the middle; the GPS
 * and LINK pills and the gauges right of it; the
 * device, MENU and PAC right-aligned beside ESC CLOSES, the last three in the
 * accent (art/images/tablet_screen.png). The vehicle tablet's device reads
 * "VEHICLE . <vehicle callsign>" (FUNC(vehicleName)).
 *
 * Redrawn only when one of those has changed - the key is the line itself.
 *
 * Arguments:
 * 0: The bar's body <CONTROL>
 * 1: The rows' last drawn keys <HASHMAP>
 *
 * Return Value:
 * Redrawn <BOOL>
 *
 * Example:
 * [_body, _keys] call tacbft_devices_fnc_tabletBar
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_keys", createHashMap, [createHashMap]]];
if (isNull _body) exitWith {false};

private _device = (createHashMapFromArray DEVICE_NAMES) getOrDefault [GVAR(device), toUpper GVAR(device)];
if (GVAR(device) isEqualTo VEHICLE_DEVICE && {!isNull GVAR(vehicle)}) then {
    _device = format ["%1 %2 %3", _device, MIDDOT, [GVAR(vehicle)] call FUNC(vehicleName)];
};

// THE FACTS ARE EVERY DEVICE'S (FUNC(deviceFacts)): time, the grid (8
// or 10 figures), who,
// the custom-channel gauge.
private _f = [] call FUNC(deviceFacts);
private _gridText = _f get "grid";
// THE DATE-TIME GROUP IN THE MIDDLE (user, 2026-10-30: "move time to center";
// docs/layout-cursor-strip, 2026-12-04: the full group, not the bare clock):
// heading, the grid and who to its left; the link pill, the
// channels, nav and battery to its right.
private _clock = _f get "dtg";
private _link = if (isNil QEFUNC(bft,linkState)) then {[]} else {([] call EFUNC(bft,linkState)) select 1};
// THE HEADING IS WRITTEN IN PLACE, every tick, and is not part of the bar's
// key: it changes with every step, and a bar redrawn that often loses the
// presses on MENU and PAC.
private _hdg = format ["HDG %1%2", _f get "heading", toString [HDG_DEGREE_SIGN]];
private _hdgCtrl = _body getVariable [QGVAR(barHdg), controlNull];
// Three spaces between facts, not six: with the clock in the middle each
// block has a third of the bar, and the wide gaps wrapped the facts under
// it (user, 2026-10-31: "wrapping?").
private _left = format ["GRID %1   %2", _gridText, _f get "who"];
// The battery first, so a short room cuts the channels, never it (user,
// 2026-12-24: "there should be a power indicator somewhere in the tablet").
private _right = [_f getOrDefault ["batt", ""], _f get "channels", _f getOrDefault ["nav", ""]] select {_x isNotEqualTo ""} joinString "   ";

// THE PAC BUTTON (user, 2026-11-01: "make pac a button between menu and esc
// closes"): wherever the PAC app is there, as the PAC tile it stands in for.
private _pac = TABLET_PAC_APP in (missionNamespace getVariable [QEGVAR(tacpad,appHandlers), createHashMap]);

// MY STATUS, wherever tacbft_app_squad is there.
private _status = TABLET_STATUS_APP in EGVAR(tacpad,appHandlers);
// SQUAD, wherever tacbft_app_squad is there and on (user, 2026-12-22: "a button
// up top and not an app").
private _squad = TABLET_SQUAD_APP in EGVAR(tacpad,appHandlers) && {[TABLET_SQUAD_APP] call EFUNC(tacpad,appAllowed)};

// ADMIN, for admins only, wherever tacbft_app_adminpanel is there and on
// (user, 2026-12-20: "a button on the top bar and not an app"; "only admins
// see the button"). Its own check: on, and this player an admin.
private _admin = TABLET_ADMIN_APP in EGVAR(tacpad,appHandlers) && {[TABLET_ADMIN_APP] call EFUNC(tacpad,appAllowed)};

private _text = +(["barText"] call EFUNC(tacpad,theme));
_text set [3, 1];
private _key = str [_clock, _left, _right, _device, _pac, _status, _squad, _admin, _link];
if (_key isEqualTo (_keys getOrDefault ["bar", ""]) && {!isNull _hdgCtrl}) exitWith {
    if (_hdg isNotEqualTo (_body getVariable [QGVAR(barHdgText), ""])) then {
        _body setVariable [QGVAR(barHdgText), _hdg];
        [_hdgCtrl, _hdg, _text, TEXT_BODY, true, "left", false, FONT_MONO, true] call EFUNC(tacpad,retext);
    };
    false
};
_keys set ["bar", _key];

{ctrlDelete _x} forEach (allControls (ctrlParent _body) select {(ctrlParentControlsGroup _x) isEqualTo _body});

(ctrlPosition _body) params ["", "", "_w", "_h"];
private _pad = _w * TABLET_GAP / TABLET_DESIGN_W;
private _brandW = _w * TABLET_BAR_BRAND_W;
private _escW = _w * TABLET_BAR_ESC_W;
private _menuW = _w * TABLET_BAR_MENU_W;
private _deviceW = _w * TABLET_BAR_DEVICE_W;
private _clockW = _w * TABLET_BAR_CLOCK_W;
private _pacW = _w * TABLET_BAR_PAC_W;
// The device's name and MENU stand left of PAC by its width and a gap.
private _pacRoom = [0, _pacW + _pad] select _pac;
private _accent = ["accent"] call EFUNC(tacpad,theme);
private _hdgW = _w * TABLET_BAR_HDG_W;
private _pillW = _w * TABLET_BAR_PILL_W;

[_body, [_pad, 0, _brandW, _h], DEVICE_BRAND, _accent, TEXT_BODY, true] call EFUNC(tacpad,drawText);
// The facts are numbers - time, grid, battery: the monospace. The left block
// runs from the brand to the clock, the right block from the clock to the
// device's name.
private _clockX = (_w - _clockW) * 0.5;
private _rightX = _clockX + _clockW + _pad;
private _deviceX = _w - _escW - _pacRoom - _menuW - _deviceW - 3 * _pad;
private _leftX = _pad + _brandW + _hdgW;
_body setVariable [QGVAR(barHdg), [_body, [_pad + _brandW, 0, _hdgW, _h], _hdg, _text, TEXT_BODY, true, "left", false, FONT_MONO, true] call EFUNC(tacpad,drawText)];
_body setVariable [QGVAR(barHdgText), _hdg];
[_body, [_leftX, 0, _clockX - _leftX - _pad, _h], _left, _text, TEXT_BODY, true, "left", false, FONT_MONO, true] call EFUNC(tacpad,drawText);
[_body, [_clockX, 0, _clockW, _h], _clock, _text, TEXT_BODY, true, "center", false, FONT_MONO, true] call EFUNC(tacpad,drawText);
// THE PILL: LINK in the BFT link's colour.
private _pillY = _h * (1 - TABLET_BAR_PILL_H) * 0.5;
private _pillH = _h * TABLET_BAR_PILL_H;
{
    _x params ["_label", "_colour"];
    if (_colour isEqualTo []) then {continue};
    private _fill = [_colour # 0, _colour # 1, _colour # 2, 1];
    [_body, [_rightX, _pillY, _pillW, _pillH], _fill] call EFUNC(tacpad,drawFill);
    [_body, [_rightX, _pillY, _pillW, _pillH], _label, PILL_INK, TEXT_BODY, true, "center", false, "", true] call EFUNC(tacpad,drawText);
    _rightX = _rightX + _pillW + _pad;
} forEach [
    ["LINK", _link]
];
// The device's name first, right-aligned in its box; the channels, nav and
// battery then have everything from the pills to the name. Held to the gap
// between the pills and the name's box, they were squeezed into a sliver and
// wrapped a letter to a line (user, 2026-12-05: the "B A -" beside LINK).
private _deviceCtrl = [_body, [_deviceX, 0, _deviceW, _h], _device, _text, TEXT_BODY, true, "right"] call EFUNC(tacpad,drawText);
private _rightEnd = _deviceX + _deviceW - (ctrlTextWidth _deviceCtrl) - 2 * _pad;
// ADMIN, SQUAD, MY STATUS RUN RIGHT FROM THE PILL (user, 2026-12-24 screenshot:
// ADMIN over LINK): laid from the device name leftwards they ran back over the
// pill on a long vehicle name. From the pill they cannot reach it; one that
// would run into the name is left out.
{
    _x params ["_on", "_width", "_word", "_app"];
    if (!_on) then {continue};
    private _bw = _w * _width;
    if (_rightX + _bw > _rightEnd) then {continue};
    private _rect = [_rightX, 0, _bw, _h];
    [_body, _rect, _word, _accent, TEXT_BODY, true, "center"] call EFUNC(tacpad,drawText);
    private _hit = [_body, _rect, {[(_this # 0) getVariable [QGVAR(barApp), ""], [], true] call EFUNC(tacpad,openApp)}] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(barApp), _app];
    _rightX = _rightX + _bw + _pad;
} forEach [
    [_admin, TABLET_BAR_ADMIN_W, TABLET_BAR_ADMIN, TABLET_ADMIN_APP],
    [_squad, TABLET_BAR_SQUAD_W, TABLET_BAR_SQUAD, TABLET_SQUAD_APP],
    [_status, TABLET_BAR_STATUS_W, TABLET_BAR_STATUS, TABLET_STATUS_APP]
];
[_body, [_rightX, 0, (_rightEnd - _rightX) max 0, _h], _right, _text, TEXT_BODY, true, "left", false, FONT_MONO, true] call EFUNC(tacpad,drawText);
// MENU: every app and the settings, one press (user, 2026-10-30: "add a menu
// icon to get to each app and settings").
private _menuRect = [_w - _escW - _pacRoom - _menuW - 2 * _pad, 0, _menuW, _h];
[_body, _menuRect, TABLET_BAR_MENU, _accent, TEXT_BODY, true, "right"] call EFUNC(tacpad,drawText);
[_body, _menuRect, {[TABLET_MENU_APP, [], true] call EFUNC(tacpad,openApp)}] call EFUNC(tacpad,drawHit);
// PAC: the app the map's PAC tile opens, the same way (user, 2026-11-01).
if (_pac) then {
    private _pacRect = [_w - _escW - _pacW - 2 * _pad, 0, _pacW, _h];
    [_body, _pacRect, TABLET_BAR_PAC, _accent, TEXT_BODY, true, "right"] call EFUNC(tacpad,drawText);
    [_body, _pacRect, {[TABLET_PAC_APP, [], true] call EFUNC(tacpad,openApp)}] call EFUNC(tacpad,drawHit);
};
[_body, [_w - _escW - _pad, 0, _escW, _h], "ESC CLOSES", _accent, TEXT_BODY, false, "right"] call EFUNC(tacpad,drawText);

true
