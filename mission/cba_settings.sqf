// TAC-BFT - CBA settings in this mission. Every single TAC-BFT value is a CBA
// setting; the radio set-up and the message cards are in tac\bft\.
// A few examples below, not every setting: set the rest in Eden (Settings >
// Addon Options > Mission) or copy them from Addon Options > Export.
// "force" keeps a player from changing it; "force force" also beats the server.
// Remove the // to use a line.

// Admins (TAC-BFT Server: Admins): Steam IDs, a comma between.
// force force tacbft_common_admins = "7656...,7656...";

// Parts (TAC-BFT Server: 1 Parts): false takes a part away. Needs a restart.
// force tacbft_hatchet_on = false;
// force tacbft_devices_unit = "mech";          // "inf", "mech" or "sf"

// Apps (TAC-BFT Server: 2 Apps).
// force tacbft_app_atragmx_on = false;

// Map tracks (TAC-BFT Server: 3 Map tracks).
// force tacbft_bft_aiCarry = false;            // only men with a device show
// force tacbft_bft_memberMarkers = 1;          // 0 none, 1 own squad

// Messages (TAC-BFT Server: 4 Messages).
// force tacbft_messaging_templateSet = "custom";   // use tac\bft\cards.hpp
// force tacbft_messaging_namedBoxes = "C2, AIR, FIRES, MEDICAL";

// Layers (TAC-BFT Server: 5 Layers & tools): "" takes a layer away.
// force tacbft_draw_layerIntel = "";
