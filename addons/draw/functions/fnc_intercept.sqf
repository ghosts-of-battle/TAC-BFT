#include "script_component.hpp"
/*
 * Author: YonV
 * Where to meet a moving NAV target (user, 2026-12-24: the heading and time to
 * meet it, not just range and bearing). The target's ground velocity held
 * steady; you at your own speed now, never under INTERCEPT_OWN_MIN (a man
 * standing still still has legs). Solves |D + V t| = s t for the first t > 0.
 *
 * Only a unit or vehicle moving faster than INTERCEPT_TARGET_MIN has an
 * intercept; a point, or a target standing still, is a plain NAV leg.
 *
 * Arguments:
 * 0: NAV target: unit or position <OBJECT, ARRAY>
 *
 * Return Value:
 * [] for no moving target, else
 * 0: Where you meet, [x, y]; [] when you cannot catch it <ARRAY>
 * 1: Seconds to it, -1 when you cannot <NUMBER>
 *
 * Example:
 * ([GVAR(navTo)] call tacbft_draw_fnc_intercept) params [["_meet", []], ["_secs", -1]]
 *
 * Public: No
 */

params [["_target", [], [objNull, []]]];

if !(_target isEqualType objNull) exitWith {[]};
if (isNull _target || {!alive _target}) exitWith {[]};
private _vehicle = vehicle _target;
private _v = velocity _vehicle;
_v = [_v select 0, _v select 1, 0];
if ((vectorMagnitude _v) < INTERCEPT_TARGET_MIN) exitWith {[]};

private _unit = call CBA_fnc_currentUnit;
private _mine = velocity (vehicle _unit);
private _s = (vectorMagnitude [_mine select 0, _mine select 1, 0]) max INTERCEPT_OWN_MIN;

private _me = getPosASL _unit;
private _at = getPosASL _vehicle;
private _d = [(_at select 0) - (_me select 0), (_at select 1) - (_me select 1), 0];

// a t^2 + b t + c = 0
private _a = (_v vectorDotProduct _v) - _s * _s;
private _b = 2 * (_d vectorDotProduct _v);
private _c = _d vectorDotProduct _d;

private _t = -1;
if (abs _a < INTERCEPT_EPSILON) then {
    if (_b < 0) then {_t = -_c / _b};
} else {
    private _disc = _b * _b - 4 * _a * _c;
    if (_disc >= 0) then {
        private _root = sqrt _disc;
        private _times = [(-_b - _root) / (2 * _a), (-_b + _root) / (2 * _a)] select {_x > 0};
        if (_times isNotEqualTo []) then {_t = selectMin _times};
    };
};

if (_t < 0) exitWith {[[], -1]};

private _meet = _d vectorAdd (_v vectorMultiply _t);
[[(_me select 0) + (_meet select 0), (_me select 1) + (_meet select 1)], _t]
