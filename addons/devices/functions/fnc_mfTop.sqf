#include "script_component.hpp"
/*
 * Author: YonV
 * The crosshair, top left, on the tablet's map: a press puts you in
 * the middle and keeps you there (FUNC(mfFollowSet)). Lit while it does; moving the
 * map yourself lets go. Left of it the compass needle, pointing north from where
 * you face (tacbft_tacpad_fnc_compass; user, 2026-12-24: "just a simple arrow,
 * no big box"; the heading is in the top bar, FUNC(tabletBar)); between them
 * ACE, your own ACE report (MY STATUS).
 *
 * Arguments:
 * 0: The tablet dialog <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] call tacbft_devices_fnc_mfTop
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

if (isNull _display || {!(_display getVariable [QGVAR(mapFirst), false])}) exitWith {};
([_display] call FUNC(mfUnit)) params ["_uw", "_uh"];
((_display getVariable [QGVAR(rows), createHashMap]) getOrDefault ["map", [0, 0, 0, 0]]) params ["_mx", "_my"];

private _ground = +(["ground"] call EFUNC(tacpad,theme));
_ground set [3, 1];
private _ink = ["ink"] call EFUNC(tacpad,theme);
([] call EFUNC(tacpad,compassSize)) params ["_compassW", "_compassH"];
private _compass = [_display, "compass", [_mx + MF_EDGE_U * _uw, _my + MF_EDGE_U * _uh, _compassW, _compassH]] call FUNC(mfFloat);
[_compass, [0, 0]] call EFUNC(tacpad,compass);
private _compassStep = _compassW + MF_GAP_U * _uw;
// ACE, YOUR OWN ACE REPORT, between the compass and the crosshair (user,
// 2026-12-24: "put it between the compass and the center ... do his own ACE
// report"): MY STATUS.
private _aceRect = [0, 0, MF_CENTRE_U * _uw, MF_CENTRE_U * _uh];
private _ace = [_display, "ace", [_mx + MF_EDGE_U * _uw + _compassStep, _my + MF_EDGE_U * _uh, _aceRect # 2, _aceRect # 3]] call FUNC(mfFloat);
[_ace, _aceRect, _ground] call EFUNC(tacpad,drawFill);
[_ace, _aceRect, _ink, RULE_THICK] call EFUNC(tacpad,drawFrame);
[_ace, _aceRect, MF_ACE_WORD, _ink, TEXT_BODY, true, "center"] call EFUNC(tacpad,drawText);
[_ace, _aceRect, {[TABLET_STATUS_APP, [], true] call EFUNC(tacpad,openApp)}] call EFUNC(tacpad,drawHit);
_compassStep = _compassStep + (MF_CENTRE_U + MF_GAP_U) * _uw;
// What stands right of them and under them (FUNC(mfLayer), FUNC(mfDetails)).
_display setVariable [QGVAR(mfCompassW), _compassStep];
_display setVariable [QGVAR(mfTopH), _compassH max (MF_CENTRE_U * _uh)];

private _rect = [0, 0, MF_CENTRE_U * _uw, MF_CENTRE_U * _uh];
private _body = [_display, "top", [_mx + MF_EDGE_U * _uw + _compassStep, _my + MF_EDGE_U * _uh, _rect # 2, _rect # 3]] call FUNC(mfFloat);
private _on = profileNamespace getVariable [MF_FOLLOW_PROFILE, true];
[_body, _rect, [_ground, _ink] select _on] call EFUNC(tacpad,drawFill);
[_body, _rect, _ink, RULE_THICK] call EFUNC(tacpad,drawFrame);
private _iconH = MF_CENTRE_K * (_rect # 3);
private _iconW = _iconH * pixelW / pixelH;
[_body, [((_rect # 2) - _iconW) / 2, ((_rect # 3) - _iconH) / 2, _iconH], MF_CENTRE_TEX, [_ink, _ground] select _on] call EFUNC(tacpad,drawIcon);
[_body, _rect, {[true] call FUNC(mfFollowSet)}] call EFUNC(tacpad,drawHit);
