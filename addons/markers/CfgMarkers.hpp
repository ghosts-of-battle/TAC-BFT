// Our own markers (the same set the host mods carry in their map addon):
// CAS points, drop and landing zones, assault, support, dive points, downed
// aircrew. The draw bar lists them under its OURS tab (tacbft_draw_fnc_catalog
// finds them by this addon, not by name).
class CfgMarkers {
    class iconcasap {
        name = "CAS Action Point";
        icon = "\z\tacbft\addons\markers\data\aap.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconcasbp {
        name = "CAS Battle Point";
        icon = "\z\tacbft\addons\markers\data\abp.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconcascp {
        name = "CAS Control Point";
        icon = "\z\tacbft\addons\markers\data\acp.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconcasop {
        name = "CAS Orbit Point";
        icon = "\z\tacbft\addons\markers\data\orbit.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconcasip {
        name = "CAS Initiation Point";
        icon = "\z\tacbft\addons\markers\data\aip.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconcascck {
        name = "CAS Communications Point";
        icon = "\z\tacbft\addons\markers\data\ackp.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconcasep {
        name = "CAS Egress Point";
        icon = "\z\tacbft\addons\markers\data\aep.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconcasdz {
        name = "Drop Zone";
        icon = "\z\tacbft\addons\markers\data\DZ.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconcasilz {
        name = "Landing Zone Insertion";
        icon = "\z\tacbft\addons\markers\data\ILZ.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconcaselz {
        name = "Landing Zone Extraction";
        icon = "\z\tacbft\addons\markers\data\ELZ.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconcasflz {
        name =  "Landing Zone False\Fake";
        icon = "\z\tacbft\addons\markers\data\FLZ.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconassultd {
        name = "Assult";
        icon = "\z\tacbft\addons\markers\data\assult.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconsupportd {
        name = "Support";
        icon = "\z\tacbft\addons\markers\data\support.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconXMARKx {
        name = "X";
        icon = "\z\tacbft\addons\markers\data\x.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconXMARKnrp {
        name = "Dive Referance Point";
        icon = "\z\tacbft\addons\markers\data\nrp.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconXMARKnsp {
        name = "Dive Special Referance Point";
        icon = "\z\tacbft\addons\markers\data\nsp.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconXMARKnnp {
        name = "Dive Navigation Point";
        icon = "\z\tacbft\addons\markers\data\nnp.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconXMARKdive {
        name = "Dive Point";
        icon = "\z\tacbft\addons\markers\data\dive.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconXMARKsurface {
        name = "Dive Surface Point";
        icon = "\z\tacbft\addons\markers\data\surface.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconXMARKland {
        name = "Dive\Amphibious Landing Point";
        icon = "\z\tacbft\addons\markers\data\land.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconXMARKacrew {
        name = "Downed Aircrew";
        icon = "\z\tacbft\addons\markers\data\down.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconcasapsym {
        name = "CAS Action Point (Symbol)";
        icon = "\z\tacbft\addons\markers\data\AP.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconcasbpsym {
        name = "CAS Battle Point (Symbol)";
        icon = "\z\tacbft\addons\markers\data\BP.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconcascpsym {
        name = "CAS Control Point (Symbol)";
        icon = "\z\tacbft\addons\markers\data\CP.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconcasepsym {
        name = "CAS Egress Point (Symbol)";
        icon = "\z\tacbft\addons\markers\data\EP.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconcasipsym {
        name = "CAS Initiation Point (Symbol)";
        icon = "\z\tacbft\addons\markers\data\IP.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };
    class iconcaspup {
        name = "CAS Pull-Up Point";
        icon = "\z\tacbft\addons\markers\data\pup.paa";
        size = 24;
        shadow = "False";
        scope=2;
        scopeCurator=2;
        markerClass="xmark_assets";
        color[] = {1, 1, 1, 1};
    };

    // The control points' own markers (user, 2026-12-13; tools/gen_point_marks.py
    // draws them). CfgTacbftMeasures names the control each one carries.
    #define POINT_MARK(ID,NAME) \
        class GVAR(ID) { \
            name = NAME; \
            icon = QPATHTOF(data\TRIPLES(pt,ID,ca).paa); \
            size = 24; \
            shadow = "False"; \
            scope = 2; \
            scopeCurator = 2; \
            markerClass = "xmark_assets"; \
            color[] = {1, 1, 1, 1}; \
        }
    POINT_MARK(lz,"Landing Zone");
    POINT_MARK(pz,"Pickup Zone");
    POINT_MARK(wp,"Waypoint");
    POINT_MARK(pop,"Pop-Up Point");
    POINT_MARK(coord,"Coordinating Point");
    POINT_MARK(rly,"Rally Point");
    POINT_MARK(ckp,"Checkpoint");
    POINT_MARK(trp,"Target Reference Point");
    POINT_MARK(axp,"Ambulance Exchange Point");
    POINT_MARK(contact,"Contact Point");
    POINT_MARK(dp,"Decision Point");
    POINT_MARK(lu,"Linkup Point");
    POINT_MARK(pp,"Passage Point");
    POINT_MARK(pd,"Point of Departure");
    POINT_MARK(rp,"Release Point");
    POINT_MARK(sp,"Start Point");
    POINT_MARK(farp,"FARP");
};
