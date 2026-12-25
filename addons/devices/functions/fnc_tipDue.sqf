#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a pop-up hint is still to be shown: the hints are on, there is one for
 * it (GVAR(tips)), and the player has not closed it before.
 *
 * Arguments:
 * 0: Hint id <STRING>
 *
 * Return Value:
 * To be shown <BOOL>
 *
 * Example:
 * ["draw"] call tacbft_devices_fnc_tipDue
 *
 * Public: No
 */

params [["_id", "", [""]]];

GVAR(tipsOn) && {_id in GVAR(tips)} && {!(_id in (profileNamespace getVariable [TIPS_SEEN_PROFILE, []]))}
