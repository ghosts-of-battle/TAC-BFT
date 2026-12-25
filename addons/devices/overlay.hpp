// THE WALKING VIEW. The phone and the two side devices are one title layer:
// a ground the colour of the scheme, the status cells, a map with the squad
// list, the talking chip and the call strip over it, a row of net cells and
// the frame over the lot. No status row and no notification line (user,
// 2026-10-21). Nothing here has a position -
// FUNC(overlayPlace) lays every control out from CfgTacbftDevices at runtime,
// the way FUNC(layout) does for the tablet, because a square texture cannot
// be placed on a monitor whose aspect is not known until it is up.
//
// A TITLE LAYER, NOT A DIALOG (user, 2026-10-19): the walking view is read
// only and takes no input. The map control is declared here rather than
// ctrlCreate'd because the engine hosts a map properly only when it is part
// of the display's own definition - see dialog.hpp.
//
// RscText, RscPicture and RscMapControl are already declared by dialog.hpp,
// which config.cpp includes before this file.

class RscStructuredText;

// A net cell, one per net button on the page shown (OVERLAY_NET_CELLS): the outline (a coloured block), the label inset over it so the
// block shows round it as the outline, the ear tag (L / B / R; netRx, which
// was the receive-only R before the ear took it) at its right end and the
// receive-only R (netRo) at its left. Square, no rounded corners (user,
// 2026-10-19). Last, over them, the red strike of a muted net (user,
// 2026-11-01: "red line through muted channels").
#define OVERLAY_NET_CELL(N) \
    class DOUBLES(netEdge,N): RscText { \
        idc = IDC_OVERLAY_NETEDGE(N); \
        text = ""; \
        colorBackground[] = {0, 0, 0, 0}; \
        x = 0; y = 0; w = 0; h = 0; \
    }; \
    class DOUBLES(net,N): RscText { \
        idc = IDC_OVERLAY_NET(N); \
        text = ""; \
        colorBackground[] = {0, 0, 0, 0}; \
        x = 0; y = 0; w = 0; h = 0; \
    }; \
    class DOUBLES(netNum,N): RscText { \
        idc = IDC_OVERLAY_NETNUM(N); \
        style = ST_CENTER; \
        font = "RobotoCondensedBold"; \
        text = ""; \
        colorBackground[] = {0, 0, 0, 0}; \
        x = 0; y = 0; w = 0; h = 0; \
    }; \
    class DOUBLES(netName,N): RscText { \
        idc = IDC_OVERLAY_NETNAME(N); \
        style = ST_CENTER; \
        font = "RobotoCondensedBold"; \
        text = ""; \
        colorBackground[] = {0, 0, 0, 0}; \
        x = 0; y = 0; w = 0; h = 0; \
    }; \
    class DOUBLES(netRx,N): RscText { \
        idc = IDC_OVERLAY_NETRX(N); \
        font = "RobotoCondensed"; \
        text = ""; \
        colorBackground[] = {0, 0, 0, 0}; \
        x = 0; y = 0; w = 0; h = 0; \
    }; \
    class DOUBLES(netRo,N): RscText { \
        idc = IDC_OVERLAY_NETRO(N); \
        style = ST_CENTER; \
        font = "RobotoCondensed"; \
        text = ""; \
        colorBackground[] = {0, 0, 0, 0}; \
        x = 0; y = 0; w = 0; h = 0; \
    }; \
    class DOUBLES(netMute,N): RscText { \
        idc = IDC_OVERLAY_NETMUTE(N); \
        text = ""; \
        colorBackground[] = {0, 0, 0, 0}; \
        x = 0; y = 0; w = 0; h = 0; \
    }

// A radio row's short name (152, 343), in front of its chips (FUNC(overlayRadioRows)).
#define OVERLAY_RADIO_NAME(N) \
    class DOUBLES(radioName,N): RscText { \
        idc = IDC_OVERLAY_RADIONAME(N); \
        style = ST_CENTER; \
        font = "RobotoCondensedBold"; \
        text = ""; \
        colorBackground[] = {0, 0, 0, 0}; \
        x = 0; y = 0; w = 0; h = 0; \
    }

