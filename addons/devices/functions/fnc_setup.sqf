#include "script_component.hpp"
/*
 * Author: YonV
 * THE FIRST BOOT SETUP (user, 2026-12-12: "as part of the first boot the text
 * scroll, then a prompt to set the preset and a role question"): after the
 * tablet's boot screen, until an answer is saved (PRESET_PROFILE), the role
 * (PRESET_ROLES) over the screen; the unit is the mission's setting
 * (tacbft_devices_unit; user, 2026-12-13). The answer sets the preset
 * (FUNC(setupPick), FUNC(presetApply)) and is never asked again; SETTINGS >
 * SETUP > RESET DEVICE asks again (FUNC(presetReset)).
 *
 * A display of its own over the tablet dialog, so nothing the tablet redraws
 * comes up over it. Closed without an answer (Esc), it asks at the next open.
 *
 * Arguments:
 * 0: The tablet dialog <DISPLAY>
 *
 * Return Value:
 * Shown <BOOL>
 *
 * Example:
 * [_display] call tacbft_devices_fnc_setup
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

if (isNull _display || {!isNil {profileNamespace getVariable PRESET_PROFILE}}) exitWith {false};
private _setup = uiNamespace getVariable [QGVAR(setupDisplay), displayNull];
if (isNull _setup) then {
    _setup = _display createDisplay SETUP_DISPLAY;
    uiNamespace setVariable [QGVAR(setupDisplay), _setup];
};
if (isNull _setup) exitWith {false};
{ctrlDelete _x} forEach allControls _setup;

(_display getVariable [QGVAR(hintArgs), []]) params ["", "", ["_screen", [0, 0, 0, 0]]];
_screen params ["_sx", "_sy", "_sw", "_sh"];
private _group = _setup ctrlCreate [QEGVAR(tacpad,panel), -1];
_group ctrlSetPosition _screen;
_group ctrlCommit 0;
private _body = _setup ctrlCreate [QEGVAR(tacpad,bodyPlain), -1, _group];
_body ctrlSetPosition [0, 0, _sw, _sh];
_body ctrlCommit 0;

([] call EFUNC(tacpad,theme)) params ["", "_ink"];
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _rowH = SETUP_ROW_K * _sh;
private _gap = SETUP_GAP_K * _sh;
private _w = SETUP_W_K * _sw;
private _x0 = (_sw - _w) / 2;
private _rowY = SETUP_TOP_K * _sh;

[_body, [0, 0, _sw, _sh], BOOT_GROUND] call EFUNC(tacpad,drawFill);
[_body, [_x0, _rowY, _w, _rowH], SETUP_TITLE, _ink, TEXT_TITLE, true, "center", true, FONT_MONO_BOLD, true] call EFUNC(tacpad,drawText);
_rowY = _rowY + _rowH;
[_body, [_x0, _rowY, _w, _rowH], SETUP_ROLE, _dim, TEXT_BODY, false, "center", true, FONT_MONO, true] call EFUNC(tacpad,drawText);
_rowY = _rowY + _rowH + _gap;
{
    _x params ["_id", "_name"];
    private _rect = [_x0, _rowY, _w, _rowH];
    [_body, _rect, _ink, RULE_THICK] call EFUNC(tacpad,drawFrame);
    [_body, _rect, _name, _ink, TEXT_TITLE, true, "center", true, "", true] call EFUNC(tacpad,drawText);
    [_body, _rect, compile format ["[%1] call %2", str _id, QFUNC(setupPick)]] call EFUNC(tacpad,drawHit);
    _rowY = _rowY + _rowH + _gap;
} forEach PRESET_ROLES;
[_body, [_x0, _sh - _rowH - _gap, _w, _rowH], SETUP_HINT, _dim, TEXT_LABEL, false, "center", true, "", true] call EFUNC(tacpad,drawText);
true
