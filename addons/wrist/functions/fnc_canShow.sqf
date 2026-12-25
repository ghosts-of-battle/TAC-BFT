#include "script_component.hpp"
/*
 * Author: YonV
 * Whether TAC//WRIST may be up (docs/DESIGN_WATCH.md section 3): the item is in
 * the watch slot, the player is alive, the mission has not turned the watch
 * off (its showWatch value, which ACE respects too), and no full-screen device
 * is open.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * May show <BOOL>
 *
 * Example:
 * [] call tacbft_wrist_fnc_canShow
 *
 * Public: No
 */

alive ACE_player
&& {WATCH_ITEM in assignedItems ACE_player}
&& {getMissionConfigValue ["showWatch", 1] in [true, 1]}
&& {isNull (uiNamespace getVariable [QEGVAR(devices,display), displayNull])}