// A status cell: its icon and value (the word and value where the provider
// has no icon), one line, centred; red ground when it alerts - the old top
// bar (user, 2026-10-21), with the design's icons (2026-12-04). Three
// controls: the block under it that carries the alert red across the whole
// cell, the value's text, and the icon's picture - white on clear, tinted the
// text's colour by FUNC(overlayDraw).
#define OVERLAY_STATUS_BACK(N) \
    class DOUBLES(cellBack,N): RscText { \
        idc = IDC_OVERLAY_CELLBACK(N); \
        text = ""; \
        colorBackground[] = {0, 0, 0, 0}; \
        x = 0; y = 0; w = 0; h = 0; \
    }

#define OVERLAY_STATUS_ICON(N) \
    class DOUBLES(cellIcon,N): RscPicture { \
        idc = IDC_OVERLAY_CELLICON(N); \
        text = ""; \
        x = 0; y = 0; w = 0; h = 0; \
    }

#define OVERLAY_STATUS_CELL(N) \
    class DOUBLES(cell,N): RscText { \
        idc = IDC_OVERLAY_CELL(N); \
        style = ST_CENTER; \
        font = "RobotoCondensedBold"; \
        text = ""; \
        colorBackground[] = {0, 0, 0, 0}; \
        x = 0; y = 0; w = 0; h = 0; \
    }

#define OVERLAY_STATUS_SEP(N) \
    class DOUBLES(sep,N): RscText { \
        idc = IDC_OVERLAY_SEP(N); \
        text = ""; \
        colorBackground[] = {0, 0, 0, 0}; \
        x = 0; y = 0; w = 0; h = 0; \
    }

#define OVERLAY_TEXT(NAME,IDC,FONT) \
    class NAME: RscStructuredText { \
        idc = IDC; \
        x = 0; y = 0; w = 0; h = 0; \
        colorBackground[] = {0, 0, 0, 0}; \
        class Attributes { \
            font = FONT; \
            color = "#FFFFFF"; \
            align = "left"; \
            shadow = 0; \
        }; \
    }

