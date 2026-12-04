#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {
            "tacbft_moduleFiresArtillery",
            "tacbft_moduleFiresVirtual",
            "tacbft_moduleFiresCruise",
            "tacbft_moduleFiresLoiter"
        };
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        // tacbft_support is the core this addon is a provider of; it brings
        // tacbft_messaging, which says SPLASH on the requester's screen.
        requiredAddons[] = {
            "tacbft_main",
            "tacbft_common",
            "tacbft_support"
        };
        authorUrl = "https://github.com/Joint-Multi-Functional-Strike-Battalion/";
        author = QAUTHOR;
        authors[] = {"TAC-BFT"};
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
#include "CfgVehicles.hpp"
