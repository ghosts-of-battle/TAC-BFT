#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {
            QGVAR(moduleCAS),
            QGVAR(moduleTransport),
            QGVAR(moduleQRF)
        };
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        // tacbft_support is the core this addon is a provider of. tacbft_cas
        // owns the strike itself - terminal guidance, the stores read and the
        // release - and the CAS module here flies its runs through those
        // rather than a second copy of them. tacbft_messaging says what
        // happens to the side.
        requiredAddons[] = {
            "tacbft_main",
            "tacbft_common",
            "tacbft_messaging",
            "tacbft_support",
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
