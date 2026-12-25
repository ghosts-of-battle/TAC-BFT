# TAC//NGAV

Prefix `tacngav_` (follows the name). Own repo. Status: design. Written 2026-12-25.

Next generation augmented vision.

```mermaid
graph BT
  NGBM[TAC//NGBM] --> NGAV[TAC//NGAV]
```

Arrow points to the mod that builds on it.

## What it is

Goggles that take the place of the NGBM tablets. The soldier sees the NGBM in the goggles instead of pulling out a device. A human interface that extends what the player can see, feel and work out.

## Reference

Rivet Integrated Task Systems (rivet.us/integrated-task-systems). What we take from it:

| Rivet idea | In the mod |
|---|---|
| AR glasses show data in place, on the world | NGBM data drawn over the world and on a heads-up layer |
| Sensor data (telemetry, signals, comms traffic) shown spatially | Tracks, contacts, signals, links shown where they are |
| Alerts by sight and sound | NGBM notifications as heads-up and audio cues |
| Tactile controls | Simple controls; no screen to hold |
| Body-worn compute, edge AI | Ties to TAC//NGCM (planned) |
| Replaces handheld radios, meters, night vision goggles | Replaces the tablet, phone and side devices for the wearer |
| Machine links to vehicles, drones, equipment | Drone and vehicle feeds in the goggles |

## Depends on

- Hard: TAC//NGBM only.

## Open

2. Do the NGBM HUDs (medical, recon, EOD, TL) move into this mod, or stay in NGBM.
3. Does it replace night vision / thermal, or work with them.
4. Controls: which keys (the NGBM base keybind set) and what the player can do without a device in hand.
5. Who gets goggles: item in the arsenal (TAC//NGFM), by role or for all.
6. Does it also show TAC//NGTN and TAC//NGEW data (nets, jamming).
