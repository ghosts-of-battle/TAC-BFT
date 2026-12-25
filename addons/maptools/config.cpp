#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        // tacbft_tacpad for the theme tokens every line and label is drawn in
        // and the host map's idc.
        requiredAddons[] = {
            "tacbft_main",
            "tacbft_common",
            "tacbft_tacpad",
            "cba_xeh"
        };
        author = QAUTHOR;
        authors[] = {"YonV"};
        authorUrl = URL;
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
