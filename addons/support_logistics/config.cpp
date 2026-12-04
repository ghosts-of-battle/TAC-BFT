#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        // The old TAC-BFT - Logistics Drop keeps its class name (user,
        // 2026-11-01: it moved here from support_air, and missions that
        // placed it must still load) - see CfgVehicles.hpp.
        units[] = {
            QGVAR(module),
            QGVAR(moduleCatalog),
            "tacbft_support_air_moduleLogistics"
        };
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        // tacbft_support is the core this addon is a provider of.
        // tacbft_support_air flies the same aircraft the same way: its
        // waypoint, removal and flight-time helpers are used, not copied, and
        // it must load first so the moved Logistics Drop class is defined
        // here only. tacbft_cas writes the ETA the way every board line does.
        requiredAddons[] = {
            "tacbft_main",
            "tacbft_common",
            "tacbft_messaging",
            "tacbft_support",
            "tacbft_support_air",
            "tacbft_cas",
            "cba_xeh"
        };
        authorUrl = "https://github.com/Joint-Multi-Functional-Strike-Battalion/";
        author = QAUTHOR;
        authors[] = {"TAC-BFT"};
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
#include "CfgEden.hpp"
#include "CfgVehicles.hpp"
