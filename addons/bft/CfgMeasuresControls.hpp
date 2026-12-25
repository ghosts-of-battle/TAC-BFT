// THE CONTROLS (docs/new/DESIGN_OS.md section 7.2, owner's list 2026-12-06):
// the control types of the draw bar's CONTROL drop-down that the measure
// table above did not have yet. Included inside CfgTacbftMeasures; the fields
// are the table's (CfgMeasures.hpp). meaning is the drop-down's hover.
//
// Points go on a marker (draw MARKER), lines on LINE / FREE, corridors on
// LINE, areas on SQUARE / CIRCLE. Air controls (the 2525C Aviation group) sit
// on the airspace layer with an optional altitude band (alt 1).
//
// Colours and layers are Claude's pick (2026-12-06): ground blue, fires
// purple, sustainment and obstacles green, no-fire red (red only for no-fire,
// no-fly and the threat), air cyan, air defence magenta. No trigger, not
// reportable, not a board column.

#define CONTROL_SHAPES_POINT {"point"}
#define CONTROL_SHAPES_LINE {"line"}
#define CONTROL_SHAPES_ARROW {"arrow"}
#define CONTROL_SHAPES_CORRIDOR {"corridor"}
#define CONTROL_SHAPES_AREA {"area", "circle", "rectangle"}
#define CONTROL_DRAW_POINT {"MARKER"}
#define CONTROL_DRAW_LINE {"LINE", "FREE"}
#define CONTROL_DRAW_CORRIDOR {"LINE"}
#define CONTROL_DRAW_AREA {"SQUARE", "CIRCLE"}

#define CONTROL_TYPE(ID,NAME,SHORT,MEANING,SHAPES,COLOUR,FILL,LAYER,ALT,ICON,DRAW) \
    class ID { \
        displayName = NAME; \
        short = SHORT; \
        meaning = MEANING; \
        shapes[] = SHAPES; \
        colour[] = COLOUR; \
        dash = 0; \
        fillAlpha = FILL; \
        layer = LAYER; \
        trigger = "none"; \
        range = 0; \
        reportable = 0; \
        alt = ALT; \
        hudLocked = 0; \
        board = 0; \
        pointIcon = ICON; \
        draw[] = DRAW; \
    }

#define CONTROL_POINT(ID,NAME,SHORT,MEANING,COLOUR,ICON) CONTROL_TYPE(ID,NAME,SHORT,MEANING,CONTROL_SHAPES_POINT,COLOUR,0,"measures",0,ICON,CONTROL_DRAW_POINT)
#define CONTROL_POINT_AIR(ID,NAME,SHORT,MEANING,ICON) CONTROL_TYPE(ID,NAME,SHORT,MEANING,CONTROL_SHAPES_POINT,RGBA_MEASURE_CYAN,0,"airspace",0,ICON,CONTROL_DRAW_POINT)
#define CONTROL_LINE(ID,NAME,SHORT,MEANING,COLOUR) CONTROL_TYPE(ID,NAME,SHORT,MEANING,CONTROL_SHAPES_LINE,COLOUR,0,"measures",0,"",CONTROL_DRAW_LINE)
#define CONTROL_LINE_AIR(ID,NAME,SHORT,MEANING) CONTROL_TYPE(ID,NAME,SHORT,MEANING,CONTROL_SHAPES_LINE,RGBA_MEASURE_CYAN,0,"airspace",1,"",CONTROL_DRAW_LINE)
#define CONTROL_CORRIDOR_AIR(ID,NAME,SHORT,MEANING) CONTROL_TYPE(ID,NAME,SHORT,MEANING,CONTROL_SHAPES_CORRIDOR,RGBA_MEASURE_CYAN,0.08,"airspace",1,"",CONTROL_DRAW_CORRIDOR)
#define CONTROL_AREA(ID,NAME,SHORT,MEANING,COLOUR,FILL) CONTROL_TYPE(ID,NAME,SHORT,MEANING,CONTROL_SHAPES_AREA,COLOUR,FILL,"measures",0,"",CONTROL_DRAW_AREA)
#define CONTROL_AREA_AIR(ID,NAME,SHORT,MEANING,COLOUR) CONTROL_TYPE(ID,NAME,SHORT,MEANING,CONTROL_SHAPES_AREA,COLOUR,0.08,"airspace",1,"",CONTROL_DRAW_AREA)

