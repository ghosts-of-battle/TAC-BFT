// Only an admin or a BFT admin is offered it (tacbft_tacpad_fnc_appAllowed).
class CfgTacbftApps {
    class admin {
        displayName = "ADMIN";
        menu = 1;
        pane = "wide";
        condition = QUOTE([] call EFUNC(common,canSetUp));
    };
};
