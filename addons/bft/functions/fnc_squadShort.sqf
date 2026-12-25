#include "script_component.hpp"
/*
 * Author: YonV
 * A squad's name in four characters for a map label (user, 2026-12-13): its
 * first letters, with the figures of its name kept at the end - "NOMAD" is
 * NOMA, "Alpha 1-2" AL12.
 *
 * Arguments:
 * 0: Squad's name (groupId) <STRING>
 *
 * Return Value:
 * Short name, "" for a name with no letter or figure <STRING>
 *
 * Example:
 * ["Alpha 1-2"] call tacbft_bft_fnc_squadShort
 *
 * Public: Yes
 */

params [["_name", "", [""]]];

private _chars = toArray toUpper _name;
private _figures = (_chars select {_x >= CHAR_0 && _x <= CHAR_9}) select [0, SQUAD_SHORT_FIGURES];
private _letters = (_chars select {_x >= CHAR_A && _x <= CHAR_Z}) select [0, SQUAD_SHORT_LEN - count _figures];
toString (_letters + _figures)
