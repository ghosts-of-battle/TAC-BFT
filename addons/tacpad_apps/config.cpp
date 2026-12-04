#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        // tacbft_messaging feeds the reader and tacbft_hacking feeds two of the
        // tiles, but neither is required: a panel whose source is absent draws
        // its rest state and says so, rather than refusing to load.
        // tacbft_support is: the reader names a support asset's box by its
        // call sign, and the support core's delivery receipts land on the
        // notify rail.
        requiredAddons[] = {
            "tacbft_main",
            "tacbft_common",
            "tacbft_tacpad",
            "tacbft_support",
            "cba_xeh"
        };
        author = QAUTHOR;
        authors[] = {"TAC-BFT"};
        authorUrl = URL;
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"


