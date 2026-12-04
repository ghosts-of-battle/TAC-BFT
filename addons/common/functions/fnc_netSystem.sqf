#include "script_component.hpp"
/*
 * Author: YonV
 * Which voice system answers for the net row: the suite voice, ACRE, TFAR,
 * or none (docs/PORT.md P6).
 *
 * THE SUITE VOICE FIRST. A host mod that ships its own voice (jmsb) keeps it;
 * the standalone mod reads whichever radio mod the mission loaded. ACRE before
 * TFAR, arbitrarily - a mission with both has bigger problems than which one
 * the row reads.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * NET_SYSTEM_VOICE, NET_SYSTEM_ACRE, NET_SYSTEM_TFAR or "" <STRING>
 *
 * Example:
 * [] call tacbft_common_fnc_netSystem
 *
 * Public: Yes
 */

switch (true) do {
    case (!isNil QEFUNC(voice,netState)): {NET_SYSTEM_VOICE};
    case (!isNil "acre_api_fnc_getCurrentRadioList"): {NET_SYSTEM_ACRE};
    case (!isNil "TFAR_fnc_activeSwRadio"): {NET_SYSTEM_TFAR};
    default {""};
}
