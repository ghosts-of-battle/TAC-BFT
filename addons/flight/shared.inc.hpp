// What tacbft_flight shares with the four flight apps (tacbft_app_airboard,
// _task, _airspace, _threat; STATE removed, user 2026-12-24: "The state app is
// useless. When I have the vehicle app"). Included from each one's
// script_component.hpp after tacbft_tacpad_apps' shared.inc.hpp. Defines only.

// The apps' ids (each CfgTacbftApps.hpp has the class).
#define BOARD_APP "airboard"
#define TASK_APP "airtask"
#define AIRSPACE_APP "airspace"
#define THREAT_APP "airthreat"
// FLIGHT, the aircraft's status page on the walking devices and the flight
// panels (tacbft_flight_fnc_pageView); tacbft_devices FLIGHT_PAGE is this id.
#define FLIGHT_STATUS_APP "airstatus"

// Green is good, amber is low, red is bad and nothing else, grey is waiting.
#define FLIGHT_GREEN [0.263, 0.627, 0.278, 1]
#define FLIGHT_AMBER [0.85, 0.65, 0.15, 1]
#define FLIGHT_RED [1, 0.337, 0.235, 1]
#define FLIGHT_GREY [0.55, 0.55, 0.55, 1]

// What the flight units setting is asked to say (tacbft_flight_fnc_say).
#define SAY_ALT "alt"
#define SAY_SPEED "speed"
#define SAY_DIST "dist"

// What an aircraft is doing (tacbft_flight_fnc_status).
#define STATUS_GROUND "ON GROUND"
#define STATUS_ROUTE "EN ROUTE"
#define STATUS_STATION "ON STATION"
#define STATUS_RTB "RTB"

// Its weapons in one word (tacbft_flight_fnc_arms).
#define ARMS_NONE "UNARMED"
#define ARMS_GREEN "GREEN"
#define ARMS_LOW "AMBER"
#define ARMS_OUT "WINCHESTER"

// The taskings that can go to an aircraft, the one that is a strike, and a
// thread's states while it is open.
#define AIR_CARD_CAS "cas"
#define AIR_CARDS [AIR_CARD_CAS, "onstation", "pickup", "hlz", "extract", "airdrop", "jump", "casevac", "resupply"]
#define AIR_OPEN_STATES ["ISSUED", "RECEIPT", "ACCEPTED", "IN_PROGRESS"]

// Free text, as a message's template and its one field.
#define TEXT_CARD "freetext"
#define TEXT_FIELD "Text.A"

#define DEG_FULL 360
#define SERVER_OWNER 2

// The flight units setting (tacbft_flight_units) and its lengths.
#define UNITS_AVIATION "aviation"
#define UNITS_METRIC "metric"
#define M_PER_NM 1852
#define M_PER_KM 1000
