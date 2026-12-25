#include "script_component.hpp"
/*
 * Author: YonV
 * VEHICLE STATUS: the vehicle tablet's own app (user, 2026-10-19: "there
 * should be a vehicle status app only on the vehicle term"). One page for the
 * vehicle the tablet was opened from:
 *
 *   DAMAGE + FUEL              every part group green / amber / red, the tank
 *                              and a rough range on it
 *   AMMUNITION + COUNTERMEAS.  turret by turret and weapon by weapon, rounds
 *                              and magazines; smoke and flares apart
 *   CREW + APS + VOICE NETS    who sits where (ON BOARD's own read), the APS
 *                              charges and holds, the voice nets aboard
 *
 * Over them a strip: the vehicle's callsign and type (the type only when the
 * callsign is not already it), speed and engine.
 *
 * NOTHING SQUEEZED (user, 2026-12-24, flight tablet: "the vehicle status
 * screen is still too squished up"): rows are a text line plus air, the three
 * columns as wide as their words (FUNC(vehicleMeasure)) - side by side where
 * they fit, under each other in the side pane - and the page scrolls when it
 * is taller than its pane, kept where it was over the timer's redraw.
 *
 * ONLY ON THE VEHICLE TABLET. It is registered with the shell when the vehicle
 * tablet opens and taken out when it closes (FUNC(onLoad), FUNC(onUnload)), so
 * no other host has it to offer - no tile, no F-key, no place in the arrows'
 * ring. Read-only: it shows what the engine and the owning systems already
 * know, and changes nothing.
 *
 * REFRESHED ON A TIMER ONLY WHILE OPEN: a CBA loop that redraws through the
 * shell every VEHICLE_APP_TICK seconds, holds while the cursor is on the page
 * (tacbft_tacpad_fnc_appIdle) and removes itself the moment the page is no
 * longer the open app. STARTED ONCE, NOT ON EVERY DRAW: the loop's own redraw
 * comes back through here, and a fresh CBA handler runs on the very next
 * frame - restarting it per draw turned the two-second tick into a redraw
 * every frame. Its handle is GVAR(vehiclePFH), in missionNamespace, so a
 * mission that ends with the page open leaves no stale handle behind.
 *
 * Arguments (app handler):
 * 0: The host display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["vehicle", [], true] call tacbft_tacpad_fnc_openApp
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];
if (isNull _display) exitWith {};

private _vehicle = GVAR(vehicle);
private _columns = [_vehicle] call FUNC(vehicleLines);

// A ROW IS ITS TEXT LINE PLUS AIR (VEHICLE_ROW_H): on the flight frame's
// short screen the old share-of-the-host row was shorter than its words.
private _rowH = VEHICLE_ROW_H;
private _rowFraction = _rowH / HOST_H;

// ASKED HEIGHT, for the native map only (a device host gives the app its whole
// pane): the longest column, in rows, never taller than the map area.
private _units = 0;
{
    private _columnUnits = 0;
    {
        _columnUnits = _columnUnits + (switch (_x select 0) do {
            case "head": {VEHICLE_HEAD_ROWS};
            case "gap": {VEHICLE_GAP_ROWS};
            default {1};
        });
    } forEach _x;
    _units = _units max _columnUnits;
} forEach _columns;

// WHERE IT WAS SCROLLED, kept over the timer's redraw (the old body goes with
// the old frame).
private _oldBody = uiNamespace getVariable [QGVAR(vehicleBody), controlNull];
private _scrollAt = if (isNull _oldBody) then {0} else {((ctrlScrollValues _oldBody) param [0, 0]) max 0};

([_display, VEHICLE_APP_TITLE, VEHICLE_APP_W, ((_units + VEHICLE_APP_SPARE_ROWS) * _rowFraction) min 1, true] call EFUNC(tacpad,appFrame)) params ["", "_body"];
if (isNull _body) exitWith {};
uiNamespace setVariable [QGVAR(vehicleBody), _body];

([] call EFUNC(tacpad,theme)) params ["", "_ink", "_accent", "_line"];
private _muted = ["muted"] call EFUNC(tacpad,theme);

(ctrlPosition _body) params ["", "", "_w", "_h"];
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;

// THE COLUMNS, MEASURED (FUNC(vehicleMeasure)), and laid out in bands: side by
// side while their words fit the width, the next one under the band when it
// does not, the spare width shared out by need. Answers the placings
// [index, x, y, w, h] from _top and how tall they stand.
private _measures = _columns apply {[_body, _x] call FUNC(vehicleMeasure)};
private _fnc_layout = {
    params ["_width", "_top"];
    private _bands = [];
    private _band = [];
    private _used = 0;
    {
        private _need = (_x select 0) min _width;
        if (_band isNotEqualTo [] && {_used + _need > _width}) then {
            _bands pushBack _band;
            _band = [];
            _used = 0;
        };
        _band pushBack _forEachIndex;
        _used = _used + _need;
    } forEach _measures;
    if (_band isNotEqualTo []) then {_bands pushBack _band};

    private _placed = [];
    private _y = _top;
    {
        private _needs = _x apply {((_measures select _x) select 0) min _width};
        private _sum = 0;
        {_sum = _sum + _x} forEach _needs;
        private _tall = 0;
        private _cx = 0;
        {
            private _cw = [_width / count _needs, _width * (_needs select _forEachIndex) / _sum] select (_sum > 0);
            private _ch = (_measures select _x) select 1;
            _placed pushBack [_x, _cx, _y, _cw, _ch];
            _cx = _cx + _cw;
            _tall = _tall max _ch;
        } forEach _x;
        _y = _y + _tall + _rowH * VEHICLE_BAND_GAP_ROWS;
    } forEach _bands;
    [_placed, _y - _top]
};

// ---------------------------------------------------------------- strip ----
private _name = [_vehicle] call FUNC(vehicleName);
private _type = if (isNull _vehicle) then {"NO VEHICLE"} else {toUpper getText (configOf _vehicle >> "displayName")};
private _state = switch (true) do {
    case (isNull _vehicle): {""};
    case (!alive _vehicle): {"DESTROYED"};
    default {
        format ["%1 KM/H  %2  ENGINE %3", round abs speed _vehicle, MIDDOT, ["OFF", "ON"] select (isEngineOn _vehicle)]
    };
};
private _title = [format ["%1  %2  %3", _name, MIDDOT, _type], _type] select (_name isEqualTo _type || _name isEqualTo "");
private _dead = !isNull _vehicle && {!alive _vehicle};

// MEASURED, AT THE ONE SIZE (user, 2026-12-24): the callsign and type on one
// line when they fit, else the callsign over the type; the speed after the
// last of them when it fits beside it, else on a line of its own.
private _inner = _w - 2 * _pad;
private _titles = [[_title], [_name, _type]] select (_title isNotEqualTo _type && {([_title, true] call EFUNC(tacpad,textWidth)) > _inner});
private _stateW = ([_state, true] call EFUNC(tacpad,textWidth)) + ([0, 2 * _pad] select _dead);
private _lastW = [_titles select -1, true] call EFUNC(tacpad,textWidth);
private _stateOwn = _state isNotEqualTo "" && {_lastW + _pad + _stateW > _inner};
private _y = _padY;
{
    private _room = [_inner, _inner - _pad - _stateW] select (_forEachIndex isEqualTo (count _titles - 1) && !_stateOwn && _state isNotEqualTo "");
    [_body, [_pad, _y, _room, _rowH], _x, _ink, VEHICLE_TEXT_STRIP, true, "left", false, "", false] call EFUNC(tacpad,drawText);
    if (_forEachIndex < count _titles - 1 || _stateOwn) then {_y = _y + _rowH};
} forEach _titles;

// DESTROYED is the inverted block, as every red on the page is - the accent is
// not red on every scheme, so the fill and the word carry it, not the hue.
private _stateRect = [_w - _pad - _stateW, _y, _stateW, _rowH];
private _stateInk = _muted;
if (_dead) then {
    _stateInk = ["ground"] call EFUNC(tacpad,theme);
    private _blockH = _rowH * VEHICLE_BLOCK_ROW;
    [_body, [_stateRect select 0, _y + (_rowH - _blockH) * 0.5, _stateRect select 2, _blockH], _accent] call EFUNC(tacpad,drawFill);
    _stateRect set [2, (_stateRect select 2) - _pad];
};
[_body, _stateRect, _state, _stateInk, VEHICLE_TEXT_ROW, true, "right", false, "", false] call EFUNC(tacpad,drawText);
private _top = _y + _rowH + _padY;
[_body, [0, _top, _w, RULE_THICK * pixelH], _ink] call EFUNC(tacpad,drawFill);
_top = _top + RULE_THICK * pixelH + _padY;

// -------------------------------------------------------------- columns ----
// TALLER THAN THE PANE, IT SCROLLS: laid out again clear of the scroll bar.
([_w, _top] call _fnc_layout) params ["_placed", "_tall"];
if (_top + _tall > _h) then {
    ([_w - ([] call EFUNC(tacpad,scrollW)), _top] call _fnc_layout) params ["_again", "_againTall"];
    _placed = _again;
    _tall = _againTall;
};
{
    _x params ["_index", "_cx", "_cy", "_cw", "_ch"];
    if (_cx > 0) then {
        [_body, [_cx, _cy, RULE_THIN * pixelW, _ch], _line] call EFUNC(tacpad,drawFill);
    };
    // Room for every line: the page scrolls, nothing is counted away.
    [_body, [_cx, _cy, _cw, _cy + _ch + _rowH], _columns select _index, _measures select _index] call FUNC(vehicleColumn);
} forEach _placed;

// Back to where it was scrolled - now, and again once the engine has measured
// the new content.
if (_scrollAt > 0) then {
    _body ctrlSetScrollValues [_scrollAt, -1];
    [{
        params ["_body", "_at"];
        if (!isNull _body) then {_body ctrlSetScrollValues [_at, -1]};
    }, [_body, _scrollAt]] call CBA_fnc_execNextFrame;
};

// ------------------------------------------------------------- the timer ----
// Once: a close and reopen inside one tick finds the loop still running and
// it simply carries on.
if (GVAR(vehiclePFH) < 0) then {
    GVAR(vehiclePFH) = [{
        params ["", "_handle"];

        if !([VEHICLE_APP] call EFUNC(tacpad,appAlive)) exitWith {
            [_handle] call CBA_fnc_removePerFrameHandler;
            GVAR(vehiclePFH) = -1;
        };

        if !([] call EFUNC(tacpad,appIdle)) exitWith {};
        [VEHICLE_APP] call EFUNC(tacpad,openApp);
    }, VEHICLE_APP_TICK, []] call CBA_fnc_addPerFrameHandler;
};
