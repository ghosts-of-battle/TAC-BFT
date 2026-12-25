# TAC//FIRES

Prefix `tacfires_`. Own repo. Status: planned, not now. Written 2026-12-20.

```mermaid
graph BT
  BMS[TAC//BMS] -.-> FIRES[TAC//FIRES planned]
  FIRES -.-> PAC[TAC//PAC]
```

Arrow points to the mod that builds on it. Dashed = planned / soft.

## What it is

Support for the TAC mods: CAS, artillery and transport, by AI or player assets.

## Depends on

- TAC//BMS.
- Used by: TAC//PAC (soft).

## Known (from earlier support design)

- No separate support app. Support is called through BMS messaging, the same way as messaging a player.
- The asset answers in the thread and asks for BDA.
- Support engine: core plus providers.
- Template flows: transport has MOVE (loiter, land), wave off, RTB; CAS has status and time on station; FRAGO changes any part of the current tasking.
- Earlier draft: `DESIGN_FIRES_ARTY.md` (ITC Land Systems and real fires apps as reference).

## Open

1. Providers: Simplex, Drongo's Artillery, others.
2. How it works with ALiVE combat support in TAC//ALIVE.
3. Name: TAC//FIRES or TAC//SUPPORT (FIRES taken as default).
