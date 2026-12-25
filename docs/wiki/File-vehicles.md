# vehicles.hpp

Which vehicles have a Vehicle, Aircraft or Boat System, and which seats open it.

You need it only to change the defaults:

| Vehicles | Seats that open it |
|---|---|
| Land vehicles | `driver`, `gunner`, `commander`, `turret`, `front` |
| Helicopters and planes | `driver`, `copilot` |
| Boats and subs | `driver`, `gunner`, `commander`, `turret` |
| M1301 Infantry Squad Vehicle | `driver`, `front` |
| Rubber boats, lifeboats, water scooter, quad bike, kart | None |

Static weapons and parachutes never have one.

## Example

```cpp
class CfgTacbftVehicles {
    class B_MRAP_01_F {seats[] = {"driver", "front"};};
    class C_Offroad_01_F {seats[] = {};};
    class Helicopter {seats[] = {"driver", "copilot", "cargo"};};
};
```

- The Hunter: driver and front passenger only.
- The offroad: no system.
- Every helicopter: the passengers have it too.

## Seat words

| Word | Seat |
|---|---|
| `driver` | The driver or pilot |
| `gunner` | The main gunner |
| `commander` | The commander |
| `copilot` | The co-pilot |
| `turret` | Any other turret, not a firing-from-vehicle seat |
| `front` | The front passenger: a seat in the driver's row |
| `ffv` | Every firing-from-vehicle seat |
| `cargo` | Every passenger seat |

`seats[] = {};` takes the system away.

## Which class to write

- **One vehicle:** its class name. In Eden, right-click the vehicle > Log > Log Classes to Clipboard.
- **A whole family:** a parent class, such as `LandVehicle`, `Helicopter`, `Plane` or `Ship`.

The class closest to the vehicle wins. `LandVehicle` in your file does not change the quad bike, because the mod names the quad bike's own class. Name that class to change it.

Your list replaces the mod's for that class. Write every seat you want.
