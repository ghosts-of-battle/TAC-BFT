// THE MEASURE TYPE TABLE (docs/DESIGN_C2_APP.md "Measure type table"), one
// class per type, class name = type id. Read once by FUNC(measureTypes); C2
// (store, triggers, board, drawing tool) and the BFT views both use it.
//
// shapes[]   the drawing tool shapes the type allows
// colour[]   RGBA; red only for no-fire, no-fly and the threat (RGBA_MEASURE_*)
// dash       0/1     fillAlpha  0 = outline only (areas)
// layer      one of the bft LAYERS
// trigger    cross, cross_warn, near_warn, enter, near, nofire, air_leave, air_enter, none
// range      m, for near and near_warn
// reportable 0/1     alt  0 none, 1 optional, 2 required (altitude band)
// hudLocked  0/1 drawn in the HUD even with it off     board  0/1 can be a board column
// pointIcon  CfgMarkers class, point shapes only
// markers[]  more marker classes that carry this control (a point type with
//            MARKER in draw[] is always carried by its pointIcon)
// meaning    the control's meaning, the CONTROL drop-down's hover (DESIGN_OS.md 7.2)
// draw[]     the draw bar tools the type is a control for: LINE, FREE, SQUARE,
//            CIRCLE, MARKER (a point on a marker)
//
// Kept from the old C2 MEASURE_TYPES ids: phase_line, loa, boundary, route,
// axis, objective, no_fire_area, lz, rally_point, checkpoint.
class CfgTacbftMeasures {
    // Ground (DESIGN_C2_APP.md "Measures", Ground)
    class phase_line {
        displayName = "PHASE LINE";
        short = "PL";
        meaning = "Easily identifiable line used to control movement and timing";
        shapes[] = {"line"};
        colour[] = RGBA_MEASURE_BLUE;
        dash = 0;
        fillAlpha = 0;
        layer = "measures";
        trigger = "cross";
        range = 0;
        reportable = 1;
        alt = 0;
        hudLocked = 0;
        board = 1;
        pointIcon = "";
        draw[] = {"LINE", "FREE"};
    };
    class loa {
        displayName = "LIMIT OF ADVANCE";
        short = "LOA";
        meaning = "Phase line attacking elements may not go beyond";
        shapes[] = {"line"};
        colour[] = RGBA_MEASURE_AMBER;
        dash = 0;
        fillAlpha = 0;
        layer = "measures";
        trigger = "near_warn";
        range = 50;
        reportable = 1;
        alt = 0;
        hudLocked = 1;
        board = 1;
        pointIcon = "";
        draw[] = {"LINE"};
    };
    class boundary {
        displayName = "BOUNDARY";
        short = "BDY";
        meaning = "Divides surface areas to coordinate and deconflict adjacent units";
        shapes[] = {"line"};
        colour[] = RGBA_MEASURE_BLACK;
        dash = 0;
        fillAlpha = 0;
        layer = "measures";
        trigger = "cross_warn";
        range = 0;
        reportable = 0;
        alt = 0;
        hudLocked = 0;
        board = 0;
        pointIcon = "";
        draw[] = {"LINE", "FREE"};
    };
    class route {
        displayName = "ROUTE";
        short = "RTE";
        shapes[] = {"line", "corridor"};
        colour[] = RGBA_MEASURE_GREEN;
        dash = 0;
        fillAlpha = 0;
        layer = "measures";
        trigger = "none";
        range = 0;
        reportable = 0;
        alt = 0;
        hudLocked = 0;
        board = 0;
        pointIcon = "";
        draw[] = {"LINE", "FREE"};
    };
    class axis {
        displayName = "AXIS OF ADVANCE";
        short = "AXIS";
        meaning = "General route of advance given to a force - with freedom to manoeuvre";
        shapes[] = {"arrow"};
        colour[] = RGBA_MEASURE_BLUE;
        dash = 0;
        fillAlpha = 0;
        layer = "measures";
        trigger = "none";
        range = 0;
        reportable = 0;
        alt = 0;
        hudLocked = 0;
        board = 0;
        pointIcon = "";
        draw[] = {"LINE"};
    };
    // A named area (DESIGN_BFT_UI.md section 14, ISR's shape tag): a name on an
    // area, no trigger, not a board column.
    class named_area {
        displayName = "NAMED AREA OF INTEREST";
        short = "NAI";
        meaning = "Where information for a set requirement can be collected";
        shapes[] = {"area", "circle", "rectangle"};
        colour[] = RGBA_MEASURE_BLUE;
        dash = 1;
        fillAlpha = 0;
        layer = "measures";
        trigger = "none";
        range = 0;
        reportable = 0;
        alt = 0;
        hudLocked = 0;
        board = 0;
        pointIcon = "";
        draw[] = {"SQUARE", "CIRCLE"};
    };
    class objective {
        displayName = "OBJECTIVE";
        short = "OBJ";
        meaning = "Goal or terrain feature an operation is directed at";
        shapes[] = {"area", "circle"};
        colour[] = RGBA_MEASURE_BLUE;
        dash = 0;
        fillAlpha = 0.1;
        layer = "measures";
        trigger = "enter";
        range = 0;
        reportable = 1;
        alt = 0;
        hudLocked = 0;
        board = 1;
        pointIcon = "";
        draw[] = {"SQUARE", "CIRCLE"};
    };
    class no_fire_area {
        displayName = "NO FIRE AREA";
        short = "NFA";
        meaning = "No fires or effects of fires allowed";
        shapes[] = {"area", "circle"};
        colour[] = RGBA_MEASURE_RED;
        dash = 0;
        fillAlpha = 0.2;
        layer = "measures";
        trigger = "nofire";
        range = 0;
        reportable = 0;
        alt = 0;
        hudLocked = 1;
        board = 0;
        pointIcon = "";
        draw[] = {"SQUARE", "CIRCLE"};
    };
    class assembly_area {
        displayName = "ASSEMBLY AREA";
        short = "AA";
        meaning = "Where a command assembles before further action";
        shapes[] = {"area"};
        colour[] = RGBA_MEASURE_BLUE;
        dash = 1;
        fillAlpha = 0.08;
        layer = "measures";
        trigger = "enter";
        range = 0;
        reportable = 1;
        alt = 0;
        hudLocked = 0;
        board = 1;
        pointIcon = "";
        draw[] = {"SQUARE"};
    };
    class rally_point {
        displayName = "RALLY POINT";
        short = "RLY";
        meaning = "Easily identifiable point where dispersed units reassemble and reorganise";
        shapes[] = {"point"};
        colour[] = RGBA_MEASURE_BLUE;
        dash = 0;
        fillAlpha = 0;
        layer = "measures";
        trigger = "near";
        range = 25;
        reportable = 1;
        alt = 0;
        hudLocked = 0;
        board = 1;
        pointIcon = "tacbft_markers_rly";
        draw[] = {"MARKER"};
    };
    class checkpoint {
        displayName = "CHECKPOINT";
        short = "CP";
        meaning = "Point used to control movement - manoeuvre and orientation";
        shapes[] = {"point"};
        colour[] = RGBA_MEASURE_BLUE;
        dash = 0;
        fillAlpha = 0;
        layer = "measures";
        trigger = "near";
        range = 25;
        reportable = 1;
        alt = 0;
        hudLocked = 0;
        board = 1;
        pointIcon = "tacbft_markers_ckp";
        draw[] = {"MARKER"};
    };
    class trp {
        displayName = "TARGET REFERENCE POINT";
        short = "TRP";
        meaning = "Easily recognised point used to orient direct and indirect fires";
        shapes[] = {"point"};
        colour[] = RGBA_MEASURE_PURPLE;
        dash = 0;
        fillAlpha = 0;
        layer = "measures";
        trigger = "none";
        range = 0;
        reportable = 0;
        alt = 0;
        hudLocked = 0;
        board = 0;
        pointIcon = "tacbft_markers_trp";
        draw[] = {"MARKER"};
    };

