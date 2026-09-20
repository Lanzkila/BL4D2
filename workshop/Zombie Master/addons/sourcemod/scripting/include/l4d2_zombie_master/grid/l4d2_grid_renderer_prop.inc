/**
 * Grid Renderer Backend: prop_dynamic + Custom Model
 * Spawns colored quad models at cell positions
 */

#if defined _l4d2_grid_renderer_prop_included
 #endinput
#endif
#define _l4d2_grid_renderer_prop_included

// SDKHooks for transmit filtering
#include <sdkhooks>

// ============================================================================
// Constants
// ============================================================================

#define GRIDRENDERERPROP_MODEL_BASE "models/grid/grid_cell7"
#define GRIDRENDERERPROP_MODEL      GRIDRENDERERPROP_MODEL_BASE ... ".mdl"
#define GRIDRENDERERPROP_MODEL_VVD  GRIDRENDERERPROP_MODEL_BASE ... ".vvd"
#define GRIDRENDERERPROP_MODEL_VTX  GRIDRENDERERPROP_MODEL_BASE ... ".dx90.vtx"

// Render modes
#define RENDER_NORMAL     0
#define RENDER_TRANSCOLOR 1
#define RENDER_TRANSTEXTURE 2
#define RENDER_TRANSALPHA 4
#define RENDER_TRANSADD   5

#define GRID_RENDERMODE RENDER_TRANSCOLOR
#define GRID_RENDERFX RENDERFX_MAX

// Entity effect flags
//#define EF_DIMLIGHT  4   // Dim, dynamic light at entity origin
#define EF_NOINTERP  8   // Don't interpolate position (snap instantly)
#define EF_NOSHADOW  16  // Don't cast shadows
#define EF_NODRAW    32  // Don't render

// The GRIDSKIN_* indices and the per-class tint/skin tables live in grid_draw_plan.inc,
// alongside the code that picks between them.

// One material per skin index, precached below. Order must match the GRIDSKIN_* indices
// and the $texturegroup skin family list in tools/models/grid/grid_cell7.qc.
static const char GRIDSKIN_NAMES[][24] = {
	"valid", "blocked2", "conditional", "target", "ring",
	"valid_xray", "blocked2_xray", "conditional_xray",
	"seen", "near", "seen_xray", "near_xray"
};

#if GRIDRENDERER_MAX_CELLS > PVSFORCE_MAX_ORIGINS
 #error PVSFORCE_MAX_ORIGINS must be at least GRIDRENDERER_MAX_CELLS
#endif

// ============================================================================
// Data Structures
// ============================================================================

enum struct PropPool
{
	int entities[GRIDRENDERER_MAX_CELLS];      // Entity refs
	int assignedCell[GRIDRENDERER_MAX_CELLS];  // Cell index assigned to each entity (-1 = free)
	int lastColor[GRIDRENDERER_MAX_CELLS];     // Last packed RGBA written
	int lastSkin[GRIDRENDERER_MAX_CELLS];      // Last m_nSkin written
	int lastBody[GRIDRENDERER_MAX_CELLS];      // Last m_nBody written
	// Enum struct fields cannot be two-dimensional, so these hold 3 floats per slot,
	// starting at idx*3. Only ResetSlot and TransformChanged touch them.
	float lastPos[GRIDRENDERER_MAX_CELLS * 3];  // Last origin written
	float lastAng[GRIDRENDERER_MAX_CELLS * 3];  // Last angles written
	bool glowOn[GRIDRENDERER_MAX_CELLS];       // Last glow state written
	int glowRgb[GRIDRENDERER_MAX_CELLS];       // Last glow colour written
	bool hidden[GRIDRENDERER_MAX_CELLS];       // Currently EF_NODRAW'd by us
	int activeCount;                                  // Currently visible entities
	int totalAllocated;                               // Total allocated in pool
	bool initialized;                                 // Pool is ready

	int focusEntity;         // Entity ref, or INVALID_ENT_REFERENCE
	int focusLastColor;      // Last packed RGBA written
	int focusLastSkin;       // Last m_nSkin written
	bool focusHidden;
	bool focusCreateFailed;
}