// ---- Points ----------------------------------------------------------------------
CONTROL_POINT_AIR(air_control_point,"AIR CONTROL POINT","ACP","Easily identifiable ground point used to control and orient aircraft along a flight route","iconcascp");
CONTROL_POINT(ambulance_exchange_point,"AMBULANCE EXCHANGE POINT","AXP","Where a patient moves from one ambulance to another on the way to a treatment facility",RGBA_MEASURE_GREEN,"tacbft_markers_axp");
CONTROL_POINT_AIR(communications_checkpoint,"COMMUNICATIONS CHECKPOINT","CCP","Air control point where aircraft report to the control agency","iconcascck");
CONTROL_POINT(contact_point,"CONTACT POINT","","Where two or more ground or air units make physical - radio or visual - contact",RGBA_MEASURE_BLUE,"tacbft_markers_contact");
CONTROL_POINT(coordinating_point,"COORDINATING POINT","","Point on a boundary where adjacent units coordinate fires and manoeuvre",RGBA_MEASURE_BLUE,"tacbft_markers_coord");
CONTROL_POINT(decision_point,"DECISION POINT","DP","Point in space and time where the commander expects a key decision",RGBA_MEASURE_BLUE,"tacbft_markers_dp");
CONTROL_POINT_AIR(downed_aircrew_pickup_point,"DOWNED AIRCREW PICKUP POINT","","Where personnel recovery forces pick up downed aircrew","iconXMARKacrew");
CONTROL_POINT(linkup_point,"LINKUP POINT","","Where two converging friendly forces make physical contact",RGBA_MEASURE_BLUE,"tacbft_markers_lu");
CONTROL_POINT(passage_point,"PASSAGE POINT","PP","Where passing units move through stationary units",RGBA_MEASURE_BLUE,"tacbft_markers_pp");
CONTROL_POINT(point_of_departure,"POINT OF DEPARTURE","PD","Where a unit crosses the line of departure",RGBA_MEASURE_BLUE,"tacbft_markers_pd");
CONTROL_POINT_AIR(pop_up_point,"POP-UP POINT","PUP","Where low-flying aircraft climb fast to acquire and engage a target","tacbft_markers_pop");
CONTROL_POINT_AIR(pull_up_point,"PULL-UP POINT","","Where an aircraft starts climbing from low-level ingress to release altitude","iconcaspup");
CONTROL_POINT(release_point,"RELEASE POINT","RP","Point on a route where march elements are released from central control",RGBA_MEASURE_BLUE,"tacbft_markers_rp");
CONTROL_POINT(start_point,"START POINT","SP","Where march elements come under a commander's control",RGBA_MEASURE_BLUE,"tacbft_markers_sp");

// ---- Lines and corridors -----------------------------------------------------------
CONTROL_LINE(alternate_supply_route,"ALTERNATE SUPPLY ROUTE","ASR","Used when the main supply route is impassable or overcrowded",RGBA_MEASURE_GREEN);
CONTROL_LINE(coordinated_fire_line,"COORDINATED FIRE LINE","CFL","Beyond it surface-to-surface indirect fires may fire at any time without more coordination",RGBA_MEASURE_PURPLE);
CONTROL_LINE_AIR(coordinating_altitude,"COORDINATING ALTITUDE","","Vertical boundary between fixed-wing and rotary-wing airspace users");
CONTROL_TYPE(direction_of_attack,"DIRECTION OF ATTACK","","Direction or route the main attack must follow",CONTROL_SHAPES_ARROW,RGBA_MEASURE_BLUE,0,"measures",0,"",CONTROL_DRAW_CORRIDOR);
CONTROL_LINE(final_protective_line,"FINAL PROTECTIVE LINE","FPL","Line of interlocking grazing fire to stop an assault",RGBA_MEASURE_PURPLE);
CONTROL_LINE(fire_support_coordination_line,"FIRE SUPPORT COORDINATION LINE","FSCL","Ensures coordination of fire not under the establishing commander's control",RGBA_MEASURE_PURPLE);
CONTROL_LINE(feba,"FORWARD EDGE OF THE BATTLE AREA","FEBA","Foremost limit of the areas where ground combat units are deployed",RGBA_MEASURE_BLUE);
CONTROL_LINE(flot,"FORWARD LINE OF OWN TROOPS","FLOT","Most forward friendly positions",RGBA_MEASURE_BLUE);
CONTROL_LINE_AIR(iff_line,"IFF SWITCH-OFF/ON LINE","","Where aircraft turn IFF off or on");
CONTROL_LINE(line_of_contact,"LINE OF CONTACT","LC","Where two opposing forces are engaged",RGBA_MEASURE_BLACK);
CONTROL_LINE(line_of_departure,"LINE OF DEPARTURE","LD","Phase line that coordinates the departure of attacking elements",RGBA_MEASURE_BLUE);
CONTROL_CORRIDOR_AIR(lltr,"LOW-LEVEL TRANSIT ROUTE","LLTR","Temporary 3D corridor in the forward area - safe from friendly air defence");
CONTROL_LINE(main_supply_route,"MAIN SUPPLY ROUTE","MSR","Route that carries the bulk of sustainment traffic",RGBA_MEASURE_GREEN);
CONTROL_CORRIDOR_AIR(minimum_risk_route,"MINIMUM-RISK ROUTE","MRR","Temporary corridor for fast low-level aircraft with the fewest known hazards");
CONTROL_LINE(no_fire_line,"NO-FIRE LINE","NFL","Short of it artillery or ships do not fire except on request of the establishing commander",RGBA_MEASURE_RED);
CONTROL_LINE(probable_line_of_deployment,"PROBABLE LINE OF DEPLOYMENT","PLD","Phase line where a unit deploys into assault formation",RGBA_MEASURE_BLUE);
CONTROL_LINE(recon_handover_line,"RECONNAISSANCE HANDOVER LINE","RHL","Phase line where reconnaissance passes from one unit to another",RGBA_MEASURE_BLUE);
CONTROL_LINE(restrictive_fire_line,"RESTRICTIVE FIRE LINE","RFL","Between converging friendly forces - no fires across it without coordination",RGBA_MEASURE_PURPLE);
CONTROL_CORRIDOR_AIR(saafr,"STANDARD USE ARMY AIRCRAFT FLIGHT ROUTE","SAAFR","Below the coordinating altitude - for army aviation in the forward area");
CONTROL_CORRIDOR_AIR(transit_corridor,"TRANSIT CORRIDOR","","Two-way air corridor through air defence or restricted areas");

