# DESIGN_HATCHET_BRIDGE

Tie Hatchet H-60 crews into the suite without changing Hatchet.

## 1. Rules

- Hatchet's licence is no-derivatives. Ship none of its files. Change none of its files.
- The bridge is our own addon. It calls Hatchet's events and functions and nothing else.
- Hatchet is optional. At load, check each name below exists. If any is missing, the bridge switches off and logs which one.
- Facts here come from Hatchet's public GitHub main branch. Confirm every name against the installed Stable build before coding.

```mermaid
flowchart LR
  subgraph SUITE["Suite"]
    M[Messaging threads]
    T[Track table]
  end
  subgraph BRIDGE["Bridge"]
    J[JVMF converter]
    F[BFT feed]
  end
  subgraph HATCHET["Hatchet H-60"]
    V[JVMF page]
    C[Caution advisory]
    P[TAC map page]
    W[Flight computer]
  end
  M -->|air templates| J -->|message event| V
  V -->|reply event| J --> M
  V --> C
  V -->|waypoint key| W
  T -->|live tracks| F -->|sensor targets| P
```

## 2. How Hatchet's JVMF works

| Thing | What the source shows |
|---|---|
| Message | Seven parts: ID, sender, recipient, type, ten text lines, data, replies |
| Types that work | 0 free text. 2 position, carrying one map position |
| Type 1, 5-line CAS | Listed, but the sender rejects it |
| Limits | Free text needs all ten lines present, each under 50 characters |
| Send | Global CBA event `vtx_uh60_jvmf_messageSent`, carrying the message array |
| Validated send | `vtx_uh60_jvmf_fnc_attemptSendMessage` checks the message, stamps it and raises the event |
| Reply | Global CBA event `vtx_uh60_jvmf_replySent`: reply sender, message ID, reply text, time, sender object |
| Recipient field | Display only. Every client receives every message |
| On receipt | Raises a "NEW JVMF MSG" advisory in the cockpit |
| Position messages | Crew can push one to the flight computer as a waypoint. The map page shows bearing and distance |
| Listening | Handlers are added only when JVMF is enabled on the aircraft |
| Ground item | "JVMF Tablet" |
| cTab | Polls cTab markers every second and turns each into a position message |

## 3. JVMF bridge

| Direction | What happens |
|---|---|
| Suite to helo | Air templates are cut to their short form, fitted to ten lines under 50 characters, and sent through the validated send |
| Which templates | MOVE, LZ, wave off, RTB, MEDEVAC, CAS. Setting widens it to every message tagged for an air callsign |
| With a grid | Sent as a position message, so the pilot gets the waypoint key |
| Helo to suite | Pilot replies and new cockpit messages are posted into the matching suite thread as replies |
| Task state | Lives in the suite thread. The cockpit reply moves it |
| Loop guard | Bridge message IDs carry a fixed prefix. Messages with that prefix are ignored on the way back |
| Thread view | A `JVMF` mark on any message that went to a cockpit |

Limits that cannot be designed around:

- Every Hatchet crew sees every JVMF message.
- No threading in the cockpit.
- Long templates lose detail at ten short lines.

## 4. Aircraft in the address list

| Rule | Behaviour |
|---|---|
| Auto-add | Every friendly aircraft appears as it spawns and drops off when destroyed |
| Entry shows | Callsign, type, crew names |
| Hatchet aircraft | Tagged `JVMF`. Messages go through the bridge |
| Other aircraft | No tag. Messages go to the crew's own device |
| Who can be messaged | Only aircraft with a player in the pilot or copilot seat |
| AI-flown | Listed, greyed, marked `AI`, not selectable |
| Support assets | AI aircraft registered with the support engine stay messageable through it |
| Seat changes | The entry updates live |
| Passengers | Do not count as player control |
| Duplicates | Hatchet crew get the message in the cockpit only. Setting sends it to their device too |

## 5. BFT feed

| Finding | Detail |
|---|---|
| How Hatchet shows friendlies | It marks units as known sensor targets for the side. The map page draws those |
| Where it gets them | Only from cTab's unit lists |
| Without cTab | Its function exits at once. A comment says non-cTab support is "later" |
| Side | Its own code is hard-coded to BLUFOR |

| Direction | What happens |
|---|---|
| Suite to helo | The bridge reports our live tracks as sensor targets for the helo's own side, refreshed on a short timer |
| Helo to suite | Nothing new. The helo is a vehicle track and crew see it as their own |
| Hooking | Hatchet's map cursor already hooks sensor targets |
| Jammed | The bridge stops feeding. The cockpit picture empties after a couple of seconds |

Limits:

- Live tracks only. Stale, faded and last-known positions cannot show in the cockpit.
- Hatchet's symbols, not ours. No team colours, role letters or target-number labels.
- Reported enemy markers can cross as position messages. Off by default, or they bury the inbox.

## 6. Optional extras

Not approved. See README Q5.

| Extra | How | Catch |
|---|---|---|
| Cockpit advisories for FLASH and TIC | Hatchet's advisory function takes any text | None found |
| Pilot-transmitted waypoints become LZs | The flight computer's transmit action sends a position message. Catch it | None found |
| Laser spot on the suite map | The laser target is readable | Must not spam markers |
| Load a route into the flight computer | Its add-waypoint function is callable | It also writes to the ACE MicroDAGR, so needs ACE |
| Point the FLIR at a target number | The camera can be slewed by script | Must not take it from a pilot who is using it |

## 7. Settings

| Setting | Default | Scope |
|---|---|---|
| Hatchet bridge on | On | Server |
| Templates that cross | Transport and CAS only | Server |
| Reported enemies to the cockpit inbox | Off | Server |
| Also deliver to Hatchet crew's own device | Off | Client |
| BFT feed interval | 1 s | Server |

## 8. Checks

1. With Hatchet loaded, send a MOVE with a grid to a player-flown H-60. The cockpit shows "NEW JVMF MSG" and a position message. The waypoint key adds the point.
2. The pilot presses a reply. The suite thread shows it as a reply and the task state moves.
3. The bridge's own message does not come back into the suite as a new message.
4. Squad members appear on the Hatchet map page and can be hooked.
5. Jam the helo. Cockpit friendlies vanish within a few seconds and return when the jam ends.
6. Put AI in the pilot seat. The aircraft greys out in the address list.
7. Start without Hatchet. No errors. No JVMF tags anywhere.
8. Rename one Hatchet function in a test copy. The bridge switches off and logs the name.

## 9. Not known

- Whether the installed Stable build matches main.
- How Hatchet's radios interact with TFAR net chips. It ships an ACRE addon. Nothing for TFAR was seen.
- What its hoist and stretcher systems expose.
