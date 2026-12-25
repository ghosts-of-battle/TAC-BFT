#define COMPONENT maptools
#define COMPONENT_BEAUTIFIED Map Tools
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_MAPTOOLS
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_MAPTOOLS
    #define DEBUG_SETTINGS DEBUG_SETTINGS_MAPTOOLS
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

// The host geometry and idcs - IDD_MAP and IDC_HOST_MAP. Geometry only: the
// shell's own script_component.hpp would redefine COMPONENT.
#include "\z\tacbft\addons\tacpad\shared.inc.hpp"

// ------------------------------------------------------------- the tools ---
// The ids EFUNC(maptools,start) takes. Public: the MAP TOOLS pane names them.
#define TOOL_RULER "ruler"
#define TOOL_PROTRACTOR "protractor"
#define TOOL_GRID "grid"
#define TOOL_VIEWSHED "viewshed"
#define TOOL_ROUTE "route"
#define TOOL_RINGS "rings"
#define TOOL_LOS "los"
#define TOOL_ROAD "road"
#define TOOLS_ALL [TOOL_RULER, TOOL_PROTRACTOR, TOOL_GRID, TOOL_VIEWSHED, TOOL_ROUTE, TOOL_RINGS, TOOL_LOS, TOOL_ROAD]

// ROAD ROUTE (FUNC(roadAdd)): what the path finder is asked to drive, and a
// leg's states.
#define ROAD_VEHICLE "car"
#define ROAD_BEHAVIOUR "safe"
#define ROAD_WAIT "wait"
#define ROAD_DONE "done"
#define ROAD_NONE "none"
#define ROAD_NONE_TEXT "  NO ROAD"

// RANGE RINGS: the settings' ranges - metres between rings, and how many.
// Each ring's reading sits at its north.
#define RING_STEP_MIN 25
#define RING_STEP_MAX 2000
#define RING_STEP_DEFAULT 100
#define RING_COUNT_MIN 1
#define RING_COUNT_MAX 10
#define RING_COUNT_DEFAULT 5
// LOS: how far apart the line is sampled, m, for where the ground blocks it
// (FUNC(losCheck)), and the readings.
#define LOS_STEP 25
#define LOS_CLEAR "  LOS CLEAR"
#define LOS_BLOCKED "  LOS BLOCKED AT %1"
// LOS's height profile (FUNC(profile), FUNC(drawProfile)): samples along the
// line, the strip's width and height in screen units at a full-width map, its
// gap under the line in label heights, the least height span it shows (so a
// flat line is not stretched into hills), and its back's alpha.
#define PROFILE_SAMPLES 48
#define PROFILE_W 0.3
#define PROFILE_H 0.09
#define PROFILE_GAP_K 1.5
#define PROFILE_SPAN_MIN 10
#define PROFILE_BACK_ALPHA 0.8
#define PROFILE_TEXT "  GROUND %1-%2 M"

// --------------------------------------------------------------- numbers ---
#define DEG_PER_TURN 360
#define MILS_PER_TURN 6400
#define M_PER_KM 1000
#define BEARING_DIGITS_DEG 3
#define BEARING_DIGITS_MIL 4
#define KM_DECIMALS 2

// THE 10-DIGIT GRID: five digits an axis, metres inside a 100 km square. The
// map's own coarse square comes from mapGridPosition (whatever digit count the
// terrain's config gives it) and the metres inside it from where the square's
// lines were found to fall - see FUNC(gridCalibrate).
#define GRID_DIGITS 5
#define GRID_SPAN 100000
#define GRID_BISECT 12

// READ GRID's second readout (FUNC(geoText); setting gridSecond): the
// choices; metres per degree of latitude; UTM's southern false northing; the
// latitude bands (8 degrees from 80 S, X is 12); the 100 km square letters -
// the column sets by zone, the rows, the rows' shift on even zones; the
// square, and its digits an axis.
#define GEO_NONE "none"
#define GEO_LATLONG "latlong"
#define GEO_MGRS "mgrs"
#define GEO_M_PER_DEG 111320
#define GEO_LON_SHIFT 180
#define GEO_ZONE_DEG 6
#define GEO_DEG_DECIMALS 5
#define GEO_FALSE_NORTHING 10000000
#define GEO_BANDS "CDEFGHJKLMNPQRSTUVWX"
#define GEO_BAND_DEG 8
#define GEO_BAND_SHIFT 10
#define GEO_COL_SETS ["ABCDEFGH", "JKLMNPQR", "STUVWXYZ"]
#define GEO_ROWS "ABCDEFGHJKLMNPQRSTUV"
#define GEO_ROW_EVEN_SHIFT 5
#define GEO_SQUARE 100000
#define GEO_DIGITS 5

// --------------------------------------------------------------- the draw ---
// Map labels, in drawIcon text units at a full-width map. A smaller host (the
// tablet's screen) shrinks them by its width against the safe zone, never
// below TEXT_MIN_K.
#define LABEL_SIZE 0.045
#define LABEL_FONT "RobotoCondensedBold"
#define LABEL_SHADOW 2
#define TEXT_MIN_K 0.5
#define ICON_NONE "#(argb,8,8,3)color(0,0,0,0)"
#define ICON_SIZE_LABEL 1
#define ICON_SIZE_DOT 12
#define DOT_MARKER "mil_dot"
#define FILL_SOLID "#(rgb,8,8,3)color(1,1,1,1)"
// GRID's second line, your own grid, this many label heights under the first.
#define OWN_PREFIX "  YOU "
#define OWN_LINE_K 1.2
// READ GRID's two lines against the other labels.
#define GRID_LABEL_K 1.5

// A release this far (screen units) from where its press anchored the ruler
// is a drag; nearer than this it was a click and the ruler waits for a second.
#define DRAG_MIN 0.01

// The protractor: radius in screen units at a full-width map, its tick steps
// in degrees, and tick lengths as fractions of the radius.
#define PROT_RADIUS 0.09
#define PROT_TICK_MINOR 10
#define PROT_TICK_MAJOR 30
#define PROT_TICK_MINOR_K 0.08
#define PROT_TICK_MAJOR_K 0.18
#define PROT_CARDINALS [["N", 0], ["E", 90], ["S", 180], ["W", 270]]
#define PROT_LABEL_K 1.15

// CENTRE's pan, seconds.
#define CENTRE_ANIM 0.2

// ------------------------------------------------------------- viewshed ---
// Eye and target heights over the ground, metres: a man standing looking for
// a man standing.
#define VS_EYE 1.7
#define VS_TARGET 1.5
// Rays a frame. The whole of the cost is here: a frame never traces more.
#define VS_RAYS_PER_FRAME 60
// Sectors: enough that the outer ring's cells are about the cell size wide,
// held between these so a small radius is not a pie and a large one does not
// trace thousands of slivers.
#define VS_SECTORS_MIN 24
#define VS_SECTORS_MAX 180
// The settings' ranges, metres.
#define VS_RADIUS_MIN 200
#define VS_RADIUS_MAX 3000
#define VS_RADIUS_DEFAULT 1000
#define VS_CELL_MIN 20
#define VS_CELL_MAX 200
#define VS_CELL_DEFAULT 50
// The most cells one viewshed draws (two triangles each, every frame the map is
// open); a finer setting at a wide radius gets a coarser cell instead.
#define VS_CELLS_MAX 4000
// Fill alphas: what the point sees, and what it does not.
#define VS_ALPHA_SEEN 0.35
#define VS_ALPHA_HIDDEN 0.3
#define PERCENT 100
