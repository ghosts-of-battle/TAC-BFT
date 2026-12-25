// THE TASK GRAPHICS of the bar's ATTACK, DEFEND and OBSTACLE tabs (TAC-BFT
// docs/DESIGN_BFT_UI.md section 14; TODO_BFT_DRAW_BAR.md "TASK_SHAPES"). One
// class per graphic:
//
//   tab        attack, defend or obstacle
//   name       the cell's text and the hover name
//   kind       line: from the first press (0, 0) to the second (1, 0), y to
//              the left, scaled by the length. area: the two presses are
//              opposite corners, 0 to 1 each way
//   parts[]    {"l", points} a line; {"d", points} dashed; {"a", points} a
//              line with an arrow head on its last point; {"z", points} a
//              closed outline; {"c", {x, y}, r, from, to} an arc, degrees
//              anticlockwise from +x; {"t", "B", {x, y}} a letter or word
//   hostile[]  the enemy form (drawn when OPFOR is the colour); empty: parts
//
// Shapes after the US/NATO task graphics, drawn from memory of the common
// forms; not checked against MIL-STD-2525 line by line.

class CfgTacbftTaskShapes {
    // ---- ATTACK --------------------------------------------------------------
    class attack {
        tab = "attack"; name = "ATTACK"; kind = "line";
        parts[] = {{"a", {{0, 0}, {1, 0}}}};
        hostile[] = {{"a", {{0, 0}, {1, 0}}}, {"l", {{0, 0.12}, {0, -0.12}}}, {"l", {{0.1, 0.12}, {0.1, -0.12}}}};
    };
    class seize {
        tab = "attack"; name = "SEIZE"; kind = "line";
        parts[] = {{"c", {0, 0}, 0.08, 0, 360}, {"a", {{0.08, 0.02}, {0.3, 0.2}, {0.6, 0.22}, {0.85, 0.12}, {1, 0}}}, {"t", "S", {0.5, 0.08}}};
        hostile[] = {};
    };
    class clear {
        tab = "attack"; name = "CLEAR"; kind = "line";
        parts[] = {{"l", {{1, 0.3}, {1, -0.3}}}, {"a", {{0, 0.2}, {1, 0.2}}}, {"a", {{0, 0}, {1, 0}}}, {"a", {{0, -0.2}, {1, -0.2}}}, {"t", "C", {0.5, 0.1}}};
        hostile[] = {};
    };
    class breach {
        tab = "attack"; name = "BREACH"; kind = "line";
        parts[] = {{"l", {{0, 0.45}, {0.15, 0.3}, {1, 0.3}}}, {"l", {{0, -0.45}, {0.15, -0.3}, {1, -0.3}}}, {"l", {{1, 0.3}, {1, -0.3}}}, {"t", "B", {0.55, 0}}};
        hostile[] = {};
    };
    class bypass {
        tab = "attack"; name = "BYPASS"; kind = "line";
        parts[] = {{"a", {{0, 0}, {0, 0.3}, {1, 0.3}}}, {"a", {{0, 0}, {0, -0.3}, {1, -0.3}}}, {"t", "B", {0.5, 0}}};
        hostile[] = {};
    };
    class fix {
        tab = "attack"; name = "FIX"; kind = "line";
        parts[] = {{"a", {{0, 0}, {0.2, 0}, {0.3, 0.1}, {0.4, -0.1}, {0.5, 0.1}, {0.6, -0.1}, {0.7, 0.1}, {0.8, 0}, {1, 0}}}, {"t", "F", {0.5, 0.22}}};
        hostile[] = {};
    };
    class isolate {
        tab = "attack"; name = "ISOLATE"; kind = "line";
        parts[] = {{"c", {0.5, 0}, 0.5, 25, 335}, {"a", {{0.95, -0.21}, {0.8, -0.1}}}, {"t", "I", {0.5, 0}}};
        hostile[] = {};
    };
    class interdict {
        tab = "attack"; name = "INTERDICT"; kind = "line";
        parts[] = {{"a", {{0, 0}, {1, 0}}}, {"l", {{0.42, 0.14}, {0.58, -0.14}}}, {"l", {{0.42, -0.14}, {0.58, 0.14}}}, {"t", "I", {0.25, 0.14}}};
        hostile[] = {};
    };
    class neutralize {
        tab = "attack"; name = "NEUTRALIZE"; kind = "line";
        parts[] = {{"l", {{0, -0.5}, {1, 0.5}}}, {"d", {{0, 0.5}, {1, -0.5}}}, {"t", "N", {0.5, 0.25}}};
        hostile[] = {};
    };
    class destroy {
        tab = "attack"; name = "DESTROY"; kind = "line";
        parts[] = {{"l", {{0, 0.5}, {1, -0.5}}}, {"l", {{0, -0.5}, {1, 0.5}}}, {"t", "D", {0.5, 0.25}}};
        hostile[] = {{"l", {{0, 0.5}, {1, -0.5}}}, {"l", {{0, -0.5}, {1, 0.5}}}, {"c", {0.5, 0}, 0.25, 0, 360}};
    };
    class suppress {
        tab = "attack"; name = "SUPPRESS"; kind = "line";
        parts[] = {{"a", {{0, 0}, {1, 0}}}, {"l", {{0.5, 0.18}, {0.5, -0.18}}}, {"t", "S", {0.28, 0.14}}};
        hostile[] = {};
    };
    class support_by_fire {
        tab = "attack"; name = "SBF"; kind = "line";
        parts[] = {{"l", {{0, 0.4}, {0, -0.4}}}, {"a", {{0, 0.4}, {1, 0.25}}}, {"a", {{0, -0.4}, {1, -0.25}}}, {"l", {{0, 0.4}, {-0.1, 0.5}}}, {"l", {{0, -0.4}, {-0.1, -0.5}}}};
        hostile[] = {};
    };
    class follow_assume {
        tab = "attack"; name = "FOLLOW ASSUME"; kind = "line";
        parts[] = {{"d", {{0, 0}, {0.75, 0}}}, {"a", {{0.75, 0}, {1, 0}}}};
        hostile[] = {};
    };
    class follow_support {
        tab = "attack"; name = "FOLLOW SUPPORT"; kind = "line";
        parts[] = {{"d", {{0, 0}, {0.85, 0}}}, {"z", {{0.85, 0.12}, {1, 0}, {0.85, -0.12}}}};
        hostile[] = {};
    };
    class canalize {
        tab = "attack"; name = "CANALIZE"; kind = "line";
        parts[] = {{"l", {{0, 0.4}, {1, 0.15}}}, {"l", {{0, -0.4}, {1, -0.15}}}, {"t", "C", {0.5, 0}}};
        hostile[] = {};
    };
    class contain {
        tab = "attack"; name = "CONTAIN"; kind = "line";
        parts[] = {{"c", {1, 0}, 0.45, 90, 270}, {"a", {{0, 0}, {0.55, 0}}}, {"t", "C", {0.8, 0}}};
        hostile[] = {};
    };
    class turn {
        tab = "attack"; name = "TURN"; kind = "line";
        parts[] = {{"a", {{0, 0}, {0.55, 0}, {0.8, 0.08}, {0.95, 0.22}, {1, 0.4}}}, {"t", "T", {0.35, 0.12}}};
        hostile[] = {};
    };
    class disrupt {
        tab = "attack"; name = "DISRUPT"; kind = "line";
        parts[] = {{"a", {{0, 0.15}, {0.6, 0.15}}}, {"a", {{0, 0}, {1, 0}}}, {"a", {{0, -0.15}, {0.8, -0.15}}}, {"t", "D", {0.2, 0.32}}};
        hostile[] = {};
    };
    class defeat {
        tab = "attack"; name = "DEFEAT"; kind = "line";
        parts[] = {{"a", {{0, 0}, {1, 0}}}, {"t", "DEFEAT", {0.5, 0.15}}};
        hostile[] = {};
    };
    class reduce {
        tab = "attack"; name = "REDUCE"; kind = "line";
        parts[] = {{"a", {{0, 0}, {1, 0}}}, {"t", "REDUCE", {0.5, 0.15}}};
        hostile[] = {};
    };

