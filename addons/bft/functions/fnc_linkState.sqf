#include "script_component.hpp"
/*
 * Author: YonV
 * This player's BFT link state, as the link dot shows it: white (device just
 * on), green or red (no device).
 * Updated on the track tick by FUNC(linkUpdate).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [state <STRING>, dot colour RGBA <ARRAY>] <ARRAY>
 *
 * Example:
 * ([] call tacbft_bft_fnc_linkState) params ["_state", "_colour"]
 *
 * Public: Yes
 */

[GVAR(link), (LINK_COLOURS) get GVAR(link)]
