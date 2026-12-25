#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        // The BFT bar (TAC-BFT docs/DESIGN_BFT_UI.md section 14). tacbft_bft:
        // the layers, the channel layers and the measure types the TAG row
        // offers. tacbft_tacpad: the UI vocabulary. C2, the devices, the map
        // TOOLS and TAC//PAC are read guarded.
        requiredAddons[] = {
            "tacbft_main",
            "tacbft_common",
            "tacbft_notify",
            "tacbft_tacpad",
            "tacbft_bft",
            "cba_settings"
        };
        author = QAUTHOR;
        authors[] = {"TAC-BMS"};
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
#include "CfgTaskShapes.hpp"