// ---- Areas and volumes -------------------------------------------------------------
CONTROL_AREA_AIR(adiz,"AIR DEFENSE IDENTIFICATION ZONE","ADIZ","Airspace where aircraft must be identified - located and controlled",RGBA_MEASURE_MAGENTA);
CONTROL_AREA_AIR(airspace_coordination_area,"AIRSPACE COORDINATION AREA","ACA","3D block where friendly aircraft are reasonably safe from friendly surface fires",RGBA_MEASURE_CYAN);
CONTROL_AREA(area_of_operations,"AREA OF OPERATIONS","AO","Area a commander defines for land and maritime forces",RGBA_MEASURE_BLUE,0);
CONTROL_AREA(attack_position,"ATTACK POSITION","","Last position of the assault echelon before crossing the line of departure",RGBA_MEASURE_BLUE,0);
CONTROL_AREA_AIR(base_defense_zone,"BASE DEFENSE ZONE","BDZ","Air defence zone around an air base",RGBA_MEASURE_MAGENTA);
CONTROL_AREA(brigade_support_area,"BRIGADE SUPPORT AREA","BSA","Where sustainment units give logistic and medical support",RGBA_MEASURE_GREEN,0);
CONTROL_AREA(division_support_area,"DIVISION SUPPORT AREA","DSA","Where sustainment units give logistic and medical support",RGBA_MEASURE_GREEN,0);
CONTROL_AREA(engagement_area,"ENGAGEMENT AREA","EA","Where the commander means to contain and destroy an enemy force with massed fires",RGBA_MEASURE_PURPLE,0);
CONTROL_AREA(free_fire_area,"FREE-FIRE AREA","FFA","Any weapon may fire into it without more coordination",RGBA_MEASURE_PURPLE,0);
CONTROL_AREA_AIR(hidacz,"HIGH-DENSITY AIRSPACE CONTROL ZONE","HIDACZ","Busy airspace where a ground commander controls access",RGBA_MEASURE_CYAN);
CONTROL_AREA(obstacle_belt,"OBSTACLE BELT","","Measure that allows - limits or focuses obstacles and minefields",RGBA_MEASURE_GREEN,0);
CONTROL_AREA(obstacle_zone,"OBSTACLE ZONE","","Measure that allows - limits or focuses obstacles and minefields",RGBA_MEASURE_GREEN,0);
CONTROL_AREA(obstacle_restricted_area,"OBSTACLE RESTRICTED AREA","","Measure that allows - limits or focuses obstacles and minefields",RGBA_MEASURE_GREEN,0);
CONTROL_AREA(restrictive_fire_area,"RESTRICTIVE FIRE AREA","RFA","Fires beyond its restrictions need coordination",RGBA_MEASURE_PURPLE,0);
CONTROL_AREA(strong_point,"STRONG POINT","","Heavily fortified battle position tied to an obstacle",RGBA_MEASURE_BLUE,0);
CONTROL_AREA(targeted_area_of_interest,"TARGETED AREA OF INTEREST","TAI","Where high-value targets can be found and engaged",RGBA_MEASURE_PURPLE,0);
CONTROL_AREA_AIR(weapon_engagement_zone,"WEAPON ENGAGEMENT ZONE","WEZ","Airspace where one air defence weapon system normally owns engagement",RGBA_MEASURE_MAGENTA);
CONTROL_AREA_AIR(weapons_free_zone,"WEAPONS FREE ZONE","WFZ","Air defence zone where weapons may fire at anything not identified as friendly",RGBA_MEASURE_MAGENTA);