// ============================================================================
// Private State
// ============================================================================

static PropPool g_PropPool[MAXPLAYERS+1];
static int g_Prop_OwnerClient[2049];   // Entity index -> owner client
static bool g_PropModelPrecached = false;
static bool g_PropClusterOverflowWarned = false;

// ============================================================================
// Backend Interface
// ============================================================================

stock void GridRendererProp_Init()
{
	for (int i = 0; i <= MaxClients; i++) // 0 is the zm_debug_grid pool
		GridRendererProp_DestroyPool(i);

	for (int i = 0; i <= MaxClients; i++)
	{
		g_PropPool[i].initialized = false;
		g_PropPool[i].totalAllocated = 0;
		g_PropPool[i].activeCount = 0;
		for (int j = 0; j < GRIDRENDERER_MAX_CELLS; j++)
			GridRendererProp_ResetSlot(i, j);
		GridRendererProp_ResetFocus(i);
	}

	for (int i = 0; i < sizeof(g_Prop_OwnerClient); i++)
		g_Prop_OwnerClient[i] = 0;

	g_PropClusterOverflowWarned = false;

	// Precache model and add to downloads table
	if (GridRendererProp_PrecacheAssets())
	{
		g_PropModelPrecached = true;
		if (DEBUG) LogMessage("[GridRenderer Prop] Model precached: %s", GRIDRENDERERPROP_MODEL);
	}
	else
	{
		g_PropModelPrecached = false;
		if (DEBUG) LogError("[GridRenderer Prop] Failed to precache model! Backend will be unavailable.");
	}
}

stock void GridRendererProp_Cleanup()
{
	for (int i = 0; i <= MaxClients; i++)
	{
		GridRendererProp_DestroyPool(i);
	}
}

stock void GridRendererProp_OnClientEnabled(int client)
{
	if (!g_PropModelPrecached)
		return;

	GridRendererProp_CreatePool(client);
}

stock void GridRendererProp_OnClientDisabled(int client)
{
	GridRendererProp_DestroyPool(client);
}

/**
 * Draw cells using prop_dynamic entities with stable reconciliation.
 *
 * What to draw is decided by GridPlan_Build, which is pure. This function only feeds it
 * the pool's current assignments and hands the resulting plan to ApplyPlan, which owns
 * every entity write.
 *
 * assignedCell[] stores the GridLib cell index (can be any positive int),
 * NOT the 0-24 slot in the cells array.
 */
stock int GridRendererProp_DrawCells(int client,
                                     GridCellState[] cells,
                                     int count,
                                     int closestValidIdx)
{
	if (!g_PropPool[client].initialized || !g_PropModelPrecached)
		return 0;

	int totalEnts = g_PropPool[client].totalAllocated;
	if (totalEnts <= 0)
		return 0;

	// Clamp count to pool size
	if (count > totalEnts)
		count = totalEnts;

	GridDrawOp ops[GRIDRENDERER_MAX_CELLS];
	int clusterOrder[GRIDRENDERER_MAX_CELLS];
	int clusterCount, focusSlot;

	int drawn = GridPlan_Build(cells, count, closestValidIdx, totalEnts,
		g_PropPool[client].assignedCell, ops, clusterOrder, clusterCount, focusSlot);

	GridRendererProp_ApplyPlan(client, cells, totalEnts, ops, clusterOrder, clusterCount, focusSlot);

	g_PropPool[client].activeCount = drawn;
	return drawn;
}

/**
 * Write a draw plan to the world: entity assignments, transforms, colours, the focus
 * marker and the PVS origin set. The only place in this module that touches entities
 * during a frame.
 */
