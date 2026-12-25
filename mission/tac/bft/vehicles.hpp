// TAC-BFT: which vehicles have a vehicle tablet, and which seats open it.
// The mod already has every vehicle: land vehicles (driver, gunner,
// commander, turret, front), helicopters and planes (driver, copilot), boats
// and subs (driver, gunner, commander, turret). A class here wins over the mod's; the closest class
// wins, so a class here for one vehicle beats the mod's for its family.
//
// A class: the vehicle's class name, or a parent class for a whole family.
// seats[]: the seats that open the tablet, any of these words:
//   driver     the driver, or the pilot
//   gunner     the main gunner
//   commander  the commander
//   copilot    the co-pilot
//   turret     any other turret seat that is not a firing-from-vehicle seat
//   front      the front passenger seat (a passenger seat in the driver's row)
//   ffv        every firing-from-vehicle seat
//   cargo      every passenger seat
// seats[] = {}; takes the tablet away from that class.
//
// Example:
//   class B_MRAP_01_F {seats[] = {"driver", "front"};};
//   class C_Offroad_01_F {seats[] = {"driver", "front"};};
class CfgTacbftVehicles {
};
