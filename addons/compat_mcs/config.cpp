#include "script_component.hpp"

// Military Container Systems (MCS, Noryzzo, Workshop 3844340520) and this mod
// on one picture. Skipped whole when MCS is not loaded. MCS is read through
// its public variables and functions only; nothing of its code is copied.
class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
            "tacbft_main",
            "tacbft_common",
            "tacbft_tacpad",
            "tacbft_bft",
            "cba_xeh",
            "mcs_ew"
        };
        skipWhenMissingDependencies = 1;
        authorUrl = "https://github.com/Joint-Multi-Functional-Strike-Battalion/";
        author = QAUTHOR;
        authors[] = {"YonV"};
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
#include "CfgFunctions.hpp"
