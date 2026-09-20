/**
 * Grid Draw Plan
 *
 * Turns a set of resolved grid cells into a plan: one row per pool entity saying
 * where it goes, how it is tinted and skinned, and whether it has to move.
 */

#if defined _zm_grid_draw_plan_included
 #endinput
#endif
#define _zm_grid_draw_plan_included

// ============================================================================
// Skin info
// ============================================================================

// order must match the $texturegroup skin family list in tools/models/grid/grid_cell7.qc
#define GRIDSKIN_VALID        0
#define GRIDSKIN_BLOCKED      1
#define GRIDSKIN_CONDITIONAL  2
#define GRIDSKIN_TARGET       3
#define GRIDSKIN_RING         4

// X-ray twins. Selected when a cell is underwater or out of the ZM's direct sight, so it
// draws through geometry
#define GRIDSKIN_VALID_XRAY       5
#define GRIDSKIN_BLOCKED_XRAY     6
#define GRIDSKIN_CONDITIONAL_XRAY 7
#define GRIDSKIN_SEEN             8
#define GRIDSKIN_NEAR             9
#define GRIDSKIN_SEEN_XRAY        10
#define GRIDSKIN_NEAR_XRAY        11
#define GRIDSKIN_COUNT            12

// The matching material-name list, GRIDSKIN_NAMES, sits with the precache code in
// l4d2_grid_renderer_prop.inc and must stay in this index order.

// How each cell class looks, indexed by GRIDCELL_CLASS_*. A new class is one row per table.
static const int GRIDCELL_SKIN[] = {
	GRIDSKIN_VALID, GRIDSKIN_SEEN, GRIDSKIN_NEAR, GRIDSKIN_BLOCKED, GRIDSKIN_CONDITIONAL
};
static const int GRIDCELL_SKIN_XRAY[] = {
	GRIDSKIN_VALID_XRAY, GRIDSKIN_SEEN_XRAY, GRIDSKIN_NEAR_XRAY, GRIDSKIN_BLOCKED_XRAY, GRIDSKIN_CONDITIONAL_XRAY
};
static const int GRIDCELL_TINT[][4] = {
	GRIDRENDERER_COLOR_VALID, GRIDRENDERER_COLOR_PENDING, GRIDRENDERER_COLOR_PENDING,
	GRIDRENDERER_COLOR_BLOCKED, GRIDRENDERER_COLOR_CONDITIONAL
};
static const int GRIDCELL_TINT_HIGHLIGHT[][4] = {
	GRIDRENDERER_COLOR_HIGHLIGHT, GRIDRENDERER_COLOR_HIGHLIGHT_PENDING, GRIDRENDERER_COLOR_HIGHLIGHT_PENDING,
	GRIDRENDERER_COLOR_HIGHLIGHT_BLOCKED, GRIDRENDERER_COLOR_HIGHLIGHT_CONDITIONAL
};

// ============================================================================
// Data Structures
// ============================================================================

/**
 * What one pool entity should look like this frame, indexed by pool entity slot.
 *
 * slot is the index into the caller's cells[]; -1 means the entity has no cell and
 * should be hidden. cellIdx is the GridLib cell id to record as the entity's new
 * assignment, which is a different number space from slot.
 */
enum struct GridDrawOp
{
	int   slot;         // index into the caller's cells[], -1 to hide this entity
	int   cellIdx;      // GridLib cell id to record as the new assignment, -1 when free
	float position[3];  // where the prop goes, rescue override included
	float angles[3];    // prop orientation, derived from the cell's surface normal
	int   color[4];     // RGBA tint; alpha 0 marks a budget-skipped cell, drawn invisible
	int   skin;         // GRIDSKIN_* row in the model's skin family
	int   body;         // bodygroup holding the glyph's spin, 0-3, one per quarter turn
	bool  isTarget;     // needs focus marker/highlight
	bool  occluded;     // must be drawn through walls/water
}

// ============================================================================
// Cell Visuals
// ============================================================================

