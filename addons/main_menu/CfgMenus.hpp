
class EMM_mainMenu_CfgMenus {
    class VN {
        class menus {
            class MainMenu;
            class MultiplayerVN: MainMenu {
                items[] = {"tacbft", "ServerBrowser", "SOGPrairieFire", "MikeForce", "Exit"};

                class ServerBrowser;
                class tacbft: ServerBrowser {
                    action = QUOTE(call (uiNamespace getVariable QQFUNC(join)));
                    text = "TAC-BFT";
                };
            };
        };
    };
};
