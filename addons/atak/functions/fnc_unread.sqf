#include "script_component.hpp"
/*
 * Author: YonV
 * How many TAC//MSG threads have unread traffic - the number on CHAT. The
 * messaging index's rows (tacbft_messaging_index), as the walking MSG page
 * reads them; 0 without messaging.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Threads with unread messages <NUMBER>
 *
 * Example:
 * [] call tacbft_atak_fnc_unread
 *
 * Public: No
 */

{
    _x isEqualType createHashMap && {(_x getOrDefault ["unread", 0]) > 0}
} count (missionNamespace getVariable [QEGVAR(messaging,index), []])
