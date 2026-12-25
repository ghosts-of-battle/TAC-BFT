#include "script_component.hpp"
/*
 * Author: YonV
 * A date-time group from the mission clock: DDHHMMZ MON YY, the long form,
 * or DDHHMMZ, the short (DESIGN_BFT_UI.md section 14, the DTG amplifier).
 *
 * Arguments:
 * 0: Short <BOOL> (optional, default false)
 *
 * Return Value:
 * DTG <STRING>
 *
 * Example:
 * [] call tacbft_draw_fnc_dtg  // "051430Z DEC 26"
 *
 * Public: No
 */

params [["_short", false, [false]]];

date params ["_year", "_month", "_day", "_hour", "_minute"];
private _months = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];
private _two = {[_this, 2] call CBA_fnc_formatNumber};
private _head = format ["%1%2%3%4", _day call _two, _hour call _two, _minute call _two, TIME_ZONE];
if (_short) exitWith {_head};
format ["%1 %2 %3", _head, _months select ((_month - 1) max 0 min 11), (_year mod 100) call _two]
