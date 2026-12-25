#include "script_component.hpp"
/*
 * Author: YonV
 * MAP FIRST's accent colour (the plan's rules; setting tacbft_devices_mfAccent):
 * the colour of the player's own range and bearing and nav lines.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * RGBA <ARRAY>
 *
 * Example:
 * [] call tacbft_devices_fnc_mfAccent
 *
 * Public: Yes
 */

+(MF_ACCENTS param [GVAR(mfAccent), MF_ACCENTS # 0])
