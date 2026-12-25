// THE MAP'S OWN ICONS AT ONE SIZE (user, 2026-12-24: "I want the map icons to
// stay one single size. Not grow to be the entire size of the map as I zoom
// out"). RscMapControl grows these up to 4x zoomed out (coefMax 4); here they
// keep their size (coefMin = coefMax = 1), with the game's own icon, size and
// colour. Included inside every device's map class (devices dialog.hpp,
// overlay.hpp, atak screen.hpp).
class Bush {
    icon = "\A3\ui_f\data\map\mapcontrol\bush_ca.paa";
    size = 7;
    importance = 0.2 * 14 * 0.05 * 0.05;
    coefMin = 1;
    coefMax = 1;
    color[] = {0.45, 0.64, 0.33, 0.4};
};
class Rock {
    icon = "\A3\ui_f\data\map\mapcontrol\rock_ca.paa";
    size = 12;
    importance = 0.5 * 12 * 0.05;
    coefMin = 1;
    coefMax = 1;
    color[] = {0.1, 0.1, 0.1, 0.8};
};
class SmallTree {
    icon = "\A3\ui_f\data\map\mapcontrol\bush_ca.paa";
    size = 12;
    importance = 0.6 * 12 * 0.05;
    coefMin = 1;
    coefMax = 1;
    color[] = {0.45, 0.64, 0.33, 0.4};
};
class Tree {
    icon = "\A3\ui_f\data\map\mapcontrol\bush_ca.paa";
    size = 12;
    importance = 0.9 * 16 * 0.05;
    coefMin = 1;
    coefMax = 1;
    color[] = {0.45, 0.64, 0.33, 0.4};
};
class Bunker {
    icon = "\A3\ui_f\data\map\mapcontrol\bunker_ca.paa";
    size = 14;
    importance = 1.5 * 14 * 0.05;
    coefMin = 1;
    coefMax = 1;
    color[] = {0, 0, 0, 1};
};
class Fortress {
    icon = "\A3\ui_f\data\map\mapcontrol\bunker_ca.paa";
    size = 16;
    importance = 2 * 16 * 0.05;
    coefMin = 1;
    coefMax = 1;
    color[] = {0, 0, 0, 1};
};
class Fountain {
    icon = "\A3\ui_f\data\map\mapcontrol\fountain_ca.paa";
    size = 11;
    importance = 1 * 12 * 0.05;
    coefMin = 1;
    coefMax = 1;
    color[] = {0, 0, 0, 1};
};
class Ruin {
    icon = "\A3\ui_f\data\map\mapcontrol\ruin_ca.paa";
    size = 16;
    importance = 1.2 * 16 * 0.05;
    coefMin = 1;
    coefMax = 1;
    color[] = {0, 0, 0, 1};
};
class Stack {
    icon = "\A3\ui_f\data\map\mapcontrol\stack_ca.paa";
    size = 20;
    importance = 2 * 16 * 0.05;
    coefMin = 1;
    coefMax = 1;
    color[] = {0, 0, 0, 1};
};
class Tourism {
    icon = "\A3\ui_f\data\map\mapcontrol\tourism_ca.paa";
    size = 16;
    importance = 1 * 16 * 0.05;
    coefMin = 1;
    coefMax = 1;
    color[] = {0, 0, 0, 1};
};
class ViewTower {
    icon = "\A3\ui_f\data\map\mapcontrol\viewtower_ca.paa";
    size = 16;
    importance = 2.5 * 16 * 0.05;
    coefMin = 1;
    coefMax = 1;
    color[] = {0, 0, 0, 1};
};
