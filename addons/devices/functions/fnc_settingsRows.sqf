#include "script_component.hpp"
/*
 * Author: YonV
 * The rows of the tablet's SETTINGS > SETUP, KEYS, MARKS, RADIO and
 * PHONE pages (user, 2026-12-13: "this needs a big overhaul ... more
 * intuitive"): short names, and one device at a time where a page is per
 * device. Registered with tacbft_tacpad_apps' settings app in XEH_preInit and
 * drawn by it (tacbft_tacpad_apps_fnc_appSettings), so the ranges, the key
 * lists and the button list stay this addon's.
 *
 * CBA settings are changed through tacbft_tacpad_apps_fnc_setSetting /
 * settingStep / settingCycle, which go through CBA's own setter so a change
 * persists as Addon Options keeps it; a setting the server or mission forces
 * is drawn read-only (tacbft_tacpad_apps_fnc_settingLocked). The walking view's
 * shown state is the player's profile, not a CBA setting. The layers are the
 * LAYERS app's (tacbft_bft_fnc_layersPanel), not a page here (user, 2026-12-24:
 * "I prefer just keep the layer app and I don't need layer settings").
 *
 * Arguments:
 * 0: Page - "setup", "keys", "vehicle", "marks" or "phone" <STRING>
 *
 * Return Value:
 * Rows, each [label, value, action, down action, locked, [down glyph, up glyph],
 * [drop-down items, selected, tag]]; an action of {} is a line to read, and with
 * no value a heading <ARRAY>
 *
 * Example:
 * ["keys"] call tacbft_devices_fnc_settingsRows
 *
 * Public: No
 */

params [["_section", "setup", [""]]];

// The settings page is rebuilt to show a change that is not a CBA setting -
// next frame, because the press that made it is still running on a control
// the rebuild deletes.
private _reopen = {[{["settings"] call EFUNC(tacpad,openApp)}] call CBA_fnc_execNextFrame};

// A slider as a minus / plus pair, clamped to its range.
private _fnc_slider = {
    params ["_label", "_setting", "_min", "_max", "_step", "_decimals", "_percent"];
    private _now = missionNamespace getVariable [_setting, _min];
    private _code = {
        params ["_delta"];
        compile format ["[%1, %2, %3, %4, %5] call %6", str _setting, _delta, _min, _max, _decimals, QEFUNC(tacpad_apps,settingStep)]
    };
    [
        _label,
        [_now toFixed _decimals, format ["%1%2", round (_now * PERCENT), "%"]] select _percent,
        [_step] call _code,
        [-_step] call _code,
        [_setting] call EFUNC(tacpad_apps,settingLocked)
    ]
};

// A switch: ON or OFF, flipped by a press anywhere on the row.
private _fnc_switch = {
    params ["_label", "_setting"];
    private _on = missionNamespace getVariable [_setting, false];
    [
        _label,
        ["OFF", "ON"] select _on,
        compile format ["[%1, %2] call %3", str _setting, !_on, QEFUNC(tacpad_apps,setSetting)],
        {},
        [_setting] call EFUNC(tacpad_apps,settingLocked)
    ]
};

