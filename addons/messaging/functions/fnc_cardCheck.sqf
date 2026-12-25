#include "script_component.hpp"
/*
 * Author: YonV
 * Checks a card and cleans it: a mission card (cards.hpp, FUNC(loadTemplates)), on
 * every machine. The cleaned card has no source, builtin or starter option;
 * the caller sets its source.
 *
 * Arguments:
 * 0: Card [id, title, short, lines, options], as FUNC(registerTemplate) takes
 *    it <ARRAY>
 *
 * Return Value:
 * 0: What is wrong, "" when it is good <STRING>
 * 1: The card, cleaned <ARRAY>
 *
 * Example:
 * ([_card] call tacbft_messaging_fnc_cardCheck) params ["_why", "_clean"]
 *
 * Public: Yes
 */

params [["_card", [], [[]]]];
_card params [["_id", "", [""]], ["_title", "", [""]], ["_short", "", [""]], ["_lines", [], [[]]], ["_options", [], [[]]]];

_options = _options select {
    _x isEqualType [] && {count _x isEqualTo 2} && {(_x # 0) isEqualType ""} && {!((_x # 0) in ["source", "builtin", "starter"])}
};
private _hidden = ["hidden", true] in _options;
private _clean = [toLower _id, trim _title, trim _short, _lines, _options];

private _why = switch (true) do {
    case !(_id regexMatch CARD_ID_PATTERN): {"THE ID TAKES LETTERS, NUMBERS AND _"};
    case (_hidden): {""};
    case (trim _title isEqualTo ""): {"THE TEMPLATE NEEDS A TITLE"};
    // An answer may be the word alone, as ROGER is.
    case (_lines isEqualTo [] && {!(["kind", KIND_REPLY] in _options)}): {"THE TEMPLATE NEEDS A LINE"};
    case (count _lines > CARD_LINES_MAX): {format ["AT MOST %1 LINES", CARD_LINES_MAX]};
    default {
        private _bad = _lines findIf {
            !(_x isEqualTypeParams ["", "", []])
            || {(_x # 2) isEqualTo []}
            || {count (_x # 2) > CARD_FIELDS_MAX}
            || {(_x # 2) findIf {!(_x isEqualType []) || {count _x < 3} || {!((_x # 2) in FIELD_TYPES)}} >= 0}
        };
        if (_bad >= 0) exitWith {format ["LINE %1 IS NOT COMPLETE", _bad + 1]};

        // Two lines of one name would share their field keys.
        private _names = _lines apply {toLower ((_x # 0) regexReplace ["\s+", ""])} select {_x isNotEqualTo ""};
        if (count _names isNotEqualTo count (_names arrayIntersect _names)) exitWith {"TWO LINES HAVE THE SAME NAME"};
        ""
    };
};

[_why, _clean]