/**
 * Compute alpha for a cell based on its distance rank from center.
 * Cells are sorted closest-first, so dataIdx 0 = center, count-1 = edge.
 *
 * @param dataIdx       Index in the sorted cellIndices array (0 = closest)
 * @param count         Total cells being rendered
 * @param isClosest     Whether this is the highlighted (closest valid) cell
 * @return              Alpha value (0-255)
 */
static int GridPlan_ComputeAlpha(int dataIdx, int count, bool isClosest, int state = SPAWNER_OK)
{
    // Spawner took too long to calculate, cell will be hidden
	if (state==SPAWNER_BUDGET) return 0;

	static const int ALPHA_CENTER = 230;
	static const int ALPHA_EDGE = 66;

	int alpha;
	if (isClosest && g_GridRenderPolicy.highlightTarget)
		alpha = 255;
	else if (!g_GridRenderPolicy.alphaFade)
		alpha = 95;
	else if (count <= 1)
		alpha = ALPHA_CENTER;
	else
	{
		// Linear interpolation: t goes from 0.0 (center) to 1.0 (edge)
		float t = float(dataIdx) / float(count - 1);
		alpha = RoundToNearest(float(ALPHA_CENTER) + t * float(ALPHA_EDGE - ALPHA_CENTER));
	}

	return alpha;
}

/**
 * Lay the cell quad flat on a surface, in the model's rest orientation. The glyph's spin
 * is the bodygroup's job, so these angles depend on the surface alone.
 *
 * @param normal      Surface normal (unit length)
 * @param angles      Output: pitch, yaw, roll in degrees
 */
static void GridPlan_OrientCell(const float normal[3], float angles[3])
{
	float texUp[3];
	texUp[0] = 0.0;
	texUp[1] = 1.0;
	texUp[2] = 0.0;

	float along = GetVectorDotProduct(texUp, normal);
	for (int k = 0; k < 3; k++)
		texUp[k] -= normal[k] * along;

	if (NormalizeVector(texUp, texUp) < 0.001)
	{
		texUp = view_as<float>({ 0.0, 0.0, 1.0 });
		along = GetVectorDotProduct(texUp, normal);
		for (int k = 0; k < 3; k++)
			texUp[k] -= normal[k] * along;
		NormalizeVector(texUp, texUp);
	}

	float fwd[3];
	GetVectorCrossProduct(texUp, normal, fwd);

	float xyDist = SquareRoot(fwd[0] * fwd[0] + fwd[1] * fwd[1]);

	angles[0] = RadToDeg(ArcTangent2(-fwd[2], xyDist));
	if (xyDist > 0.001)
	{
		angles[1] = RadToDeg(ArcTangent2(fwd[1], fwd[0]));
		angles[2] = RadToDeg(ArcTangent2(texUp[2], normal[2]));
	}
	else
	{
		angles[1] = RadToDeg(ArcTangent2(-texUp[0], texUp[1]));
		angles[2] = 0.0;
	}
}

/**
 * Resolve everything the pool needs to draw one cell: where it goes, how it is tinted,
 * and which skin family it uses.
 *
 * The ZM's active pick gets the target skin, which already carries $ignorez and so needs
 * no x-ray twin. Every other class swaps to its twin once the cell is occluded.
 *
 * @param cells        Resolved cell slots
 * @param idx          Slot to resolve
 * @param count        Number of cells being drawn, for the distance fade
 * @param isClosest    Whether this slot is the closest valid cell
 */
static void GridPlan_ResolveCellVisual(GridCellState[] cells, int idx, int count, bool isClosest,
                                       float position[3], float angles[3],
                                       int color[4], int &skin, int &body, bool &isTarget)
{
	float normal[3];
	cells[idx].GetRenderTransform(position, normal);

	GridPlan_OrientCell(normal, angles);

	// Body 0 is the rest orientation, so the grid keeps its old look while the policy flag
	// is off.
	body = g_GridRenderPolicy.faceGlyphsToZM ? g_GridRenderPolicy.glyphBody : 0;

	int cellClass = GridRenderer_ClassifyCell(cells[idx].valid, cells[idx].context);
	isTarget = isClosest && cells[idx].valid && g_GridRenderPolicy.highlightTarget;

	if (isClosest && g_GridRenderPolicy.highlightTarget) color = GRIDCELL_TINT_HIGHLIGHT[cellClass];
	else color = GRIDCELL_TINT[cellClass];
	color[3] = GridPlan_ComputeAlpha(idx, count, isClosest, cells[idx].context);

	if (isTarget) skin = GRIDSKIN_TARGET;
	else if (cells[idx].occluded) skin = GRIDCELL_SKIN_XRAY[cellClass];
	else skin = GRIDCELL_SKIN[cellClass];
}