// A list as a drop-down, each choice's name without its bracketed note.
private _fnc_list = {
    params ["_label", "_setting", "_ids", "_names"];
    private _at = (_ids find (missionNamespace getVariable [_setting, ""])) max 0;
    private _words = _names apply {toUpper trim ((_x splitString "(") param [0, ""])};
    [
        _label,
        _words param [_at, ""],
        compile format ["[%1, %2 param [_this # 1, %3]] call %4", str _setting, str _ids, str (_ids # 0), QEFUNC(tacpad_apps,setSetting)],
        {},
        [_setting] call EFUNC(tacpad_apps,settingLocked),
        ["<", ">"],
        [_words, _at, _setting]
    ]
};

// Which device the page is about: < NAME >, kept in a variable.
private _fnc_device = {
    params ["_variable", "_count", "_at", "_name"];
    private _code = {
        params ["_dir"];
        compile format ["%1 = %2; call %3", _variable, (_at + _dir + _count) mod _count, _reopen]
    };
    ["DEVICE", _name, [1] call _code, [-1] call _code, false, ["<", ">"]]
};

// A keybind as the player has it bound (CBA_fnc_getKeybind), so a rebound key
// reads rebound: modifiers, then the key's own name; UNBOUND for none.
private _fnc_bound = {
    params ["_action"];
    private _bind = [TACBFT_CATEGORY, _action] call CBA_fnc_getKeybind;
    if (isNil "_bind") exitWith {"--"};
    (_bind param [5, [0, []]]) params [["_dik", 0, [0]], ["_mods", [], [[]]]];
    if (_dik <= 1) exitWith {"UNBOUND"};
    private _words = [];
    {
        if (_mods param [_forEachIndex, false]) then {_words pushBack _x};
    } forEach ["SHIFT", "CTRL", "ALT"];
    _words pushBack toUpper (((keyName _dik) splitString """") joinString "");
    _words joinString "+"
};

// SETUP (user, 2026-12-12): the role, a pick that sets the preset again with the
// mission's unit (FUNC(presetApply)); the hint cards; RESET DEVICE asks the
// first boot setup again (FUNC(presetReset)).
if (_section isEqualTo "setup") exitWith {
    private _roleNow = (profileNamespace getVariable [PRESET_PROFILE, ["", ""]]) param [1, "", [""]];
    [
        ["MY ROLE", "", {
            params ["", "_index"];
            [GVAR(unit), (PRESET_ROLES # _index) # 0] call FUNC(presetApply);
            [] call FUNC(tabletReopen);
        }, {}, false, ["<", ">"], [PRESET_ROLES apply {_x # 1}, PRESET_ROLES findIf {(_x # 0) isEqualTo _roleNow}, ""]],
        ["HINT CARDS", QGVAR(tipsOn)] call _fnc_switch,
        ["SHOW ALL HINTS AGAIN", "SHOW", compile format ["[] call %1", QFUNC(tipReset)]],
        ["RESET DEVICE", PRESET_RESET_DO, compile format ["[] call %1", QFUNC(presetReset)]]
    ]
};

// MARKS (user, 2026-12-13): what DROP MARK's eight buttons drop (tacbft_draw_mark1
// to tacbft_draw_mark8), and the nav line's two colours.
// VEHICLE (user, 2026-12-24): the vehicle's fuel limits, as FLIGHT has the
// aircraft's.
if (_section isEqualTo "vehicle") exitWith {
    [["FUEL LOW AT", QGVAR(vehicleFuelLow)], ["FUEL CRITICAL AT", QGVAR(vehicleFuelCritical)]] apply {
        _x params ["_label", "_setting"];
        private _fnc_step = {
            params ["_by"];
            compile format ["[%1, %2, %3, %4, 2] call %5", str _setting, _by, VEHICLE_FUEL_MIN, VEHICLE_FUEL_MAX, QEFUNC(tacpad_apps,settingStep)]
        };
        [
            _label,
            format ["%1%2", round ((missionNamespace getVariable [_setting, 0]) * PERCENT), "%"],
            [VEHICLE_FUEL_STEP] call _fnc_step,
            [-VEHICLE_FUEL_STEP] call _fnc_step,
            [_setting] call EFUNC(tacpad_apps,settingLocked)
        ]
    }
};

if (_section isEqualTo "marks") exitWith {
    if (isNil QEFUNC(draw,quickChoices)) exitWith {[]};
    ([] call EFUNC(draw,quickChoices)) params ["_values", "_names"];
    private _rows = [];
    {
        _rows pushBack ([format ["MARK %1", _forEachIndex + 1], _x, _values, _names] call _fnc_list);
    } forEach [
        QEGVAR(draw,mark1), QEGVAR(draw,mark2), QEGVAR(draw,mark3), QEGVAR(draw,mark4),
        QEGVAR(draw,mark5), QEGVAR(draw,mark6), QEGVAR(draw,mark7), QEGVAR(draw,mark8)
    ];
    ([] call EFUNC(draw,navColours)) params ["_colours", "_colourNames"];
    _rows pushBack (["NAV: ACTIVE LEG", QEGVAR(draw,navActive), _colours, _colourNames] call _fnc_list);
    _rows pushBack (["NAV: REMAINING LEGS", QEGVAR(draw,navRest), _colours, _colourNames] call _fnc_list);
    // An admin's, two presses (tacbft_draw_fnc_clearAll).
    if ([] call EFUNC(bft,isAdmin)) then {
        _rows pushBack [
            "DELETE EVERY MARK AND DRAWING",
            ["DELETE", "PRESS AGAIN"] select (diag_tickTime < EGVAR(draw,clearArmed)),
            compile format ["[] call %1; call %2", QEFUNC(draw,clearAll), _reopen]
        ];
    };
    _rows
};

// KEYS (2026-12-06, DESIGN_OS.md section 3): what each key opens, a set per kind
// of device, one device at a time, each with the key it is bound to. OTHER KEYS
// lists the rest as they are bound.
if (_section isEqualTo "keys") exitWith {
    private _page = GVAR(keysPage);
    private _rows = [[QGVAR(keysPage), count KEYS_PAGES, _page, KEYS_PAGES select _page] call _fnc_device];
    // Keys F1 on, or with a third value the arrows held for a quick look.
    private _fnc_keySet = {
        params ["_keys", "_choices", ["_arrows", false]];
        _choices params ["_ids", "_names"];
        {
            private _word = [format ["F%1", _forEachIndex + 1], LOOK_KEY_NAMES param [_forEachIndex, ""]] select _arrows;
            private _bound = [format ["%1_%2", QGVAR(button), [_word, toLower _word] select _arrows]] call _fnc_bound;
            private _label = [format ["KEY %1 (%2)", _forEachIndex + 1, _bound], format ["%1 (%2)", _word, _bound]] select _arrows;
            _rows pushBack ([_label, _x, _ids, _names] call _fnc_list);
        } forEach _keys;
    };
    // One place in an order of the player's own, and the way back to the usual one.
    private _fnc_setting = {[QGVAR(moreOrder), QGVAR(cycleOrder)] select (_this isEqualTo ORDER_CYCLE)};
    private _fnc_place = {
        params ["_which", "_at", "_label"];
        ([_which] call FUNC(orderChoices)) params ["_ids", "_names"];
        private _now = _ids find (([_which] call FUNC(appOrder)) param [_at, ""]);
        [
            _label, _names param [_now, ""],
            compile format ["[%1, %2, %3 param [_this # 1, '']] call %4", str _which, _at, str _ids, QFUNC(orderPick)],
            {},
            [_which call _fnc_setting] call EFUNC(tacpad_apps,settingLocked),
            ["<", ">"],
            [_names, _now, ""]
        ]
    };
    private _fnc_usual = {
        private _setting = _this call _fnc_setting;
        ["BACK TO THE USUAL ORDER", "RESET", compile format ["[%1, ''] call %2", str _setting, QEFUNC(tacpad_apps,setSetting)], {}, [_setting] call EFUNC(tacpad_apps,settingLocked)]
    };
    switch (_page) do {
        case KEYS_PAGE_TABLET: {
            [[QGVAR(tabF1), QGVAR(tabF2), QGVAR(tabF3), QGVAR(tabF4), QGVAR(tabF5), QGVAR(tabF6), QGVAR(tabF7), QGVAR(tabF8)], [true] call FUNC(appKeyChoices)] call _fnc_keySet;
            _rows pushBack (["SHOW KEY LABELS", QGVAR(hintsBasic)] call _fnc_switch);
        };
        // THE PAGES MORE TURNS TO, key by key, with a key to spare (FUNC(appOrder)).
        case KEYS_PAGE_MORE: {
            private _keyNames = HINT_APP_KEYS;
            private _moreAt = ([] call FUNC(keyValues)) find (TOOL_KEY_PREFIX + MF_TOOL_MORE);
            if (_moreAt < 0) exitWith {_rows pushBack ["PUT MORE ON A TABLET KEY FIRST", "", {}]};
            _keyNames deleteAt _moreAt;
            private _each = count _keyNames;
            private _pages = ceil ((count ([ORDER_MORE] call FUNC(appOrder)) + 1) / _each);
            for "_at" from 0 to _pages * _each - 1 do {
                if (_at mod _each isEqualTo 0) then {_rows pushBack [format ["PAGE %1", 2 + floor (_at / _each)], "", {}]};
                _rows pushBack ([ORDER_MORE, _at, _keyNames select (_at mod _each)] call _fnc_place);
            };
            _rows pushBack (ORDER_MORE call _fnc_usual);
        };
        // WHAT SHIFT + F3 / F4 STEP THROUGH ON TWO FLIGHT PANELS, in order (O33; 2026-12-24).
        case KEYS_PAGE_CYCLE: {
            for "_at" from 0 to (CYCLE_SLOTS max count ([ORDER_CYCLE] call FUNC(appOrder))) - 1 do {
                _rows pushBack ([ORDER_CYCLE, _at, str (_at + 1)] call _fnc_place);
            };
            _rows pushBack (ORDER_CYCLE call _fnc_usual);
        };
        case KEYS_PAGE_PHONE: {
            [[QGVAR(keyF1), QGVAR(keyF2), QGVAR(keyF3), QGVAR(keyF4)], [] call FUNC(appKeyChoices)] call _fnc_keySet;
            _rows pushBack [KEYS_HOLD, "", {}];
            [[QGVAR(lookLeft), QGVAR(lookRight)], [false, true] call FUNC(appKeyChoices), true] call _fnc_keySet;
            _rows pushBack (["SHOW KEY LABELS", QGVAR(hintsSmall)] call _fnc_switch);
        };
        case KEYS_PAGE_SIDE: {
            [[QGVAR(sideF1), QGVAR(sideF2), QGVAR(sideF3), QGVAR(sideF4)], [] call FUNC(appKeyChoices)] call _fnc_keySet;
            _rows pushBack [KEYS_HOLD, "", {}];
            [[QGVAR(sideLookLeft), QGVAR(sideLookRight)], [false, true] call FUNC(appKeyChoices), true] call _fnc_keySet;
            // Two flight panels: the map panel's third and fourth keys (FUNC(sideKey)).
            _rows pushBack (["TWO PANELS: MAP KEY 3", QGVAR(mapKey3), [""] + (MAP_KEY_LAYERS apply {_x # 0}), [ORDER_NONE_NAME] + (MAP_KEY_LAYERS apply {_x # 2})] call _fnc_list);
            _rows pushBack ((["TWO PANELS: MAP KEY 4", QGVAR(mapKey4)] + ([] call FUNC(appKeyChoices))) call _fnc_list);
            _rows pushBack (["SHOW KEY LABELS", QGVAR(hintsSmall)] call _fnc_switch);
        };
        default {
            {
                _x params ["_label", "_actions"];
                _rows pushBack [_label, (_actions apply {[_x] call _fnc_bound}) joinString " / ", {}];
            } forEach ([
                ["OPEN THE TABLET", [QGVAR(tabletKey)]],
                ["SHOW OR HIDE THE PHONE", [QGVAR(overlayKey)]],
                ["UP / DOWN", [QGVAR(button_up), QGVAR(button_down)]],
                ["LEFT / RIGHT", [QGVAR(button_left), QGVAR(button_right)]],
                ["MESSAGE: PICK UP / DOWN", [QGVAR(replyUp), QGVAR(replyDown)]],
                ["MESSAGE: REPLIES ON / OFF", [QGVAR(replyOpen), QGVAR(replyClose)]],
                ["RADIO APP", [QGVAR(radioAppKey)]],
                ["RADIO TABS", [QGVAR(tabPrev), QGVAR(tabNext)]],
                ["TROOPS IN CONTACT", [QEGVAR(tacpad_apps,ticKey)]],
                ["NET 1: SELECT / MUTE", [format ["%1_1", QGVAR(netSelect)], format ["%1_1", QGVAR(netMute)]]]
            ] + GVAR(keyRows));
            _rows pushBack ["CHANGE THESE IN", "CONFIGURE ADDONS", {}];
        };
    };
    _rows
};

// PHONE: the handhelds and the flight panels on the game screen.
[
    ["SHOW IT", ["OFF", "ON"] select GVAR(overlayShown), compile format ["[] call %1; call %2", QFUNC(overlayToggle), _reopen]],
    ["SHOW MY SQUAD LIST", QGVAR(squadList)] call _fnc_switch,
    ["RING WHO IS TALKING", QEGVAR(bft,memberVoiceRings)] call _fnc_switch,
    ["MAP ZOOM", QGVAR(phoneZoom), ZOOM_MIN, ZOOM_MAX, ZOOM_STEP, ZOOM_DECIMALS, false] call _fnc_slider,
    ["OPACITY", QGVAR(overlayOpacity), OPACITY_MIN, OPACITY_MAX, OPACITY_STEP, FILL_DECIMALS, true] call _fnc_slider,
    ["PHONE SIZE", QGVAR(phoneFill), PHONE_FILL_MIN, PHONE_FILL_MAX, FILL_STEP, FILL_DECIMALS, true] call _fnc_slider,
    ["SQUAD NAMES SIZE", QGVAR(squadNamesSize), SQUAD_NAMES_SIZE_MIN, SQUAD_NAMES_SIZE_MAX, SQUAD_NAMES_SIZE_STEP, FILL_DECIMALS, true] call _fnc_slider,
    ["PHONE POSITION", QGVAR(phonePosition), PHONE_POSITIONS, PHONE_POSITION_NAMES] call _fnc_list,
    ["FLIGHT PANEL SIZE", QGVAR(sideFill), SIDE_FILL_MIN, SIDE_FILL_MAX, FILL_STEP, FILL_DECIMALS, true] call _fnc_slider,
    ["ONE FLIGHT PANEL ON THE", QGVAR(sideEdge), EDGES, EDGE_NAMES] call _fnc_list,
    ["GRID FIGURES", QGVAR(gridDigits), GRID_DIGIT_CHOICES, GRID_DIGIT_NAMES] call _fnc_list,
    ["TABLET TYPE", QGVAR(tabletFrame), TABLET_FRAME_IDS, TABLET_FRAME_NAMES] call _fnc_list
]
