// THE VEHICLES WITH A SYSTEM (the vehicle tablet) and the seats that open it
// (FUNC(vehicleSystemSeats), FUNC(crewSeat)). A mission adds or changes classes
// in its tac\bft\vehicles.hpp (description.ext CfgTacbftVehicles); see that
// file for the seat words. ALL VEHICLES (user, 2026-12-24: "all vehicles"):
// every land vehicle, helicopter, plane, boat and sub; the seats are cTab's
// front-section rules (user: "look in the cTab repo"). A static weapon or a
// parachute is never one (VEHICLE_TABLET_EXCLUDED).
class CfgTacbftVehicles {
    class LandVehicle {seats[] = {"driver", "gunner", "commander", "turret", "front"};};
    class Helicopter {seats[] = {"driver", "copilot"};};
    class Plane {seats[] = {"driver", "copilot"};};
    // The infantry squad vehicle: the driver and the front passenger only
    // (user, 2026-12-24: the middle passenger had it, the front right did not).
    class COS_M1301_base_F {seats[] = {"driver", "front"};};
    class Ship {seats[] = {"driver", "gunner", "commander", "turret"};};
    // NO CONSOLE, NO SYSTEM (user, 2026-12-24: "I should not have a boat system
    // in something that doesn't have a console"): no seats. The rubber assault
    // boats and the water scooter, the quad bike and the kart, by their game
    // base classes (the names are not checked in game); a mission adds a mod's
    // open boats and bikes the same way.
    class Rubber_duck_base_F {seats[] = {};};
    // The assault boat and the rescue boat by name as well, in case they do
    // not come down from it (user, 2026-12-24: "Rescue boat should not have it").
    class Boat_Transport_01_base_F {seats[] = {};};
    class B_Lifeboat {seats[] = {};};
    class O_Lifeboat {seats[] = {};};
    class C_Rubberboat {seats[] = {};};
    class Scooter_Transport_01_base_F {seats[] = {};};
    class Quadbike_01_base_F {seats[] = {};};
    class Kart_01_Base_F {seats[] = {};};
};
