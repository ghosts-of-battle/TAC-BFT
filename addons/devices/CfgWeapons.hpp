// THE DEVICES AS ITEMS. Each is the vanilla GPS with a different name: it
// goes in the GPS slot, replaces the vanilla GPS there, and keeps the engine's
// own GPS behaviour (the mini-map stays available). The walking view shows
// only while one of these is assigned - see FUNC(overlayDevice) - and a
// player carries ONE of them.
//
// THE PICTURE is the device with a lit screen (tools/gen_device_icons.py), not
// the frame texture, whose screen is a transparent hole and read as an empty
// dark rectangle in the arsenal (user, 2026-10-21).
//
// On the ground they wear the vanilla UAV terminal's model (user, 2026-10-19):
// the frames are screen textures, not objects. The RDC has a model of its own
// in the MPU5 asset (tacbft_radios data\rdc.p3d, tools/gen_radios.py), not worn
// until the generated meshes have been seen in game - the MPU5's was reported
// invisible on the ground (addons/radios/README.md).

class CfgWeapons {
    class ItemGPS;
    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;

    class GVAR(phone): ItemGPS {
        author = QAUTHOR;
        MACRO_ITEM_COMMON
        displayName = "BMS Handheld";
        descriptionShort = "Handheld. A GPS with the unit's walking view on it: status, traffic, map and nets, bottom centre of the screen.";
        picture = QPATHTOF(data\phone_icon_ca.paa);
        model = "\A3\Drones_F\Weapons_F_Gamma\Items\UAV_controller_F.p3d";
    };

    // The MPU5's chest screen (user, 2026-10-30): the walking view where the
    // phone's is, and the tablet its carrier opens wears its frame.
    class GVAR(rdc): ItemGPS {
        author = QAUTHOR;
        MACRO_ITEM_COMMON
        displayName = "BMS RDC";
        descriptionShort = "Rugged Display Controller, the MPU5's chest screen. A GPS with the unit's walking view on it, bottom centre of the screen.";
        picture = QPATHTOF(data\rdc_icon_ca.paa);
        model = "\A3\Drones_F\Weapons_F_Gamma\Items\UAV_controller_F.p3d";
    };

    // THE FLIGHT DEVICES (user, 2026-12-22: "a pilot phone", "pilot side
    // devices", "dual pilot side devices"; FUNC(overlayDevices)), on foot and
    // in an aircraft. The infantry panels are gone (user, 2026-12-24: "The
    // flight panels should be the only ones"). The pictures are the phone's
    // and the panels' until their own are made.
    class GVAR(flightPhone): ItemGPS {
        author = QAUTHOR;
        MACRO_ITEM_COMMON
        displayName = "BMS Flight Handheld";
        descriptionShort = "Flight handheld. Bottom centre of the screen, on foot and in an aircraft.";
        picture = QPATHTOF(data\phone_icon_ca.paa);
        model = "\A3\Drones_F\Weapons_F_Gamma\Items\UAV_controller_F.p3d";
    };

    class GVAR(flightSide): ItemGPS {
        author = QAUTHOR;
        MACRO_ITEM_COMMON
        displayName = "BMS Flight Panel";
        descriptionShort = "Flight panel. One flight panel on a lower corner of the screen, on foot and in an aircraft.";
        picture = QPATHTOF(data\side_icon_ca.paa);
        model = "\A3\Drones_F\Weapons_F_Gamma\Items\UAV_controller_F.p3d";
    };

    // TWO FLIGHT PANELS, ONE DEVICE (user, 2026-12-24: "a left and a right,
    // and the right version of it has the F keys on the right, the left have
    // the left"): the panel with the F keys shows the apps, the other the map
    // (FUNC(overlayPair)). The item says which side has the F keys.
    class GVAR(flightDualLeft): ItemGPS {
        author = QAUTHOR;
        MACRO_ITEM_COMMON
        displayName = "BMS Flight Panels (Left)";
        descriptionShort = "Two flight panels, one on each lower corner of the screen. The left one has the F keys and shows your apps; the right one shows the map.";
        picture = QPATHTOF(data\side2_icon_ca.paa);
        model = "\A3\Drones_F\Weapons_F_Gamma\Items\UAV_controller_F.p3d";
    };

    class GVAR(flightDualRight): ItemGPS {
        author = QAUTHOR;
        MACRO_ITEM_COMMON
        displayName = "BMS Flight Panels (Right)";
        descriptionShort = "Two flight panels, one on each lower corner of the screen. The right one has the F keys and shows your apps; the left one shows the map.";
        picture = QPATHTOF(data\side2_icon_ca.paa);
        model = "\A3\Drones_F\Weapons_F_Gamma\Items\UAV_controller_F.p3d";
    };

    // THE TABLET AS AN ITEM (user, 2026-12-24: "if you don't have a tablet,
    // you don't get the tablet view. You just get an exploded phone view").
    // An inventory item, not a GPS-slot one, so a walking device and the tablet
    // are carried at once (user, 2026-12-24: "The terminal or the large tablet
    // needs to be an inventory item, not a terminal item"). In the inventory the
    // tablet key opens the tablet; without it the key enlarges the walking
    // device (FUNC(fullScreen)). Its own landscape picture, the tablet frame
    // with a lit screen (user, 2026-12-24: "in portrait when it should be
    // landscape"); the vanilla terminal's model until its own.
    class GVAR(tablet): CBA_MiscItem {
        author = QAUTHOR;
        MACRO_ITEM_COMMON
        displayName = "BMS Tablet";
        descriptionShort = "Tablet. The full battle management screen: the tablet key opens it.";
        picture = QPATHTOF(data\tablet_icon_ca.paa);
        model = "\A3\Drones_F\Weapons_F_Gamma\Items\UAV_controller_F.p3d";
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = TABLET_ITEM_MASS;
        };
    };
};
