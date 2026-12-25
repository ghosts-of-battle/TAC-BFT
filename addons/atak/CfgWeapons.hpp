// THE TWO ATAK PHONES (user, 2026-12-24), each its own item: the vanilla GPS
// under a TAC-BFT name, so each goes in the GPS slot or anywhere in the
// inventory (FUNC(carried) looks in both). On the ground each wears its own
// model, made in parallel (the path is set; the model is not checked in game).
// The pictures are the phone's until their own are made. No ATAK tablet (user,
// 2026-12-24: "the ATAK tablet should not be a thing ... There should be no
// such thing as that").

class CfgWeapons {
    class ItemGPS;

    class GVAR(s20): ItemGPS {
        author = QAUTHOR;
        MACRO_ITEM_COMMON
        displayName = "ATAK S20";
        descriptionShort = "ATAK phone. The map first, tied into TAC//MSG: walking view bottom of the screen, full screen on the tablet key.";
        picture = QPATHTOEF(devices,data\phone_icon_ca.paa);
        model = QPATHTOEF(devices,data\models\atak_s20.p3d);
    };

    class GVAR(jugg): ItemGPS {
        author = QAUTHOR;
        MACRO_ITEM_COMMON
        displayName = "ATAK S23";
        descriptionShort = "ATAK phone. The map first, tied into TAC//MSG: walking view bottom of the screen, full screen on the tablet key.";
        picture = QPATHTOEF(devices,data\phone_icon_ca.paa);
        model = QPATHTOEF(devices,data\models\atak_jugg.p3d);
    };
};