    // Air (DESIGN_C2_APP.md "Measures", Air)
    class air_corridor {
        displayName = "AIR CORRIDOR";
        short = "AC";
        meaning = "Restricted 3D air route for friendly aircraft - to prevent friendly fire";
        shapes[] = {"corridor"};
        colour[] = RGBA_MEASURE_CYAN;
        dash = 0;
        fillAlpha = 0.08;
        layer = "airspace";
        trigger = "air_leave";
        range = 0;
        reportable = 0;
        alt = 2;
        hudLocked = 0;
        board = 0;
        pointIcon = "";
        draw[] = {"LINE"};
    };
    class roz {
        displayName = "RESTRICTED OPERATIONS ZONE";
        short = "ROZ";
        meaning = "Airspace for set missions (UAS orbits - special operations)";
        shapes[] = {"area", "circle"};
        colour[] = RGBA_MEASURE_CYAN;
        dash = 1;
        fillAlpha = 0.1;
        layer = "airspace";
        trigger = "air_enter";
        range = 0;
        reportable = 0;
        alt = 2;
        hudLocked = 0;
        board = 0;
        pointIcon = "";
        draw[] = {"CIRCLE"};
    };
    class no_fly_area {
        displayName = "NO FLY AREA";
        short = "NOFLY";
        shapes[] = {"area", "circle"};
        colour[] = RGBA_MEASURE_RED;
        dash = 1;
        fillAlpha = 0.15;
        layer = "airspace";
        trigger = "air_enter";
        range = 0;
        reportable = 0;
        alt = 1;
        hudLocked = 0;
        board = 0;
        pointIcon = "";
        draw[] = {"SQUARE", "CIRCLE"};
    };
    class holding_area {
        displayName = "HOLDING AREA";
        short = "HA";
        shapes[] = {"circle"};
        colour[] = RGBA_MEASURE_CYAN;
        dash = 1;
        fillAlpha = 0.05;
        layer = "airspace";
        trigger = "enter";
        range = 0;
        reportable = 1;
        alt = 2;
        hudLocked = 0;
        board = 1;
        pointIcon = "";
        draw[] = {"CIRCLE"};
    };
    class initial_point {
        displayName = "INITIAL POINT";
        short = "IP";
        meaning = "Well-defined point used as the start of an attack run on a target";
        shapes[] = {"point"};
        colour[] = RGBA_MEASURE_MAGENTA;
        dash = 0;
        fillAlpha = 0;
        layer = "airspace";
        trigger = "near";
        range = 200;
        reportable = 1;
        alt = 0;
        hudLocked = 0;
        board = 1;
        pointIcon = "iconcasip";
        markers[] = {"iconcasipsym"};
        draw[] = {"MARKER"};
    };
    class battle_position {
        displayName = "BATTLE POSITION";
        short = "BP";
        meaning = "Defensive location facing a likely enemy avenue of approach";
        shapes[] = {"area"};
        colour[] = RGBA_MEASURE_BLUE;
        dash = 0;
        fillAlpha = 0.08;
        layer = "airspace";
        trigger = "enter";
        range = 0;
        reportable = 1;
        alt = 0;
        hudLocked = 0;
        board = 1;
        pointIcon = "";
    };
    class waypoint {
        displayName = "WAYPOINT";
        short = "WP";
        meaning = "Point along a route used for navigation";
        shapes[] = {"point"};
        colour[] = RGBA_MEASURE_MAGENTA;
        dash = 0;
        fillAlpha = 0;
        layer = "airspace";
        trigger = "near";
        range = 200;
        reportable = 0;
        alt = 1;
        hudLocked = 0;
        board = 1;
        pointIcon = "tacbft_markers_wp";
        draw[] = {"MARKER"};
    };
    class landing_strip {
        displayName = "LANDING STRIP";
        short = "STRIP";
        shapes[] = {"corridor"};
        colour[] = RGBA_MEASURE_RUNWAY;
        dash = 0;
        fillAlpha = 0;
        layer = "runways";
        trigger = "none";
        range = 0;
        reportable = 0;
        alt = 0;
        hudLocked = 0;
        board = 0;
        pointIcon = "";
    };
    class lz {
        displayName = "LANDING ZONE";
        short = "LZ";
        meaning = "Ground area for aircraft to land";
        shapes[] = {"point", "circle", "area"};
        colour[] = RGBA_MEASURE_BLUE;
        dash = 0;
        fillAlpha = 0.08;
        layer = "measures";
        trigger = "near";
        range = 100;
        reportable = 1;
        alt = 0;
        hudLocked = 0;
        board = 1;
        pointIcon = "tacbft_markers_lz";
        markers[] = {"iconcasilz", "iconcaselz", "iconcasflz"};
        draw[] = {"MARKER", "SQUARE", "CIRCLE"};
    };
    class pz {
        displayName = "PICKUP ZONE";
        short = "PZ";
        meaning = "Ground area for aircraft to pick up troops and equipment";
        shapes[] = {"point", "circle", "area"};
        colour[] = RGBA_MEASURE_BLUE;
        dash = 0;
        fillAlpha = 0.08;
        layer = "measures";
        trigger = "near";
        range = 100;
        reportable = 1;
        alt = 0;
        hudLocked = 0;
        board = 1;
        pointIcon = "tacbft_markers_pz";
        draw[] = {"MARKER", "SQUARE", "CIRCLE"};
    };
    class farp {
        displayName = "FARP";
        short = "FARP";
        shapes[] = {"point"};
        colour[] = RGBA_MEASURE_BLUE;
        dash = 0;
        fillAlpha = 0;
        layer = "sustain";
        trigger = "near";
        range = 100;
        reportable = 1;
        alt = 0;
        hudLocked = 0;
        board = 1;
        pointIcon = "tacbft_markers_farp";
        draw[] = {"MARKER"};
    };
    class kill_box {
        displayName = "KILL BOX";
        short = "KB";
        shapes[] = {"rectangle"};
        colour[] = RGBA_MEASURE_PURPLE;
        dash = 0;
        fillAlpha = 0.08;
        layer = "airspace";
        trigger = "none";
        range = 0;
        reportable = 0;
        alt = 2;
        hudLocked = 0;
        board = 0;
        pointIcon = "";
        draw[] = {"SQUARE"};
    };
    class gun_target_line {
        displayName = "GUN-TARGET LINE";
        short = "GTL";
        shapes[] = {"line"};
        colour[] = RGBA_MEASURE_AMBER;
        dash = 1;
        fillAlpha = 0;
        layer = "impact";
        trigger = "cross_warn";
        range = 0;
        reportable = 0;
        alt = 1;
        hudLocked = 0;
        board = 0;
        pointIcon = "";
        draw[] = {};
    };
    class impact_area {
        displayName = "IMPACT AREA";
        short = "IA";
        shapes[] = {"circle", "ellipse", "area"};
        colour[] = RGBA_MEASURE_AMBER;
        dash = 1;
        fillAlpha = 0.12;
        layer = "impact";
        trigger = "air_enter";
        range = 0;
        reportable = 0;
        alt = 0;
        hudLocked = 0;
        board = 0;
        pointIcon = "";
        draw[] = {"SQUARE", "CIRCLE"};
    };
    class threat_ring {
        displayName = "THREAT RING";
        short = "THREAT";
        shapes[] = {"circle"};
        colour[] = RGBA_MEASURE_RED;
        dash = 0;
        fillAlpha = 0.05;
        layer = "threat";
        trigger = "air_enter";
        range = 0;
        reportable = 0;
        alt = 0;
        hudLocked = 0;
        board = 0;
        pointIcon = "";
    };

    // The rest of the owner's control list (DESIGN_OS.md 7.2).
    #include "CfgMeasuresControls.hpp"
};
