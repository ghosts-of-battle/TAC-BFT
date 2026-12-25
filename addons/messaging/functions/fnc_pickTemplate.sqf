#include "script_component.hpp"
/*
 * Author: YonV
 * Works out which card of an id is in use: the highest source that counts
 * (FUNC(templateSources)). A card switched off, or a mission card while the
 * setting is not CUSTOM, leaves every list; messages already sent on it still
 * draw.
 *
 * Arguments:
 * 0: Template id <STRING>
 *
 * Return Value:
 * Whether the card is offered now <BOOL>
 *
 * Example:
 * ["sitrep"] call tacbft_messaging_fnc_pickTemplate
 *
 * Public: No
 */

params [["_id", "", [""]]];

private _ranks = GVAR(templateRanks) getOrDefault [_id, createHashMap];
private _there = [_id] call FUNC(templateSources);
reverse _there;
private _rest = (CARD_SOURCES select {_x in _ranks}) - _there;
private _drawn = (_there + _rest) select {!((_ranks get _x) getOrDefault ["hidden", false])};
private _shown = _there isNotEqualTo [] && {_drawn isNotEqualTo []} && {(_there # 0) isEqualTo (_drawn # 0)};

if (_drawn isEqualTo []) then {
    GVAR(templates) deleteAt _id;
} else {
    GVAR(templates) set [_id, _ranks get (_drawn # 0)];
};

// In the order the cards first came, so a card switched back on keeps its place.
if (_shown isNotEqualTo (_id in GVAR(templateIds))) then {
    GVAR(templateIds) = GVAR(templateOrder) select {
        (_x in GVAR(templateIds) && _x isNotEqualTo _id) || (_shown && _x isEqualTo _id)
    };
};

// One RPT line for every card that stands over another, the next frame.
if (count _there > 1) then {
    if (GVAR(templatesOver) isEqualTo []) then {
        [{
            private _over = GVAR(templatesOver);
            GVAR(templatesOver) = [];
            private _overText = _over joinString ", ";
            INFO_2("%1 template(s) stand over another of the same id: %2",count _over,_overText);
        }] call CBA_fnc_execNextFrame;
    };
    GVAR(templatesOver) pushBackUnique format ["%1 (%2)", _id, _there # 0];
};

_shown
