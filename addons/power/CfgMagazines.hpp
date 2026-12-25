// THE CHARGING PACK (user, 2026-12-24: "connect charging pack"). A magazine,
// so each pack carries its charges as its round count and the inventory shows
// how many are left. Not loadable in any weapon. The picture is the devices'
// BATT status icon until it has its own; on the ground it wears the default
// magazine model (not checked in game).
// ACE_isUnique: ACE Arsenal lists it under misc items (not checked in game).

class CfgMagazines {
    class CA_Magazine;

    class GVAR(pack): CA_Magazine {
        author = QAUTHOR;
        scope = 2;
        scopeArsenal = 2;
        scopeCurator = 2;
        displayName = "Charging Pack";
        displayNameShort = "Charging Pack";
        descriptionShort = "Charges every device you carry. One charge a use. ACE self-interaction > Connect charging pack, or its key in Configure Addons.";
        picture = PACK_ICON;
        count = PACK_CHARGES;
        mass = PACK_MASS;
        type = MAGAZINE_TYPE_ITEM;
        ACE_isUnique = 1;
    };
};
