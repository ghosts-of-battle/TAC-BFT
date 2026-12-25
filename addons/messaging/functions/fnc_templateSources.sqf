#include "script_component.hpp"
/*
 * Author: YonV
 * The sources whose card of an id counts now, lowest first. The mission's cards
 * (cards.hpp, FUNC(loadTemplates)) count only with the setting GVAR(templateSet)
 * on CUSTOM (user, 2026-12-12: "a setting in cba to switch between nato
 * standard, shorten, and custom").
 *
 * Arguments:
 * 0: Template id <STRING>
 *
 * Return Value:
 * Some of CARD_SOURCES <ARRAY of STRING>
 *
 * Example:
 * ["sitrep"] call tacbft_messaging_fnc_templateSources
 *
 * Public: Yes
 */

params [["_id", "", [""]]];

private _ranks = GVAR(templateRanks) getOrDefault [_id, createHashMap];
private _custom = (missionNamespace getVariable [QGVAR(templateSet), TEMPLATE_SET_NATO]) isEqualTo TEMPLATE_SET_CUSTOM;

CARD_SOURCES select {_x in _ranks && {_custom || _x isNotEqualTo CARD_MISSION}}
