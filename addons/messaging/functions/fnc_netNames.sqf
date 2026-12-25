#include "script_component.hpp"
/*
 * Author: YonV
 * The named nets, in the order they are drawn and opened, from ONE place.
 *
 * THREE SOURCES, ASKED IN ORDER. A PAC addon's structure first, when one is
 * loaded - its "nets" section, each net a record {id, name, order}. Then a
 * set-up a storage addon put in tacbft_db_web, in the setting's place
 * (2026-12-15). Then the server's CBA setting GVAR(namedBoxes)
 * ("Nets"), a comma between.
 *
 * The server opens a mailbox per name (XEH_postInit, FUNC(netsApply)) and
 * every client draws its rail from the same list (FUNC(railNets)), which is
 * what keeps the two from drifting.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Net names, in order <ARRAY>
 *
 * Example:
 * private _nets = [] call tacbft_messaging_fnc_netNames
 *
 * Public: Yes
 */

private _pac = (missionNamespace getVariable ["tacbft_pac_structure", createHashMap]) getOrDefault ["nets", createHashMap];
if (_pac isEqualType createHashMap && {count _pac > 0}) exitWith {
    private _rows = [];
    {
        private _order = if (_y isEqualType createHashMap) then {_y getOrDefault ["order", 0]} else {0};
        if !(_order isEqualType 0) then {_order = 0};
        _rows pushBack [_order, _x];
    } forEach _pac;
    _rows sort true;
    _rows apply {_x # 1}
};

private _web = (createHashMapFromArray (missionNamespace getVariable [QEGVAR(db,web), []])) getOrDefault ["nets", []];
if (_web isNotEqualTo []) exitWith {+_web};

(((missionNamespace getVariable [QGVAR(namedBoxes), ""]) splitString ",") apply {trim _x}) select {_x isNotEqualTo ""}