static void GridRendererProp_ApplyPlan(int client, GridCellState[] cells, int totalEnts,
                                       GridDrawOp[] ops,
                                       int clusterOrder[GRIDRENDERER_MAX_CELLS], int clusterCount,
                                       int focusSlot)
{
	// --- Record the new assignments, then draw or hide each slot ---
	for (int e = 0; e < totalEnts; e++)
	{
		g_PropPool[client].assignedCell[e] = ops[e].cellIdx;

		if (ops[e].slot < 0)
		{
			GridRendererProp_HideEntity(client, e);
			continue;
		}

		// UpdateEntity gates its own teleport on TransformChanged, so it is safe to call
		// unconditionally
		GridRendererProp_UpdateEntity(client, e, ops[e].position, ops[e].angles,
			ops[e].color, ops[e].skin, ops[e].body, ops[e].isTarget, ops[e].occluded);
	}

	// --- Claim one PVS origin per cluster, in the priority order the planner chose ---
	int clusterKeys[PVSFORCE_MAX_ORIGINS];
	int clusterEnts[PVSFORCE_MAX_ORIGINS];
	int clusterSetCount = 0;

	for (int k = 0; k < clusterCount; k++)
	{
		int e = clusterOrder[k];
		GridRendererProp_CollectClusterOrigin(cells[ops[e].slot], ops[e].color[3],
			EntRefToEntIndex(g_PropPool[client].entities[e]),
			clusterKeys, clusterEnts, clusterSetCount);
	}

	// --- Position the focus marker on the target cell ---
	if (!g_GridRenderPolicy.showFocusRing)
	{
		GridRendererProp_HideFocusMarker(client);
	}
	else
	{
		int focusTargetEnt = INVALID_ENT_REFERENCE;
		if (focusSlot >= 0)
			focusTargetEnt = EntRefToEntIndex(g_PropPool[client].entities[focusSlot]);

		if (focusTargetEnt == INVALID_ENT_REFERENCE || !IsValidEntity(focusTargetEnt))
		{
			GridRendererProp_HideFocusMarker(client);
		}
		else if (!GridRendererProp_EnsureFocusMarker(client))
		{
			GridRendererProp_HideFocusMarker(client);
		}
		else
		{
			// Read the transform back off the prop instead of using the plan: an entity
			// whose cell just lost its override is not teleported, so the prop is still
			// at the old spot and the ring has to follow it there.
			float focusPos[3], focusAng[3];
			GetEntPropVector(focusTargetEnt, Prop_Send, "m_vecOrigin", focusPos);
			GetEntPropVector(focusTargetEnt, Prop_Send, "m_angRotation", focusAng);
			GridRendererProp_UpdateFocusMarker(client, focusPos, focusAng);
		}
	}

	if (client>0) PvsForce_SetOrigins(client, clusterEnts, clusterSetCount);
}

static void GridRendererProp_CollectClusterOrigin(GridCellState cell, int alpha, int entity,
                                                    int clusterKeys[PVSFORCE_MAX_ORIGINS],
                                                    int clusterEnts[PVSFORCE_MAX_ORIGINS],
                                                    int &setCount)
{
	if (alpha == 0 || entity <= 0 || !IsValidEntity(entity))
		return;

	// A rescued cell sits away from its baked cluster, so it cannot share a representative.
	if (cell.hasOverride)
	{
		if (setCount >= PVSFORCE_MAX_ORIGINS)
		{
			if (!g_PropClusterOverflowWarned)
			{
				LogError("[GridRenderer Prop] PVS cluster set hit its bound (%d); some drawn cells might not transmit through walls this frame.", PVSFORCE_MAX_ORIGINS);
				g_PropClusterOverflowWarned = true;
			}
			return;
		}
		clusterKeys[setCount] = -2 - setCount;
		clusterEnts[setCount] = entity;
		setCount++;
		return;
	}

	int cluster = cell.cluster;

	if (cluster == -1)
		return;

	for (int j = 0; j < setCount; j++)
	{
		if (clusterKeys[j] == cluster)
			return; // Cluster already has a representative origin
	}

	if (setCount >= PVSFORCE_MAX_ORIGINS)
	{
		if (!g_PropClusterOverflowWarned)
		{
			LogError("[GridRenderer Prop] PVS cluster set hit its bound (%d); some drawn cells will not transmit through walls this frame.", PVSFORCE_MAX_ORIGINS);
			g_PropClusterOverflowWarned = true;
		}
		return;
	}

	clusterKeys[setCount] = cluster;
	clusterEnts[setCount] = entity;
	setCount++;
}