    // ---- DEFEND --------------------------------------------------------------
    class battle_position {
        tab = "defend"; name = "DEFEND BP"; kind = "area";
        parts[] = {{"z", {{0, 0}, {1, 0}, {1, 1}, {0, 1}}}, {"t", "BP", {0.5, 0.5}}};
        hostile[] = {};
    };
    class strong_point {
        tab = "defend"; name = "STRONG POINT"; kind = "area";
        parts[] = {{"z", {{0, 0}, {1, 0}, {1, 1}, {0, 1}}}, {"l", {{0, 0}, {-0.08, -0.08}}}, {"l", {{1, 0}, {1.08, -0.08}}}, {"l", {{1, 1}, {1.08, 1.08}}}, {"l", {{0, 1}, {-0.08, 1.08}}}, {"t", "SP", {0.5, 0.5}}};
        hostile[] = {};
    };
    class retain {
        tab = "defend"; name = "RETAIN"; kind = "line";
        parts[] = {{"c", {0.5, 0}, 0.5, 0, 360}, {"l", {{0.5, 0.5}, {0.5, 0.62}}}, {"l", {{0.5, -0.5}, {0.5, -0.62}}}, {"l", {{0, 0}, {-0.12, 0}}}, {"l", {{1, 0}, {1.12, 0}}}, {"t", "R", {0.5, 0}}};
        hostile[] = {};
    };
    class secure {
        tab = "defend"; name = "SECURE"; kind = "line";
        parts[] = {{"c", {0.5, 0}, 0.5, 40, 360}, {"a", {{0.88, 0.32}, {0.9, 0.3}}}, {"t", "S", {0.5, 0}}};
        hostile[] = {};
    };
    class occupy {
        tab = "defend"; name = "OCCUPY"; kind = "line";
        parts[] = {{"c", {0.5, 0}, 0.5, 40, 360}, {"l", {{0.82, 0.42}, {1, 0.2}}}, {"l", {{0.82, 0.2}, {1, 0.42}}}, {"t", "O", {0.5, 0}}};
        hostile[] = {};
    };
    class block {
        tab = "defend"; name = "BLOCK"; kind = "line";
        parts[] = {{"l", {{1, 0.4}, {1, -0.4}}}, {"l", {{0, 0}, {1, 0}}}, {"t", "B", {0.5, 0.12}}};
        hostile[] = {};
    };
    class delay {
        tab = "defend"; name = "DELAY"; kind = "line";
        parts[] = {{"l", {{1, 0}, {0.2, 0}}}, {"c", {0.2, 0.15}, 0.15, 90, 270}, {"a", {{0.2, 0.3}, {0.45, 0.3}}}, {"t", "D", {0.6, 0.12}}};
        hostile[] = {};
    };
    class withdraw {
        tab = "defend"; name = "WITHDRAW"; kind = "line";
        parts[] = {{"a", {{0, 0}, {1, 0}}}, {"l", {{0.05, 0.25}, {0.05, -0.25}}}, {"t", "W", {0.5, 0.12}}};
        hostile[] = {};
    };
    class disengage {
        tab = "defend"; name = "DISENGAGE"; kind = "line";
        parts[] = {{"a", {{0, 0}, {1, 0}}}, {"l", {{0, 0.3}, {0, -0.3}}}, {"t", "D", {0.5, 0.12}}};
        hostile[] = {{"a", {{0, 0}, {1, 0}}}, {"l", {{0, 0.3}, {0, -0.3}}}, {"l", {{0.1, 0.3}, {0.1, -0.3}}}};
    };
    class screen {
        tab = "defend"; name = "SCREEN"; kind = "line";
        parts[] = {{"a", {{0.4, 0}, {0.1, 0}, {0, 0.25}}}, {"a", {{0.6, 0}, {0.9, 0}, {1, 0.25}}}, {"t", "S", {0.5, 0}}};
        hostile[] = {};
    };
    class guard {
        tab = "defend"; name = "GUARD"; kind = "line";
        parts[] = {{"a", {{0.4, 0}, {0.1, 0}, {0, 0.25}}}, {"a", {{0.6, 0}, {0.9, 0}, {1, 0.25}}}, {"t", "G", {0.5, 0}}};
        hostile[] = {};
    };
    class cover {
        tab = "defend"; name = "COVER"; kind = "line";
        parts[] = {{"a", {{0.4, 0}, {0.1, 0}, {0, 0.25}}}, {"a", {{0.6, 0}, {0.9, 0}, {1, 0.25}}}, {"t", "C", {0.5, 0}}};
        hostile[] = {};
    };
    class ambush {
        tab = "defend"; name = "AMBUSH"; kind = "line";
        parts[] = {{"c", {0, 0}, 0.4, -60, 60}, {"a", {{0.4, 0.25}, {1, 0.25}}}, {"a", {{0.4, 0}, {1, 0}}}, {"a", {{0.4, -0.25}, {1, -0.25}}}};
        hostile[] = {};
    };
    class engagement_area {
        tab = "defend"; name = "ENGAGEMENT AREA"; kind = "area";
        parts[] = {{"z", {{0, 0}, {1, 0}, {1, 1}, {0, 1}}}, {"t", "EA", {0.5, 0.5}}};
        hostile[] = {};
    };

