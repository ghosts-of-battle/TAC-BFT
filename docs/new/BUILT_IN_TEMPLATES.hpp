// Every message template built into TAC-BFT, as text.
// To change one: copy its whole class into TACBFTFR_Templates in your mission's
// tacbft_config.hpp, keep the class name, and edit it there. Yours replaces it.
// The mod does not read this file.

class TACBFTFR_Templates {
    class contactrep {
        title = "SALUTE";
        short = "SALUTE";
        anchor = "L.A";
        reportable = "spotrep";
        replyableWith[] = {"roger", "wilco", "inprogress", "cantco", "freetext", "close"};
        subject = "CONTACT {S.A} {U.A} - {L.A}";
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6", "L7"};
        class Lines {
            class L1 {
                name = "S";
                label = "SIZE";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Size of the element";
                        type = "text";
                        required = 1;
                    };
                };
            };
            class L2 {
                name = "A";
                label = "ACTIVITY";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Activity the element is performing";
                        type = "text";
                    };
                };
            };
            class L3 {
                name = "L";
                label = "LOCATION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Grid of contact";
                        type = "grid";
                        required = 1;
                        source = "mapClick";
                    };
                };
            };
            class L4 {
                name = "U";
                label = "UNIT";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Type of unit you believe the element to be";
                        type = "text";
                    };
                };
            };
            class L5 {
                name = "T";
                label = "TIME";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Time the unit was at this location";
                        type = "time";
                        autoFill = "missionTime";
                    };
                };
            };
            class L6 {
                name = "E";
                label = "EQUIPMENT";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Equipment the unit has";
                        type = "textarea";
                    };
                };
            };
            class L7 {
                name = "R";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Remarks";
                        type = "textarea";
                    };
                };
            };
        };
    };
    class mist {
        title = "MIST";
        short = "MIST";
        kind = "both";
        replyableWith[] = {"roger", "wilco", "inprogress", "cantco", "freetext", "close"};
        subject = "MIST {Patient.A} - {M.A}";
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6"};
        class Lines {
            class L1 {
                name = "Patient";
                label = "PATIENT";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Who - name or callsign";
                        type = "text";
                    };
                };
            };
            class L2 {
                name = "M";
                label = "MECHANISM OF INJURY & TIME";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "What caused it and when";
                        type = "text";
                        required = 1;
                    };
                };
            };
            class L3 {
                name = "I";
                label = "INJURIES SUSTAINED";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Injuries sustained";
                        type = "textarea";
                    };
                };
            };
            class L4 {
                name = "S";
                label = "SYMPTOMS AND VITALS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "A-Airway B-Breathing C-Pulse D-Responsive E-Everything else";
                        type = "textarea";
                    };
                };
            };
            class L5 {
                name = "T";
                label = "TREATMENT GIVEN";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Treatment given";
                        type = "textarea";
                    };
                };
            };
            class L6 {
                name = "Remarks";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Remarks";
                        type = "textarea";
                    };
                };
            };
        };
    };
    class tic {
        title = "TROOPS IN CONTACT";
        short = "TIC";
        priority = "high";
        anchor = "Location.A";
        broadcast = "tic";
        replyableWith[] = {"roger", "freetext", "close"};
        shortLines[] = {"Location"};
        subject = "TIC {Location.A} - {Enemy.A}";
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6"};
        class Lines {
            class L1 {
                name = "Location";
                label = "LOCATION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Grid / map position of the contact";
                        type = "grid";
                        required = 1;
                        source = "mapClick";
                    };
                };
            };
            class L2 {
                name = "Enemy";
                label = "ENEMY";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "What is shooting at you";
                        type = "text";
                    };
                };
            };
            class L3 {
                name = "Casualties";
                label = "FRIENDLY CASUALTIES";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Friendly casualties";
                        type = "text";
                    };
                };
            };
            class L4 {
                name = "Intentions";
                label = "INTENTIONS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "What you intend to do";
                        type = "text";
                    };
                };
            };
            class L5 {
                name = "Assistance";
                label = "ASSISTANCE REQUIRED";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Any assistance required";
                        type = "text";
                    };
                };
            };
            class L6 {
                name = "Remarks";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Remarks";
                        type = "textarea";
                    };
                };
            };
        };
    };
    class sitrep {
        title = "SITREP";
        short = "SITREP";
        kind = "both";
        anchor = "Location.A";
        reportable = "sitrep";
        replyableWith[] = {"roger", "freetext", "close"};
        shortLines[] = {"Location", "Status"};
        subject = "SITREP {Location.A}";
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6"};
        class Lines {
            class L1 {
                name = "Location";
                label = "LOCATION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Grid";
                        type = "grid";
                        source = "mapClick";
                    };
                };
            };
            class L2 {
                name = "Enemy";
                label = "ENEMY SITUATION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Enemy strength / activity";
                        type = "text";
                    };
                    class F2 {
                        prefix = "EKIA ";
                        hint = "Enemy KIA";
                        type = "number";
                        min = 0;
                        max = 999;
                    };
                };
            };
            class L3 {
                name = "Friendly";
                label = "FRIENDLY SITUATION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Friendly forces / posture";
                        type = "text";
                    };
                    class F2 {
                        prefix = "FKIA ";
                        hint = "Friendly KIA";
                        type = "number";
                        min = 0;
                        max = 999;
                    };
                    class F3 {
                        prefix = "FWIA ";
                        hint = "Friendly WIA";
                        type = "number";
                        min = 0;
                        max = 999;
                    };
                };
            };
            class L4 {
                name = "Civ";
                label = "CIVILIAN SITUATION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Civilian presence / casualties";
                        type = "text";
                    };
                };
            };
            class L5 {
                name = "Status";
                label = "STATUS (GREEN/AMBER/RED/BLACK)";
                class Fields {
                    class F1 {
                        prefix = "AMMO ";
                        hint = "Ammo state - the squad's ACE A";
                        type = "choice";
                        choices[] = {"GREEN", "AMBER", "RED", "BLACK"};
                        autoFill = "squadAce:A";
                    };
                    class F2 {
                        prefix = "CAS ";
                        hint = "Medical / casevac state - the squad's ACE C";
                        type = "choice";
                        choices[] = {"GREEN", "AMBER", "RED", "BLACK"};
                        autoFill = "squadAce:C";
                    };
                    class F3 {
                        prefix = "VEH ";
                        hint = "Vehicle state";
                        type = "choice";
                        choices[] = {"GREEN", "AMBER", "RED", "BLACK"};
                    };
                    class F4 {
                        prefix = "CE ";
                        hint = "Combat effectiveness";
                        type = "choice";
                        choices[] = {"GREEN", "AMBER", "RED", "BLACK"};
                    };
                };
            };
            class L6 {
                name = "Remarks";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Remarks";
                        type = "textarea";
                    };
                };
            };
        };
    };
    class casevac {
        title = "9-LINE CASEVAC";
        short = "CASEVAC";
        priority = "high";
        transitionsTo = "ISSUED";
        replyableWith[] = {"roger", "wilco", "inprogress", "cantco", "freetext", "close", "execute", "move", "escort", "clearedland", "continueapp", "goaround"};
        anchor = "Line1.A";
        shortLines[] = {"Line 1", "Line 3", "Line 6"};
        subject = "CASEVAC {Line1.A}";
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6", "L7", "L8", "L9", "L10"};
        class Lines {
            class L1 {
                name = "Line 1";
                label = "LOCATION OF PICKUP SITE";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Grid / map position of the pickup site";
                        type = "grid";
                        required = 1;
                        source = "mapClick";
                    };
                };
            };
            class L2 {
                name = "Line 2";
                label = "CALL SIGN / NET";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Filled from the sender";
                        type = "callsign";
                        autoFill = "ownCallsign";
                    };
                };
            };
            class L3 {
                name = "Line 3";
                label = "PATIENTS BY PRECEDENCE";
                class Fields {
                    class F1 {
                        prefix = "A URGENT ";
                        hint = "Urgent";
                        type = "number";
                        min = 0;
                        max = 99;
                    };
                    class F2 {
                        prefix = "B URGENT-SURG ";
                        hint = "Urgent surgical";
                        type = "number";
                        min = 0;
                        max = 99;
                    };
                    class F3 {
                        prefix = "C PRIORITY ";
                        hint = "Priority";
                        type = "number";
                        min = 0;
                        max = 99;
                    };
                    class F4 {
                        prefix = "D ROUTINE ";
                        hint = "Routine";
                        type = "number";
                        min = 0;
                        max = 99;
                    };
                };
            };
            class L4 {
                name = "Line 4";
                label = "SPECIAL EQUIPMENT";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "What the crew must bring";
                        type = "choice";
                        choices[] = {"NONE", "HOIST", "EXTRACTION", "VENTILATOR"};
                    };
                };
            };
            class L5 {
                name = "Line 5";
                label = "PATIENTS BY TYPE";
                class Fields {
                    class F1 {
                        prefix = "LITTER ";
                        hint = "Litter";
                        type = "number";
                        min = 0;
                        max = 99;
                    };
                    class F2 {
                        prefix = "AMBULATORY ";
                        hint = "Ambulatory";
                        type = "number";
                        min = 0;
                        max = 99;
                    };
                };
            };
            class L6 {
                name = "Line 6";
                label = "SECURITY AT PICKUP SITE";
                class Fields {
                    class F1 {
                        prefix = "N";
                        hint = "No enemy troops in the area";
                        type = "bool";
                        exclusive = "security";
                    };
                    class F2 {
                        prefix = "P";
                        hint = "Possible enemy troops - approach with caution";
                        type = "bool";
                        exclusive = "security";
                    };
                    class F3 {
                        prefix = "E";
                        hint = "Enemy troops in the area - approach with caution";
                        type = "bool";
                        exclusive = "security";
                    };
                    class F4 {
                        prefix = "X";
                        hint = "Enemy troops in the area - armed escort required";
                        type = "bool";
                        exclusive = "security";
                    };
                };
            };
            class L7 {
                name = "Line 7";
                label = "METHOD OF MARKING";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "How the site is marked - the crew calls the colour";
                        type = "choice";
                        choices[] = {"PANELS", "PYRO", "SMOKE", "NONE", "OTHER"};
                    };
                };
            };
            class L8 {
                name = "Line 8";
                label = "PATIENT NATIONALITY AND STATUS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Nationality and status";
                        type = "choice";
                        choices[] = {"MIL", "CIV", "OTHER MIL", "OTHER CIV", "EPW"};
                    };
                };
            };
            class L9 {
                name = "Line 9";
                label = "CBRN / TERRAIN";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "CBRN contamination, or the terrain at the site";
                        type = "text";
                    };
                };
            };
            class L10 {
                name = "Remarks";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Anything the crew must know - MIST follows in the thread";
                        type = "textarea";
                    };
                };
            };
        };
    };
    class frago {
        title = "FRAGO";
        short = "FRAGO";
        kind = "reply";
        allowedFrom[] = {"ISSUED", "RECEIPT", "ACCEPTED", "IN_PROGRESS"};
        senderMustBe = "issuer";
        openFields = 1;
        assetThread = 1;
        subject = "FRAGO {Reason.A}";
        lineOrder[] = {"L1", "L2"};
        class Lines {
            class L1 {
                name = "Card";
                label = "ORDER";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "The order it changes - filled by the composer";
                        type = "text";
                        required = 1;
                    };
                };
            };
            class L2 {
                name = "Reason";
                label = "REASON";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Optional";
                        type = "text";
                    };
                };
            };
        };
    };
    class defrep {
        title = "VEHICLE REPORT (DEFREP)";
        short = "DEFREP";
        routing = "Command.A";
        replyableWith[] = {"roger", "freetext", "close"};
        shortLines[] = {"Vehicle", "Line 1", "Line 3"};
        subject = "DEFREP {Vehicle.A}";
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6"};
        class Lines {
            class L1 {
                name = "Vehicle";
                label = "VEHICLE";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Call sign / type - filled from the vehicle you are in";
                        type = "text";
                        autoFill = "vehicle";
                    };
                };
            };
            class L2 {
                name = "Line 1";
                label = "DAMAGE";
                class Fields {
                    class F1 {
                        prefix = "GREEN";
                        hint = "No damage";
                        type = "bool";
                        exclusive = "damage";
                        autoFill = "vehicleDamage";
                    };
                    class F2 {
                        prefix = "YELLOW";
                        hint = "Slight damage, still combat effective";
                        type = "bool";
                        exclusive = "damage";
                        autoFill = "vehicleDamage";
                    };
                    class F3 {
                        prefix = "RED";
                        hint = "Not combat effective";
                        type = "bool";
                        exclusive = "damage";
                        autoFill = "vehicleDamage";
                    };
                    class F4 {
                        prefix = "BLACK";
                        hint = "Destroyed";
                        type = "bool";
                        exclusive = "damage";
                        autoFill = "vehicleDamage";
                    };
                };
            };
            class L3 {
                name = "Line 2";
                label = "EQUIPMENT";
                class Fields {
                    class F1 {
                        prefix = "GREEN";
                        hint = "No damage";
                        type = "bool";
                        exclusive = "equipment";
                    };
                    class F2 {
                        prefix = "YELLOW";
                        hint = "Slight damage, can carry on with mission";
                        type = "bool";
                        exclusive = "equipment";
                    };
                    class F3 {
                        prefix = "RED";
                        hint = "Major damage to equipment";
                        type = "bool";
                        exclusive = "equipment";
                    };
                    class F4 {
                        prefix = "BLACK";
                        hint = "No longer mission capable";
                        type = "bool";
                        exclusive = "equipment";
                    };
                };
            };
            class L4 {
                name = "Line 3";
                label = "FUEL";
                class Fields {
                    class F1 {
                        prefix = "GREEN";
                        hint = "More than 1/2";
                        type = "bool";
                        exclusive = "fuel";
                        autoFill = "vehicleFuel";
                    };
                    class F2 {
                        prefix = "YELLOW";
                        hint = "Less than 1/2";
                        type = "bool";
                        exclusive = "fuel";
                        autoFill = "vehicleFuel";
                    };
                    class F3 {
                        prefix = "RED";
                        hint = "Less than 1/4";
                        type = "bool";
                        exclusive = "fuel";
                        autoFill = "vehicleFuel";
                    };
                    class F4 {
                        prefix = "BLACK";
                        hint = "EMPTY!";
                        type = "bool";
                        exclusive = "fuel";
                        autoFill = "vehicleFuel";
                    };
                };
            };
            class L5 {
                name = "Remarks";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Remarks";
                        type = "textarea";
                    };
                };
            };
            class L6 {
                name = "Command";
                label = "ROUTING";
                class Fields {
                    class F1 {
                        prefix = "CMD";
                        hint = "Also send to the command group";
                        type = "bool";
                    };
                };
            };
        };
    };
    class uxo9 {
        title = "UXO / IED 9-LINE";
        short = "UXO";
        replyableWith[] = {"roger", "wilco", "inprogress", "cantco", "freetext", "close"};
        shortLines[] = {"2", "4", "9"};
        subject = "UXO {4.A} - {2.A}";
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6", "L7", "L8", "L9"};
        class Lines {
            class L1 {
                name = "1";
                label = "DATE-TIME GROUP";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "When it was found";
                        type = "time";
                        autoFill = "missionTime";
                    };
                };
            };
            class L2 {
                name = "2";
                label = "REPORTING UNIT AND LOCATION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Unit and grid of the item";
                        type = "text";
                        required = 1;
                    };
                };
            };
            class L3 {
                name = "3";
                label = "CONTACT METHOD";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Callsign / net to reach the reporter";
                        type = "text";
                    };
                };
            };
            class L4 {
                name = "4";
                label = "TYPE OF ORDNANCE";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Dropped, projected, placed or thrown - and how many";
                        type = "text";
                        required = 1;
                    };
                };
            };
            class L5 {
                name = "5";
                label = "CBRN CONTAMINATION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Any CBRN sign - none if none";
                        type = "text";
                    };
                };
            };
            class L6 {
                name = "6";
                label = "RESOURCES THREATENED";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Equipment, facilities, routes at risk";
                        type = "text";
                    };
                };
            };
            class L7 {
                name = "7";
                label = "IMPACT ON MISSION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "How it affects the mission";
                        type = "text";
                    };
                };
            };
            class L8 {
                name = "8";
                label = "PROTECTIVE MEASURES";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Marked, cordoned, evacuated - what was done";
                        type = "text";
                    };
                };
            };
            class L9 {
                name = "9";
                label = "RECOMMENDED PRIORITY";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Immediate, indirect, minor or no threat";
                        type = "text";
                        required = 1;
                    };
                };
            };
        };
    };
    class freetext {
        title = "MESSAGE";
        short = "MSG";
        kind = "both";
        replyableWith[] = {"roger", "wilco", "inprogress", "cantco", "freetext", "close"};
        subject = "{Text.A}";
        lineOrder[] = {"L1"};
        class Lines {
            class L1 {
                name = "Text";
                label = "MESSAGE";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Anything the templates do not cover";
                        type = "textarea";
                        required = 1;
                    };
                };
            };
        };
    };
    class roger {
        title = "ROGER";
        short = "ROGER";
        kind = "reply";
        transitionsTo = "RECEIPT";
        allowedFrom[] = {"ISSUED", "OPEN"};
        lineOrder[] = {};
        class Lines {
        };
    };
    class wilco {
        title = "WILCO";
        short = "WILCO";
        kind = "reply";
        transitionsTo = "ACCEPTED";
        allowedFrom[] = {"ISSUED", "RECEIPT"};
        senderMustBe = "assignee";
        lineOrder[] = {"L1"};
        class Lines {
            class L1 {
                name = "Text";
                label = "DETAIL";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Optional, e.g. ETA 2:40";
                        type = "text";
                    };
                };
            };
        };
    };
    class inprogress {
        title = "ON TASK";
        short = "ON TASK";
        kind = "reply";
        transitionsTo = "IN_PROGRESS";
        allowedFrom[] = {"ACCEPTED", "RECEIPT"};
        senderMustBe = "assignee";
        lineOrder[] = {"L1"};
        class Lines {
            class L1 {
                name = "Text";
                label = "DETAIL";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Optional, e.g. ETA 2:40";
                        type = "text";
                    };
                };
            };
        };
    };
    class cantco {
        title = "CANTCO";
        short = "CANTCO";
        kind = "reply";
        priority = "high";
        transitionsTo = "DECLINED";
        allowedFrom[] = {"ISSUED", "RECEIPT", "ACCEPTED", "IN_PROGRESS"};
        senderMustBe = "assignee";
        subject = "CANTCO - {Reason.A}";
        lineOrder[] = {"L1"};
        class Lines {
            class L1 {
                name = "Reason";
                label = "REASON UNABLE TO COMPLY";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Why not";
                        type = "textarea";
                        required = 1;
                    };
                };
            };
        };
    };
    class close {
        title = "CLOSE THREAD";
        short = "CLOSE";
        kind = "reply";
        transitionsTo = "CLOSED";
        senderMustBe = "issuer";
        lineOrder[] = {"L1"};
        class Lines {
            class L1 {
                name = "Outcome";
                label = "OUTCOME / END OF MISSION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "How it ended";
                        type = "text";
                    };
                };
            };
        };
    };
    class checkin {
        title = "AIRFRAME CHECK-IN";
        short = "CHECK-IN";
        anchor = "Line3.A";
        replyableWith[] = {"roger", "freetext", "close"};
        shortLines[] = {"Line 1", "Line 5"};
        subject = "CHECK-IN {Line1.A} - {Line2.A}";
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6", "L7", "L8", "L9"};
        class Lines {
            class L1 {
                name = "Line 1";
                label = "AIRFRAME CALL SIGN";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Call sign";
                        type = "callsign";
                        autoFill = "ownCallsign";
                    };
                };
            };
            class L2 {
                name = "Line 2";
                label = "NUMBER AND TYPE OF AIRCRAFT";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "e.g. 2x AH-99";
                        type = "text";
                    };
                };
            };
            class L3 {
                name = "Line 3";
                label = "POSITION AND ALTITUDE";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Grid or map marker";
                        type = "grid";
                        source = "mapClick";
                    };
                    class F2 {
                        prefix = "ALT ";
                        hint = "Altitude (m)";
                        type = "number";
                        min = 0;
                        max = 20000;
                    };
                };
            };
            class L4 {
                name = "Line 4";
                label = "ORDNANCE";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "How many of each weapon";
                        type = "textarea";
                    };
                };
            };
            class L5 {
                name = "Line 5";
                label = "TIME ON STATION (MIN)";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Minutes available";
                        type = "number";
                        min = 0;
                        max = 999;
                    };
                };
            };
            class L6 {
                name = "Line 6";
                label = "ABORT CODE";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "From the flight lead";
                        type = "text";
                    };
                };
            };
            class L7 {
                name = "Capabilities";
                label = "CAPABILITIES";
                class Fields {
                    class F1 {
                        prefix = "FMV";
                        hint = "Full-motion video";
                        type = "bool";
                    };
                    class F2 {
                        prefix = "LASER";
                        hint = "Laser designator";
                        type = "bool";
                    };
                    class F3 {
                        prefix = "IR";
                        hint = "IR pointer";
                        type = "bool";
                    };
                    class F4 {
                        prefix = "NVG";
                        hint = "Night vision";
                        type = "bool";
                    };
                };
            };
            class L8 {
                name = "Laser";
                label = "LASER CODE";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Four digits, 1111-1788";
                        type = "number";
                        min = 1111;
                        max = 1788;
                    };
                };
            };
            class L9 {
                name = "Line 7";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Remarks";
                        type = "textarea";
                    };
                };
            };
        };
    };
    class bda {
        title = "BATTLE DAMAGE ASSESSMENT";
        short = "BDA";
        kind = "both";
        anchor = "Target.A";
        replyableWith[] = {"roger", "freetext", "close"};
        shortLines[] = {"Result", "Reattack"};
        subject = "BDA {Target.A} - {Result.A}";
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5"};
        class Lines {
            class L1 {
                name = "Target";
                label = "TARGET LOCATION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Target grid - in a thread, the thread's own point";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                        autoFill = "threadAnchor";
                    };
                };
            };
            class L2 {
                name = "Result";
                label = "RESULT";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "What the strike did";
                        type = "choice";
                        required = 1;
                        choices[] = {"DESTROYED", "DAMAGED", "NO EFFECT", "NOT OBSERVED"};
                    };
                };
            };
            class L3 {
                name = "Count";
                label = "COUNT";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "How many destroyed or damaged";
                        type = "number";
                        min = 0;
                    };
                };
            };
            class L4 {
                name = "Reattack";
                label = "DECISION";
                class Fields {
                    class F1 {
                        prefix = "RE-ATTACK";
                        hint = "Attack again";
                        type = "bool";
                        exclusive = "decision";
                    };
                    class F2 {
                        prefix = "BACK TO STATION";
                        hint = "Wait for the next task";
                        type = "bool";
                        exclusive = "decision";
                    };
                    class F3 {
                        prefix = "RTB";
                        hint = "Go home";
                        type = "bool";
                        exclusive = "decision";
                    };
                };
            };
            class L5 {
                name = "Remarks";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "What was seen, what is left";
                        type = "textarea";
                    };
                };
            };
        };
    };
    class cas {
        title = "CAS REQUEST (9-LINE)";
        short = "CAS";
        priority = "high";
        anchor = "Line6.A";
        shortLines[] = {"Line 5", "Line 6", "Line 8"};
        shortFields[] = {"Line8.B"};
        subject = "CAS {Line6.A} - {Line5.A}";
        transitionsTo = "ISSUED";
        replyableWith[] = {"roger", "wilco", "inprogress", "cantco", "freetext", "close"};
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6", "L7", "L8", "L9", "L10", "L11", "L12"};
        class Lines {
            class L1 {
                name = "Control";
                label = "TYPE OF CONTROL";
                class Fields {
                    class F1 {
                        prefix = "1";
                        hint = "Type 1 - you see the aircraft and the target";
                        type = "bool";
                        exclusive = "control";
                    };
                    class F2 {
                        prefix = "2";
                        hint = "Type 2 - you see the target, each pass cleared";
                        type = "bool";
                        exclusive = "control";
                    };
                    class F3 {
                        prefix = "3";
                        hint = "Type 3 - cleared to engage within the limits given";
                        type = "bool";
                        exclusive = "control";
                    };
                };
            };
            class L2 {
                name = "Line 1";
                label = "IP / BP";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Initial point - grid or map marker";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                };
            };
            class L3 {
                name = "Line 2";
                label = "HEADING (IP TO TARGET)";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Degrees - filled from the IP and the target";
                        type = "text";
                        autoFill = "ipHeading";
                    };
                };
            };
            class L4 {
                name = "Line 3";
                label = "DISTANCE (IP TO TARGET)";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Metres - filled from the IP and the target";
                        type = "text";
                        autoFill = "ipDistance";
                    };
                };
            };
            class L5 {
                name = "Line 4";
                label = "TARGET ELEVATION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Metres - filled from the map";
                        type = "text";
                        autoFill = "targetElevation";
                    };
                };
            };
            class L6 {
                name = "Line 5";
                label = "TARGET DESCRIPTION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "What, how many, moving?";
                        type = "textarea";
                        required = 1;
                    };
                };
            };
            class L7 {
                name = "Line 6";
                label = "TARGET LOCATION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Target grid or map marker";
                        type = "grid";
                        required = 1;
                        source = "mapClick";
                        noCur = 1;
                    };
                };
            };
            class L8 {
                name = "Line 7";
                label = "MARK / CODE";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "How the target is marked";
                        type = "choice";
                        choices[] = {"SMOKE", "LASER", "IR", "TRACER", "NONE"};
                    };
                    class F2 {
                        prefix = "";
                        hint = "Laser code or mark detail";
                        type = "text";
                    };
                };
            };
            class L9 {
                name = "Line 8";
                label = "FRIENDLIES";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Direction and distance from the target - filled from your position";
                        type = "text";
                        autoFill = "friendlies";
                    };
                    class F2 {
                        prefix = "DANGER CLOSE";
                        hint = "Under 300 m - tick to acknowledge";
                        type = "bool";
                    };
                };
            };
            class L10 {
                name = "Line 9";
                label = "EGRESS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Way out - grid or map marker";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                };
            };
            class L11 {
                name = "Remarks";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Restrictions, final attack heading, munitions";
                        type = "textarea";
                    };
                };
            };
            class L12 {
                name = "TOT";
                label = "TIME ON TARGET";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "1430, 143015, or +5 for 5 min from now";
                        type = "time";
                    };
                };
            };
        };
    };
    class readback {
        title = "READBACK";
        short = "READBACK";
        kind = "reply";
        roots[] = {"cas"};
        allowedFrom[] = {"ISSUED", "RECEIPT", "ACCEPTED", "IN_PROGRESS"};
        subject = "READBACK {Text.A}";
        lineOrder[] = {"L1"};
        class Lines {
            class L1 {
                name = "Text";
                label = "READBACK";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Lines 4 and 6, and the restrictions";
                        type = "textarea";
                        required = 1;
                    };
                };
            };
        };
    };
    class in {
        title = "IN";
        short = "IN";
        kind = "reply";
        roots[] = {"cas"};
        transitionsTo = "IN_PROGRESS";
        allowedFrom[] = {"RECEIPT", "ACCEPTED", "IN_PROGRESS"};
        senderMustBe = "assignee";
        lineOrder[] = {"L1"};
        class Lines {
            class L1 {
                name = "Text";
                label = "DETAIL";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Optional, e.g. FROM 090";
                        type = "text";
                    };
                };
            };
        };
    };
    class clearedhot {
        title = "CLEARED HOT";
        short = "CLEARED HOT";
        kind = "reply";
        roots[] = {"cas"};
        priority = "high";
        allowedFrom[] = {"ISSUED", "RECEIPT", "ACCEPTED", "IN_PROGRESS"};
        senderMustBe = "issuer";
        lineOrder[] = {};
        class Lines {
        };
    };
    class abort {
        title = "ABORT";
        short = "ABORT";
        kind = "reply";
        roots[] = {"cas"};
        priority = "high";
        allowedFrom[] = {"ISSUED", "RECEIPT", "ACCEPTED", "IN_PROGRESS"};
        lineOrder[] = {};
        class Lines {
        };
    };
    class onstation {
        title = "REQUEST ON STATION";
        short = "ON STATION";
        anchor = "Line2.A";
        shortLines[] = {"Line 2"};
        subject = "ON STATION {Line2.A}";
        transitionsTo = "ISSUED";
        replyableWith[] = {"roger", "wilco", "inprogress", "cantco", "freetext", "close"};
        lineOrder[] = {"L1", "L2", "L3"};
        class Lines {
            class L1 {
                name = "Line 1";
                label = "TIME ON STATION (MIN)";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Minutes wanted on station";
                        type = "number";
                        min = 1;
                        max = 999;
                    };
                };
            };
            class L2 {
                name = "Line 2";
                label = "AREA";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Grid or map marker";
                        type = "grid";
                        required = 1;
                        source = "mapClick";
                    };
                };
            };
            class L3 {
                name = "Remarks";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Threats, what it is wanted for";
                        type = "textarea";
                    };
                };
            };
        };
    };
    class pickup {
        title = "PICKUP";
        short = "PICKUP";
        anchor = "Pickup.A";
        shortLines[] = {"Pickup"};
        subject = "PICKUP {Pickup.A}";
        transitionsTo = "ISSUED";
        replyableWith[] = {"roger", "wilco", "inprogress", "cantco", "freetext", "close"};
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6", "L7"};
        class Lines {
            class L1 {
                name = "Pickup";
                label = "PICKUP";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Grid or map marker";
                        type = "grid";
                        required = 1;
                        source = "mapClick";
                    };
                };
            };
            class L2 {
                name = "Pax";
                label = "PAX / LOAD";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Passengers or load";
                        type = "text";
                    };
                };
            };
            class L3 {
                name = "Marking";
                label = "MARKING METHOD";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "How the pickup is marked - the crew calls the colour";
                        type = "choice";
                        choices[] = {"SMOKE", "IR STROBE", "PANEL", "CHEMLIGHT", "FLARE", "NONE", "OTHER"};
                    };
                };
            };
            class L4 {
                name = "Heading";
                label = "LAND HEADING";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Degrees";
                        type = "number";
                        min = 0;
                        max = 360;
                    };
                };
            };
            class L5 {
                name = "Wind";
                label = "WIND";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Surface wind - filled from the game";
                        type = "text";
                        autoFill = "wind";
                    };
                };
            };
            class L6 {
                name = "Obstacles";
                label = "OBSTACLES";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Wires, trees, slope";
                        type = "text";
                    };
                };
            };
            class L7 {
                name = "Remarks";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Remarks";
                        type = "textarea";
                    };
                };
            };
        };
    };
    class hlz {
        title = "INSERTION (HLZ)";
        short = "INSERT";
        anchor = "Line1.A";
        shortLines[] = {"Line 1", "Insert"};
        subject = "INSERT {Line1.A}";
        transitionsTo = "ISSUED";
        replyableWith[] = {"roger", "wilco", "inprogress", "cantco", "freetext", "close"};
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6", "L7", "L8", "L9", "L10", "L11"};
        class Lines {
            class L1 {
                name = "Line 1";
                label = "DROP-OFF LZ";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Grid or map marker";
                        type = "grid";
                        required = 1;
                        source = "mapClick";
                    };
                };
            };
            class L2 {
                name = "Insert";
                label = "INSERTION";
                class Fields {
                    class F1 {
                        prefix = "LAND";
                        hint = "Land at the LZ";
                        type = "bool";
                        exclusive = "insert";
                    };
                    class F2 {
                        prefix = "FAST ROPE";
                        hint = "Fast rope from the hover";
                        type = "bool";
                        exclusive = "insert";
                    };
                    class F3 {
                        prefix = "RAPPEL";
                        hint = "Rappel from the hover";
                        type = "bool";
                        exclusive = "insert";
                    };
                };
            };
            class L3 {
                name = "Line 4";
                label = "SECURITY AT THE DROP-OFF";
                class Fields {
                    class F1 {
                        prefix = "GREEN";
                        hint = "Secure, no threat";
                        type = "bool";
                        exclusive = "lz";
                    };
                    class F2 {
                        prefix = "YELLOW";
                        hint = "Secure but threatened";
                        type = "bool";
                        exclusive = "lz";
                    };
                    class F3 {
                        prefix = "RED";
                        hint = "Under fire";
                        type = "bool";
                        exclusive = "lz";
                    };
                };
            };
            class L4 {
                name = "Line 5";
                label = "MARKING METHOD";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "How the LZ is marked - the crew calls the colour";
                        type = "choice";
                        choices[] = {"SMOKE", "IR STROBE", "PANEL", "CHEMLIGHT", "FLARE", "NONE", "OTHER"};
                    };
                };
            };
            class L5 {
                name = "Heading";
                label = "LAND HEADING";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Degrees";
                        type = "number";
                        min = 0;
                        max = 360;
                    };
                };
            };
            class L6 {
                name = "Line 3";
                label = "PAX / LOAD";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Passengers or load";
                        type = "text";
                    };
                };
            };
            class L7 {
                name = "Line 6";
                label = "ROUTE TO THE LZ";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Route point 1 - grid or map marker, optional";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                    class F2 {
                        prefix = "";
                        hint = "Route point 2 - grid or map marker, optional";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                    class F3 {
                        prefix = "";
                        hint = "Route point 3 - grid or map marker, optional";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                    class F4 {
                        prefix = "";
                        hint = "Route point 4 - grid or map marker, optional";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                };
            };
            class L8 {
                name = "Line 7";
                label = "EGRESS AFTER THE DROP";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Egress point 1 - grid or map marker, optional";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                    class F2 {
                        prefix = "";
                        hint = "Egress point 2 - grid or map marker, optional";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                    class F3 {
                        prefix = "";
                        hint = "Egress point 3 - grid or map marker, optional";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                    class F4 {
                        prefix = "";
                        hint = "Egress point 4 - grid or map marker, optional";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                };
            };
            class L9 {
                name = "Wind";
                label = "WIND";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Surface wind - filled from the game";
                        type = "text";
                        autoFill = "wind";
                    };
                };
            };
            class L10 {
                name = "Obstacles";
                label = "OBSTACLES";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Wires, trees, slope";
                        type = "text";
                    };
                };
            };
            class L11 {
                name = "Remarks";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Remarks";
                        type = "textarea";
                    };
                };
            };
        };
    };
    class extract {
        title = "EXTRACTION (HLZ)";
        short = "EXTRACT";
        anchor = "Pickup.A";
        shortLines[] = {"Pickup", "Security"};
        subject = "EXTRACT {Pickup.A}";
        transitionsTo = "ISSUED";
        replyableWith[] = {"roger", "wilco", "inprogress", "cantco", "freetext", "close"};
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6", "L7", "L8", "L9"};
        class Lines {
            class L1 {
                name = "Pickup";
                label = "PICKUP HLZ";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Grid or map marker";
                        type = "grid";
                        required = 1;
                        source = "mapClick";
                    };
                };
            };
            class L2 {
                name = "Station";
                label = "STATION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Where it holds until called in, optional";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                };
            };
            class L3 {
                name = "Security";
                label = "LZ SECURITY";
                class Fields {
                    class F1 {
                        prefix = "GREEN";
                        hint = "Secure, no threat";
                        type = "bool";
                        exclusive = "lz";
                    };
                    class F2 {
                        prefix = "YELLOW";
                        hint = "Secure but threatened";
                        type = "bool";
                        exclusive = "lz";
                    };
                    class F3 {
                        prefix = "RED";
                        hint = "Under fire";
                        type = "bool";
                        exclusive = "lz";
                    };
                };
            };
            class L4 {
                name = "Marking";
                label = "MARKING METHOD";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "How the HLZ is marked - the crew calls the colour";
                        type = "choice";
                        choices[] = {"SMOKE", "IR STROBE", "PANEL", "CHEMLIGHT", "FLARE", "NONE", "OTHER"};
                    };
                };
            };
            class L5 {
                name = "Passengers";
                label = "NUMBER OF PASSENGERS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "How many to lift";
                        type = "number";
                        min = 1;
                        max = 99;
                    };
                };
            };
            class L6 {
                name = "Egress";
                label = "EGRESS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Egress point 1 - grid or map marker, optional";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                    class F2 {
                        prefix = "";
                        hint = "Egress point 2 - grid or map marker, optional";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                    class F3 {
                        prefix = "";
                        hint = "Egress point 3 - grid or map marker, optional";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                    class F4 {
                        prefix = "";
                        hint = "Egress point 4 - grid or map marker, optional";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                };
            };
            class L7 {
                name = "Wind";
                label = "WIND";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Surface wind - filled from the game";
                        type = "text";
                        autoFill = "wind";
                    };
                };
            };
            class L8 {
                name = "Obstacles";
                label = "OBSTACLES";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Wires, trees, slope";
                        type = "text";
                    };
                };
            };
            class L9 {
                name = "Remarks";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Threats at the pickup, casualties, who is in charge";
                        type = "textarea";
                    };
                };
            };
        };
    };
    class airdrop {
        title = "PARADROP";
        short = "PARADROP";
        anchor = "Line1.A";
        shortLines[] = {"Line 1"};
        subject = "PARADROP {Line1.A}";
        transitionsTo = "ISSUED";
        replyableWith[] = {"roger", "wilco", "inprogress", "cantco", "freetext", "close"};
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6"};
        class Lines {
            class L1 {
                name = "Line 1";
                label = "DROP ZONE";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Grid or map marker";
                        type = "grid";
                        required = 1;
                        source = "mapClick";
                    };
                };
            };
            class L2 {
                name = "Contents";
                label = "LOAD";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Who or what jumps";
                        type = "text";
                    };
                };
            };
            class L3 {
                name = "Marking";
                label = "MARKING";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "How the DZ is marked - the crew calls the colour";
                        type = "choice";
                        choices[] = {"SMOKE", "IR STROBE", "PANEL", "CHEMLIGHT", "FLARE", "NONE", "OTHER"};
                    };
                };
            };
            class L4 {
                name = "Line 6";
                label = "INGRESS LOCATION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Start of the run-in";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                };
            };
            class L5 {
                name = "Line 7";
                label = "EGRESS LOCATION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Way out";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                };
            };
            class L6 {
                name = "Remarks";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Remarks";
                        type = "textarea";
                    };
                };
            };
        };
    };
    class jump {
        title = "JUMP REQUEST";
        short = "JUMP";
        anchor = "Green.A";
        shortLines[] = {"Type", "Red", "Green"};
        subject = "JUMP {Red.A} - {Green.A}";
        transitionsTo = "ISSUED";
        replyableWith[] = {"roger", "wilco", "inprogress", "cantco", "freetext", "close"};
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6"};
        class Lines {
            class L1 {
                name = "Type";
                label = "TYPE";
                class Fields {
                    class F1 {
                        prefix = "HALO";
                        hint = "High altitude, low opening";
                        type = "bool";
                        required = 1;
                        exclusive = "type";
                    };
                    class F2 {
                        prefix = "HAHO";
                        hint = "High altitude, high opening";
                        type = "bool";
                        required = 1;
                        exclusive = "type";
                    };
                    class F3 {
                        prefix = "STATIC";
                        hint = "Static line";
                        type = "bool";
                        required = 1;
                        exclusive = "type";
                    };
                };
            };
            class L2 {
                name = "Passes";
                label = "PASSES";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Passes over the DZ";
                        type = "number";
                        min = 1;
                        max = 4;
                    };
                };
            };
            class L3 {
                name = "Red";
                label = "RED LIGHT";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Grid or map marker - start of the run";
                        type = "grid";
                        required = 1;
                        source = "mapClick";
                        noCur = 1;
                    };
                };
            };
            class L4 {
                name = "Green";
                label = "GREEN LIGHT";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Grid or map marker - where the stick goes";
                        type = "grid";
                        required = 1;
                        source = "mapClick";
                        noCur = 1;
                    };
                };
            };
            class L5 {
                name = "Pickup";
                label = "PICKUP";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Grid or map marker, optional";
                        type = "grid";
                        source = "mapClick";
                    };
                };
            };
            class L6 {
                name = "Remarks";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Remarks";
                        type = "textarea";
                    };
                };
            };
        };
    };
    class qrf {
        title = "REACT/QRF LINK-UP";
        short = "QRF";
        anchor = "Line2.A";
        shortLines[] = {"Line 2", "Line 5"};
        subject = "QRF LINK-UP {Line2.A} - {Line1.A}";
        transitionsTo = "ISSUED";
        replyableWith[] = {"roger", "wilco", "inprogress", "cantco", "freetext", "close"};
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6", "L7"};
        class Lines {
            class L1 {
                name = "Line 2";
                label = "LINK-UP LOCATION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Grid or map marker";
                        type = "grid";
                        required = 1;
                        source = "mapClick";
                    };
                };
            };
            class L2 {
                name = "Line 5";
                label = "ACTION ON ARRIVAL";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "What the QRF does there";
                        type = "choice";
                        choices[] = {"CORDON", "BLOCK", "CCP", "REINFORCE", "ASSAULT"};
                    };
                    class F2 {
                        prefix = "";
                        hint = "Detail";
                        type = "text";
                    };
                };
            };
            class L3 {
                name = "Signals";
                label = "RECOGNITION SIGNALS";
                class Fields {
                    class F1 {
                        prefix = "FAR ";
                        hint = "Far: smoke, panel, IR";
                        type = "text";
                    };
                    class F2 {
                        prefix = "NEAR ";
                        hint = "Near: challenge and password";
                        type = "text";
                    };
                };
            };
            class L4 {
                name = "Line 3";
                label = "SUGGESTED ROUTE";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Route to the link-up";
                        type = "text";
                    };
                };
            };
            class L5 {
                name = "Line 4";
                label = "ATTACHMENTS NEEDED";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Medic, engineer, armor";
                        type = "text";
                    };
                };
            };
            class L6 {
                name = "Line 1";
                label = "WHO LINKS WITH WHO";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Elements linking up";
                        type = "text";
                    };
                };
            };
            class L7 {
                name = "Remarks";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Remarks";
                        type = "textarea";
                    };
                };
            };
        };
    };
    class resupply {
        title = "RESUPPLY REQUEST";
        short = "RESUPPLY";
        anchor = "Location.A";
        shortLines[] = {"Item 1", "Location"};
        subject = "RESUPPLY {Location.A} - {Method.A}";
        transitionsTo = "ISSUED";
        replyableWith[] = {"roger", "wilco", "inprogress", "cantco", "freetext", "close"};
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6", "L7", "L8"};
        class Lines {
            class L1 {
                name = "Item 1";
                label = "ITEM 1";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "What is needed";
                        type = "text";
                        required = 1;
                    };
                    class F2 {
                        prefix = "COUNT";
                        hint = "How many";
                        type = "number";
                        min = 1;
                    };
                };
            };
            class L2 {
                name = "Item 2";
                label = "ITEM 2";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "What is needed";
                        type = "text";
                    };
                    class F2 {
                        prefix = "COUNT";
                        hint = "How many";
                        type = "number";
                        min = 1;
                    };
                };
            };
            class L3 {
                name = "Item 3";
                label = "ITEM 3";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "What is needed";
                        type = "text";
                    };
                    class F2 {
                        prefix = "COUNT";
                        hint = "How many";
                        type = "number";
                        min = 1;
                    };
                };
            };
            class L4 {
                name = "Item 4";
                label = "ITEM 4";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "What is needed";
                        type = "text";
                    };
                    class F2 {
                        prefix = "COUNT";
                        hint = "How many";
                        type = "number";
                        min = 1;
                    };
                };
            };
            class L5 {
                name = "Location";
                label = "DELIVERY POINT";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Grid or map marker";
                        type = "grid";
                        required = 1;
                        source = "mapClick";
                    };
                };
            };
            class L6 {
                name = "Method";
                label = "METHOD";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "How it is delivered";
                        type = "choice";
                        choices[] = {"AIRDROP", "SLING", "LANDED", "VEHICLE"};
                    };
                };
            };
            class L7 {
                name = "Marking";
                label = "MARKING";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "How the point is marked - the crew calls the colour";
                        type = "choice";
                        choices[] = {"SMOKE", "IR STROBE", "PANEL", "CHEMLIGHT", "FLARE", "NONE", "OTHER"};
                    };
                };
            };
            class L8 {
                name = "Remarks";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Threats at the point, who receives it";
                        type = "textarea";
                    };
                };
            };
        };
    };
    class opord {
        title = "OPORD";
        short = "OPORD";
        subject = "OPORD {Header.A}";
        replyableWith[] = {"mettc", "roger", "freetext", "close"};
        shortLines[] = {"Header", "Mission"};
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6"};
        class Lines {
            class L1 {
                name = "Header";
                label = "OPORD";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Title";
                        type = "text";
                        required = 1;
                    };
                    class F2 {
                        prefix = "";
                        hint = "Date";
                        type = "text";
                    };
                };
            };
            class L2 {
                name = "Situation";
                label = "1. SITUATION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Enemy, friendly, civil";
                        type = "textarea";
                    };
                };
            };
            class L3 {
                name = "Mission";
                label = "2-3. MISSION AND EXECUTION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Who, what, where, when, why - and how";
                        type = "textarea";
                    };
                };
            };
            class L4 {
                name = "AdminLog";
                label = "4. ADMIN AND LOGISTICS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Supply, medical, transport";
                        type = "textarea";
                    };
                };
            };
            class L5 {
                name = "CommandSignal";
                label = "5. COMMAND AND SIGNAL";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Chain of command, nets, signals";
                        type = "textarea";
                    };
                };
            };
            class L6 {
                name = "ROE";
                label = "ROE";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Rules of engagement";
                        type = "textarea";
                    };
                };
            };
        };
    };
    class mettc {
        title = "METT-TC";
        short = "METT-TC";
        kind = "both";
        subject = "METT-TC {Mission.A}";
        anchor = "Location.A";
        replyableWith[] = {"roger", "freetext", "close"};
        shortLines[] = {"Mission", "Enemy", "Time"};
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6", "L7"};
        class Lines {
            class L1 {
                name = "Mission";
                label = "M - MISSION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "The mission as you understand it";
                        type = "textarea";
                    };
                };
            };
            class L2 {
                name = "Enemy";
                label = "E - ENEMY";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Who, where, how strong, what they want";
                        type = "textarea";
                    };
                };
            };
            class L3 {
                name = "Terrain";
                label = "T - TERRAIN AND WEATHER";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Cover, obstacles, key ground, routes, weather";
                        type = "textarea";
                    };
                };
            };
            class L4 {
                name = "Troops";
                label = "T - TROOPS AND SUPPORT";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Own troops, attachments, support";
                        type = "textarea";
                    };
                };
            };
            class L5 {
                name = "Time";
                label = "T - TIME";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Time available, timings";
                        type = "text";
                    };
                };
            };
            class L6 {
                name = "Civil";
                label = "C - CIVIL CONSIDERATIONS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Civilians, buildings, events";
                        type = "textarea";
                    };
                };
            };
            class L7 {
                name = "Location";
                label = "LOCATION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Grid or map marker";
                        type = "grid";
                        source = "mapClick";
                    };
                };
            };
        };
    };
    class callforfire {
        title = "CALL FOR FIRE - GRID";
        short = "CFF GRID";
        priority = "high";
        shortLines[] = {"Warno 3A", "Warno 1", "Description"};
        anchor = "Warno3A.A";
        transitionsTo = "ISSUED";
        replyableWith[] = {"roger", "wilco", "inprogress", "cantco", "freetext", "close"};
        subject = "CFF GRID {Warno3A.A} - {Description.A}";
        dangerClose = 600;
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6", "L7", "L8", "L9", "L10", "L11", "L12", "L13"};
        class Lines {
            class L1 {
                name = "Warno 3A";
                label = "TARGET - GRID";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Target grid or map marker";
                        type = "grid";
                        required = 1;
                        source = "mapClick";
                        noCur = 1;
                    };
                };
            };
            class L2 {
                name = "Warno 1";
                label = "TYPE OF MISSION";
                class Fields {
                    class F1 {
                        prefix = "A";
                        hint = "Adjust fire";
                        type = "bool";
                        required = 1;
                        exclusive = "mission";
                    };
                    class F2 {
                        prefix = "B";
                        hint = "Fire for effect";
                        type = "bool";
                        required = 1;
                        exclusive = "mission";
                    };
                    class F3 {
                        prefix = "C";
                        hint = "Suppress";
                        type = "bool";
                        required = 1;
                        exclusive = "mission";
                    };
                    class F4 {
                        prefix = "D";
                        hint = "Immediate suppression";
                        type = "bool";
                        required = 1;
                        exclusive = "mission";
                    };
                };
            };
            class L3 {
                name = "Description";
                label = "TARGET DESCRIPTION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "What, how many, in what cover";
                        type = "textarea";
                    };
                };
            };
            class L4 {
                name = "Shape";
                label = "TARGET SHAPE (EMPTY = POINT)";
                class Fields {
                    class F1 {
                        prefix = "A";
                        hint = "Point";
                        type = "bool";
                        exclusive = "shape";
                    };
                    class F2 {
                        prefix = "B";
                        hint = "Area - the size is its radius";
                        type = "bool";
                        exclusive = "shape";
                    };
                    class F3 {
                        prefix = "C";
                        hint = "Linear";
                        type = "bool";
                        exclusive = "shape";
                    };
                    class F4 {
                        prefix = "D";
                        hint = "Creeping";
                        type = "bool";
                        exclusive = "shape";
                    };
                    class F5 {
                        prefix = "";
                        hint = "Size (m) - radius or length";
                        type = "number";
                        min = 0;
                        max = 5000;
                    };
                };
            };
            class L5 {
                name = "End";
                label = "LINEAR / CREEPING - FAR END OR ATTITUDE";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Far end - grid or map marker";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                    class F2 {
                        prefix = "";
                        hint = "Attitude (deg)";
                        type = "number";
                        min = 0;
                        max = 360;
                    };
                };
            };
            class L6 {
                name = "Engagement";
                label = "METHOD OF ENGAGEMENT";
                class Fields {
                    class F1 {
                        prefix = "A";
                        hint = "HE";
                        type = "bool";
                        exclusive = "shell";
                    };
                    class F2 {
                        prefix = "B";
                        hint = "Smoke";
                        type = "bool";
                        exclusive = "shell";
                    };
                    class F3 {
                        prefix = "C";
                        hint = "Illumination";
                        type = "bool";
                        exclusive = "shell";
                    };
                    class F4 {
                        prefix = "D";
                        hint = "Cluster";
                        type = "bool";
                        exclusive = "shell";
                    };
                    class F5 {
                        prefix = "E";
                        hint = "Laser-guided";
                        type = "bool";
                        exclusive = "shell";
                    };
                    class F6 {
                        prefix = "F";
                        hint = "Airburst";
                        type = "bool";
                        exclusive = "shell";
                    };
                    class F7 {
                        prefix = "";
                        hint = "Rounds per gun";
                        type = "number";
                        min = 1;
                        max = 200;
                    };
                };
            };
            class L7 {
                name = "Danger Close";
                label = "DANGER CLOSE - UNDER 600 M";
                class Fields {
                    class F1 {
                        prefix = "DC";
                        hint = "Danger close - tick to acknowledge";
                        type = "bool";
                    };
                    class F2 {
                        prefix = "";
                        hint = "Distance to friendlies (m)";
                        type = "number";
                        min = 0;
                        max = 5000;
                    };
                };
            };
            class L8 {
                name = "Method";
                label = "METHOD OF FIRE (EMPTY = ONE VOLLEY)";
                class Fields {
                    class F1 {
                        prefix = "INT";
                        hint = "Seconds between a gun's rounds";
                        type = "number";
                        min = 0;
                        max = 600;
                    };
                    class F2 {
                        prefix = "VOL";
                        hint = "Volleys";
                        type = "number";
                        min = 1;
                        max = 99;
                    };
                    class F3 {
                        prefix = "CONT";
                        hint = "Or continuous for (min)";
                        type = "number";
                        min = 0;
                        max = 60;
                    };
                };
            };
            class L9 {
                name = "Control";
                label = "METHOD OF FIRE CONTROL";
                class Fields {
                    class F1 {
                        prefix = "A";
                        hint = "Fire when ready";
                        type = "bool";
                        exclusive = "control";
                    };
                    class F2 {
                        prefix = "B";
                        hint = "At my command";
                        type = "bool";
                        exclusive = "control";
                    };
                    class F3 {
                        prefix = "C";
                        hint = "Time on target";
                        type = "bool";
                        exclusive = "control";
                    };
                    class F4 {
                        prefix = "D";
                        hint = "Cannot observe";
                        type = "bool";
                        exclusive = "control";
                    };
                };
            };
            class L10 {
                name = "TOT";
                label = "TIME ON TARGET (IF C)";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "1430, 143015, or +5 for 5 min from now";
                        type = "time";
                    };
                };
            };
            class L11 {
                name = "Observer";
                label = "OBSERVER";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Observer call sign";
                        type = "callsign";
                        autoFill = "ownCallsign";
                    };
                };
            };
            class L12 {
                name = "Warno 2";
                label = "GUNS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Guns to fire; empty = all";
                        type = "number";
                        min = 0;
                        max = 99;
                    };
                };
            };
            class L13 {
                name = "Remarks";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Remarks";
                        type = "textarea";
                    };
                };
            };
        };
    };
    class cffpolar {
        title = "CALL FOR FIRE - POLAR";
        short = "CFF POLAR";
        priority = "high";
        shortLines[] = {"Polar", "Warno 1", "Description"};
        transitionsTo = "ISSUED";
        replyableWith[] = {"roger", "wilco", "inprogress", "cantco", "freetext", "close"};
        subject = "CFF POLAR {Polar.A} {Polar.B} - {Description.A}";
        dangerClose = 600;
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6", "L7", "L8", "L9", "L10", "L11", "L12", "L13"};
        class Lines {
            class L1 {
                name = "Polar";
                label = "TARGET - POLAR FROM THE OBSERVER";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Direction (deg)";
                        type = "number";
                        required = 1;
                        min = 0;
                        max = 360;
                    };
                    class F2 {
                        prefix = "";
                        hint = "Distance (m)";
                        type = "number";
                        required = 1;
                        min = 1;
                        max = 30000;
                    };
                };
            };
            class L2 {
                name = "Warno 1";
                label = "TYPE OF MISSION";
                class Fields {
                    class F1 {
                        prefix = "A";
                        hint = "Adjust fire";
                        type = "bool";
                        required = 1;
                        exclusive = "mission";
                    };
                    class F2 {
                        prefix = "B";
                        hint = "Fire for effect";
                        type = "bool";
                        required = 1;
                        exclusive = "mission";
                    };
                    class F3 {
                        prefix = "C";
                        hint = "Suppress";
                        type = "bool";
                        required = 1;
                        exclusive = "mission";
                    };
                    class F4 {
                        prefix = "D";
                        hint = "Immediate suppression";
                        type = "bool";
                        required = 1;
                        exclusive = "mission";
                    };
                };
            };
            class L3 {
                name = "Description";
                label = "TARGET DESCRIPTION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "What, how many, in what cover";
                        type = "textarea";
                    };
                };
            };
            class L4 {
                name = "Shape";
                label = "TARGET SHAPE (EMPTY = POINT)";
                class Fields {
                    class F1 {
                        prefix = "A";
                        hint = "Point";
                        type = "bool";
                        exclusive = "shape";
                    };
                    class F2 {
                        prefix = "B";
                        hint = "Area - the size is its radius";
                        type = "bool";
                        exclusive = "shape";
                    };
                    class F3 {
                        prefix = "C";
                        hint = "Linear";
                        type = "bool";
                        exclusive = "shape";
                    };
                    class F4 {
                        prefix = "D";
                        hint = "Creeping";
                        type = "bool";
                        exclusive = "shape";
                    };
                    class F5 {
                        prefix = "";
                        hint = "Size (m) - radius or length";
                        type = "number";
                        min = 0;
                        max = 5000;
                    };
                };
            };
            class L5 {
                name = "End";
                label = "LINEAR / CREEPING - FAR END OR ATTITUDE";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Far end - grid or map marker";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                    class F2 {
                        prefix = "";
                        hint = "Attitude (deg)";
                        type = "number";
                        min = 0;
                        max = 360;
                    };
                };
            };
            class L6 {
                name = "Engagement";
                label = "METHOD OF ENGAGEMENT";
                class Fields {
                    class F1 {
                        prefix = "A";
                        hint = "HE";
                        type = "bool";
                        exclusive = "shell";
                    };
                    class F2 {
                        prefix = "B";
                        hint = "Smoke";
                        type = "bool";
                        exclusive = "shell";
                    };
                    class F3 {
                        prefix = "C";
                        hint = "Illumination";
                        type = "bool";
                        exclusive = "shell";
                    };
                    class F4 {
                        prefix = "D";
                        hint = "Cluster";
                        type = "bool";
                        exclusive = "shell";
                    };
                    class F5 {
                        prefix = "E";
                        hint = "Laser-guided";
                        type = "bool";
                        exclusive = "shell";
                    };
                    class F6 {
                        prefix = "F";
                        hint = "Airburst";
                        type = "bool";
                        exclusive = "shell";
                    };
                    class F7 {
                        prefix = "";
                        hint = "Rounds per gun";
                        type = "number";
                        min = 1;
                        max = 200;
                    };
                };
            };
            class L7 {
                name = "Danger Close";
                label = "DANGER CLOSE - UNDER 600 M";
                class Fields {
                    class F1 {
                        prefix = "DC";
                        hint = "Danger close - tick to acknowledge";
                        type = "bool";
                    };
                    class F2 {
                        prefix = "";
                        hint = "Distance to friendlies (m)";
                        type = "number";
                        min = 0;
                        max = 5000;
                    };
                };
            };
            class L8 {
                name = "Method";
                label = "METHOD OF FIRE (EMPTY = ONE VOLLEY)";
                class Fields {
                    class F1 {
                        prefix = "INT";
                        hint = "Seconds between a gun's rounds";
                        type = "number";
                        min = 0;
                        max = 600;
                    };
                    class F2 {
                        prefix = "VOL";
                        hint = "Volleys";
                        type = "number";
                        min = 1;
                        max = 99;
                    };
                    class F3 {
                        prefix = "CONT";
                        hint = "Or continuous for (min)";
                        type = "number";
                        min = 0;
                        max = 60;
                    };
                };
            };
            class L9 {
                name = "Control";
                label = "METHOD OF FIRE CONTROL";
                class Fields {
                    class F1 {
                        prefix = "A";
                        hint = "Fire when ready";
                        type = "bool";
                        exclusive = "control";
                    };
                    class F2 {
                        prefix = "B";
                        hint = "At my command";
                        type = "bool";
                        exclusive = "control";
                    };
                    class F3 {
                        prefix = "C";
                        hint = "Time on target";
                        type = "bool";
                        exclusive = "control";
                    };
                    class F4 {
                        prefix = "D";
                        hint = "Cannot observe";
                        type = "bool";
                        exclusive = "control";
                    };
                };
            };
            class L10 {
                name = "TOT";
                label = "TIME ON TARGET (IF C)";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "1430, 143015, or +5 for 5 min from now";
                        type = "time";
                    };
                };
            };
            class L11 {
                name = "Observer";
                label = "OBSERVER";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Observer call sign";
                        type = "callsign";
                        autoFill = "ownCallsign";
                    };
                    class F2 {
                        prefix = "";
                        hint = "Observer grid or map marker";
                        type = "grid";
                        source = "mapClick";
                    };
                };
            };
            class L12 {
                name = "Warno 2";
                label = "GUNS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Guns to fire; empty = all";
                        type = "number";
                        min = 0;
                        max = 99;
                    };
                };
            };
            class L13 {
                name = "Remarks";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Remarks";
                        type = "textarea";
                    };
                };
            };
        };
    };
    class cffshift {
        title = "CALL FOR FIRE - SHIFT";
        short = "CFF SHIFT";
        priority = "high";
        shortLines[] = {"Known", "Warno 1", "Description"};
        anchor = "Known.A";
        transitionsTo = "ISSUED";
        replyableWith[] = {"roger", "wilco", "inprogress", "cantco", "freetext", "close"};
        subject = "CFF SHIFT {Known.A} - {Description.A}";
        dangerClose = 600;
        lineOrder[] = {"L1", "L2", "L3", "L4", "L5", "L6", "L7", "L8", "L9", "L10", "L11", "L12", "L13", "L14", "L15", "L16"};
        class Lines {
            class L1 {
                name = "Known";
                label = "KNOWN POINT";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Grid or map marker of the known point";
                        type = "grid";
                        required = 1;
                        source = "mapClick";
                        noCur = 1;
                    };
                };
            };
            class L2 {
                name = "Lateral";
                label = "SHIFT - LEFT / RIGHT (M)";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Left or right";
                        type = "choice";
                        choices[] = {"LEFT", "RIGHT"};
                    };
                    class F2 {
                        prefix = "";
                        hint = "Metres";
                        type = "number";
                        min = 0;
                        max = 5000;
                    };
                };
            };
            class L3 {
                name = "Range";
                label = "SHIFT - ADD / DROP (M)";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Add or drop";
                        type = "choice";
                        choices[] = {"ADD", "DROP"};
                    };
                    class F2 {
                        prefix = "";
                        hint = "Metres";
                        type = "number";
                        min = 0;
                        max = 5000;
                    };
                };
            };
            class L4 {
                name = "Vertical";
                label = "SHIFT - UP / DOWN (M)";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Up or down";
                        type = "choice";
                        choices[] = {"UP", "DOWN"};
                    };
                    class F2 {
                        prefix = "";
                        hint = "Metres";
                        type = "number";
                        min = 0;
                        max = 5000;
                    };
                };
            };
            class L5 {
                name = "Warno 1";
                label = "TYPE OF MISSION";
                class Fields {
                    class F1 {
                        prefix = "A";
                        hint = "Adjust fire";
                        type = "bool";
                        required = 1;
                        exclusive = "mission";
                    };
                    class F2 {
                        prefix = "B";
                        hint = "Fire for effect";
                        type = "bool";
                        required = 1;
                        exclusive = "mission";
                    };
                    class F3 {
                        prefix = "C";
                        hint = "Suppress";
                        type = "bool";
                        required = 1;
                        exclusive = "mission";
                    };
                    class F4 {
                        prefix = "D";
                        hint = "Immediate suppression";
                        type = "bool";
                        required = 1;
                        exclusive = "mission";
                    };
                };
            };
            class L6 {
                name = "Description";
                label = "TARGET DESCRIPTION";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "What, how many, in what cover";
                        type = "textarea";
                    };
                };
            };
            class L7 {
                name = "Shape";
                label = "TARGET SHAPE (EMPTY = POINT)";
                class Fields {
                    class F1 {
                        prefix = "A";
                        hint = "Point";
                        type = "bool";
                        exclusive = "shape";
                    };
                    class F2 {
                        prefix = "B";
                        hint = "Area - the size is its radius";
                        type = "bool";
                        exclusive = "shape";
                    };
                    class F3 {
                        prefix = "C";
                        hint = "Linear";
                        type = "bool";
                        exclusive = "shape";
                    };
                    class F4 {
                        prefix = "D";
                        hint = "Creeping";
                        type = "bool";
                        exclusive = "shape";
                    };
                    class F5 {
                        prefix = "";
                        hint = "Size (m) - radius or length";
                        type = "number";
                        min = 0;
                        max = 5000;
                    };
                };
            };
            class L8 {
                name = "End";
                label = "LINEAR / CREEPING - FAR END OR ATTITUDE";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Far end - grid or map marker";
                        type = "grid";
                        source = "mapClick";
                        noCur = 1;
                    };
                    class F2 {
                        prefix = "";
                        hint = "Attitude (deg)";
                        type = "number";
                        min = 0;
                        max = 360;
                    };
                };
            };
            class L9 {
                name = "Engagement";
                label = "METHOD OF ENGAGEMENT";
                class Fields {
                    class F1 {
                        prefix = "A";
                        hint = "HE";
                        type = "bool";
                        exclusive = "shell";
                    };
                    class F2 {
                        prefix = "B";
                        hint = "Smoke";
                        type = "bool";
                        exclusive = "shell";
                    };
                    class F3 {
                        prefix = "C";
                        hint = "Illumination";
                        type = "bool";
                        exclusive = "shell";
                    };
                    class F4 {
                        prefix = "D";
                        hint = "Cluster";
                        type = "bool";
                        exclusive = "shell";
                    };
                    class F5 {
                        prefix = "E";
                        hint = "Laser-guided";
                        type = "bool";
                        exclusive = "shell";
                    };
                    class F6 {
                        prefix = "F";
                        hint = "Airburst";
                        type = "bool";
                        exclusive = "shell";
                    };
                    class F7 {
                        prefix = "";
                        hint = "Rounds per gun";
                        type = "number";
                        min = 1;
                        max = 200;
                    };
                };
            };
            class L10 {
                name = "Danger Close";
                label = "DANGER CLOSE - UNDER 600 M";
                class Fields {
                    class F1 {
                        prefix = "DC";
                        hint = "Danger close - tick to acknowledge";
                        type = "bool";
                    };
                    class F2 {
                        prefix = "";
                        hint = "Distance to friendlies (m)";
                        type = "number";
                        min = 0;
                        max = 5000;
                    };
                };
            };
            class L11 {
                name = "Method";
                label = "METHOD OF FIRE (EMPTY = ONE VOLLEY)";
                class Fields {
                    class F1 {
                        prefix = "INT";
                        hint = "Seconds between a gun's rounds";
                        type = "number";
                        min = 0;
                        max = 600;
                    };
                    class F2 {
                        prefix = "VOL";
                        hint = "Volleys";
                        type = "number";
                        min = 1;
                        max = 99;
                    };
                    class F3 {
                        prefix = "CONT";
                        hint = "Or continuous for (min)";
                        type = "number";
                        min = 0;
                        max = 60;
                    };
                };
            };
            class L12 {
                name = "Control";
                label = "METHOD OF FIRE CONTROL";
                class Fields {
                    class F1 {
                        prefix = "A";
                        hint = "Fire when ready";
                        type = "bool";
                        exclusive = "control";
                    };
                    class F2 {
                        prefix = "B";
                        hint = "At my command";
                        type = "bool";
                        exclusive = "control";
                    };
                    class F3 {
                        prefix = "C";
                        hint = "Time on target";
                        type = "bool";
                        exclusive = "control";
                    };
                    class F4 {
                        prefix = "D";
                        hint = "Cannot observe";
                        type = "bool";
                        exclusive = "control";
                    };
                };
            };
            class L13 {
                name = "TOT";
                label = "TIME ON TARGET (IF C)";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "1430, 143015, or +5 for 5 min from now";
                        type = "time";
                    };
                };
            };
            class L14 {
                name = "Observer";
                label = "OBSERVER";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Observer call sign";
                        type = "callsign";
                        autoFill = "ownCallsign";
                    };
                    class F2 {
                        prefix = "";
                        hint = "Observer grid or map marker";
                        type = "grid";
                        source = "mapClick";
                    };
                };
            };
            class L15 {
                name = "Warno 2";
                label = "GUNS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Guns to fire; empty = all";
                        type = "number";
                        min = 0;
                        max = 99;
                    };
                };
            };
            class L16 {
                name = "Remarks";
                label = "REMARKS";
                class Fields {
                    class F1 {
                        prefix = "";
                        hint = "Remarks";
                        type = "textarea";
                    };
                };
            };
        };
    };
};
