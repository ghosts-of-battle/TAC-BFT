#include "script_component.hpp"
/*
 * Author: YonV
 * Which voice system answers for the net row: the suite voice, ACRE, TFAR,
 * or none (docs/PORT.md P6).
 *
 * THE SUITE VOICE FIRST. A host mod that ships its own voice (jmsb) keeps it;
 * the standalone mod reads whichever radio mod the mission loaded. One is ever
 * loaded; two is a hard error (XEH_postInit, DESIGN_OS.md 7.0b), so the order
 * below is no feature.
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
    // ACRE and TFAR only when their bridge is on (the mission's settings
    // radio_acre on, radio_tfar on).
    case (!isNil "acre_api_fnc_getCurrentRadioList" && {missionNamespace getVariable [QEGVAR(radio_acre,on), true]}): {NET_SYSTEM_ACRE};
    case (!isNil "TFAR_fnc_activeSwRadio" && {missionNamespace getVariable [QEGVAR(radio_tfar,on), true]}): {NET_SYSTEM_TFAR};
    default {""};
}
