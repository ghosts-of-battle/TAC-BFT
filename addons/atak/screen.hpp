// THE ATAK'S TWO VIEWS. The full screen is a dialog (FUNC(onLoad)) and, while
// up, the tacpad shell's host: its map carries the host map's idc, so the
// shell's apps, the reader and the composer draw on it. The walking view is a
// title layer (FUNC(walkTick)): read-only, over the world. Both are the stock
// game map under the frame; what floats over it is drawn at run time
// (FUNC(chrome)). Nothing here carries a colour of the suite's: the theme is
// applied when it is drawn.

class RscText;
class RscPicture;
class RscMapControl;

class GVAR(screen) {
    idd = IDD_SCREEN;
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = QUOTE([_this select 0] call FUNC(onLoad));
    onUnload = QUOTE([_this select 0] call FUNC(onUnload));

    class controlsBackground {
        class Backdrop: RscText {
            idc = IDC_BACKDROP;
            x = "safezoneXAbs";
            y = "safezoneY";
            w = "safezoneWAbs";
            h = "safezoneH";
            colorBackground[] = {0, 0, 0, BACKDROP_ALPHA};
        };
        class Map: RscMapControl {
            idc = IDC_HOST_MAP;
            x = 0;
            y = 0;
            w = 0;
            h = 0;
            #include "\z\tacbft\addons\tacpad\mapIcons.inc.hpp"
        };
    };

    class controls {
        class Frame: RscPicture {
            idc = IDC_FRAME;
            text = "";
            x = 0;
            y = 0;
            w = 0;
            h = 0;
        };
    };
};

class RscTitles {
    class GVAR(walk) {
        idd = IDD_WALK;
        movingEnable = 0;
        fadeIn = 0;
        fadeOut = 0;
        duration = "1e+011";
        onLoad = QUOTE(uiNamespace setVariable [ARR_2(QQGVAR(walkDisplay),_this select 0)]);
        class controls {
            class Map: RscMapControl {
                idc = IDC_WALK_MAP;
                x = 0;
                y = 0;
                w = 0;
                h = 0;
                #include "\z\tacbft\addons\tacpad\mapIcons.inc.hpp"
            };
            class Frame: RscPicture {
                idc = IDC_WALK_FRAME;
                text = "";
                x = 0;
                y = 0;
                w = 0;
                h = 0;
            };
        };
    };
    // THE CASE OVER THE WALKING MAP, its own layer above it (FUNC(walkTick)):
    // in the walking layer the map drew over the case's round corners and
    // over the squad's name list (user, 2026-12-24: "square corners", "see
    // through the device", "I do not see my squad members on the ATAK").
    class GVAR(walkTop) {
        idd = IDD_WALK_TOP;
        movingEnable = 0;
        fadeIn = 0;
        fadeOut = 0;
        duration = "1e+011";
        onLoad = QUOTE(uiNamespace setVariable [ARR_2(QQGVAR(walkTopDisplay),_this select 0)]);
        class controls {
            class Frame: RscPicture {
                idc = IDC_WALK_TOP_FRAME;
                text = "";
                x = 0;
                y = 0;
                w = 0;
                h = 0;
            };
        };
    };
};
