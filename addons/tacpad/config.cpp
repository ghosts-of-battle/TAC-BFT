#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
            "tacbft_main",
            "tacbft_common",
            "cba_xeh"
        };
        author = QAUTHOR;
        authors[] = {"TAC-BMS"};
        authorUrl = URL;
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
#include "CfgTacbftApps.hpp"
#include "CfgTacbftReplies.hpp"
#include "gui.hpp"
#include "dialog.hpp"
