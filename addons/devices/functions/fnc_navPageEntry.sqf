#include "script_component.hpp"
/*
 * Author: YonV
 * The walking devices' NAV page entry (GVAR(pageProviders), docs/new/
 * PLAN_ATAK_STYLE.md step 18): one more page after the apps, drawn by
 * FUNC(navPageView). None without tacbft_draw, which holds the nav target and
 * the range and bearing text.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Page entries, tile-shaped: [appId, kicker, qualifier, value, detail, state] <ARRAY>
 *
 * Example:
 * [] call tacbft_devices_fnc_navPageEntry
 *
 * Public: No
 */

if (isNil QEFUNC(draw,rbText)) exitWith {[]};
[[NAV_PAGE, NAV_PAGE_TITLE, "", "", "", "rest"]]
