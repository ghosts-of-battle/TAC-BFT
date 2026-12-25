#include "script_component.hpp"

if (!hasInterface) exitWith {};

// THE PART'S SWITCH (the server's CBA setting tacbft_wrist_on), read once the settings are in.
[{
    if (!GVAR(on)) exitWith {INFO("wrist: off (setting tacbft_wrist_on)")};

    // THE RAISE KEY, O by default - the game's own Watch key, as the ACE3
    // altimeter uses (docs/DESIGN_WATCH.md section 2). It acts only while
    // TAC//WRIST is in the watch slot, so it never meets the vanilla watch (ACE
    // hides that from the item's tag) or ACE's altimeter (one watch slot).
    [
        TACBFT_CATEGORY,
        QGVAR(raise),
        ["Raise wrist watch", "TAC//WRIST in the watch slot: tap to keep it up, hold to look, press again to put it away. The watch's own keys (option, pin, backlight, previous, next) work it while it is up."],
        {[] call FUNC(keyDown)},
        {[] call FUNC(keyUp)},
        [DIK_O, [false, false, false]]
    ] call CBA_fnc_addKeybind;

    // THE WATCH HAS ITS OWN KEYS (user, 2026-12-05: "the buttons conflict"; owner,
    // 2026-12-06: F9 / F10 and Shift + F9 / F10). The default is the device key
    // layout's when tacbft_devices is loaded (WRIST_KEYS). In the F-row layout a
    // press with the watch down is still consumed, so the engine's F9 / F10 squad
    // selection never fires (tacbft_devices_fnc_keyOwned).
    {
        _x params ["_id", "_name", "_tip", "_index", "_default"];
        private _action = format ["%1_%2", QGVAR(key), _id];
        if (!isNil QEFUNC(devices,keyDefault)) then {_default = [_action, _default] call EFUNC(devices,keyDefault)};
        [
            TACBFT_CATEGORY,
            _action,
            [_name, _tip],
            compile format ["private _done = [%1] call %2; if (!isNil %3) then {_done = [] call %4}; _done", _index, QFUNC(button), str QEFUNC(devices,keyOwned), QEFUNC(devices,keyOwned)],
            {false},
            _default
        ] call CBA_fnc_addKeybind;
    } forEach WRIST_KEYS;
}] call EFUNC(common,runAfterSettingsInit);
