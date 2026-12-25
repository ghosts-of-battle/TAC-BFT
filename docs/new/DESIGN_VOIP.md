# TAC//VOIP

Prefix `tacvoip_`. Own repo. Status: work in progress. Written 2026-12-20.

```mermaid
graph BT
  BMS[TAC//BMS] --> VOIP[TAC//VOIP]
  VOIP --> SPECTRUM[TAC//SPECTRUM]
```

Arrow points to the mod that builds on it.

## What it is

A modern to futuristic mesh radio system. Its own voice nets. ACRE and TFAR support is in TAC//BMS, not here.

## Depends on

- Hard: TAC//BMS.
- Built on by: TAC//SPECTRUM.

## Parts (from earlier design work, to confirm for TAC)

### Nets
- Nets, not frequencies. The player sees nets; the set handles the rest.
- One team net per team, plus all-call nets C2 and A2G.
- Shown on the BMS devices as voice chips (4 across, radio lock key set).

### Mesh
- Multi-hop relay between radios (MANET style).
- Range and links depend on terrain and relays.

### Calls
- Phone-style call from one player to another.
- Voice notes (leave a message), store and forward.

### Kit
- Radio model: MPU5. Phone-size device: KAGWERKS EUD (3D Military Assets pack).

### Voice back end
- Last stated (Oct 20 2026): Arma 3 in-game voice (VON), with the mesh / RF model driving it. Confirm.
- No TeamSpeak, no Mumble.

## Open

1. Voice back end: confirm VON, or other.
2. How jamming from TAC//SPECTRUM reaches voice and data (SPECTRUM builds on VOIP).
3. Data over the mesh: which BMS data rides it (tracks, messages, health).
4. Arma 4: wanted to carry over.
