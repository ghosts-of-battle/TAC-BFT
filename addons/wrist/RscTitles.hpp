// The raised watch: an RscTitles layer, like the ACE3 altimeter's, so the game
// stays live underneath (docs/DESIGN_WATCH.md section 4). Its controls are
// made by FUNC(show) with ctrlCreate, because position and size are the
// player's settings.
class RscTitles {
    class GVAR(display) {
        idd = -1;
        enableSimulation = 1;
        movingEnable = 0;
        fadeIn = 0;
        fadeOut = 0;
        duration = 1e10;
        onLoad = QUOTE(uiNamespace setVariable [ARR_2(QQGVAR(display),_this select 0)]);
        class controls {};
    };
};

// One line of screen text, centred, flush left or flush right on its x. No
// colour or font here: FUNC(text) sets them from the tablet theme.
class RscText;
class GVAR(textC): RscText {
    idc = -1;
    style = ST_CENTER;
    shadow = 0;
    text = "";
    colorBackground[] = {0, 0, 0, 0};
};
class GVAR(textL): GVAR(textC) {
    style = ST_LEFT;
};
class GVAR(textR): GVAR(textC) {
    style = ST_RIGHT;
};
