#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        // ace_interact_menu + ace_common for the map self-interaction that lets a
        // group leader set their own name, icon and colour. tacbft_common for the
        // admin flag and the #tacbft command harness the admin surface hangs off.
        requiredAddons[] = {
            "tacbft_main",
            "tacbft_common",
            "ace_interact_menu",
            "ace_common",
            "cba_xeh"
        };
        author = QAUTHOR;
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
#include "CfgMeasures.hpp"