// ============================================================================
// Asset Management
// ============================================================================

/**
 * Precache model and add files to download table
 */
stock bool GridRendererProp_PrecacheAssets()
{
	// Check if model file exists before trying to precache
	if (!FileExists(GRIDRENDERERPROP_MODEL, true))
	{
		LogError("[GridRenderer Prop] Model file not found: %s", GRIDRENDERERPROP_MODEL);
		LogError("[GridRenderer Prop] To use this backend, create the model files.");
		LogError("[GridRenderer Prop] See RENDERER_BACKENDS.md for details.");
		return false;
	}

	PrecacheModel(GRIDRENDERERPROP_MODEL, true);

	// Add model files, and every skin family's material, to the downloads table
	if (FindConVar("sv_allowdownload").BoolValue)
	{
		AddFileToDownloadsTable(GRIDRENDERERPROP_MODEL);
		AddFileToDownloadsTable(GRIDRENDERERPROP_MODEL_VVD);
		AddFileToDownloadsTable(GRIDRENDERERPROP_MODEL_VTX);

		char path[PLATFORM_MAX_PATH];
		for (int i = 0; i < sizeof(GRIDSKIN_NAMES); i++)
		{
			FormatEx(path, sizeof(path), "materials/models/grid/grid_cell_%s.vmt", GRIDSKIN_NAMES[i]);
			AddFileToDownloadsTable(path);

			FormatEx(path, sizeof(path), "materials/models/grid/grid_cell_%s.vtf", GRIDSKIN_NAMES[i]);
			AddFileToDownloadsTable(path);
		}
	}

	return true;
}

// ============================================================================
// Pool Management
// ============================================================================

static void GridRendererProp_ResetSlot(int client, int idx)
{
	g_PropPool[client].assignedCell[idx] = -1;
	g_PropPool[client].lastColor[idx] = 0;
	g_PropPool[client].lastSkin[idx] = -1;
	g_PropPool[client].lastBody[idx] = -1;
	g_PropPool[client].glowOn[idx] = false;
	g_PropPool[client].glowRgb[idx] = 0;
	g_PropPool[client].hidden[idx] = true;

	// Out of any map's bounds, so the first transform written always counts as a change.
	for (int k = idx * 3; k < idx * 3 + 3; k++)
	{
		g_PropPool[client].lastPos[k] = 1.0e20;
		g_PropPool[client].lastAng[k] = 1.0e20;
	}
}

static void GridRendererProp_ResetFocus(int client)
{
	g_PropPool[client].focusEntity = INVALID_ENT_REFERENCE;
	g_PropPool[client].focusLastColor = 0;
	g_PropPool[client].focusLastSkin = -1;
	g_PropPool[client].focusHidden = true;
	g_PropPool[client].focusCreateFailed = false;
}

/**
 * Draw one cell into the debug pool, which is owned by client 0 and so reaches nobody.
 *
 * @param idx      Pool slot, 0 to GRIDRENDERER_MAX_CELLS-1
 * @param skin     GRIDSKIN_* to show; use GRIDSKIN_COUNT-1 as the upper bound when picking
 * @return         false once idx runs past the pool
 */
stock bool GridRendererProp_DebugDrawCell(int idx, const float pos[3], const int color[4], int skin)
{
	if (idx < 0 || idx >= GRIDRENDERER_MAX_CELLS)
		return false;

	GridRendererProp_CreatePool(0);
	GridRendererProp_UpdateEntity(0, idx, pos, {0.0, 0.0, 0.0}, color, skin, 0, false, false);
	return true;
}

/**
 * Create the entity pool for a client
 */
