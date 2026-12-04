[
    QGVAR(enableAddon),
    "CHECKBOX",
    ["Enable Back To Game", "Activate teleport and loadout restore after reconnect."],
    ["TAC-BFT - Mission & Admin", "Back To Game"],
    true,
    true
] call CBA_fnc_addSetting;

[
    QGVAR(teleportToLeader),
    "CHECKBOX",
    ["Teleport to leader", "Allow player teleportation to his group leader."],
    ["TAC-BFT - Mission & Admin", "Back To Game"],
    true,
    true
] call CBA_fnc_addSetting;

[
    QGVAR(teleportToVehicle),
    "CHECKBOX",
    ["Teleport to vehicle", "Allow player teleportation to his last vehicle or group leader vehicle."],
    ["TAC-BFT - Mission & Admin", "Back To Game"],
    true,
    true
] call CBA_fnc_addSetting;

[
    QGVAR(removeBody),
    "CHECKBOX",
    ["Remove body", "Removes bodies of alive people who disconnected."],
    ["TAC-BFT - Mission & Admin", "Back To Game"],
    true,
    true
] call CBA_fnc_addSetting;
