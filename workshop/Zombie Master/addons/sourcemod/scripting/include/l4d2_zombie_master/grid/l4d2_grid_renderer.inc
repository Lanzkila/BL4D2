/**
 * L4D2 Grid Renderer
 * Prop-based rendering for grid cell visualization
 *
 * Version: 2.1.0
 * Author: zyiks
 * Dependencies: l4d2_grid_lib, sdktools
 *
 * Renders grid cells as prop_dynamic_override entities using a custom flat
 * quad model. Each cell is a filled colored rectangle with per-client
 * visibility via SDKHook_SetTransmit.
 *
 */

#if defined _l4d2_grid_renderer_included
 #endinput
#endif
#define _l4d2_grid_renderer_included

// Require dependencies
#if !defined _l4d2_grid_lib_included
    #include <l4d2_grid_lib>
#endif

#if !defined _sdktools_included
    #include <sdktools>
#endif

// ============================================================================
// Constants
// ============================================================================

#define GRIDRENDERER_VERSION "2.1.0"

#if !defined GRID_MAX_CELLS
 #define GRID_MAX_CELLS 25
#endif
#define GRIDRENDERER_MAX_CELLS GRID_MAX_CELLS   // one pool entity per cell

// Cell colors (RGBA)
#define GRIDRENDERER_COLOR_VALID             {0, 100, 0, 255}      // Dark green
#define GRIDRENDERER_COLOR_HIGHLIGHT         {0, 255, 0, 255}      // Green

#define GRIDRENDERER_COLOR_BLOCKED           {100, 0,   0, 255}      // Dark red
#define GRIDRENDERER_COLOR_HIGHLIGHT_BLOCKED {255, 128, 0, 255}    // Orange

#define GRIDRENDERER_COLOR_CONDITIONAL           {0, 0,   100, 255}      // Dark blue
#define GRIDRENDERER_COLOR_HIGHLIGHT_CONDITIONAL {0, 128, 255, 255}    // ???

#define GRIDRENDERER_COLOR_PENDING           {40, 90, 200, 255}
#define GRIDRENDERER_COLOR_HIGHLIGHT_PENDING {90, 170, 255, 255}

#define GRIDCELL_CLASS_VALID   0
#define GRIDCELL_CLASS_SEEN    1
#define GRIDCELL_CLASS_NEAR    2
#define GRIDCELL_CLASS_DEAD    3
#define GRIDCELL_CLASS_UNKNOWN 4

// ============================================================================
// Render Policy
// ============================================================================

/**
 * How the caller wants the grid drawn.
 */
enum struct GridRenderPolicy
{
    bool  highlightTarget;  // tint and skin the closest valid cell as the ZM's active pick
    bool  showFocusRing;    // draw the ring marker on that cell
    bool  alphaFade;        // fade cells with distance from the centre
    bool  noInterp;         // snap cells to new positions instead of interpolating
    bool  faceGlyphsToZM;   // spin cells so their glyphs read upright from the ZM's view
    int   glyphBody;        // quarter turns of glyph spin, 0-3, as a model bodygroup
}

GridRenderPolicy g_GridRenderPolicy;

stock void GridRenderer_SetPolicy(const GridRenderPolicy policy)
{
	g_GridRenderPolicy = policy;
}

// ============================================================================
// Include Draw Planner and Prop Backend
// ============================================================================

// The planner declares GridDrawOp and the skin vocabulary the backend consumes, so it
// has to come first. Both need the policy and colour defines above.
#include <l4d2_zombie_master/grid/grid_draw_plan>
#include <l4d2_zombie_master/grid/l4d2_grid_renderer_prop>

// ============================================================================
// Public API - Lifecycle
// ============================================================================

/**
 * Initialize the renderer system
 * Call in OnMapStart() after precaching sprites/models
 */
stock void GridRenderer_Init()
{
	GridRendererProp_Init();
	if (DEBUG) LogMessage("[GridRenderer] Initialized (prop_dynamic)");
}

/**
 * Cleanup the renderer system
 * Call in OnMapEnd() and OnPluginEnd()
 */
stock void GridRenderer_Cleanup()
{
	GridRendererProp_Cleanup();
}

/**
 * Called when a client enables their grid
 *
 * @param client    Client index
 */
stock void GridRenderer_OnClientEnabled(int client)
{
	GridRendererProp_OnClientEnabled(client);
}

/**
 * Called when a client disables their grid
 *
 * @param client    Client index
 */
stock void GridRenderer_OnClientDisabled(int client)
{
	GridRendererProp_OnClientDisabled(client);
}

// ============================================================================
// Public API - Rendering
// ============================================================================

/**
 * Draw cells for a client using prop_dynamic entities
 *
 * @param client             Client to draw for
 * @param cells              Resolved cell slots, closest first
 * @param count              Number of cells (max GRIDRENDERER_MAX_CELLS)
 * @param closestValidIdx    Index into cells of the closest valid cell, or -1
 * @return                   Number of cells drawn
 */
stock int GridRenderer_DrawCells(int client,
                                 GridCellState[] cells,
                                 int count,
                                 int closestValidIdx)
{
	if (count <= 0)
		return 0;

	if (count > GRIDRENDERER_MAX_CELLS)
		count = GRIDRENDERER_MAX_CELLS;

	return GridRendererProp_DrawCells(client, cells, count, closestValidIdx);
}

/**
 * Hide all grid cells for a client
 */
stock void GridRenderer_HideAll(int client)
{
	GridRendererProp_HideAll(client);
}

/**
 * Draw one cell into the debug pool. See GridRendererProp_DebugDrawCell.
 */
stock bool GridRenderer_DebugDrawCell(int idx, const float pos[3], const int color[4], int skin)
{
	return GridRendererProp_DebugDrawCell(idx, pos, color, skin);
}

// ============================================================================
// Helpers
// ============================================================================

/**
 * Reduce a cell's validation result to the class that drives both its colour and
 * its skin.
 *
 * @param isValid     Cell passed every validation check
 * @param context     Cell's rejection reason (a SPAWNER_* constant)
 * @return            One of the GRIDCELL_CLASS_* constants
 */
stock int GridRenderer_ClassifyCell(bool isValid, int context)
{
	if (isValid) return GRIDCELL_CLASS_VALID;

	switch (context)
	{
		case SPAWNER_SIGHT:    return GRIDCELL_CLASS_SEEN;
		case SPAWNER_DISTANCE: return GRIDCELL_CLASS_NEAR;
		case SPAWNER_NAV, SPAWNER_INVALID, SPAWNER_OTHER: return GRIDCELL_CLASS_DEAD;
	}

	return GRIDCELL_CLASS_UNKNOWN;
}

