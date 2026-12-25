#include "script_component.hpp"
/*
 * Author: YonV
 * The walking view's quick-answer strip, as structured text (user, 2026-11-06:
 * "using 6-9 when the phone is open and not the tablet ... the choice should be
 * displayed on the phone till answered"). Over the map, above the call strip:
 *
 *   RAVEN  READY TO LAND - CLEARED?                         1 OF 2
 *   SENT CLEARED TO LAND
 *
 * Who asks in bold - red when FLASH - then what; which question of how many
 * wait. The answers are beside their keys (the key hints, FUNC(hintWords)).
 * After a press: SENT and the word, until the answer comes back. A crew's
 * list reads ASK <requester>. Data from tacbft_tacpad_fnc_askView; "" when
 * nothing is on the keys.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Structured text, "" for none <STRING>
 *
 * Example:
 * private _line = [] call tacbft_devices_fnc_overlayAsk
 *
 * Public: No
 */

if (isNil QEFUNC(tacpad,askView)) exitWith {""};
private _view = [] call EFUNC(tacpad,askView);
if (_view isEqualTo createHashMap) exitWith {""};

private _fnc_safe = {[_this] call EFUNC(tacpad,xmlSafe)};

private _mode = _view get "mode";
private _who = toUpper (_view get "who");
private _head = switch (_mode) do {
    case ASK_VIEW_CREW: {format [ASK_CREW_HEAD, _who]};
    default {_who};
};
private _whoColour = [HTML_TEXT, HTML_TX] select (_view get "flash");
private _first = format ["<t font='RobotoCondensedBold' color='%1'>%2</t> <t color='%3'>%4</t>",
    _whoColour, _head call _fnc_safe, HTML_TEXT, (toUpper (_view get "text")) call _fnc_safe];
if ((_view get "of") > 1) then {
    _first = _first + format [" <t color='%1'>%2 OF %3</t>", HTML_DIM, _view get "n", _view get "of"];
};

private _sent = _view get "sent";
// THE ANSWERS ARE BESIDE THEIR KEYS (owner, 2026-12-06, DESIGN_OS section 5:
// "If Left is YES, the word YES is on the screen beside the Left key"): the
// key hints show them (FUNC(hintWords)); the strip keeps the question and,
// after a press, what was sent.
if (_sent isEqualTo "") exitWith {_first};
format ["%1<br/><t color='%2'>SENT</t> <t font='RobotoCondensedBold' color='%3'>%4</t>", _first, HTML_DIM, HTML_OK, _sent call _fnc_safe]
