#include "script_component.hpp"
/*
 * Author: YonV
 * The status line and the jammed state (docs/DESIGN_WATCH.md section 3b):
 * the link dot and word, the active net's short name, and whether someone
 * is talking on it.
 *
 * - Link: the BFT link state (tacbft_bft_fnc_linkState) while a device is
 *   carried. Red is NO LINK and the ring goes red (jammed). Without BFT the
 *   link is always green and the ring never red (section 10). Watch only, no
 *   link is shown: there is nothing to carry it.
 * - Net: the active net's name (tacbft_common_fnc_netState), with a device.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [link shown, link word, link RGBA, jammed, net name, someone talking] <ARRAY>
 *
 * Example:
 * ([] call tacbft_wrist_fnc_statusData) params ["_showLink", "_word", "_linkRgba", "_jammed", "_net", "_talking"]
 *
 * Public: No
 */

private _paired = [] call FUNC(paired);

private _showLink = true;
private _word = WORD_LINK;
private _linkRgba = ["link"] call FUNC(colour);
private _jammed = false;
if (!isNil QEFUNC(bft,linkState)) then {
    _showLink = _paired;
    ([] call EFUNC(bft,linkState)) params ["_state", "_colour"];
    _linkRgba = _colour;
    _jammed = _paired && _state isEqualTo BFT_LINK_RED;
    if (_jammed) then {_word = WORD_NO_LINK};
};

private _net = "";
private _talking = false;
if (_paired && {!isNil QEFUNC(common,netSystem)} && {([] call EFUNC(common,netSystem)) isNotEqualTo ""}) then {
    private _nets = [] call EFUNC(common,netState);
    private _active = _nets findIf {_x param [NET_STATE_ACTIVE, false]};
    if (_active >= 0) then {
        (_nets select _active) params ["", ["_name", "", [""]], "", "", "", "", "", ["_talkers", [], [[]]]];
        _net = toUpper _name;
        _talking = _talkers isNotEqualTo [];
    };
};

[_showLink, _word, _linkRgba, _jammed, _net, _talking]