class RscTitles {
    class GVAR(overlay) {
        idd = IDD_OVERLAY;
        movingEnable = 0;
        fadeIn = 0;
        fadeOut = 0;
        duration = "1e+011";
        onLoad = QUOTE(uiNamespace setVariable [ARR_2(QQGVAR(overlayDisplay),_this select 0)]);
        class controls {
            // Creation order is paint order: ground, the map, what sits on
            // the map, the rows, and the frame whose transparent screen lets
            // it all through.
            class Ground: RscText {
                idc = IDC_OVERLAY_GROUND;
                text = "";
                colorBackground[] = {0, 0, 0, 1};
                x = 0; y = 0; w = 0; h = 0;
            };
            // THE DESIGN'S MAP (docs/DESIGN_PHONE_WALKING.md): a flat light
            // ground and a faint grid - no satellite picture, forest, rock
            // or contour lines.
            class Map: RscMapControl {
                idc = IDC_OVERLAY_MAP;
                x = 0; y = 0; w = 0; h = 0;
                maxSatelliteAlpha = 0;
                // Zoomed out past the game's 1 (ZOOM_MAX).
                scaleMax = ZOOM_MAX;
                colorBackground[] = {0.851, 0.843, 0.812, 1};
                colorForest[] = {0, 0, 0, 0};
                colorForestBorder[] = {0, 0, 0, 0};
                colorRocks[] = {0, 0, 0, 0};
                colorRocksBorder[] = {0, 0, 0, 0};
                colorCountlines[] = {0, 0, 0, 0};
                colorMainCountlines[] = {0, 0, 0, 0};
                colorGrid[] = {0.125, 0.118, 0.114, 0.1};
                colorGridMap[] = {0.125, 0.118, 0.114, 0.1};
                #include "\z\tacbft\addons\tacpad\mapIcons.inc.hpp"
            };
            OVERLAY_TEXT(Squad,IDC_OVERLAY_SQUAD,"RobotoCondensed");
            OVERLAY_TEXT(Squad2,IDC_OVERLAY_SQUAD2,"RobotoCondensed");
            OVERLAY_TEXT(Talk,IDC_OVERLAY_TALK,"RobotoCondensedBold");
            OVERLAY_TEXT(Call,IDC_OVERLAY_CALL,"RobotoCondensed");
            OVERLAY_TEXT(Ask,IDC_OVERLAY_ASK,"RobotoCondensed");
            // OVERLAY_STATUS_CELLS of them - seven with BATT (2026-10-30);
            // six here left the seventh cell without a control, so MSG
            // never drew. The alert blocks first, under the cells; the
            // icons after them.
            OVERLAY_STATUS_BACK(0);
            OVERLAY_STATUS_BACK(1);
            OVERLAY_STATUS_BACK(2);
            OVERLAY_STATUS_BACK(3);
            OVERLAY_STATUS_BACK(4);
            OVERLAY_STATUS_BACK(5);
            OVERLAY_STATUS_BACK(6);
            OVERLAY_STATUS_CELL(0);
            OVERLAY_STATUS_CELL(1);
            OVERLAY_STATUS_CELL(2);
            OVERLAY_STATUS_CELL(3);
            OVERLAY_STATUS_CELL(4);
            OVERLAY_STATUS_CELL(5);
            OVERLAY_STATUS_CELL(6);
            OVERLAY_STATUS_ICON(0);
            OVERLAY_STATUS_ICON(1);
            OVERLAY_STATUS_ICON(2);
            OVERLAY_STATUS_ICON(3);
            OVERLAY_STATUS_ICON(4);
            OVERLAY_STATUS_ICON(5);
            OVERLAY_STATUS_ICON(6);
            OVERLAY_STATUS_SEP(0);
            OVERLAY_STATUS_SEP(1);
            OVERLAY_STATUS_SEP(2);
            OVERLAY_STATUS_SEP(3);
            OVERLAY_STATUS_SEP(4);
            OVERLAY_STATUS_SEP(5);
            OVERLAY_NET_CELL(0);
            OVERLAY_NET_CELL(1);
            OVERLAY_NET_CELL(2);
            OVERLAY_NET_CELL(3);
            // The radio rows' further cells (RADIO_OVERLAY_ROWS x RADIO_OVERLAY_CHIPS)
            // and each row's radio name (FUNC(overlayRadioRows)).
            OVERLAY_NET_CELL(4);
            OVERLAY_NET_CELL(5);
            OVERLAY_NET_CELL(6);
            OVERLAY_NET_CELL(7);
            OVERLAY_NET_CELL(8);
            OVERLAY_NET_CELL(9);
            OVERLAY_NET_CELL(10);
            OVERLAY_NET_CELL(11);
            OVERLAY_RADIO_NAME(0);
            OVERLAY_RADIO_NAME(1);
            OVERLAY_RADIO_NAME(2);
            // The net page marker, "2/3" (NET_PAGE_MARK; FUNC(overlayDraw)).
            class NetPage: RscText {
                idc = IDC_OVERLAY_NETPAGE;
                style = ST_CENTER;
                font = "RobotoCondensedBold";
                text = "";
                colorBackground[] = {0, 0, 0, 0};
                x = 0; y = 0; w = 0; h = 0;
            };
            class Frame: RscPicture {
                idc = IDC_OVERLAY_FRAME;
                text = "";
                x = 0; y = 0; w = 0; h = 0;
            };
        };
    };
    // THE SECOND DEVICE (dual, walking or flying): the same screen under its
    // own idd and its own uiNamespace name, a layer of its own
    // (OVERLAY_LAYERS, FUNC(overlayOpen)).
    class GVAR(overlay2): GVAR(overlay) {
        idd = IDD_OVERLAY2;
        onLoad = QUOTE(uiNamespace setVariable [ARR_2(QQGVAR(overlayDisplay2),_this select 0)]);
    };
};
