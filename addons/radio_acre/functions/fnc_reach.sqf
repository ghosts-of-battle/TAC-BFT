#include "script_component.hpp"
/*
 * Author: YonV
 * Each man's reach by ACRE, for the reach bars (tacbft_tacpad_fnc_reachBars):
 * ACRE's own signal from each radio he carries, on the channel it is on, to
 * this player's active radio - the number ACRE works out on this machine when
 * he talks (ACRE2 source: sys_modes fnc_sc_speaking calls
 * acre_sys_signal_fnc_getSignal [MHz, mW, receiving radio, sending radio]; a
 * mission's custom signal function, acre_api_fnc_setCustomSignalFunc, is
 * honoured there). getSignal and acre_sys_data_fnc_dataEvent are marked
 * Public: No.
 *
 * ACRE answers late: the extension works it out and the next ask reads it
 * (sys_signal fnc_getSignalCore, fnc_handleSignalReturn). Until then, and while
 * he is talking (acre_api_fnc_isBroadcasting, not to mix into the real
 * signal), the last level stays (REACH_KEEP).
 *
 * The bars: the best dBm on the receiving radio's own scale, sensitivityMin to
 * sensitivityMax (its CfgAcreComponents, as fnc_handleSignalReturn reads it),
 * in thirds; below sensitivityMin, or no radio either side, REACH_OUT. The
 * radios' own squelch is in their code and not read.
 *
 * Arguments:
 * 0: The men <ARRAY>
 *
 * Return Value:
 * A level for each, in order <ARRAY>
 *
 * Example:
 * [[_unit]] call tacbft_radio_acre_fnc_reach
 *
 * Public: No
 */

params [["_units", [], [[]]]];

private _rx = [[] call acre_api_fnc_getCurrentRadio] param [0, "", [""]];
if (_rx isEqualTo "") exitWith {_units apply {REACH_OUT}};

private _scale = configFile >> "CfgAcreComponents" >> ([_rx] call acre_api_fnc_getBaseRadio);
private _min = getNumber (_scale >> "sensitivityMin");
private _span = ((getNumber (_scale >> "sensitivityMax")) - _min) max 1;

_units apply {
    private _unit = _x;
    private _radios = (assignedItems _unit + items _unit) select {[_x] call acre_api_fnc_isRadio};
    _radios = _radios arrayIntersect _radios;
    switch (true) do {
        case (!alive _unit || {_radios isEqualTo []}): {REACH_OUT};
        case ([_unit] call acre_api_fnc_isBroadcasting): {REACH_KEEP};
        default {
            private _best = SIGNAL_NONE;
            {
                private _data = [_x, "getCurrentChannelData"] call acre_sys_data_fnc_dataEvent;
                if (!isNil "_data" && {_data isEqualType locationNull}) then {
                    private _freq = _data getVariable FREQ_FIELD;
                    private _power = _data getVariable POWER_FIELD;
                    if (!isNil "_freq" && {!isNil "_power"}) then {
                        private _signal = [[_freq, _power, _rx, _x] call acre_sys_signal_fnc_getSignal] param [0, [], [[]]];
                        _best = _best max (_signal param [1, SIGNAL_NONE, [0]]);
                    };
                };
            } forEach _radios;

            switch (true) do {
                case (_best < SIGNAL_READ): {REACH_KEEP};
                case (_best < _min): {REACH_OUT};
                default {1 max (ceil (((_best - _min) / _span) * REACH_BARS)) min REACH_BARS};
            };
        };
    };
}
