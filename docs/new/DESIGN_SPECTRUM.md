# TAC//SPECTRUM

Prefix `tacspectrum_`. Own repo. Status: design. Written 2026-12-20.

```mermaid
graph BT
  BMS[TAC//BMS] --> VOIP[TAC//VOIP]
  VOIP --> SPECTRUM[TAC//SPECTRUM]
```

Arrow points to the mod that builds on it.

## What it is

EW for the TAC mods: jamming, drones, air defence and intel. "It's all data": you block it, spoof it, read it or change it.

## Depends on

- Hard: TAC//VOIP (and through it TAC//BMS).
- PAC does not depend on it.

## Parts (from earlier EW, IADS and Ghost intel design, to confirm for TAC)

### One EW brain
- When SPECTRUM is loaded it is the only EW logic. Other EW mods act as hardware feeding it; their own jamming and drone-kill logic stands down.
- Compats for other EW / drone mods: EW Drone Jammer, Military Container Systems, others. Crows Electronic Warfare used as a reference.

### Jamming
- Percent based, 0-100 % jammed. Not on / off.
- Hits voice, data and GPS.
- Static jammers (rugged comms hub = large zone, comms terminal = small zone). Jamming stops when the jammer is hacked or destroyed.

### Detection and DF
- Transmissions over 1 W can be detected, unless SATCOM.
- Direction finding: more stations and longer key-down give a smaller error.

### Drones
- Friendly drones can add enemy units to the BMS map.
- Enemy drone patrol and attack.

### Air defence (IADS / EMCON)
- Air-search radars blink on and off in random order (EMCON).
- Better sensor datalink.
- Redundant C2: "two is one, one is none". Player side: containers. Enemy side: widely spread terminals.
- A site under attack takes its nodes offline.

### Intel and hacking
- Hacking gives hints, not a show-all.
- Hacks run from a tablet: pick the kind of data first, one page per target in range.
- Results are map circles that shrink with each new hack, never exact.
- Collected intel items (phones, radios) are dropped at an intel drop at base to count toward hints.

### Screens on the BMS devices
- Spectrum, jammer control, DF / emitter map, drone feed, EW status, nodes.

## Open

1. Which Ghost intel and EW parts move into SPECTRUM, and when (nothing migrated yet; Ghost is the test bed).
2. How jamming reaches TAC//VOIP and BMS data.
3. IADS and drones as parts of SPECTRUM or later split out.
