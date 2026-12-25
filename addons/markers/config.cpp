#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"tacbft_main"};
        author = QAUTHOR;
        authors[] = {"TAC-BMS"};
        VERSION_CONFIG;
    };
};

class CfgMarkerClasses {
    class xmark_assets {
        displayName = "Tactical Markers";
    };
};

class CfgMarkerColors {
    class Default;
    class ColorPink: Default {
        name = "Pink";
        scope = 2;
        color[] = {1, 0, 1, 1};
    };
};

#include "CfgMarkers.hpp"