// ============================================================================
// Planner
// ============================================================================

/**
 * Bookkeeping shared between the planning phases. Not part of the plan the caller gets.
 */
enum struct GridPlanScratch
{
	bool cellHandled[GRIDRENDERER_MAX_CELLS];   // cell slots that already have an entity
	bool justAssigned[GRIDRENDERER_MAX_CELLS];  // entities that changed cell this frame
	int  fillOrder[GRIDRENDERER_MAX_CELLS];     // newly assigned entities, in visit order
	int  fillCount;                             // entries written to fillOrder
	bool targetKept;                            // target cell held its entity from last frame
}

/**
 * Keep an entity on its cell when that cell is still in the new set. This is what makes
 * reconciliation stable: only cells that appear or disappear move between entities, so the
 * grid does not visually scramble as it slides around.
 *
 * Entities whose cell is gone come back with slot -1, free for the fill pass to claim.
 */
static void GridPlan_Reconcile(GridCellState[] cells, int count, int closestValidIdx, int totalEnts,
                               const int assignedCell[GRIDRENDERER_MAX_CELLS],
                               GridDrawOp[] ops, GridPlanScratch scratch)
{
	for (int i = 0; i < GRIDRENDERER_MAX_CELLS; i++)
		scratch.cellHandled[i] = false;

	for (int e = 0; e < totalEnts; e++)
	{
		ops[e].slot = -1;
		ops[e].cellIdx = -1;
		scratch.justAssigned[e] = false;

		int ac = assignedCell[e];
		if (ac < 0)
			continue;

		for (int i = 0; i < count; i++)
		{
			if (!scratch.cellHandled[i] && cells[i].cellIdx == ac)
			{
				ops[e].slot = i;
				ops[e].cellIdx = ac;
				scratch.cellHandled[i] = true;
				break;
			}
		}
	}

	// The target usually keeps its entity across frames, which is what lets it claim the
	// first PVS origin slot later.
	scratch.targetKept = (closestValidIdx >= 0 && scratch.cellHandled[closestValidIdx]);
}

/**
 * Hand free entities to the cells no kept entity claimed, in fill order.
 *
 * Cells are visited closest-first, except that the target jumps the queue when it is not
 * already held, so it wins a PVS origin slot even if the cluster set fills up.
 */
static void GridPlan_FillFreeCells(GridCellState[] cells, int count, int closestValidIdx,
                                   int totalEnts, GridDrawOp[] ops, GridPlanScratch scratch)
{
	scratch.fillCount = 0;

	int freeIdx = 0;
	for (int n = 0; n < count; n++)
	{
		int i = n;
		if (closestValidIdx >= 0 && closestValidIdx < count && !scratch.targetKept)
		{
			if (n == 0) i = closestValidIdx;
			else if (n == closestValidIdx) i = 0;
		}

		if (scratch.cellHandled[i])
			continue;  // Already has a kept entity

		// Find next free entity
		while (freeIdx < totalEnts && ops[freeIdx].slot >= 0)
			freeIdx++;

		if (freeIdx >= totalEnts)
			break;  // No more free entities

		if (cells[i].cellIdx < 0)
			continue;  // Budget-skipped slot, nothing to draw, and no entity spent on it

		ops[freeIdx].slot = i;
		ops[freeIdx].cellIdx = cells[i].cellIdx;
		scratch.justAssigned[freeIdx] = true;
		scratch.fillOrder[scratch.fillCount] = freeIdx;
		scratch.fillCount++;
		freeIdx++;
	}
}

/**
 * Fill in how every assigned cell looks, and note which entity carries the target.
 *
 * @return  Number of entities that will draw a cell
 */
