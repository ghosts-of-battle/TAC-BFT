#include "script_component.hpp"
/*
 * Author: YonV
 * The ATAK's NAV: the walking devices' NAV page, reused whole
 * (tacbft_devices_fnc_navPageView) - the NAV TO target, its range and bearing
 * from you, an intercept on a moving one, what was selected last and the
 * nearest hostile marks. Drawn again on the screen's tick while it is open
 * (FUNC(screenTick)). The target is set on the map (MAP TOOLS, ROUTES).
 *
 * Arguments:
 * 0: The panel's body <CONTROL>
 * 1: Width <NUMBER>
 * 2: Height <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _w, _h] call tacbft_atak_fnc_navDraw
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_h", 0, [0]]];

if (isNull _body) exitWith {};
private _display = ctrlParent _body;
([_display getVariable [QGVAR(rect), [0, 0, 0, 0]]] call FUNC(unit)) params ["_ux", "_uy"];
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _lineH = [TEXT_BODY] call EFUNC(tacpad,textH);
private _padX = PANEL_PAD_U * _ux;
private _padY = PANEL_PAD_U * _uy;

private _lines = if (isNil QEFUNC(devices,navPageView)) then {[]} else {
    ["", floor ((_h - 2 * _padY) / _lineH), 0, _ink, _dim] call EFUNC(devices,navPageView)
};
if (isNil "_lines" || {!(_lines isEqualType [])} || {_lines isEqualTo []}) exitWith {
    [_body, [_padX, _padY, _w - 2 * _padX, _lineH], WORD_NONE, _dim, TEXT_BODY] call EFUNC(tacpad,drawText);
};

private _text = _display ctrlCreate [QEGVAR(tacpad,label), -1, _body];
_text ctrlSetPosition [_padX, _padY, _w - 2 * _padX, (count _lines) * _lineH + _padY];
_text ctrlSetFontHeight ([] call EFUNC(tacpad,fontH));
_text ctrlSetStructuredText parseText (_lines joinString "<br/>");
_text ctrlCommit 0;
