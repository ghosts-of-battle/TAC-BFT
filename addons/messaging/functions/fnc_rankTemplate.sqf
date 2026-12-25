#include "script_component.hpp"
/*
 * Author: YonV
 * Puts a card in its source's place, or takes it away, and picks the card in use
 * again (FUNC(pickTemplate)).
 *
 * Arguments:
 * 0: Template id <STRING>
 * 1: Source, one of CARD_SOURCES <STRING>
 * 2: Template, [["hidden", true]] to switch it off, empty to take the source's
 *    card away <HASHMAP> (optional, default empty)
 *
 * Return Value:
 * Whether the card is offered now <BOOL>
 *
 * Example:
 * ["sitrep", "pac", _template] call tacbft_messaging_fnc_rankTemplate
 *
 * Public: No
 */

params [["_id", "", [""]], ["_source", "", [""]], ["_template", createHashMap, [createHashMap]]];

if (_id isEqualTo "" || {!(_source in CARD_SOURCES)}) exitWith {false};

private _ranks = GVAR(templateRanks) getOrDefault [_id, createHashMap, true];
if (_template isEqualTo createHashMap) then {
    _ranks deleteAt _source;
} else {
    _ranks set [_source, _template];
};

GVAR(templateOrder) pushBackUnique _id;

[_id] call FUNC(pickTemplate)
