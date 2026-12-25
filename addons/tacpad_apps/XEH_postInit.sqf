#include "script_component.hpp"

if (!hasInterface) exitWith {};

// The keys. postInit, not preInit, because CBA_fnc_addKeybind wants the
// keybinding system up - and every key here is a player action anyway.
#include "initKeybinds.inc.sqf"

// Full-size apps a tile or a reader hand-off opens. Anything not registered is
// a no-op rather than an error, so a tile for an app that does not exist yet
// sits there inert instead of throwing.
// No COMMS app: messaging is TAC//MSG, the reader (O19, owner 2026-12-06).
// The other apps register themselves from their own addons (tacbft_app_squad,
// _weather, _arty, _timer;
// DESIGN_OS.md 7.4 step 11, O29), under this same gate.
// No TAC//VOIP app here: the suite voice's RADIO board is TAC-VOIP's
// (tacbft_app_voip, DESIGN_OS.md 7.0b, O27 / O28), registered as "radio" when
// that voice is loaded.

// A message arriving while the map is open should show up in the docked reader.
//
// BOTH PATHS. This listened to arrivals only, which is traffic addressed to
// this player - and a message filed to a shared channel reaches its own sender
// on the QUIET path, as `indexRefreshed`. So sending to a channel updated
// nothing on screen until something else forced a redraw.
//
// Arrivals come through messaging's onReceive hook, run only by its
// server-checked cltReceive - not the `received` CBA event any client could
// raise (review S7).
private _fnc_readerRebuild = {
    if (!isNull (HOST_DISPLAY)) then {
        ["reader"] call EFUNC(tacpad,rebuild);
    };
};
[QEGVAR(messaging,indexRefreshed), _fnc_readerRebuild] call CBA_fnc_addEventHandler;
if (!isNil QEFUNC(messaging,onReceive)) then {
    [_fnc_readerRebuild] call EFUNC(messaging,onReceive);
};

// The map closing drops the reader back to the list. A thread left open across
// two map opens is a panel showing something the player has forgotten they
// asked for.
addMissionEventHandler ["Map", {
    params ["_opened"];
    if (!_opened) then {
        GVAR(readerThread) = "";

        // THE SHELL'S VARIABLE, not this addon's. The line below it already had
        // it right; this one was clearing tacbft_tacpad_apps_appGroup, which
        // nothing reads, and leaving the shell still holding a deleted control.
        uiNamespace setVariable [QEGVAR(tacpad,appGroup), controlNull];

        // And nothing is the open app, so no refresh loop comes back with the
        // map next time - see EFUNC(tacpad,openApp).
        uiNamespace setVariable [QEGVAR(tacpad,appCurrent), ""];
    };
}];

// NO TAC//SUPPORT APP (user, 2026-11-01, docs/DESIGN_SUPPORT_MESSAGING.md
// step 9: "no support interface. The support system stays. The JTAC requests
// support by sending a message to the asset"). Support is called from TAC//MSG.
//
// THE DELIVERY RECEIPT from the support core stays: a provider's asset
// consumed an order, or never did, and the notify rail says so. A local hook,
// not a CBA event (review R1): any client could raise the old
// tacbft_support_ack event on every machine.
if (!isNil QEFUNC(support,onAck)) then {
    [{
        params [["_assetId", ""], ["_ok", true], ["_said", ""]];
        ["SUPPORT", _said, ["high", "normal"] select _ok] call EFUNC(messaging,notify);
    }] call OPTFUNC(support,onAck);
};

["settings", FUNC(appSettings)] call EFUNC(tacpad,registerApp);
// LOG - the notices log as an app again (user, 2026-11-09: "add back in the
// logs app"): the MENU row and the LOG tile open the reader's LOG view.
[LOG_APP, FUNC(appLog)] call EFUNC(tacpad,registerApp);
// MAP FIRST: the picked notice ringed on the map (FUNC(appLogPane)).
[LOG_APP, {
    if (GVAR(logPick) isEqualTo []) exitWith {[]};
    [["pick", GVAR(logPick) # 0, GVAR(logPick) # 1]]
}] call EFUNC(tacpad,registerPaneLayer);
// The tablet bar's MENU: every app and the settings (user, 2026-10-30).
[MENU_APP, FUNC(appMenu)] call EFUNC(tacpad,registerApp);

// The radio state each client publishes (tacbft_app_voip_fnc_radioPublish),
// the RADIO board's recent contacts and its redraws are TAC-VOIP's
// (tacbft_app_voip).
