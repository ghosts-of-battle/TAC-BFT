#include "script_component.hpp"
/*
 * Author: YonV
 * What the map marks for the left pane's tab, kept between draws: players with
 * their names, vehicles with theirs, AI as dots. MARKERS leaves the map's own.
 * Each [object, label].
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_app_adminpanel_fnc_drawListUpdate
 *
 * Public: No
 */

GVAR(drawList) = switch (uiNamespace getVariable [QGVAR(leftTab), "players"]) do {
    case "vehicles": {
        (vehicles select {alive _x && {_x isKindOf "LandVehicle" || {_x isKindOf "Air"} || {_x isKindOf "Ship"}}})
            apply {[_x, toUpper getText (configOf _x >> "displayName")]}
    };
    case "ai": {(allUnits select {!isPlayer _x}) apply {[_x, ""]}};
    case "markers": {[]};
    default {(allPlayers - entities "HeadlessClient_F") apply {[_x, toUpper name _x]}};
};
