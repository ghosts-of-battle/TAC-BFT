#include "script_component.hpp"
/*
 * Author: YonV
 * The group leader's menu, under ACE self interaction with the map open: his
 * group's name, icon and colour, and its tracker on or off. On the class, so it
 * lasts through a respawn. The lists are FUNC(leaderChoices)'s.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_bft_fnc_leaderMenu
 *
 * Public: No
 */

private _root = ["ACE_SelfActions"];
private _menu = _root + [QGVAR(leader)];

private _fnc_list = {
    params ["_target", "_player", "_args"];
    [_target, group _player, _args] call FUNC(leaderChoices)
};

{
    _x params ["_path", "_id", "_title", "_icon", ["_children", {}], ["_args", []], ["_run", {}], ["_shows", {true}], ["_modify", {}]];
    private _action = [
        _id, _title, _icon, _run, _shows, _children, _args,
        {[0, 0, 0]}, 2, [false, false, false, false, false], _modify
    ] call ace_interact_menu_fnc_createAction;
    ["CAManBase", 1, _path, _action, true] call ace_interact_menu_fnc_addActionToClass;
} forEach [
    [_root, QGVAR(leader), "BFT", QPATHTOF(data\menu\mark_ca.paa), {}, [], {}, {
        params ["", "_player"];
        GVAR(mapSettings) && {visibleMap} && {_player isEqualTo leader _player}
    }],
    [_menu, QGVAR(leaderName), "Name", QPATHTOF(data\menu\name_ca.paa), _fnc_list, [CHOICE_NAME, true]],
    [_menu, QGVAR(leaderIcon), "Icon", QPATHTOF(data\menu\mark_ca.paa), _fnc_list, [CHOICE_ICON, true]],
    [_menu + [QGVAR(leaderIcon)], QGVAR(leaderIconMore), "More icons", QPATHTOF(data\menu\more_ca.paa), _fnc_list, [CHOICE_ICON, false]],
    [_menu, QGVAR(leaderColour), "Colour", QPATHTOF(data\menu\colour_ca.paa), _fnc_list, [CHOICE_COLOUR, true]],
    [_menu + [QGVAR(leaderColour)], QGVAR(leaderColourMore), "More colours", QPATHTOF(data\menu\more_ca.paa), _fnc_list, [CHOICE_COLOUR, false]],
    // One entry that says what a press does.
    [_menu, QGVAR(leaderTracker), "Turn tracker on", QPATHTOF(data\menu\on_ca.paa), {}, [], {
        params ["", "_player"];
        private _group = group _player;
        _group setVariable [QGVAR(visible), !(_group getVariable [QGVAR(visible), false]), true];
    }, {true}, {
        params ["", "_player", "", "_action"];
        if ((group _player) getVariable [QGVAR(visible), false]) then {
            _action set [1, "Turn tracker off"];
            _action set [2, QPATHTOF(data\menu\off_ca.paa)];
        };
    }]
];
