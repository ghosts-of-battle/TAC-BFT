# Artillery Tables

`tacbft_app_artytables`

ARTILLERY TABLES (DESIGN_OS.md 7.0, O35-O37). Only there when ACE's artillery tables are loaded.

- The range table of the gun ARTY uses: the one you are in, or else the nearest one in range.
- The charges along the top; pick one to see its table.
- One row every 250 m: range, low-angle elevation (mils) and time of flight, high-angle elevation and time of flight. Level ground, standard air.
- Worked out with ARTY's solver, which is ACE's `ace_artillerytables_fnc_calculateSolution`. Kept per gun type and magazines.
- ARTY is one press away (O36: two apps, linked).
- Needs `tacbft_app_arty` (ARTY): its gun (`tacbft_app_arty_fnc_gun`) and solver (`tacbft_app_arty_fnc_solve`).

Not checked in game: how long the first open of a long-range gun takes.
