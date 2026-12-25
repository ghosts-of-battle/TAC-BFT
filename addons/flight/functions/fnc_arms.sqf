#include "script_component.hpp"
/*
 * Author: YonV
 * An aircraft's weapons: the rounds of each kind, and all of them in one word.
 * Flares, smoke and the laser are no weapons. A kind is low at a quarter of the
 * most it has had since the aircraft was last armed, which is kept on this
 * machine: the rounds it was first seen with count as full.
 *
 * Arguments:
 * 0: Aircraft <OBJECT>
 *
 * Return Value:
 * 0: ARMS_GREEN, ARMS_LOW, ARMS_OUT or ARMS_NONE <STRING>
 * 1: [name, rounds, low] per kind <ARRAY>
 *
 * Example:
 * ([_vehicle] call tacbft_flight_fnc_arms) params ["_word", "_rows"]
 *
 * Public: Yes
 */

params [["_vehicle", objNull, [objNull]]];
if (isNull _vehicle) exitWith {[ARMS_NONE, []]};

private _rounds = createHashMap;
private _seats = createHashMap;
private _total = 0;
{
    _x params ["_magazine", ["_turret", [], [[]]], ["_count", 0, [0]]];
    private _name = GVAR(magazineNames) getOrDefaultCall [_magazine, {
        private _cfg = configFile >> "CfgMagazines" >> _magazine;
        private _ammo = getText (_cfg >> "ammo");
        private _kind = toLowerANSI getText (configFile >> "CfgAmmo" >> _ammo >> "simulation");
        if (_ammo isEqualTo "" || {_kind in ARMS_SKIP}) then {""} else {
            private _shown = getText (_cfg >> "displayName");
            // SHORT, SO THE ROUNDS FIT (user, 2026-12-24: "7.62 millimeter
            // minigun belt left door gun ... shorten that down").
            ((toUpper ([_shown, _magazine] select (_shown isEqualTo ""))) splitString " " select {!(_x in ARMS_NAME_DROP)}) joinString " "
        }
    }, true];
    if (_name isEqualTo "") then {continue};
    // EACH GUN ITS OWN (user, 2026-12-24: "There's a left and right minigun
    // that have separate ammos"): a kind per turret, named by its seat when
    // two turrets carry it.
    private _on = _seats getOrDefault [_name, []];
    _on pushBackUnique _turret;
    _seats set [_name, _on];
    _name = str [_name, _turret];
    _rounds set [_name, (_rounds getOrDefault [_name, 0]) + _count];
    _total = _total + _count;
} forEach (magazinesAllTurrets _vehicle);

// More than at the last look is a rearm: what it has now is full.
(_vehicle getVariable [QGVAR(armsFull), [-1, createHashMap]]) params ["_was", "_full"];
if (_total > _was) then {_full = +_rounds};
_vehicle setVariable [QGVAR(armsFull), [_total, _full]];

private _names = keys _full;
_names sort true;
private _rows = _names apply {
    private _left = _rounds getOrDefault [_x, 0];
    (parseSimpleArray _x) params ["_name", "_turret"];
    if (count (_seats getOrDefault [_name, []]) > 1) then {
        private _seat = if (_turret isEqualTo [-1]) then {ARMS_PILOT} else {
            private _words = toUpper getText ([_vehicle, _turret] call BIS_fnc_turretConfig >> "gunnerName") splitString " ";
            // LEFT / RIGHT as L / R, else the seat's first word.
            switch (true) do {
                case ("LEFT" in _words): {ARMS_LEFT};
                case ("RIGHT" in _words): {ARMS_RIGHT};
                default {_words param [0, ""]};
            }
        };
        _name = format ["%1 %2", _name, _seat];
    };
    [_name, _left, _left <= (_full get _x) * ARMS_LOW_K]
};
private _word = switch (true) do {
    case (_rows isEqualTo []): {ARMS_NONE};
    case (_total isEqualTo 0): {ARMS_OUT};
    case ((_rows findIf {_x # 2}) >= 0): {ARMS_LOW};
    default {ARMS_GREEN};
};
[_word, _rows]
