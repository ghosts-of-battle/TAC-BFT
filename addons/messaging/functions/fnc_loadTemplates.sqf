#include "script_component.hpp"
/*
 * Author: YonV
 * Registers the mission's cards, the mission's source (CARD_MISSION): its
 * tac\bft\cards.hpp, description.ext CfgTacbftCards (user, 2026-12-20: "ok
 * lets move back to having config files"; docs/new/SETTINGS_CONFIG.md).
 * Every machine, in preInit (XEH_preInit), so the registry is the same
 * everywhere.
 *
 * ONE CLASS A CARD, no limit. The class name is the card's id: one that exists
 * is replaced, a new one is added. Its code is one SQF array from the web
 * site's card maker, as text, ["Title", "Short", [lines], [options]] - the
 * lines and options FUNC(registerTemplate) takes:
 *
 *     class CfgTacbftCards {
 *         class medevac {code = "[""9-LINE"",""9LINE"",[...],[...]]";};
 *     };
 *
 * READ AS VALUES ONLY. parseSimpleArray reads numbers, strings, booleans and
 * arrays and never runs anything, so a pasted card can't run code.
 *
 * A REPLACED CARD IS NOT REFUSED. A mission card registers as the mission's
 * source, so a built-in id is a second source of that id, not the same source
 * twice: the mission's card stands over the built-in one (FUNC(rankTemplate)),
 * on the setting GVAR(templateSet) custom only (FUNC(templateSources)).
 *
 * A card that does not read: one WARNING line in the RPT, and it is skipped.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * How many cards were registered <NUMBER>
 *
 * Example:
 * call tacbft_messaging_fnc_loadTemplates
 *
 * Public: No
 */

private _made = 0;

{
    private _class = configName _x;
    private _code = trim getText (_x >> CARD_CODE_KEY);

    // No text in these lines has a comma: one inside a macro argument reads as
    // an argument separator.
    if ((_code select [0, 1]) isNotEqualTo "[") then {
        WARNING_1("cards.hpp %1: the code is empty or not a card - skipped",_class);
        continue;
    };

    private _card = parseSimpleArray _code;
    if (
        isNil "_card"
        || {!(_card isEqualType [])}
        || {!(count _card in CARD_CODE_COUNTS)}
        || {!((_card select [0, 3]) isEqualTypeArray ["", "", []])}
        || {!((_card param [3, []]) isEqualType [])}
    ) then {
        WARNING_1("cards.hpp %1: the code does not read as a card from the card maker - skipped",_class);
        continue;
    };

    _card params ["_title", "_short", "_lines", ["_options", []]];

    // Checked and cleaned; the source is set below.
    ([[_class, _title, _short, _lines, _options]] call FUNC(cardCheck)) params ["_why", "_clean"];
    if (_why isNotEqualTo "") then {
        WARNING_2("cards.hpp %1: %2 - skipped",_class,_why);
        continue;
    };
    _clean params ["_id", "_cleanTitle", "_cleanShort", "_cleanLines", "_cleanOptions"];

    _cleanOptions pushBack ["source", CARD_MISSION];

    if (([_id, _cleanTitle, _cleanShort, _cleanLines, _cleanOptions] call FUNC(registerTemplate)) isNotEqualTo "") then {
        _made = _made + 1;
    };
} forEach ("true" configClasses (missionConfigFile >> CFG_TACBFT_CARDS));

if (_made > 0) then {
    INFO_1("%1 card(s) from the mission's cards.hpp",_made);
};

_made
