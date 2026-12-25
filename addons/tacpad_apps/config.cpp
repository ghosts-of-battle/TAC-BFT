#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        // tacbft_messaging feeds the reader; hacking and support (host mods)
        // feed some tiles and the reader's box names. None is required: a
        // panel whose source is absent draws its rest state and says so.
        requiredAddons[] = {
            "tacbft_main",
            "tacbft_common",
            "tacbft_tacpad",
            "cba_xeh"
        };
        author = QAUTHOR;
        authors[] = {"TAC-BMS"};
        authorUrl = URL;
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
#include "CfgTacbftThemes.hpp"


