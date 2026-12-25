// The quick replies under a thread, per card and per side (user, 2026-12-24:
// "for each template card, there should be a list of quick replies based on
// your role. Sender, receiver"): sender[] for who sent the card (on a support
// request, the people on the ground), receiver[] for the rest (the crew). A
// mission's tac\bft\replies.hpp class of the same name wins, list by list.
// An entry is a card id (that card), {"WORD", "cardid"} (that card under its
// word), or words (sent as words). A card the thread does not take at that
// moment is not shown. A card with no list for a side keeps the general row:
// ROGER, WILCO, ON TASK, CANTCO, CLOSE ... and the player's own phrases
// (tacbft_tacpad_fnc_readerQuickTiles).
class CfgTacbftReplies {
    class cas {
        sender[] = {"clearedhot", {"ENGAGE", "clearedengage"}, "continue", "allattack", "abort", "move", "status", "hold", "frago", "rtb", "close"};
    };
    class onstation {
        sender[] = {"move", "status", "hold", "abort", "frago", "rtb", "close"};
    };
    class resupply {
        sender[] = {"escort", "status", "abort", "frago", "rtb", "close"};
    };
    class qrf {
        sender[] = {"move", "escort", "status", "hold", "abort", "frago", "rtb", "close"};
    };
    class callforfire {
        sender[] = {"adjust", "ffe", "repeat", "checkfire", "record", "frago", {"EOM", "close"}};
    };
    class cffpolar {
        sender[] = {"adjust", "ffe", "repeat", "checkfire", "record", "frago", {"EOM", "close"}};
    };
    class cffshift {
        sender[] = {"adjust", "ffe", "repeat", "checkfire", "record", "frago", {"EOM", "close"}};
    };
    class pickup {
        sender[] = {"execute", "allin", "escort", "move", "status", "hold", "abort", "frago", "rtb", "close"};
    };
    class hlz {
        sender[] = {"execute", "allin", "goaround", "escort", "move", "status", "hold", "abort", "frago", "rtb", "close"};
    };
    class extract {
        sender[] = {"execute", "extractnow", "allin", "goaround", "escort", "status", "hold", "abort", "frago", "rtb", "close"};
    };
    class casevac {
        sender[] = {"execute", "goaround", "escort", "move", "status", "hold", "abort", "frago", "rtb", "close"};
        // Situational awareness only (user, 2026-12-24): ACCEPT takes the
        // request (ON TASK).
        receiver[] = {{"ACCEPT", "inprogress"}, "EN ROUTE", "ON STATION"};
    };
    class airdrop {
        sender[] = {"execute", "nodrop", "escort", "move", "status", "hold", "abort", "frago", "rtb", "close"};
    };
    class jump {
        sender[] = {"board", "go", "nodrop", "escort", "status", "abort", "frago", "rtb", "close"};
    };
};
