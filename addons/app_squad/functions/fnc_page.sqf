#include "script_component.hpp"
/*
 * Author: YonV
 * The walking devices' SQUAD page entry (tacbft_devices_pageProviders,
 * DESIGN_OS.md 7.3): SQUAD has no tile on the band, so it answers its own
 * page, tile-shaped. FUNC(pageView) draws the page; these words are only what
 * a page without a view would show.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Page entries, one [appId, kicker, qualifier, value, detail, state] <ARRAY>
 *
 * Example:
 * [] call tacbft_app_squad_fnc_page
 *
 * Public: No
 */

[[APP_ID, VIEW_TITLE, groupId (group player), "", "", "rest"]]