    // ---- OBSTACLE ------------------------------------------------------------
    class obstacle_line {
        tab = "obstacle"; name = "OBSTACLE LINE"; kind = "line";
        parts[] = {{"l", {{0, 0}, {0.1, 0.08}, {0.2, 0}, {0.3, 0.08}, {0.4, 0}, {0.5, 0.08}, {0.6, 0}, {0.7, 0.08}, {0.8, 0}, {0.9, 0.08}, {1, 0}}}};
        hostile[] = {};
    };
    class minefield {
        tab = "obstacle"; name = "MINEFIELD"; kind = "area";
        parts[] = {{"z", {{0, 0}, {1, 0}, {1, 1}, {0, 1}}}, {"c", {0.3, 0.5}, 0.07, 0, 360}, {"c", {0.5, 0.5}, 0.07, 0, 360}, {"c", {0.7, 0.5}, 0.07, 0, 360}};
        hostile[] = {};
    };
    class wire {
        tab = "obstacle"; name = "WIRE"; kind = "line";
        parts[] = {{"l", {{0, 0}, {1, 0}}}, {"l", {{0.15, 0.07}, {0.25, -0.07}}}, {"l", {{0.15, -0.07}, {0.25, 0.07}}}, {"l", {{0.45, 0.07}, {0.55, -0.07}}}, {"l", {{0.45, -0.07}, {0.55, 0.07}}}, {"l", {{0.75, 0.07}, {0.85, -0.07}}}, {"l", {{0.75, -0.07}, {0.85, 0.07}}}};
        hostile[] = {};
    };
    class ditch {
        tab = "obstacle"; name = "DITCH"; kind = "line";
        parts[] = {{"l", {{0, 0}, {1, 0}}}, {"l", {{0.1, 0}, {0.1, 0.08}}}, {"l", {{0.3, 0}, {0.3, 0.08}}}, {"l", {{0.5, 0}, {0.5, 0.08}}}, {"l", {{0.7, 0}, {0.7, 0.08}}}, {"l", {{0.9, 0}, {0.9, 0.08}}}};
        hostile[] = {};
    };
    class abatis {
        tab = "obstacle"; name = "ABATIS"; kind = "line";
        parts[] = {{"l", {{0, 0}, {0.4, 0}, {0.5, 0.25}, {0.6, 0}, {1, 0}}}};
        hostile[] = {};
    };
    class gap_lane {
        tab = "obstacle"; name = "GAP OR LANE"; kind = "line";
        parts[] = {{"l", {{0, 0.3}, {0.3, 0.3}, {0.3, 0.45}}}, {"l", {{0, -0.3}, {0.3, -0.3}, {0.3, -0.45}}}, {"l", {{1, 0.3}, {0.7, 0.3}, {0.7, 0.45}}}, {"l", {{1, -0.3}, {0.7, -0.3}, {0.7, -0.45}}}};
        hostile[] = {};
    };
    class effect_block {
        tab = "obstacle"; name = "EFFECT BLOCK"; kind = "line";
        parts[] = {{"l", {{1, 0.4}, {1, -0.4}}}, {"l", {{0, 0}, {1, 0}}}, {"t", "BLOCK", {0.5, 0.14}}};
        hostile[] = {};
    };
    class effect_turn {
        tab = "obstacle"; name = "EFFECT TURN"; kind = "line";
        parts[] = {{"a", {{0, 0}, {0.6, 0}, {0.85, 0.1}, {1, 0.35}}}, {"t", "TURN", {0.35, 0.14}}};
        hostile[] = {};
    };
    class effect_fix {
        tab = "obstacle"; name = "EFFECT FIX"; kind = "line";
        parts[] = {{"a", {{0, 0}, {0.2, 0}, {0.3, 0.1}, {0.4, -0.1}, {0.5, 0.1}, {0.6, -0.1}, {0.7, 0.1}, {0.8, 0}, {1, 0}}}, {"t", "FIX", {0.5, 0.22}}};
        hostile[] = {};
    };
    class effect_disrupt {
        tab = "obstacle"; name = "EFFECT DISRUPT"; kind = "line";
        parts[] = {{"a", {{0, 0.15}, {0.6, 0.15}}}, {"a", {{0, 0}, {1, 0}}}, {"a", {{0, -0.15}, {0.8, -0.15}}}, {"t", "DISRUPT", {0.3, 0.32}}};
        hostile[] = {};
    };
    class contaminated {
        tab = "obstacle"; name = "CONTAMINATED"; kind = "area";
        parts[] = {{"z", {{0, 0}, {1, 0}, {1, 1}, {0, 1}}}, {"t", "CBRN", {0.5, 0.5}}};
        hostile[] = {};
    };
};
