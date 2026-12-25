#include "script_component.hpp"
/*
 * Author: YonV
 * One list of the leader's menu (FUNC(leaderMenu)). Icons and colours come in
 * two halves: the server's "shown first" list in its own order, and the rest.
 * What the server does not allow is in neither. Every choice is shown as the
 * mark would look with it.
 *
 * Arguments:
 * 0: Man the menu is on <OBJECT>
 * 1: His group <GROUP>
 * 2: What to pick, and whether it is the first half <ARRAY>
 *
 * Return Value:
 * ACE child actions <ARRAY>
 *
 * Example:
 * [player, group player, ["icon", true]] call tacbft_bft_fnc_leaderChoices
 *
 * Public: No
 */

params ["_target", "_group", "_args"];
_args params ["_what", "_first"];

private _fnc_words = {
    params ["_list"];
    (_list splitString ",") apply {trim _x} select {_x isNotEqualTo ""}
};
private _fnc_half = {
    params ["_known", "_wanted", "_blocked"];
    ([_known - _wanted, _wanted arrayIntersect _known] select _first) - _blocked
};
private _fnc_picture = {
    params ["_icon"];
    getText (configFile >> "CfgMarkers" >> format ["%1_%2", [_group] call FUNC(groupAffil), _icon] >> "icon")
};
private _fnc_html = {
    params ["_colour"];
    (getArray (configFile >> "CfgMarkerColors" >> _colour >> "color") call BIS_fnc_colorConfigToRGBA) call BIS_fnc_colorRGBtoHTML
};

private _icon = _group getVariable [QGVAR(type), GROUP_ICON_DEFAULT];
private _html = [_group getVariable [QGVAR(color), [side _group, true] call BIS_fnc_sideColor]] call _fnc_html;

// [value, title, picture, tint]
private _rows = switch (_what) do {
    case CHOICE_NAME: {
        ([GVAR(nameOptions)] call _fnc_words) apply {
            private _letter = toLower (_x select [0, 1]);
            [_x, _x, [QPATHTOF(data\menu\name_ca.paa), format [MENU_LETTER, _letter]] select (_letter in MENU_LETTERS), _html]
        }
    };
    case CHOICE_ICON: {
        ([
            GVAR(availableMarkerIcons),
            [toLower GVAR(preferredIcons)] call _fnc_words,
            [toLower GVAR(iconsBlacklist)] call _fnc_words
        ] call _fnc_half) apply {
            [_x, getText (configFile >> "CfgMarkers" >> format ["b_%1", _x] >> "name"), [_x] call _fnc_picture, _html]
        }
    };
    case CHOICE_COLOUR: {
        ([
            GVAR(availableMarkerColors),
            [toUpper GVAR(preferredColors)] call _fnc_words,
            [toUpper GVAR(colorsBlacklist)] call _fnc_words
        ] call _fnc_half) apply {
            [_x, getText (configFile >> "CfgMarkerColors" >> _x >> "name"), [_icon] call _fnc_picture, [_x] call _fnc_html]
        }
    };
    default {[]};
};

private _run = {
    params ["", "_player", "_args"];
    _args params ["_what", "_value"];
    private _group = group _player;
    switch (_what) do {
        case CHOICE_NAME: {_group setGroupIdGlobal [_value]};
        case CHOICE_ICON: {_group setVariable [QGVAR(type), _value, true]};
        case CHOICE_COLOUR: {_group setVariable [QGVAR(color), _value, true]};
    };
};

_rows apply {
    _x params ["_value", "_title", "_picture", "_tint"];
    [
        [format ["%1_%2_%3", QGVAR(leader), _what, _value], _title, [_picture, _tint], _run, {true}, {}, [_what, _value]] call ace_interact_menu_fnc_createAction,
        [],
        _target
    ]
}