static void GridRendererProp_CreatePool(int client)
{
	if (g_PropPool[client].initialized)
		return;

	int created = 0;

	for (int i = 0; i < GRIDRENDERER_MAX_CELLS; i++)
	{
		int ent = CreateEntityByName("prop_dynamic_override");
		if (!IsEntitySafe(ent))
		{
			LogError("[GridRenderer Prop] Edict limit reached at %d/%d entities", i, GRIDRENDERER_MAX_CELLS);
			break;
		}

		DispatchKeyValue(ent, "model", GRIDRENDERERPROP_MODEL);
		DispatchKeyValue(ent, "solid", "0");            // Not solid
		DispatchKeyValue(ent, "disableshadows", "1");    // No cast shadows
		DispatchKeyValue(ent, "disablereceiveshadows", "1"); // No receive shadows
		DispatchKeyValue(ent, "DisableBoneFollowers", "1"); // Save edicts

		DispatchSpawn(ent);

		// Set render mode for color/alpha support
		SetEntityRenderMode(ent, view_as<RenderMode>(GRID_RENDERMODE));
		SetEntityRenderFx(ent,view_as<RenderFx>(GRID_RENDERFX));
		SetEntityRenderColor(ent, 0, 0, 0, 0);

		// Start hidden, no shadows, no interpolation
		int effects = GetEntProp(ent, Prop_Send, "m_fEffects");
		SetEntProp(ent, Prop_Send, "m_fEffects", effects | EF_NODRAW | EF_NOSHADOW | EF_NOINTERP);

		GridRendererProp_ResetSlot(client, i);

		// Set up transmit hook for per-client visibility
		g_Prop_OwnerClient[ent] = client;
		SDKHook(ent, SDKHook_SetTransmit, GridRendererProp_OnSetTransmit);

		g_PropPool[client].entities[i] = EntIndexToEntRef(ent);
		created++;

		// Force-visible to the owner through walls and across the whole map, while
		// the SDKHook_SetTransmit gate above keeps it invisible to other clients.
		if (client>0) PvsForce_Register(ent, client);

	}

	for (int i = created; i < GRIDRENDERER_MAX_CELLS; i++)
		GridRendererProp_ResetSlot(client, i);

	g_PropPool[client].totalAllocated = created;
	g_PropPool[client].activeCount = 0;
	g_PropPool[client].initialized = true;

	GridRendererProp_ResetFocus(client);

	if (DEBUG) LogMessage("[GridRenderer Prop] Created pool for client %d: %d entities", client, created);
}

/**
 * Destroy the entity pool for a client
 */
static void GridRendererProp_DestroyPool(int client)
{
	if (!g_PropPool[client].initialized)
		return;

	if (DEBUG) LogMessage("[zm] GridRendererProp_DestroyPool: client=%d, entities=%d",
		                  client, g_PropPool[client].totalAllocated);

	for (int i = 0; i < g_PropPool[client].totalAllocated; i++)
	{
		// Unregister by the stored ref unconditionally, so the PVS-force count is
		// released even if the prop was already invalidated before teardown.
		PvsForce_UnregisterRef(g_PropPool[client].entities[i]);

		int ent = EntRefToEntIndex(g_PropPool[client].entities[i]);
		if (ent != INVALID_ENT_REFERENCE && IsValidEntity(ent))
		{
			g_Prop_OwnerClient[ent] = 0;
			RemoveEntity(ent);
		}

		GridRendererProp_ResetSlot(client, i);
	}

	PvsForce_UnregisterRef(g_PropPool[client].focusEntity);
	int focus = EntRefToEntIndex(g_PropPool[client].focusEntity);
	if (focus != INVALID_ENT_REFERENCE && IsValidEntity(focus))
	{
		g_Prop_OwnerClient[focus] = 0;
		RemoveEntity(focus);
	}
	GridRendererProp_ResetFocus(client);

	g_PropPool[client].totalAllocated = 0;
	g_PropPool[client].activeCount = 0;
	g_PropPool[client].initialized = false;
}

// ============================================================================
// Entity Updates
// ============================================================================

