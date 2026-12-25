#include "script_component.hpp"
/*
 * Author: YonV
 * Whether the player carries a battle management walking device: a handheld
 * or a panel (tacbft_devices_fnc_overlayItem). NOT THE TABLET: it has no
 * walking view, so with it and an ATAK the ATAK walks, and the tablet still
 * opens on its key and ACE self > NGBM Tablet.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Carried <BOOL>
 *
 * Example:
 * [] call tacbft_atak_fnc_bmsCarried
 *
 * Public: No
 */

([] call EFUNC(devices,overlayItem)) isNotEqualTo ""
