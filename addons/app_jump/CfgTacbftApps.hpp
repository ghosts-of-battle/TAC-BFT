// In the tablet's MENU and on the app keys (tacbft_tacpad CfgTacbftApps.hpp),
// for aircraft crew and the group leaders riding in back (FUNC(allowed)).
class CfgTacbftApps {
    class jump {
        displayName = "JUMP";
        menu = 1;
        key = 1;
        pane = "small";
        condition = "[] call tacbft_app_jump_fnc_allowed";
    };
};
