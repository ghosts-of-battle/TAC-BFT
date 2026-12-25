#include "script_component.hpp"
/*
 * Author: YonV
 * Whether the voice mod has the player on radio silence
 * (tacbft_voice_blocked): his radio nets are closed, so every radio net reads
 * RECEIVE ONLY (FUNC(netEntries), FUNC(overlayRf)). False without voice.
 * TAC-BFT does not set it itself (no EW, user 2026-12-07); whatever mod puts
 * the player on silence does.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * On radio silence <BOOL>
 *
 * Example:
 * [] call tacbft_devices_fnc_radioSilent
 *
 * Public: No
 */

(missionNamespace getVariable [QEGVAR(voice,blocked), false]) isEqualTo true
