#include "script_component.hpp"
/*
 * Author: YonV
 * Whether this player is offered the admin panel: the server's own admin flag
 * on him (tacbft_common_fnc_adminFlags). A screen gate only; every action is
 * checked again on the server.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Offered <BOOL>
 *
 * Example:
 * [] call tacbft_app_adminpanel_fnc_allowed
 *
 * Public: No
 */

GVAR(on) && {player getVariable [QEGVAR(common,isAdmin), false]}
