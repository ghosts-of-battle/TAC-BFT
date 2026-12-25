#include "script_component.hpp"
/*
 * Author: YonV
 * A radio's short name for its chip row (user, 2026-12-22: "where it says 152,
 * let's do something like PRC 152 ... so we know it's the radio", 6 characters;
 * before, 2026-12-20, the figures only): its class after the mod's prefix and
 * AN, at most RADIO_SHORT_MAX - TFAR_anprc152 PRC152, TFAR_rf7800str RF7800,
 * TFAR_rt1523g RT1523, ACRE_PRC117F PRC117, TFAR_fadak FADAK. TFAR's kinds stay
 * as they are.
 *
 * Arguments:
 * 0: Class or kind <STRING>
 *
 * Return Value:
 * Short name, in capitals <STRING>
 *
 * Example:
 * ["ACRE_PRC343"] call tacbft_common_fnc_radioShort
 *
 * Public: Yes
 */

params [["_class", "", [""]]];

private _upper = toUpper _class;
if (_upper in [RADIO_KIND_SR, RADIO_KIND_LR]) exitWith {_upper};
{
    if ((_upper find _x) isEqualTo 0) then {_upper = _upper select [count _x]};
} forEach RADIO_SHORT_PREFIXES;
// A carried radio's instance number (TFAR_anprc152_1, ACRE_PRC343_ID_1) is not its name.
((_upper splitString "_") param [0, ""]) select [0, RADIO_SHORT_MAX]
