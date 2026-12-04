#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {
            "tacbft_moduleAntiShip",
            QGVAR(launcher),
            QGVAR(radar),
            QGVAR(decoy_west),
            QGVAR(decoy_east),
            QGVAR(decoy_guer)
        };
        weapons[] = {};
        ammo[] = {QGVAR(missile)};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
            "tacbft_main",
            "tacbft_common",
            "cba_xeh"
        };
        skipWhenMissingDependencies = 1;
        author = QAUTHOR;
        authors[] = {"TAC-BFT"};
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
#include "CfgAmmo.hpp"
#include "CfgVehicles.hpp"
