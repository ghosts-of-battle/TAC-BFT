#include "script_component.hpp"
/*
 * Author: YonV
 * The mission's own colour presets: the two themes (user, 2026-12-20: "limit
 * it to two themes"), class Theme1 and Theme2 of CfgTacbftThemes - the mod's
 * (CfgTacbftThemes.hpp), each field the mission's tac\bft\themes.hpp gives over
 * it. Each a name and five colours - ground, ink, accent, button, button text.
 * An empty name: no such theme.
 *
 * THE SHIPPED SCHEMES ARE THE MOD'S AND STAY THE MOD'S. A unit that wants
 * its own colours on the tacpad had one way to get them - three swatch strips
 * and a custom scheme every player had to reassemble by hand - which is not a
 * preset, it is a colouring exercise. These are ready-made ones the server
 * sets, so every player in that mission gets the same list.
 *
 * A mission preset IS the custom scheme. Pressing one writes the three custom
 * tokens and switches to `custom`, so nothing downstream - FUNC(theme), the
 * cache key, the CBA setting - learns a seventh scheme name that would then
 * mean nothing in a mission that does not define it.
 *
 * Kept, since the settings screen redraws on every press; the mission's themes
 * do not change in game. TAC//PAC's structure, when it
 * carries a "schemes" section, comes first, then a TAC-Web set-up a storage
 * addon put in tacbft_db_web; when one arrives the cache is emptied.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * The presets, in order (Theme 1, Theme 2) <ARRAY>
 *   0: Label <STRING>
 *   1: Ground as "#RRGGBB" <STRING>
 *   2: Ink as "#RRGGBB" <STRING>
 *   3: Accent as "#RRGGBB" <STRING>
 *   4: Buttons as "#RRGGBB", "" when it has none <STRING>
 *   5: Button text as "#RRGGBB", "" when it has none <STRING>
 *
 * Example:
 * private _presets = call tacbft_tacpad_apps_fnc_missionSchemes
 *
 * Public: No
 */

if (!isNil QGVAR(missionSchemes)) exitWith {GVAR(missionSchemes)};

private _out = [];

// THE UNIT'S SCHEMES, FROM ONE PLACE: TAC//PAC's structure when it carries a
// "schemes" section (the database's, or the mission's read through PAC), else a
// TAC-Web set-up, else the two theme settings. None is not an error -
// most missions have nothing to say about colour and get the shipped six.
private _pac = (missionNamespace getVariable ["tacbft_pac_structure", createHashMap]) getOrDefault ["schemes", createHashMap];
private _web = (createHashMapFromArray (missionNamespace getVariable [QEGVAR(db,web), []])) getOrDefault ["schemes", []];
private _entries = [];
if (_pac isEqualType createHashMap && {count _pac > 0}) then {
    {
        _entries pushBack ([_x] + (SCHEME_KEYS apply {_y getOrDefault [_x, ""]}));
    } forEach _pac;
} else {
    if (_web isNotEqualTo []) exitWith {_entries = +_web};
    // The two themes: each field the mission's (description.ext
    // CfgTacbftThemes) when it gives one, else the mod's. Colours written
    // {r, g, b} from 0 to 1 become hex, as the other sources give them.
    {
        private _id = _x;
        private _mod = configFile >> CFG_TACBFT_THEMES >> _id;
        private _given = missionConfigFile >> CFG_TACBFT_THEMES >> _id;
        private _fields = SCHEME_KEYS apply {
            private _entry = [_mod >> _x, _given >> _x] select (!isNull (_given >> _x));
            switch (true) do {
                case (isText _entry): {trim getText _entry};
                case (isArray _entry): {
                    private _rgb = getArray _entry;
                    if (count _rgb >= 3) then {[_rgb] call EFUNC(tacpad,hexOf)} else {""}
                };
                default {""};
            }
        };
        if ((_fields # 0) isEqualTo "") then {continue};
        _entries pushBack ([toLower _id] + _fields);
    } forEach THEME_CLASSES;
};
_entries sort true;

{
    _x params ["_id", "_label", "_ground", "_ink", "_accent", "_button", "_buttonText"];

    // HEX OR r,g,b, whichever was written - FUNC(rgbOf) reads both, and an
    // empty fallback is how a missing or unreadable token is spotted here
    // rather than painted as black on the card.
    private _tokens = [_ground, _ink, _accent] apply {
        [_x, []] call EFUNC(tacpad,rgbOf)
    };

    if (_tokens findIf {_x isEqualTo []} > -1) then {
        WARNING_1("mission scheme '%1' has no readable ground, ink and accent - skipped",_id);
        continue;
    };

    if (_label == "") then {_label = _id};

    // Canonical hex, not what was typed. The settings screen compares the
    // preset against the three custom tokens to know which card is active, and
    // "#7de08a" against "7DE08A" is the same colour and a different string.
    private _buttons = [_button, _buttonText] apply {
        private _rgba = [_x, []] call EFUNC(tacpad,rgbOf);
        if (_rgba isEqualTo []) then {""} else {[_rgba] call EFUNC(tacpad,hexOf)}
    };
    _out pushBack ([toUpper _label] + (_tokens apply {[_x] call EFUNC(tacpad,hexOf)}) + _buttons);
} forEach _entries;

GVAR(missionSchemes) = _out;

_out
