#include "script_component.hpp"
/*
 * Author: YonV
 * SETTINGS > ADMIN > ADMINS (user, 2026-12-20: the message card editor is gone,
 * the ADMINS page stays). Listed for admins only.
 *
 * Arguments:
 * 0: Settings body <CONTROL>
 * 1: The page's room [x, y, w, h] <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _rect] call tacbft_app_admin_fnc_page
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_rect", [0, 0, 0, 0], [[]], 4]];

if (isNull _body) exitWith {};
_rect params ["_x0", "_y0", "_w", "_h"];

private _padY = PAD * HOST_H;
[_body, [_x0, _y0 + _padY, _w, _h - _padY]] call FUNC(pageAdmins);
