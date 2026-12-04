#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
            "tacbft_main",
            "tacbft_diag",
            "tacbft_notify",
            "cba_xeh"
        };
        author = QAUTHOR;
        // Brought into tacbft from the Task Force Roomba mission's scripts\ folder.
        authors[] = {"CPL.Brostrom.A", "YonV"};
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"

#include "gui.hpp"
