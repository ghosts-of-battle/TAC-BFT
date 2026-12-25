#include "script_component.hpp"
/*
 * Author: YonV
 * The squad list's lines, one per other living member of the player's group in
 * the group's own order: "<N> <NAME>", the number in his fire team's colour
 * (the number tacbft_bft_fnc_memberNumber gives him everywhere), then his
 * flags.
 *
 * You are not on it, so alone you have no list, and the SQUAD LIST setting takes it
 * off (user, 2026-12-12).
 *
 * FLAGS (docs/DESIGN_PHONE_WALKING.md, "Map overlays"):
 * - TX red: talking on a radio net; VOX magenta: talking in direct voice.
 *   Read from FUNC(voiceTalkers), the voice API's own talking list - this
 *   file names no radio mod. No voice addon, no TX / VOX.
 * - + red: wounded; ·· : no RF link to him. Both are FUNC(overlayMemberFlags)'
 *   tests, which the walking map's member marks share (FUNC(overlayMarks)).
 * - ★: your buddy, the man you paired with by ACE interaction
 *   (tacbft_bft_fnc_buddyOf; user, 2026-11-05) - a star texture, not a glyph,
 *   so it shows whatever the font carries.
 *
 * Arguments:
 * 0: RF summary from FUNC(overlayRf) <HASHMAP>
 *
 * Return Value:
 * Structured-text lines <ARRAY of STRINGs>
 *
 * Example:
 * private _lines = [tacbft_devices_overlayRf] call tacbft_devices_fnc_overlaySquad
 *
 * Public: No
 */

params [["_rf", createHashMap, [createHashMap]]];

private _unit = call CBA_fnc_currentUnit;
if (!GVAR(squadList) || {isNull _unit} || {isNull group _unit}) exitWith {[]};

private _teams = createHashMapFromArray TEAM_HTML;
private _voice = [] call FUNC(voiceTalkers);
private _hasBft = !isNil QEFUNC(bft,memberNumber);
private _buddy = objNull;
if (!isNil QEFUNC(bft,buddyOf)) then {_buddy = [_unit] call EFUNC(bft,buddyOf)};

// The names in the scheme's ink, as the list's panel is its ground.
private _listText = [["ink"] call EFUNC(tacpad,theme)] call EFUNC(tacpad,hexOf);
private _lines = [];
{
    if (!alive _x || _x isEqualTo _unit) then {continue};

    private _number = if (_hasBft) then {[_x] call EFUNC(bft,memberNumber)} else {_forEachIndex + 1};
    private _flags = [];

    private _talking = (_voice getOrDefault [hashValue _x, [objNull, 0]]) select 1;
    if (_talking isEqualTo VOICE_RADIO) then {
        _flags pushBack format ["<t color='%1'>TX</t>", HTML_TX];
    };
    if (_talking isEqualTo VOICE_DIRECT) then {
        _flags pushBack format ["<t color='%1'>VOX</t>", HTML_VOX];
    };

    // The same two tests the map's member marks use (FUNC(overlayMarks)).
    ([_x, _rf] call FUNC(overlayMemberFlags)) params ["_wounded", "_noLink"];
    if (_wounded) then {
        _flags pushBack format ["<t color='%1'>+</t>", HTML_TX];
    };
    if (_noLink) then {
        _flags pushBack format ["<t color='%1'>%2</t>", HTML_DIM, toString [183, 183]];
    };

    if (_x isEqualTo _buddy) then {
        _flags pushBack format ["<img image='%1' color='%2'/>", QPATHTOEF(bft,data\member_buddy_ca.paa), HTML_BUDDY];
    };

    _lines pushBack format [
        "<t align='left'><t font='RobotoCondensedBold' color='%1'>%2</t> <t color='%3'>%4</t></t><t align='right'>%5 </t>",
        _teams getOrDefault [assignedTeam _x, _teams get "MAIN"],
        _number,
        _listText,
        [toUpper name _x] call EFUNC(tacpad,xmlSafe),
        _flags joinString " "
    ];
} forEach (units group _unit);

_lines
