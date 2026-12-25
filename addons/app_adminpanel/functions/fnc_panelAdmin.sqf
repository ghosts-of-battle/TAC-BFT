#include "script_component.hpp"
/*
 * Author: YonV
 * The ADMIN strip on the vanilla map, between SETTINGS and HIDE, for admins:
 * the whole strip opens the admin panel.
 *
 * Arguments:
 * 0: The strip's body <CONTROL>
 * 1: Panel id <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, "admin"] call tacbft_app_adminpanel_fnc_panelAdmin
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_id", "", [""]]];

if (isNull _body) exitWith {};
{ctrlDelete _x} forEach ((allControls (ctrlParent _body)) select {(ctrlParentControlsGroup _x) isEqualTo _body});

(ctrlPosition _body) params ["", "", "_w"];
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _cellH = ([TEXT_BODY] call EFUNC(tacpad,textH)) + 2 * _padY;
private _cellY = _padY * 1.5;
private _rect = [_pad, _cellY, _w - 2 * _pad, _cellH];
private _ink = ["ink"] call EFUNC(tacpad,theme);

[_body, _rect, _ink, RULE_THICK] call EFUNC(tacpad,drawFrame);
[_body, _rect, "ADMIN", _ink, TEXT_BODY, true, "center"] call EFUNC(tacpad,drawText);
[_body, [_pad, 0, _w - _pad, _cellH + 3 * _padY], {[APP_ID, [], true] call EFUNC(tacpad,openApp)}] call EFUNC(tacpad,drawHit);
[_id, 0, (_cellH + 3 * _padY) / HOST_H] call EFUNC(tacpad,fit);
