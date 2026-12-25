#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {QGVAR(phone), QGVAR(rdc), QGVAR(flightPhone), QGVAR(flightSide), QGVAR(flightDualLeft), QGVAR(flightDualRight), QGVAR(tablet)};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
            "tacbft_main",
            "tacbft_common",
            "tacbft_tacpad",
            "tacbft_tacpad_apps",
            "cba_xeh"
        };
        author = QAUTHOR;
        authors[] = {"TAC-BMS"};
        authorUrl = URL;
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"

// THE FRAMES. One class per device: its texture and, as fractions of that
// texture, where the device body is and where its screen is. Generated from the
// renders by tools/art/devices/gen_devices.py, which measures the screen off
// the bezel rather than trusting a number typed from an older render - two of
// the spec's rects were stale that way.
class CfgTacbftDevices {
    #include "frames.hpp"
};

#include "CfgTacbftVehicles.hpp"

#include "dialog.hpp"

// THE WALKING VIEW and the items that carry it - see overlay.hpp.
#include "overlay.hpp"
#include "CfgWeapons.hpp"
