// TROOPS IN CONTACT, ON A KEY.
//
// A CBA keybind, so a player rebinds or clears it in Configure Addons. The device dialog
// passes it through while the tablet is up (tacbft_devices_fnc_keyDown),
// because CBA's keys do not reach the mission display under a dialog.
//
// SAME CODE PATH AS THE MAP BUTTON - see FUNC(ticSend), which is where the
// send, the command-net check and the shared cooldown live. Pressing this with
// the map open and pressing the cell on the map are the same action.
//
// LOUD ON REFUSAL. The cell on the map draws its own reasons - NO COMMAND NET
// CONFIGURED, SENT - 12s - because it is being looked at. A key has no screen,
// so a refusal has to say itself.
//
// DIK_NUMPAD9 and friends: TAC-BFT's macro header does not pull the key codes in.
#include "\a3\ui_f\hpp\definedikcodes.inc"

// F11, ALWAYS (user, 2026-12-06: "f11 always tic") - the numpad layout leaves
// it there. The device's key layout names it (tacbft_devices_fnc_keyDefault).
private _ticKey = [DIK_F11, [false, false, false]];
if (!isNil QEFUNC(devices,keyDefault)) then {_ticKey = [QGVAR(ticKey), _ticKey] call EFUNC(devices,keyDefault)};
[
    "TAC-BMS",
    QGVAR(ticKey),
    ["Troops In Contact", "Files a contact report from where you stand: marks the map, alerts your side and files the thread on the command net. The same button that is under the reader on the map screen. F11 by default, in both key layouts."],
    {
        // TIC, ALWAYS (user, 2026-12-05; F11 since 2026-12-06). A ringing
        // call is the answer key's.
        [true] call FUNC(ticSend);
        true
    },
    {false},
    _ticKey
] call CBA_fnc_addKeybind;
