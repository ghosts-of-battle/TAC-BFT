// APPS FROM ANY MOD (user, 2026-12-07: "make sure the bft mod is able to
// accept apps from other mods"). A mod adds its app here, one class per app,
// the class name being the app id it registers (tacbft_tacpad_fnc_registerApp):
//
//     class CfgTacbftApps {
//         class myapp {
//             displayName = "MY APP";   // MENU, the app keys, the key hints
//             icon = "\\my\\addon\\key_ca.paa"; // optional: its key label icon,
//                                       // white on clear (tacbft_devices_fnc_keyIcon)
//             menu = 1;                 // listed in the tablet's MENU
//             key = 1;                  // offered on the device app keys
//             pane = "side";            // MAP FIRST: "side" pane beside the
//                                       // map, "small" the same but only as
//                                       // tall as it asks, or "wide" (the
//                                       // default)
//             condition = "";           // optional: code, who is offered it
//         };
//     };
//
// Read by FUNC(appConfig). docs/new/APPS_FROM_OTHER_MODS.md has the rest: the
// tile, the walking page and its keys.
class CfgTacbftApps {};
