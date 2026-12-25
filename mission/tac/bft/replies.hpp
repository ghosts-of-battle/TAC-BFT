// TAC-BMS quick replies, per message template and per side (class CfgTacbftReplies).
// The buttons under a thread, and on the device keys when you read it.
//
// One class per template; the class name is the template's id (the list is in the
// mod's README, "Editing a message template"). Two lists, each optional:
//   sender[]    for who sent the template (on a support request: the ground)
//   receiver[]  for everyone else (on a support request: the crew)
// A list here replaces the mod's list for that side; a side left out keeps
// the mod's. An empty list {} means no quick replies for that side.
//
// An entry is one of:
//   "roger"                 a template's id: sends that template
//   {"ACCEPT", "inprogress"}  that template, its button named ACCEPT
//   "EN ROUTE"              anything else: sent as those words
// A template the thread does not take at that moment is not shown.
// Remove the // in front of the lines to use them.
class CfgTacbftReplies {
    // class casevac {
    //     sender[] = {"execute", "goaround", "abort", "status", "close"};
    //     receiver[] = {{"ACCEPT", "inprogress"}, "EN ROUTE", "ON STATION"};
    // };
};
