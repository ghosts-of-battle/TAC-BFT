#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        magazines[] = {QGVAR(pack)};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
            "tacbft_main",
            "tacbft_common",
            "tacbft_notify",
            "tacbft_devices",
            "cba_xeh"
        };
        author = QAUTHOR;
        authors[] = {"YonV"};
        authorUrl = URL;
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
#include "CfgMagazines.hpp"
