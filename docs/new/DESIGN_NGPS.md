# TAC//NGPS

Prefix `tacngps_`. Own repo. Optional add-on. Status: design. Written 2026-12-20.

```mermaid
graph BT
  NGBM[TAC//NGBM] --> NGPS[TAC//NGPS]
  NGFM[TAC//NGFM] --> NGPS
  NGFS[TAC//NGFS planned] -.-> NGPS
```

Arrow points to the mod that builds on it. Dashed = soft (used if loaded).

## What it is

A free unit manager, like the ones units pay for. NGPS is free, always; there will never be a charge for it. Every TAC mod runs without it. When loaded, its DB replaces the mission config files.

## Depends on

- Hard: TAC//NGBM, TAC//NGFM.
- Soft: TAC//NGFS.
- Not: TAC//ALIVE.
- Not: TAC//NGEW, TAC//NGTN.

## Parts

### DB
- MongoDB back end, or local.
- Game talks to it through an extension (DLL / .so) and an HTTP API. The web side is a sync endpoint only.
- Two data sets:
  1. Structure: rank table, quals and award catalogs, statuses, mission packages.
  2. Player data.

### Roster
- Every player, all Steam IDs, rank, role, quals, group, status.
- Status set by admins only.
- Admins are the existing mission / config admins.

### Awards
- Awards, campaign ribbons, coins.

### Attendance
- Start / stop button for an op.
- Op windows in config as backup (time on server inside the window).

### Admin
- Notes on a player. Kick, ban.

### Orders
- OPORD: written in config files without NGPS; NGPS keeps the history.
- OPORD layout: the DPSO warning order (Situation A-D, Mission, Admin/Logistics A-D, Command/Signal A-B, ROE). Marker names only, no in-game picker.
- METT-TC: sent by the squad or team leader. METT-TC-a table (Mission, Enemy, Terrain and weather with OAKOC, Troops and support, Time, Civil with ASCOPE, Arma considerations). Map marker select on fields. Pre-fills from the OPORD.

### Comm plans
- Work with TAC//NGTN, TFAR or ACRE.

### Web manager
- Web site (pac.jmsb.info): roster, players apply for roles.

### Backup
- Export and import of player data. Easy backups are a must.

## Servers

- Single server first.
- Multi-server later: a synced folder or a main-server API.
- Main-server auth: one server-side file, not in the mission.
- Other servers sync only the structure sections they do not have themselves.

## Rules

- Keep it simple and supportable (KISSS).
- CBA settings are always used.

## Later

- Delta tool: dump a config and compare it with another mission's (outside the game, web site).
- Discord bot.

## Older doc

`DESIGN_TAC_PAC.md` (Sep 2026, phase 1 single server, phase 2 performance, phase 3 multi server) predates this. Where they differ, this doc wins. Its location is not known here.
