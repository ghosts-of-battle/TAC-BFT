# TAC//ALIVE

Prefix `tacalive_`. Own repo. Optional. Status: design. Written 2026-12-20.

```mermaid
graph BT
  BMS[TAC//BMS] --> ALIVE[TAC//ALIVE optional]
  ALIVE -.-> PAC[TAC//PAC]
```

Arrow points to the mod that builds on it. Dashed = soft (used if loaded).

## What it is

The bridge between the TAC mods and ALiVE. It loads only when ALiVE is loaded. It is the only TAC code that knows about ALiVE; no other TAC mod needs ALiVE.

## Depends on

- Hard: TAC//BMS.
- Needs ALiVE loaded to do anything.
- Used by: TAC//PAC (soft).

## Parts

### Reports out
- BMS message templates go into ALiVE C2ISTAR: SITREP, SPOTREP, PATROLREP.
- Reports go in through ALiVE's own intake. TAC never runs ALiVE's systems.
- Contacts become OPCOM objectives. Tight fixes can become air requests. SPOTREPs go to G2.

### Intel in
- ALiVE intel and contacts show on the BMS map.
- ALiVE activity goes to the BMS notifications.

### Combat support
- Integration with ALiVE combat support: CAS, artillery, transport.
- Called through BMS messaging, the same way as a player asset. The asset answers in the thread (and asks for BDA).

## Rules

- Removable: the TAC mods work the same without it.
- Where TAC and ALiVE overlap, ALiVE wins (provisional rule from the Ghost work).
- Target ALiVE 3.

## Open

1. Stock ALiVE, the ALiVE rewrite, or both.
2. Whether ALiVE tasks link to BMS tasking.
3. How it works with TAC//FIRES once FIRES is built.
