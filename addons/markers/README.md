# Markers

`tacbft_markers`

Our own map markers, the same set the host mods carry in their `map` addon: CAS action, battle, control, orbit, initiation, communications and egress points; the shaped symbols for action, battle, control, egress and initiation points; CAS pull-up point; drop zone; insertion, extraction and false landing zones; assault; support; X; dive reference, special reference, navigation, dive, surface and amphibious landing points; downed aircrew. Plus the Pink marker colour.

Point marks, a pin with the control's short word in it (2026-12-13, `tools/gen_point_marks.py`, art in `art/markers`): LZ, PZ, waypoint, pop-up, coordinating, rally, checkpoint, TRP, AXP, contact, decision, linkup, passage, departure, release, start, FARP. `tacbft_bft`'s point controls draw with them.

They show in the game's marker list (class Tactical Markers) and in the BFT bar's OURS tab (`tacbft_draw`), which finds them by this addon.

TAC-BFT only: the host mods already have the first set in `map`, so the sync does not add this addon there. The point marks they do not have: `map` needs them at the next sync.
