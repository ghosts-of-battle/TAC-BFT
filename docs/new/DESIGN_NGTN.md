# TAC//NGTN

Prefix `tacngtn_`. Own repo. Status: work in progress. Written 2026-12-20.

```mermaid
graph BT
  NGBM[TAC//NGBM] --> NGTN[TAC//NGTN]
  NGTN --> NGEW[TAC//NGEW]
```

Arrow points to the mod that builds on it.

## What it is

A modern to futuristic mesh radio system. Its own voice nets. ACRE and TFAR support is in TAC//NGBM, not here.

## Depends on

- Hard: TAC//NGBM.
- Built on by: TAC//NGEW.

## Parts (from earlier design work, to confirm for TAC)

### Nets
- Nets, not frequencies. The player sees nets; the set handles the rest.
- One team net per team, plus all-call nets C2 and A2G.
- Shown on the NGBM devices as voice chips (4 across, radio lock key set).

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
2. How jamming from TAC//NGEW reaches voice and data (NGEW builds on NGTN).
3. Data over the mesh: which NGBM data rides it (tracks, messages, health).
4. Arma 4: wanted to carry over.
