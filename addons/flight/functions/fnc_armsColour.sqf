#include "script_component.hpp"
/*
 * Author: YonV
 * The colour an aircraft's weapons are said in, for the word FUNC(arms) has for
 * them: green, amber when one is low, red with none left, grey for an aircraft that
 * carries none.
 *
 * Arguments:
 * 0: ARMS_GREEN, ARMS_LOW, ARMS_OUT or ARMS_NONE <STRING>
 *
 * Return Value:
 * RGBA <ARRAY>
 *
 * Example:
 * ["GREEN"] call tacbft_flight_fnc_armsColour
 *
 * Public: Yes
 */

params [["_word", "", [""]]];

switch (_word) do {
    case ARMS_GREEN: {FLIGHT_GREEN};
    case ARMS_LOW: {FLIGHT_AMBER};
    case ARMS_OUT: {FLIGHT_RED};
    default {FLIGHT_GREY};
}
