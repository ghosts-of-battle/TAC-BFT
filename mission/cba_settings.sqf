// TAC-BMS - CBA settings in this mission. Every single TAC-BMS value is a CBA
// setting; the radio set-up and the message templates are in tac\bft\.
// A few examples below, not every setting: set the rest in Eden (Settings >
// Addon Options > Mission) or copy them from Addon Options > Export.
// "force" keeps a player from changing it. The file can also go on the server:
// Arma 3\userconfig\cba_settings.sqf, with -filePatching. There "force force"
// beats the mission too.
// Remove the // to use a line.

// Admins (TAC-BMS Server: Admins): Steam IDs, a comma between.
// force tacbft_common_admins = "7656...,7656...";

// Parts (TAC-BMS Server: 1 Parts): false takes a part away. Needs a restart.
// force tacbft_hatchet_on = false;
// force tacbft_devices_unit = "mech";          // "inf", "mech" or "sf"

// Apps (TAC-BMS Server: 2 Apps).
// force tacbft_app_atragmx_on = false;

// Map tracks (TAC-BMS Server: 3 Map tracks).
// force tacbft_bft_aiCarry = false;            // only men with a device show
// force tacbft_bft_memberMarkers = 1;          // 0 none, 1 own squad

// Messages (TAC-BMS Server: 4 Messages).
// force tacbft_messaging_templateSet = "custom";   // use tac\bft\cards.hpp
// force tacbft_messaging_namedBoxes = "C2, AIR, FIRES, MEDICAL";

// Layers (TAC-BMS Server: 5 Layers & tools): "" takes a layer away.
// force tacbft_draw_layerIntel = "";
