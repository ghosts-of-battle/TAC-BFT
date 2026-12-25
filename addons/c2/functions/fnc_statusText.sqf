#include "script_component.hpp"
/*
 * Author: YonV
 * The word for a board status, from the one table (STATUS_WORDS, STATUS_SHORT
 * in script_component.hpp), so the words change without the logic.
 *
 * Arguments:
 * 0: Status <STRING>
 * 1: The short word, for a narrow cell <BOOL> (optional, default false)
 *
 * Return Value:
 * Word, "" for no status <STRING>
 *
 * Example:
 * ["enroute", true] call tacbft_c2_fnc_statusText  // "EN RTE"
 *
 * Public: No
 */

params [["_status", "", [""]], ["_short", false, [false]]];

(createHashMapFromArray ([STATUS_WORDS, STATUS_SHORT] select _short)) getOrDefault [_status, toUpper _status]