static int GridPlan_ResolveVisuals(GridCellState[] cells, int count, int closestValidIdx,
                                   int totalEnts, GridDrawOp[] ops, int &focusSlot)
{
	focusSlot = -1;
	int drawn = 0;

	for (int e = 0; e < totalEnts; e++)
	{
		int i = ops[e].slot;
		if (i < 0)
			continue;

		float position[3], angles[3];
		int color[4], skin, body;
		bool isTarget;
		GridPlan_ResolveCellVisual(cells, i, count, i == closestValidIdx,
			position, angles, color, skin, body, isTarget);

		ops[e].position = position;
		ops[e].angles = angles;
		ops[e].color = color;
		ops[e].skin = skin;
		ops[e].body = body;
		ops[e].isTarget = isTarget;
		ops[e].occluded = cells[i].occluded;

		if (i == closestValidIdx)
			focusSlot = e;

		drawn++;
	}

	return drawn;
}

/**
 * Rank entities for the PVS origin set.
 *
 * The set is capped at PVSFORCE_MAX_ORIGINS, so the order they are offered in decides who
 * still transmits through walls once it is full. The ZM's active pick goes first, then
 * cells that just appeared, then everything held over from last frame.
 */
static void GridPlan_OrderClusters(int closestValidIdx, int totalEnts,
                                   GridDrawOp[] ops, GridPlanScratch scratch,
                                   int clusterOrder[GRIDRENDERER_MAX_CELLS], int &clusterCount)
{
	clusterCount = 0;

	bool targetCollected = false;
	if (scratch.targetKept)
	{
		for (int e = 0; e < totalEnts; e++)
		{
			if (ops[e].slot != closestValidIdx)
				continue;

			clusterOrder[clusterCount++] = e;
			targetCollected = true;
			break;
		}
	}

	for (int k = 0; k < scratch.fillCount; k++)
		clusterOrder[clusterCount++] = scratch.fillOrder[k];

	for (int e = 0; e < totalEnts; e++)
	{
		if (ops[e].slot < 0 || scratch.justAssigned[e])
			continue;
		if (ops[e].slot == closestValidIdx && targetCollected)
			continue;

		clusterOrder[clusterCount++] = e;
	}
}

/**
 * Decide what every pool entity should draw this frame.
 *
 * Four passes: keep entities on cells they already hold, hand the free ones to whatever is
 * left, work out how each of them looks, then rank them for the PVS origin set.
 *
 * assignedCell[] holds GridLib cell indices, NOT the 0-24 slot in cells[].
 * The two are different number spaces and must not be mixed.
 *
 * @param cells           Resolved cell slots, sorted closest-first
 * @param count           Number of cells in play
 * @param closestValidIdx Slot of the ZM's active pick, or -1
 * @param totalEnts       Pool size to plan for
 * @param assignedCell    Each entity's current cell id, -1 when free
 * @param ops             Output: one row per entity slot
 * @param clusterOrder    Output: entity slots in PVS-origin priority order
 * @param clusterCount    Output: entries written to clusterOrder
 * @param focusSlot       Output: entity slot drawing the target cell, or -1
 * @return                Number of entities that will draw a cell
 */
stock int GridPlan_Build(GridCellState[] cells, int count, int closestValidIdx,
                         int totalEnts, const int assignedCell[GRIDRENDERER_MAX_CELLS],
                         GridDrawOp[] ops,
                         int clusterOrder[GRIDRENDERER_MAX_CELLS], int &clusterCount,
                         int &focusSlot)
{
	GridPlanScratch scratch;

	GridPlan_Reconcile(cells, count, closestValidIdx, totalEnts, assignedCell, ops, scratch);
	GridPlan_FillFreeCells(cells, count, closestValidIdx, totalEnts, ops, scratch);
	int drawn = GridPlan_ResolveVisuals(cells, count, closestValidIdx, totalEnts, ops, focusSlot);
	GridPlan_OrderClusters(closestValidIdx, totalEnts, ops, scratch, clusterOrder, clusterCount);

	return drawn;
}
