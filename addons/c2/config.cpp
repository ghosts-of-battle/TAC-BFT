#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        // tacbft_tacpad(_apps): the app and its tile. tacbft_notify: the
        // warnings. tacbft_bft: the measure types (CfgTacbftMeasures), the
        // shape geometry and the map layers. Map TOOLS, messaging, TAC//PAC,
        // players, groups, ECOTI and the watch are read guarded.
        requiredAddons[] = {
            "tacbft_main",
            "tacbft_common",
            "tacbft_notify",
            "tacbft_tacpad",
            "tacbft_tacpad_apps",
            "tacbft_bft",
            "cba_settings"
        };
        author = QAUTHOR;
        authors[] = {"TAC-BMS"};
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
