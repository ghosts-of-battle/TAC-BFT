// TAC-BFT: this mission's message templates and colour sets. The standard ones are
// built into the mod. A new template class adds one; a built-in's class name replaces
// that one. Their text: TAC-BFT docs/new/BUILT_IN_TEMPLATES.hpp.

class TACBFTFR_Templates {
    // New: this mission's own.
    class lace {
        title = "LACE REPORT";
        short = "LACE";
        kind = "root";
        priority = "normal";
        subject = "LACE {Ammo.A}";
        replyableWith[] = {"roger", "close"};
        lineOrder[] = {"L1", "L2", "L3", "L4"};
        class Lines {
            class L1 {
                name = "Liquids";
                label = "LIQUIDS";
                class Fields {
                    class F1 {prefix = ""; hint = "Water"; type = "choice"; choices[] = {"GREEN", "AMBER", "RED", "BLACK"}; required = 1;};
                };
            };
            class L2 {
                name = "Ammo";
                label = "AMMO";
                class Fields {
                    class F1 {prefix = ""; hint = "Ammunition"; type = "choice"; choices[] = {"GREEN", "AMBER", "RED", "BLACK"}; required = 1;};
                };
            };
            class L3 {
                name = "Casualties";
                label = "CASUALTIES";
                class Fields {
                    class F1 {prefix = ""; hint = "How many"; type = "number"; min = 0; max = 50;};
                };
            };
            class L4 {
                name = "Equipment";
                label = "EQUIPMENT";
                class Fields {
                    class F1 {prefix = ""; hint = "What is broken or missing"; type = "textarea";};
                };
            };
        };
    };
};

// Colour sets for SETTINGS > COLOUR, THIS MISSION'S. "#RRGGBB" or "r,g,b" from 0
// to 1. button and buttonText may be left out.
class TACBFTFR_TacpadSchemes {
    class ember {
        name = "EMBER";
        ground = "#1B1715";
        ink = "#EFE7DF";
        accent = "#DE5C30";
        button = "#2E2723";
        buttonText = "#EFE7DF";
    };
    class coast {
        name = "COAST";
        ground = "#E3E6E8";
        ink = "#12243A";
        accent = "#3D8BD8";
    };
};