static bool GridRendererProp_ColorChanged(int client, int idx, const int color[4])
{
	int packed = (color[0] << 24) | (color[1] << 16) | (color[2] << 8) | color[3];
	if (g_PropPool[client].lastColor[idx] == packed)
		return false;

	g_PropPool[client].lastColor[idx] = packed;
	return true;
}

/**
 * Bring a hidden pool entity back on screen.
 */
static void GridRendererProp_Reveal(int client, int idx, int ent)
{
	if (!g_PropPool[client].hidden[idx])
		return;

	DISABLE_TRANSMIT_ALWAYS(ent);

	int effects = GetEntProp(ent, Prop_Send, "m_fEffects") & ~EF_NODRAW | EF_NOSHADOW;
	if (g_GridRenderPolicy.noInterp) effects |= EF_NOINTERP;
	SetEntProp(ent, Prop_Send, "m_fEffects", effects);

	g_PropPool[client].hidden[idx] = false;
}

static bool GridRendererProp_SkinChanged(int client, int idx, int skin)
{
	if (g_PropPool[client].lastSkin[idx] == skin)
		return false;

	g_PropPool[client].lastSkin[idx] = skin;
	return true;
}

/**
 * The body only changes when the ZM's view crosses a quadrant boundary, and then every
 * visible cell changes at once. Without the guard each cell would re-assert an unchanged
 * body every tick.
 */
static bool GridRendererProp_BodyChanged(int client, int idx, int body)
{
	if (g_PropPool[client].lastBody[idx] == body)
		return false;

	g_PropPool[client].lastBody[idx] = body;
	return true;
}

/**
 * A cell that keeps its slot keeps its transform: the glyph's spin lives in the bodygroup,
 * so the ZM turning moves nothing, and an override cell re-resolves to the same spot every
 * tick. Teleport is the one write here with no cheap early-out of its own, so compare
 * before spending it.
 */
static bool GridRendererProp_TransformChanged(int client, int idx, const float position[3], const float angles[3])
{
	int base = idx * 3;

	if (g_PropPool[client].lastPos[base]     == position[0]
	 && g_PropPool[client].lastPos[base + 1] == position[1]
	 && g_PropPool[client].lastPos[base + 2] == position[2]
	 && g_PropPool[client].lastAng[base]     == angles[0]
	 && g_PropPool[client].lastAng[base + 1] == angles[1]
	 && g_PropPool[client].lastAng[base + 2] == angles[2])
		return false;

	for (int k = 0; k < 3; k++)
	{
		g_PropPool[client].lastPos[base + k] = position[k];
		g_PropPool[client].lastAng[base + k] = angles[k];
	}
	return true;
}

/**
 * Update a prop entity's position, angle, color, skin, and glow state
 */
static void GridRendererProp_UpdateEntity(int client, int idx,
                                           const float position[3],
                                           const float angles[3],
                                           const int color[4],
                                           int skin,
                                           int body,
                                           bool isTarget,
                                           bool occluded)
{
	int ent = EntRefToEntIndex(g_PropPool[client].entities[idx]);
	if (ent == INVALID_ENT_REFERENCE || !IsValidEntity(ent))
		return;

	GridRendererProp_Reveal(client, idx, ent);
	if (GridRendererProp_TransformChanged(client, idx, position, angles))
		TeleportEntity(ent, position, angles, {0.0,0.0,0.0});
	if (GridRendererProp_ColorChanged(client, idx, color))
		SetEntityRenderColor(ent, color[0], color[1], color[2], color[3]);

	bool glow = color[3] != 0 && (isTarget || occluded);
	if (GridRendererProp_SkinChanged(client, idx, skin))
		SetEntProp(ent, Prop_Send, "m_nSkin", skin);
	if (GridRendererProp_BodyChanged(client, idx, body))
		SetEntProp(ent, Prop_Send, "m_nBody", body);

	GridRendererProp_SetGlow(client, idx, glow, color);
}

