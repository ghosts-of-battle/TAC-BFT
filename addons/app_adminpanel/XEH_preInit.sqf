#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

#include "initSettings.inc.sqf"

// THE PANEL'S STATE, this machine's own: the man picked, the list's filter,
// the code box (its text, where it runs, the runs and the answers), the camera
// (1st person, NVG), the mark (kind, colour), a
// press waiting for its second press, the server's readings, the players' FPS,
// and the messages.
GVAR(target) = objNull;
GVAR(filter) = "";
GVAR(code) = "";
GVAR(codeTarget) = "server";
GVAR(history) = [];
GVAR(historyAt) = -1;
GVAR(log) = [];
GVAR(camFirst) = false;
GVAR(camNvg) = false;
GVAR(camPFH) = -1;
GVAR(cam) = objNull;
GVAR(camOf) = objNull;
GVAR(markKind) = "smoke";
GVAR(markColour) = "green";
GVAR(armed) = ["", -1];
GVAR(stats) = [0, 0, 0, false, [], false];
GVAR(fps) = createHashMap;
GVAR(fpsAsked) = -1;
GVAR(messages) = [];
GVAR(unread) = 0;
GVAR(msgTo) = MSG_TO_ADMINS;
GVAR(msgText) = "";
GVAR(drawList) = [];
GVAR(refreshPFH) = -1;
GVAR(overlayWhat) = "";
GVAR(ending) = "";
GVAR(shots) = createHashMap;

// The server's own: who holds TEMP ADMIN, whether the server is locked and
// whether shots are logged.
if (isServer) then {
    GVAR(grants) = [];
    GVAR(locked) = false;
    GVAR(shotLog) = false;
    // Answers waited for (FUNC(srvAnswer)): "target machine:admin machine" -> until.
    GVAR(answers) = createHashMap;
};

// THE ADMIN STRIP on the vanilla map, between SETTINGS and HIDE, for admins
// (tacbft_tacpad_apps registers the other two; DEFAULT_ADMIN is its place).
["admin", "", DEFAULT_ADMIN, FUNC(panelAdmin), {}, 2, false, {[] call FUNC(allowed)}] call EFUNC(tacpad,register);

ADDON = true;
