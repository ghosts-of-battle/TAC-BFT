// THE MISSION'S TWO THEMES (user, 2026-12-20: "limit it to two themes"):
// SETTINGS > THEME's THIS MISSION'S cards (FUNC(missionSchemes)). Data, so a
// config file and not CBA (user, 2026-12-24: "the config file should be for
// ... larger items"; docs/new/SETTINGS_CONFIG.md).
//
// The mod's two are below. A mission sets its own in a class of the same name
// in description.ext (its tac\bft\themes.hpp): a theme class it gives takes
// each field from there, a field it leaves out keeps the mod's. An empty name:
// no such theme.
//   name        the name on the card
//   ground      the screen's ground (its background)
//   ink         the text and lines
//   accent      selection, alerts
//   button      the buttons
//   buttonText  the buttons' text
// Colours are {r, g, b} from 0 to 1, or "#RRGGBB".
class CfgTacbftThemes {
    class Theme1 {
        name = "EMBER";
        ground[] = {0.10588, 0.09020, 0.08235};
        ink[] = {0.93725, 0.90588, 0.87451};
        accent[] = {0.87059, 0.36078, 0.18824};
        button[] = {0.18039, 0.15294, 0.13725};
        buttonText[] = {0.93725, 0.90588, 0.87451};
    };
    // COAST: its buttons a shade under its ground, their text its ink.
    class Theme2 {
        name = "COAST";
        ground[] = {0.89020, 0.90196, 0.90980};
        ink[] = {0.07059, 0.14118, 0.22745};
        accent[] = {0.23922, 0.54510, 0.84706};
        button[] = {0.78824, 0.80784, 0.82745};
        buttonText[] = {0.07059, 0.14118, 0.22745};
    };
};