static void GridRendererProp_SetGlow(int client, int idx, bool glow, const int color[4])
{
	int rgb = color[0] | (color[1] << 8) | (color[2] << 16);

	if (g_PropPool[client].glowOn[idx] == glow && (!glow || g_PropPool[client].glowRgb[idx] == rgb))
		return;

	int ent = EntRefToEntIndex(g_PropPool[client].entities[idx]);
	if (ent == INVALID_ENT_REFERENCE || !IsValidEntity(ent))
		return;

	g_PropPool[client].glowOn[idx] = glow;

	if (glow)
	{
		g_PropPool[client].glowRgb[idx] = rgb;
		SetEntProp(ent, Prop_Send, "m_iGlowType", 3);
		SetEntProp(ent, Prop_Send, "m_glowColorOverride", rgb);
		SetEntProp(ent, Prop_Send, "m_nGlowRangeMin", 0);
		SetEntProp(ent, Prop_Send, "m_nGlowRange", 999999);
		AcceptEntityInput(ent, "StartGlowing");
	}
	else
	{
		AcceptEntityInput(ent, "StopGlowing");
		SetEntProp(ent, Prop_Send, "m_glowColorOverride", 0);
	}
}

static void GridRendererProp_HideEntity(int client, int idx)
{
	if (g_PropPool[client].hidden[idx] && !g_PropPool[client].glowOn[idx])
		return;
	if (g_PropPool[client].entities[idx]==INVALID_ENT_REFERENCE) return;
	int ent = EntRefToEntIndex(g_PropPool[client].entities[idx]);
	if (!IsValidEntity(ent)) return;
	SET_TRANSMIT_ALWAYS(ent);
	AcceptEntityInput(ent, "StopGlowing");
	SetEntProp(ent, Prop_Send, "m_glowColorOverride", 0);
	// Set EF_NODRAW, keep EF_NOSHADOW + EF_NOINTERP
	int effects = GetEntProp(ent, Prop_Send, "m_fEffects");
	SetEntProp(ent, Prop_Send, "m_fEffects", effects | EF_NODRAW | EF_NOSHADOW | EF_NOINTERP);
	g_PropPool[client].hidden[idx] = true;
	g_PropPool[client].glowOn[idx] = false;
	g_PropPool[client].glowRgb[idx] = 0;
}

void GridRendererProp_HideAll(int client)
{
	if (!g_PropPool[client].initialized) return;
	int totalEnts = g_PropPool[client].totalAllocated;
	for (int e = 0; e < totalEnts; e++)
	{
		g_PropPool[client].assignedCell[e] = -1;
		GridRendererProp_HideEntity(client, e);
	}
	g_PropPool[client].activeCount = 0;
	GridRendererProp_HideFocusMarker(client);
}

// ============================================================================
// Focus Marker
// ============================================================================

/**
 * Focus marker analog of GridRendererProp_ColorChanged.
 */
static bool GridRendererProp_FocusColorChanged(int client, const int color[4])
{
	int packed = (color[0] << 24) | (color[1] << 16) | (color[2] << 8) | color[3];
	if (g_PropPool[client].focusLastColor == packed)
		return false;

	g_PropPool[client].focusLastColor = packed;
	return true;
}

static bool GridRendererProp_FocusSkinChanged(int client, int skin)
{
	if (g_PropPool[client].focusLastSkin == skin)
		return false;

	g_PropPool[client].focusLastSkin = skin;
	return true;
}

