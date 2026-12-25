#include "script_component.hpp"
/*
 * Author: YonV
 * A squad's abbreviation for target numbers: the first three letters of the
 * group name, upper case (README D8). A host mod overrides it per group with
 * the group variable tacbft_bft_abbrev.
 *
 * Arguments:
 * 0: Group <GROUP>
 *
 * Return Value:
 * Abbreviation, for example "NMD" <STRING>
 *
 * Example:
 * [group player] call tacbft_bft_fnc_squadAbbrev
 *
 * Public: Yes
 */

params [["_group", grpNull, [grpNull]]];

if (isNull _group) exitWith {TN_ABBREV_FALLBACK};

private _override = _group getVariable [QGVAR(abbrev), ""];
if (_override isNotEqualTo "") exitWith {toUpper _override};

private _letters = (toArray toUpper groupId _group) select {_x >= CHAR_A && _x <= CHAR_Z};
if (_letters isEqualTo []) exitWith {TN_ABBREV_FALLBACK};
toString (_letters select [0, TN_ABBREV_LEN])
