#include "script_component.hpp"
/*
 * Author: YonV
 * The radio chip rows (FUNC(netChannels)) a walking-view slot shows: every
 * radio on both of two flight panels, which split each row's CHANNELS
 * instead (FUNC(overlayRadioRows); user, 2026-12-24: "two chips on the left,
 * two chips on the right. Because right now they're too small to see" - split
 * by radio, one radio put every chip on one panel). One device shows them all.
 *
 * Arguments:
 * 0: The radio rows <ARRAY>
 * 1: The slot's part, FUNC(overlayRole) <STRING>
 *
 * Return Value:
 * The rows this slot shows <ARRAY>
 *
 * Example:
 * [[] call tacbft_devices_fnc_netChannels, "main"] call tacbft_devices_fnc_pairRadioRows
 *
 * Public: No
 */

params [["_rows", [], [[]]], ["_role", "", [""]]];

+_rows
