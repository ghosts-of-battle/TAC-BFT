#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"tacbft_main", "tacbft_common", "tacbft_notify", "tacbft_tacpad", "tacbft_tacpad_apps"};
        author = QAUTHOR;
        authors[] = {"YonV"};
        url = URL;
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"

// THE ADMIN PANEL, for admins only (user, 2026-12-20:
// "this need to be a new app only for admins").
class CfgTacbftApps {
    class adminpanel {
        displayName = "ADMIN PANEL";
        // Not in MENU, MORE or on a key: the ADMIN button on the tablet's top bar
        // opens it, for admins only (user, 2026-12-20).
        menu = 0;
        key = 0;
        pane = "wide";
        condition = QUOTE(call FUNC(allowed));
    };
};

// ONE EMPTY SCREEN for the message box any player opens to reach the admins.
class GVAR(overlay) {
    idd = -1;
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = QUOTE(call FUNC(overlayLoad));
    onUnload = QUOTE(call FUNC(overlayUnload));
    class controlsBackground {};
    class controls {};
};
