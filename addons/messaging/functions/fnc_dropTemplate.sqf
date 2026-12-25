#include "script_component.hpp"
/*
 * Author: YonV
 * Takes a source's card away; the next one below it is in use again.
 *
 * Arguments:
 * 0: Template id <STRING>
 * 1: Source, one of CARD_SOURCES <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["sitrep", "pac"] call tacbft_messaging_fnc_dropTemplate
 *
 * Public: Yes
 */

params [["_id", "", [""]], ["_source", "", [""]]];

if (_id in GVAR(templateRanks)) then {
    [_id, _source] call FUNC(rankTemplate);
};
