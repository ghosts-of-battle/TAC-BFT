#include "script_component.hpp"
/*
 * Author: YonV
 * The range table of a gun (docs/new/DESIGN_OS.md 7.0, O35-O37): for each of
 * its charges, one row every TABLE_STEP metres out to where no charge reaches
 * - the low and the high angle's elevation (mils) and time of flight (s), on
 * level ground, standard air. Worked out with ARTY's solver
 * (tacbft_app_arty_fnc_solve), which is ACE's
 * ace_artillerytables_fnc_calculateSolution when ACE is loaded. Kept per gun
 * type and magazines (GVAR(tables)), so a second open costs nothing.
 *
 * Not checked: how long the first open of a long-range gun takes (a solve
 * per charge, per angle, per row).
 *
 * Arguments:
 * 0: The gun <OBJECT>
 *
 * Return Value:
 * [[charge label, muzzle velocity, [[range, low elev, low TOF, high elev,
 *   high TOF], ...]], ...]; -1 where an angle cannot reach <ARRAY>
 *
 * Example:
 * [vehicle player] call tacbft_app_artytables_fnc_table
 *
 * Public: No
 */

params [["_gun", objNull, [objNull]]];

if (isNull _gun) exitWith {[]};
private _key = [typeOf _gun, (_gun magazinesTurret [0]) arrayIntersect (_gun magazinesTurret [0])];
private _cached = GVAR(tables) getOrDefault [str _key, []];
if (_cached isNotEqualTo []) exitWith {_cached};

private _from = getPosASL _gun;
private _dir = getDir _gun;
private _charges = [];
private _reached = false;
for "_range" from TABLE_STEP to TABLE_MAX step TABLE_STEP do {
    private _target = [(_from # 0) + _range * sin _dir, (_from # 1) + _range * cos _dir, _from # 2];
    private _solved = [_gun, _target] call EFUNC(app_arty,solve);
    if (_solved isEqualTo []) exitWith {};
    private _rows = _solved # 3;
    if (_charges isEqualTo []) then {_charges = _rows apply {[_x # 0, _x # 1, []]}};
    private _any = false;
    {
        _x params ["", "", "_low", "_high"];
        _low params ["_lowEl", "_lowTof"];
        _high params ["_highEl", "_highTof"];
        if (_lowEl > 0 || _highEl > 0) then {_any = true};
        ((_charges param [_forEachIndex, ["", 0, []]]) # 2) pushBack [_range, _lowEl, _lowTof, _highEl, _highTof];
    } forEach _rows;
    if (_any) then {_reached = true};
    // Past the last charge's reach: the table ends.
    if (_reached && !_any) exitWith {};
};
// Each charge keeps only the rows it can reach at one angle or the other.
{
    _x set [2, (_x # 2) select {(_x # 1) > 0 || (_x # 3) > 0}];
} forEach _charges;
GVAR(tables) set [str _key, _charges];
_charges