static bool GridRendererProp_EnsureFocusMarker(int client)
{
	int existing = EntRefToEntIndex(g_PropPool[client].focusEntity);
	if (existing != INVALID_ENT_REFERENCE && IsValidEntity(existing))
		return true;

	PvsForce_UnregisterRef(g_PropPool[client].focusEntity);

	int focus = CreateEntityByName("prop_dynamic_override");
	if (!IsEntitySafe(focus))
	{
		if (!g_PropPool[client].focusCreateFailed)
		{
			LogError("[GridRenderer Prop] Edict limit reached creating focus marker for client %d", client);
			g_PropPool[client].focusCreateFailed = true;
		}
		return false;
	}

	DispatchKeyValue(focus, "model", GRIDRENDERERPROP_MODEL);
	DispatchKeyValue(focus, "solid", "0");
	DispatchKeyValue(focus, "disableshadows", "1");
	DispatchKeyValue(focus, "disablereceiveshadows", "1");
	DispatchKeyValue(focus, "DisableBoneFollowers", "1");

	DispatchSpawn(focus);

	SetEntityRenderMode(focus, view_as<RenderMode>(GRID_RENDERMODE));
	SetEntityRenderFx(focus,view_as<RenderFx>(GRID_RENDERFX));
	SetEntityRenderColor(focus, 0, 0, 0, 0);

	int focusEffects = GetEntProp(focus, Prop_Send, "m_fEffects");
	SetEntProp(focus, Prop_Send, "m_fEffects", focusEffects | EF_NODRAW | EF_NOSHADOW | EF_NOINTERP);

	g_Prop_OwnerClient[focus] = client;
	SDKHook(focus, SDKHook_SetTransmit, GridRendererProp_OnSetTransmit);

	g_PropPool[client].focusEntity = EntIndexToEntRef(focus);

	if (client > 0) PvsForce_Register(focus, client);

	g_PropPool[client].focusLastColor = 0;
	g_PropPool[client].focusLastSkin = -1;
	g_PropPool[client].focusHidden = true;
	g_PropPool[client].focusCreateFailed = false;

	if (DEBUG) LogMessage("[GridRenderer Prop] Lazily created focus marker for client %d", client);

	//SET_TRANSMIT_ALWAYS(focus); // always render (no PVS culling) -> all clients can see
	//SET_TRANSMIT_FULLCHECK(focus); // always runs SetTransmit
	DISABLE_TRANSMIT_ALWAYS(focus);

	return true;
}

static void GridRendererProp_HideFocusMarker(int client)
{
	if (g_PropPool[client].focusHidden)
		return;

	int ent = EntRefToEntIndex(g_PropPool[client].focusEntity);
	if (ent != INVALID_ENT_REFERENCE && IsValidEntity(ent))
	{
		int effects = GetEntProp(ent, Prop_Send, "m_fEffects");
		SetEntProp(ent, Prop_Send, "m_fEffects", effects | EF_NODRAW | EF_NOSHADOW | EF_NOINTERP);
		g_PropPool[client].focusHidden = true;
		SET_TRANSMIT_ALWAYS(ent);
	}
}

static void GridRendererProp_UpdateFocusMarker(int client, const float position[3], const float angles[3])
{
	int ent = EntRefToEntIndex(g_PropPool[client].focusEntity);
	if (ent == INVALID_ENT_REFERENCE || !IsValidEntity(ent)) return;
	DISABLE_TRANSMIT_ALWAYS(ent);

	TeleportEntity(ent, position, angles, {0.0,0.0,0.0});

	int color[4] = GRIDRENDERER_COLOR_HIGHLIGHT;
	if (GridRendererProp_FocusColorChanged(client, color))
		SetEntityRenderColor(ent, color[0], color[1], color[2], color[3]);

	if (GridRendererProp_FocusSkinChanged(client, GRIDSKIN_RING))
		SetEntProp(ent, Prop_Send, "m_nSkin", GRIDSKIN_RING);

	if (g_PropPool[client].focusHidden)
	{
		int effects = GetEntProp(ent, Prop_Send, "m_fEffects") & ~EF_NODRAW;
		SetEntProp(ent, Prop_Send, "m_fEffects", effects);
		g_PropPool[client].focusHidden = false;
	}
}

// ============================================================================
// Helpers
// ============================================================================

// ============================================================================
// Transmit Hook
// ============================================================================

/**
 * SetTransmit hook - only show entities to their owner client
 */
public Action GridRendererProp_OnSetTransmit(int entity, int client)
{
	if (g_Prop_OwnerClient[entity] != client)
		return Plugin_Handled;
	return Plugin_Continue;
}
