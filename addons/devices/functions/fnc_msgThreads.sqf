#include "script_component.hpp"
/*
 * Author: YonV
 * The threads the walking MSG page lists, newest activity first
 * (FUNC(overlayMsg), FUNC(msgReply)): the messaging index's rows.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Index rows <ARRAY of HASHMAPs>
 *
 * Example:
 * private _threads = [] call tacbft_devices_fnc_msgThreads
 *
 * Public: No
 */

private _keyed = ((missionNamespace getVariable [QEGVAR(messaging,index), []]) select {_x isEqualType createHashMap}) apply {
    [_x getOrDefault ["lastActivity", 0], _x]
};
_keyed sort false;
_keyed apply {_x # 1}
