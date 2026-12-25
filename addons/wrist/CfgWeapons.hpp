// TAC//WRIST - a watch-slot item, on the pattern of the ACE3 altimeter
// (docs/DESIGN_WATCH.md section 2): a child of the vanilla watch, tagged
// ACE_hideItemType = "Watch" so ACE hides the analogue watch while it is worn.
// Nothing here is taken from ACE.
class CfgWeapons {
    class ItemWatch;
    class GVAR(watch): ItemWatch {
        ACE_hideItemType = "Watch";
        author = "YonV";
        displayName = "NGBM Watch";
        descriptionShort = "TAC//WRIST. A smart watch in the watch slot. The watch key raises it: time, squad, navigation, HALO, dive and net screens. With a phone, side device or tablet it shows your squad and nets.";
        picture = QPATHTOF(data\wrist_icon_ca.paa);
    };
};
