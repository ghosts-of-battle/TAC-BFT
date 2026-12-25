#include "script_component.hpp"
/*
 * Author: YonV
 * The walking devices' FLIGHT page entry (tacbft_devices_pageProviders): there
 * only while the player crews an aircraft (FUNC(aircraft)), so a key set to it
 * does nothing on foot.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Page entries, tile-shaped: [appId, kicker, qualifier, value, detail, state] <ARRAY>
 *
 * Example:
 * [] call tacbft_flight_fnc_pageEntry
 *
 * Public: No
 */

if (isNull ([] call FUNC(aircraft))) exitWith {[]};
[[FLIGHT_STATUS_APP, FLIGHT_STATUS_TITLE, "", "", "", "rest"]]
