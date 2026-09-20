///////////////////////////////////////
#if defined _zm_spawner_grid_included
 #endinput
#endif
#define _zm_spawner_grid_included
///////////////////////////////////////

/**
 * Grid spawner provider (mode 1).
 * Uses GridRenderer for colored-cell visuals and GridLib for cell discovery.
 * Validates cells using the ZM's shared validation functions (spawner_validate.inc).
 * Flow spawns delegate to the analog provider.
 */

// ==========================================================================
// Lifecycle
// ==========================================================================

// Cache latest cell positions.
int nearbyCells_cache[GRID_MAX_CELLS];
float aimPos_cache[3];
int cellCount_cache;
#define AIMPOS_CACHE_TOL_SQ 100.0

// Where the ZM was last looking, published by Grid_ResolveAimPos so the render policy can
// spin the cell glyphs without asking the engine a second time.
float g_GridZMYaw;

// Cell glyphs snap to one of four compass directions. The ZM has to overshoot the halfway
// point between two of them by this much before the grid re-snaps, so small aim
// adjustments near a boundary do not make the whole grid flick back and forth.
#define GRID_GLYPH_DEADZONE 25.0

int g_GridGlyphQuadrant[MAXPLAYERS+1];

void Grid_Init()
{
    GridRenderer_Init();
    g_bGridReady = true;
    cellCount_cache = 0;
}

void Grid_Cleanup()
{
    if (g_hGridTimer != null)
    {
        KillTimer(g_hGridTimer);
        g_hGridTimer = null;
    }
    g_GridCellCount = 0;
    g_GridHasValidCell = false;
    g_GridValidCellCount = 0;
    if (g_bGridReady)
    {
        GridRenderer_Cleanup();
        g_bGridReady = false;
    }
    cellCount_cache = 0;
}

void Grid_OnEnabled(int client)
{
    if (!g_bGridReady)
        Grid_Init();
    GridRenderer_OnClientEnabled(client);
    g_GridGlyphQuadrant[client] = 0;  // do not inherit the last ZM's glyph orientation
    if (g_hGridTimer != null)
    {
        KillTimer(g_hGridTimer);
        g_hGridTimer = null;
    }
    if (g_iSpawnerMode==2) g_hGridTimer = CreateTimer(GRID_UPDATE_RATE, Grid_TimerUpdate, GetClientUserId(client), TIMER_REPEAT|TIMER_FLAG_NO_MAPCHANGE);
    g_GridCellCount = 0;
    g_GridHasValidCell = false;
    g_GridValidCellCount = 0;
    cellCount_cache = 0;
}

void Grid_OnDisabled(int client)
{
    if (g_hGridTimer != null)
    {
        KillTimer(g_hGridTimer);
        g_hGridTimer = null;
    }
    g_GridCellCount = 0;
    g_GridHasValidCell = false;
    g_GridValidCellCount = 0;
    if (client > 0 && client <= MaxClients)
        GridRenderer_OnClientDisabled(client);
    cellCount_cache = 0;
}

Action zm_debug_grid(int client, int args)
{
    if (args>0)
    {
        GridRenderer_HideAll(0);
        LogMessage("zm_debug_grid hidden");
        return Plugin_Continue;
    }

    static float pos[3];
    int idx = 0;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsValidClient(i) || i==zm_client) continue;
        GetClientAbsOrigin(i,pos);
        if (!GridRenderer_DebugDrawCell(idx, pos, color_allowed, GetRandomInt(0,GRIDSKIN_COUNT-1))) break;
        idx += 1;
    }
    LogMessage("zm_debug_grid drew %d cells", idx);
    return Plugin_Continue;
}

// Wrap an angle into [-180, 180].
static float Grid_NormalizeAngle(float angle)
{
    angle = angle % 360.0;
    if (angle > 180.0) angle -= 360.0;
    else if (angle < -180.0) angle += 360.0;
    return angle;
}

// Which quarter turn the cell glyphs take, held steady until the ZM's view leaves the
// deadzone
static int Grid_ResolveGlyphBody(int client)
{
    float offset = Grid_NormalizeAngle(g_GridZMYaw - g_GridGlyphQuadrant[client] * 90.0);

    if (FloatAbs(offset) > 45.0 + GRID_GLYPH_DEADZONE)
    {
        int quadrant = RoundToNearest(g_GridZMYaw / 90.0) % 4;
        if (quadrant < 0) quadrant += 4;
        g_GridGlyphQuadrant[client] = quadrant;
    }

    return g_GridGlyphQuadrant[client];
}

// Grid-only mode is the one that treats the grid as the spawner UI, so it is the only mode
// that highlights a pick, rings it, fades with distance and snaps cells into place.
static void Grid_PushRenderPolicy(int client)
{
    GridRenderPolicy policy;
    policy.highlightTarget = g_iSpawnerMode==2;
    policy.showFocusRing = g_iSpawnerMode==2;
    policy.alphaFade = g_iSpawnerMode==2;
    policy.noInterp = g_iSpawnerMode==2;
    policy.faceGlyphsToZM = g_iSpawnerMode==2;
    policy.glyphBody = Grid_ResolveGlyphBody(client);
    GridRenderer_SetPolicy(policy);
}

static bool Grid_CheckObstruction(int idx, float pos[3], bool obstructed)
{
    float t = GetEngineTime();

    if (obstructed)
    {
        g_GridMs_obstruct += (GetEngineTime() - t) * 1000.0;
        g_GridN_obstructed++;
        return false;
    }

    if (IsObstructed(pos) && !Grid_TryRescueObstruction(idx, pos))
    {
        g_GridMs_obstruct += (GetEngineTime() - t) * 1000.0;
        g_GridN_obstructed++;
        return false;
    }

    g_GridMs_obstruct += (GetEngineTime() - t) * 1000.0;
    return true;
}

//static bool Grid_CheckDistance(float pos[3], Address navArea)
//{
//    float t = GetEngineTime();
//    
//    g_GridEffectiveMinDist = g_fSpawnMinDistance;
//    if (zm_stage < ZM_STARTED) g_GridEffectiveMinDist *= 2.0;
//    
//    if (g_GridEffectiveMinDist <= 0.0 || g_iBatchSurvivorCount == 0)
//    {
//        g_GridMs_dist += (GetEngineTime() - t) * 1000.0;
//        return true;
//    }
//
//    float cellFlow = L4D_GetFlowFromPoint(pos);
//    bool tooClose = false;
//    int closestSurvByVec = -1;
//    float closestVecDist = 999999.0;
//
//    for (int s = 0; s < g_iBatchSurvivorCount; s++)
//    {
//        // Tier 1: flow distance
//        float flowDiff = FloatAbs(cellFlow - g_CachedSurvFlow[s]);
//        if (cellFlow > 0.0 && g_CachedSurvFlow[s] > 0.0
//            && flowDiff >= g_GridEffectiveMinDist)
//            continue;
//
//        // Tier 2: vector distance
//        float vecDist = GetVectorDistance(pos, g_fBatchSurvivorPos[s]);
//        if (vecDist >= g_GridEffectiveMinDist)
//            continue;
//
//        // Both too close - track closest survivor for potential NavMesh rescue
//        tooClose = true;
//        if (vecDist < closestVecDist)
//        {
//            closestVecDist = vecDist;
//            closestSurvByVec = s;
//        }
//    }
//
//    // Tier 3: bounded NavMesh path check for closest survivor only
//    if (tooClose && closestSurvByVec >= 0)
//    {
//        Address survNav = GetCachedSurvivorNavArea(closestSurvByVec);
//        if (survNav != Address_Null && navArea != Address_Null
//            && !L4D2_NavAreaBuildPath(navArea, survNav, g_GridEffectiveMinDist, TEAM_INFECTED, false))
//            tooClose = false;
//    }
//
//    // Last saferoom distance check
//    if (!tooClose)
//    {
//        float distLast = distance_last_saferoom(pos);
//        if (distLast > 0.0 && distLast <= DISTANCE_LAST_SAFEROOM)
//            tooClose = true;
//    }
//
//    if (tooClose)
//    {
//        g_GridMs_dist += (GetEngineTime() - t) * 1000.0;
//        g_GridN_dist++;
//        return false;
//    }
//
//    g_GridMs_dist += (GetEngineTime() - t) * 1000.0;
//    return true;
//}

// Run min_distance_to_survivors with store_client set to True until a valid survivor is hit with the grid cells. Then call the rest with
// This will allow flow spawns to function as intended.
int g_iGridValidateContext; // spawner context state
bool Grid_ValidateCell(int idx, float pos[3], Address navArea, bool obstructed, int zClass = ZOMBIECLASS_BOOMER)
{

    // Nav area attributes
    int navSpawnAttrs = -1; // skip LOS checks for obscured navmeshes
    float t = GetEngineTime();
    if (!nav_can_spawn_zombies(zClass,navArea,_,navSpawnAttrs))
    {
        g_GridMs_nav += (GetEngineTime() - t) * 1000.0;
        g_GridN_nav++;
        g_iGridValidateContext = SPAWNER_NAV;
        return false;
    }
    g_GridMs_nav += (GetEngineTime() - t) * 1000.0;
    
    // Distance to survivors + last saferoom
    t = GetEngineTime();
    //if (!Grid_CheckDistance(pos, navArea))
    //    return false;
    
    float distLast = distance_last_saferoom(pos);
    if (distLast > 0.0 && distLast < DISTANCE_LAST_SAFEROOM)
    {
        g_GridMs_dist += (GetEngineTime() - t) * 1000.0;
        g_iGridValidateContext = SPAWNER_INVALID;
        return false;
    }

    // Obstruction (includes z rescue)
    if (!Grid_CheckObstruction(idx, pos, obstructed))
    {
        g_iGridValidateContext = SPAWNER_OTHER;
        return false;
    }
    
    if (!Valid_Ground(pos))
    {
        g_iGridValidateContext = SPAWNER_INVALID;
        return false;
    }

    //LogMessage("Grid_ValidateCell g_DataHurt Length %d", g_DataHurt.Length);
    if (IsPointInHurt(pos))
    {
        //LogMessage("Grid_ValidateCell IsPointInHurt true");
        g_iGridValidateContext = SPAWNER_INVALID;
        return false;
    }
    
    // Check survivor distance: only care about too close if not in grid spawner mode. Otherwise always check because we need to see if flow should trigger.
    if (g_fSpawnMinDistance>0.0 || g_iSpawnerMode==2)
    {
        float min_distance = -1.0;
        if (g_iSpawnerMode==2) min_distance = min_distance_to_survivors(pos,true,_,navArea); // determine down to flow trigger distance
        else
        {
            g_GridEffectiveMinDist = g_fSpawnMinDistance;
            if (zm_stage < ZM_STARTED) g_GridEffectiveMinDist /= 2.0;
            min_distance = min_distance_to_survivors(pos,false,g_GridEffectiveMinDist,navArea); // only care about too close
        }
        if (min_distance>=0.0 && g_iSpawnerMode==2) latest_distance = min_distance; // latest_distance is used to trigger flow
        if (distance_too_close(min_distance))
        {
            g_GridMs_dist += (GetEngineTime() - t) * 1000.0;
            g_iGridValidateContext = SPAWNER_DISTANCE;
            return false;
        }
    }
    g_GridMs_dist += (GetEngineTime() - t) * 1000.0;

    // Survivor line of sight
    t = GetEngineTime();
    
    bool obscured = navSpawnAttrs>0 && ( (navSpawnAttrs & NAV_SPAWN_OBSCURED) || (navSpawnAttrs & NAV_SPAWN_IGNORE_VISIBILITY) );
    if (!obscured)
    {
        int cellCluster = g_GridCellStates[idx].cluster;
        if (can_any_alive_survivor_see_cheap(pos,cellCluster,navArea,g_GridCellStates[idx].cellIdx))
        {
            g_GridMs_los += (GetEngineTime() - t) * 1000.0;
            g_GridN_los++;
            g_iGridValidateContext = SPAWNER_SIGHT;
            return false;
        }
    }
    g_GridMs_los += (GetEngineTime() - t) * 1000.0;

    g_GridN_valid++;
    g_iGridValidateContext = SPAWNER_OK;
    return true;
}

// ==========================================================================
// Visual update (own timer)
// ==========================================================================

Action Grid_TimerUpdate(Handle timer, int userid)
{
    int client = GetClientOfUserId(userid);
    if (!IsValidClientZM() || client != zm_client || !g_bGridReady)
    {
        g_hGridTimer = null;
        return Plugin_Stop;
    }

    Grid_Rebuild(client);
    return Plugin_Continue;
}

static bool g_bGridRebuilding;

void Grid_Rebuild(int client)
{
    if (g_bGridRebuilding || !GridLib_IsReady()) return;

    g_bGridRebuilding = true;
    Grid_RebuildCells(client);
    g_bGridRebuilding = false;
}

// Forget the current cell set and stop drawing it.
static void Grid_ClearCells(int client)
{
    if (g_GridCellCount > 0) GridRenderer_HideAll(client);
    g_GridCellCount = 0;
    g_GridHasValidCell = false;
    g_GridValidCellCount = 0;
}

// The grid is only worth drawing while a menu is open and the ZM is not already committed
// to a flow spawn.
static bool Grid_ShouldHide(int zClass)
{
    if (zm_menu_state == ZM_MENU_CLOSED) return true;
    if (g_iSpawnerMode==2) return Analog_CanSpawn(zClass,false,true)==SPAWNER_FLOW;
    return get_spawner_target_survivor(false,_)>0;
}

// Where the ZM is looking. False when the aim ray hits nothing at all.
static bool Grid_ResolveAimPos(int client, float aimPos[3])
{
    static float eyePos[3], eyeAngles[3];
    GetClientEyePosition(client, eyePos);
    GetClientEyeAngles(client, eyeAngles);
    g_GridZMYaw = eyeAngles[1];

    Handle trace = TR_TraceRayFilterEx(eyePos, eyeAngles, MASK_SOLID,
        RayType_Infinite, FilterSpawner, client);

    bool hit = TR_DidHit(trace);
    if (hit) TR_GetEndPosition(aimPos, trace);
    delete trace;
    return hit;
}

// Cell indices around the aimed position. The previous set is reused while the aim stays
// within AIMPOS_CACHE_TOL_SQ of where it was last searched, but only when that search
// filled the whole batch.
static int Grid_CollectCells(const float aimPos[3], int nearbyCells[GRID_MAX_CELLS], bool &useCache)
{
    useCache = cellCount_cache==GRID_MAX_CELLS && GetVectorDistance(aimPos,aimPos_cache,true)<AIMPOS_CACHE_TOL_SQ;
    if (useCache) return cellCount_cache;

    int cellCount = GridLib_FindCellsConnected(aimPos,GRID_MAX_CELLS,nearbyCells,GRID_MAX_CELLS,300.0,_,GRID_BUDGET_MS,false);
    aimPos_cache = aimPos;
    cellCount_cache = cellCount;
    return cellCount;
}

static void Grid_ResetProfilingCounters()
{
    g_GridMs_obstruct = 0.0;
    g_GridMs_nav = 0.0;
    g_GridMs_los = 0.0;
    g_GridMs_dist = 0.0;
    g_GridN_obstructed = 0;
    g_GridN_nav = 0;
    g_GridN_los = 0;
    g_GridN_dist = 0;
    g_GridN_valid = 0;
    g_LosN_fog = 0;
    g_LosN_nav_rej = 0;
    g_LosN_shortcut = 0;
    g_LosN_pvs_rej = 0;
    g_LosN_trace_hit = 0;
    g_LosN_safe_hit = 0;
    g_LosN_clear = 0;
    g_LosMs_surv = 0.0;
    g_LosMs_safe = 0.0;
    g_LosN_surv_trace = 0;
    g_LosN_safe_trace = 0;
    g_LosN_safe_enter = 0;
    g_LosN_cellcache_hit_vis = 0;
    g_LosN_cellcache_hit_blk = 0;
    g_LosN_cellcache_miss = 0;
    g_LosN_cellcache_evict = 0;
}

/**
 * Fill g_GridCellStates for this tick and pick out the nearest cell and the nearest valid
 * cell. Returns the number of populated slots, which is zero when a flow target took over.
 */
static int Grid_ValidateCells(int client, int cellCount, bool useCache, int nearbyCells[GRID_MAX_CELLS],
                              const float aimPos[3], int zClass, float t_start,
                              int &closestIdx, int &closestValidIdx, float closestPos[3], Address &closestNavArea)
{
    closestIdx = -1;
    closestValidIdx = -1;
    float closestDist = 999999.0;
    float closestValidDist = 999999.0;
    bool over_budget = false;

    for (int i = 0; i < GRID_MAX_CELLS; i++)
        g_GridCellStates[i].Reset();

    static float pos[3], normal[3];
    Address navArea;
    bool obstructed;
    int cell;

    for (int i = 0; i < cellCount; i++)
    {
        if (useCache) cell = nearbyCells_cache[i];
        else
        {
            cell = nearbyCells[i];
            nearbyCells_cache[i] = cell;
        }

        if (!over_budget && ((GetEngineTime()-t_start)*1000.0)>=GRID_BUDGET_MS)
        {
            if (DEBUG_SPAWNER) LogMessage("Grid_ValidateCells over %1.f ms budget at %d/%d cells", GRID_BUDGET_MS, i, cellCount);
            over_budget = true;
        }

        if (over_budget || !GridLib_GetCellData(cell, pos, normal, navArea, obstructed))
        {
            g_GridCellStates[i].context = SPAWNER_BUDGET;
            continue;
        }

        g_GridCellStates[i].cellIdx = cell;
        g_GridCellStates[i].pos = pos;
        g_GridCellStates[i].normal = normal;
        g_GridCellStates[i].cluster = GridLib_GetCellCluster(cell);

        g_GridCellStates[i].valid = Grid_ValidateCell(i, pos, navArea, obstructed, zClass);
        g_GridCellStates[i].context = g_iGridValidateContext;

        float dist = GetVectorDistance(aimPos, pos);
        if (dist<closestDist)
        {
            closestIdx = i;
            closestDist = dist;
            closestPos = pos;
        }

        if (g_GridCellStates[i].valid)
        {
            if (dist < closestValidDist)
            {
                closestValidIdx = i;
                closestValidDist = dist;
                closestNavArea = navArea;
            }
            continue;
        }

        // Nothing here is spawnable, so in grid-only mode fall back to glowing a survivor
        // for a flow spawn
        if (g_iSpawnerMode==2 && Grid_TryFlowTarget())
        {
            closestValidIdx = -1;
            Grid_ClearCells(client);
            return 0;
        }
    }

    // If at least one cell is valid, ZM should not see survivor marked for flow spawns.
    if (g_iSpawnerMode==2 && closestValidIdx>=0) HideBlueSurvivorGlow();

    Grid_ResolveOcclusion(cellCount);
    return cellCount;
}

/**
 * Flag the cells the ZM cannot see, so the renderer can draw them through geometry. Runs
 * after validation because a rescued cell has moved onto a prop by then and the trace has to
 * reach where it is drawn, and outside GRID_BUDGET_MS so a trace never costs a cell its slot.
 */
static void Grid_ResolveOcclusion(int cellCount)
{
    static float renderPos[3];
    for (int i = 0; i < cellCount; i++)
    {
        if (g_GridCellStates[i].cellIdx < 0) continue;
        g_GridCellStates[i].GetSpawnPos(renderPos);
        g_GridCellStates[i].occluded = GridLib_IsCellUnderwater(g_GridCellStates[i].cellIdx)
                                       || !can_ZM_see(renderPos, 1.0);
    }
}

// Glow the survivor a flow spawn would chase. False when there is no such survivor.
static bool Grid_TryFlowTarget()
{
    int target = get_spawner_target_survivor(false,_);
    g_iGridTargetClient = target;
    UpdateBlueSurvivorGlow(target);
    if (target<=0) return false;
    return true;
}

// In grid-only mode the winning cell IS the spawner state, so publish it and move the
// preview zombie onto it.
static void Grid_PublishSpawnerState(int closestIdx, int closestValidIdx, const float closestPos[3],
                                     Address closestNavArea, const float aimPos[3])
{
    bool hasValidCell = closestValidIdx >= 0;
    float validPos[3]; // not static: draw_preview_zombie runs between the write and the read
    if (hasValidCell) g_GridCellStates[closestValidIdx].GetSpawnPos(validPos);

    if (g_iSpawnerMode==2)
    {
        if (hasValidCell)
        {
            zm_spawner_pos = validPos;
            zm_spawner_state = g_GridCellStates[closestValidIdx].context;
            zm_spawner_navArea = closestNavArea;
            draw_preview_zombie(zm_spawner_pos,zm_spawner_state);
        }
        else
        {
            zm_spawner_state = closestIdx>=0 ? g_GridCellStates[closestIdx].context : SPAWNER_INVALID;
            zm_spawner_pos = closestPos;
            hide_preview_zombie();
        }

        zm_target_pos = aimPos;
    }

    // Last, because draw_preview_zombie can reach update_spawner_zombieclass, which clears
    // these on a zombie-class group change and would otherwise leave them disagreeing with
    // the cells this tick is about to draw.
    g_GridHasValidCell = hasValidCell;
    if (hasValidCell)
    {
        g_GridClosestValidPos = validPos;
        g_GridValidCellIdx = closestValidIdx;
    }
}

static void Grid_LogPerf(int cellCount, float t_start, float ms_find, float ms_validate, float ms_render)
{
    float elapsed_ms = (GetEngineTime() - t_start) * 1000.0;
    if (!DEBUG_SPAWNER || elapsed_ms <= GRID_BUDGET_MS) return;

    LogMessage("[zm] WARNING: Grid_Rebuild took %.1f ms (%d cells: %d valid, %d obstructed, %d nav, %d LOS, %d dist) find=%.1f validate=%.1f [obstruct=%.1f nav=%.1f los=%.1f dist=%.1f] render=%.1f",
        elapsed_ms, cellCount, g_GridN_valid, g_GridN_obstructed,
        g_GridN_nav, g_GridN_los, g_GridN_dist,
        ms_find, ms_validate, g_GridMs_obstruct, g_GridMs_nav,
        g_GridMs_los, g_GridMs_dist, ms_render);
    LogMessage("[zm]   LOS breakdown: fog=%d nav_rej=%d shortcut=%d pvs_rej=%d trace_hit=%d safe_hit=%d clear=%d",
        g_LosN_fog, g_LosN_nav_rej, g_LosN_shortcut,
        g_LosN_pvs_rej, g_LosN_trace_hit, g_LosN_safe_hit, g_LosN_clear);
    LogMessage("[zm]   LOS cost split: surv=%.2fms (%d traces) safe=%.2fms (%d traces, %d enters)",
        g_LosMs_surv, g_LosN_surv_trace,
        g_LosMs_safe, g_LosN_safe_trace, g_LosN_safe_enter);
    LogMessage("[zm]   LOS cellcache: hit_vis=%d hit_blk=%d miss=%d evict=%d (enabled=%d ttl=%.2f)",
        g_LosN_cellcache_hit_vis, g_LosN_cellcache_hit_blk,
        g_LosN_cellcache_miss, g_LosN_cellcache_evict,
        g_bLosCellCache ? 1 : 0, g_fLosCellCacheTTL);
}

static void Grid_RebuildCells(int client)
{
    g_iGridTargetClient = -1;
    int zClass = get_spawner_zombieclass(); // last spawn attempt, or whichever menu the ZM opened
    g_iGridLastZombieClass = zClass;

    if (Grid_ShouldHide(zClass))
    {
        Grid_ClearCells(client);
        return;
    }

    float t_start = GetEngineTime();
    static float aimPos[3];
    if (!Grid_ResolveAimPos(client, aimPos)) return;

    float t_find = GetEngineTime();
    int nearbyCells[GRID_MAX_CELLS];
    bool useCache;
    int cellCount = Grid_CollectCells(aimPos, nearbyCells, useCache);
    float ms_find = (GetEngineTime() - t_find) * 1000.0;

    if (cellCount == 0)
    {
        Grid_ClearCells(client);
        if (g_iSpawnerMode==2) zm_spawner_state = SPAWNER_INVALID;
        return;
    }

    float t_validate = GetEngineTime();
    Spawner_CacheSurvivorData();
    Grid_ResetProfilingCounters();

    int closestIdx, closestValidIdx;
    float closestPos[3];
    Address closestNavArea;
    cellCount = Grid_ValidateCells(client, cellCount, useCache, nearbyCells, aimPos, zClass, t_start,
                                   closestIdx, closestValidIdx, closestPos, closestNavArea);
    float ms_validate = (GetEngineTime() - t_validate) * 1000.0;

    g_GridCellCount = cellCount;
    Grid_PublishSpawnerState(closestIdx, closestValidIdx, closestPos, closestNavArea, aimPos);
    t_last_spawner_grid_update = GetGameTime();

    float t_render = GetEngineTime();
    Grid_PushRenderPolicy(client);
    GridRenderer_DrawCells(client, g_GridCellStates, cellCount, closestValidIdx);
    float ms_render = (GetEngineTime() - t_render) * 1000.0;

    Grid_LogPerf(cellCount, t_start, ms_find, ms_validate, ms_render);

    g_GridValidCellCount = g_GridN_valid;
}

// ==========================================================================
// Spawner_Update (no-op, grid uses own timer)
// ==========================================================================

int Grid_Update()
{
    if (g_iSpawnerMode==1 && IsValidClientZM()) Grid_Rebuild(zm_client);
    return zm_spawner_state;
}

// ==========================================================================
// Position resolution
// ==========================================================================

void Grid_BeginSpawn()
{
    g_bGridFlowUsed = false;
    g_iGridTargetClient = -1;
    g_bGridHint = false;
    g_bGridBatchMode = false;
    g_bGridSurvivorBeamDrawn = false;
}

int Grid_ResolveCommonPositions(int count, bool flow, bool angry, bool hint,
    float[] outPositions, int maxOut)
{
    // Flow spawns delegate to analog (grid is aim-based only)
    if ( flow || (!g_GridHasValidCell && g_iGridTargetClient>0) || (get_spawner_target_survivor(false,_)>0) )
    {
        Grid_BeginSpawn();
        g_bGridHint = hint;
        g_bGridBatchMode = true;
        int result = Analog_ResolveCommonPositions(count, flow, angry, hint, outPositions, maxOut);
        g_bGridFlowUsed = g_bAnalogFlowUsed;
        g_iGridTargetClient = g_iAnalogTargetClient;
        return result;
    }

    Grid_BeginSpawn();
    g_bGridHint = hint;
    g_bGridBatchMode = true;

    if (!g_GridHasValidCell)
    {
        if (hint) update_hint_spawner(zm_spawner_state,ZOMBIECLASS_COMMON);
        return 0;
    }

    // Return valid cell positions from last timer update
    int resolved = 0;
    for (int i = 0; i < g_GridCellCount && resolved < count && resolved < maxOut; i++)
    {
        if (!g_GridCellStates[i].valid) continue;

        // Check nav_can_spawn_zombies here for specific rules.
        // Update grid cell context here.

        static float spawnPos[3];
        g_GridCellStates[i].GetSpawnPos(spawnPos);
        int idx = resolved * 3;
        outPositions[idx] = spawnPos[0];
        outPositions[idx+1] = spawnPos[1];
        outPositions[idx+2] = spawnPos[2];
        resolved++;
    }

    return resolved;
}

bool Grid_ResolveWitchPosition(bool flow, float outPos[3])
{
    if ( flow || (!g_GridHasValidCell && g_iGridTargetClient>0) || (get_spawner_target_survivor(false,_)>0) )
    {
        Grid_BeginSpawn();
        g_bGridHint = true;
        bool result = Analog_ResolveWitchPosition(flow, outPos);
        g_bGridFlowUsed = g_bAnalogFlowUsed;
        g_iGridTargetClient = g_iAnalogTargetClient;
        return result;
    }

    Grid_BeginSpawn();
    g_bGridHint = true;

    if (!g_GridHasValidCell)
    {
        if (g_iSpawnerMode == 2) update_hint_spawner(zm_spawner_state,ZOMBIECLASS_WITCH);
        return false;
    }

    outPos = g_GridClosestValidPos;
    Grid_InvalidateClosestValid();
    return true;
}

bool Grid_ResolveSpecialPosition(int zombieclass, bool flow, float outPos[3])
{
    if ( flow || (!g_GridHasValidCell && g_iGridTargetClient>0) || (get_spawner_target_survivor(false,_)>0) )
    {
        Grid_BeginSpawn();
        g_bGridHint = true;
        bool result = Analog_ResolveSpecialPosition(zombieclass, flow, outPos);
        g_bGridFlowUsed = g_bAnalogFlowUsed;
        g_iGridTargetClient = g_iAnalogTargetClient;
        return result;
    }

    Grid_BeginSpawn();
    g_bGridHint = true;

    if (!g_GridHasValidCell)
    {
        if (g_iSpawnerMode == 2) update_hint_spawner(zm_spawner_state,zombieclass);
        return false;
    }

    outPos = g_GridClosestValidPos;
    Grid_InvalidateClosestValid();
    return true;
}

// A grid cell will (probably) become red during this frame due to obstruction by a freshly spawned unit. Update relevant data to reflect this.
void Grid_InvalidateClosestValid()
{
    g_GridHasValidCell = false;
    g_GridCellStates[g_GridValidCellIdx].valid = false;
    if (g_GridValidCellCount>0) g_GridValidCellCount -= 1;
    if (g_GridValidCellCount<1) return; // no more green cells
    for (int i = 0; i < g_GridCellCount; i++)
    {
        if (g_GridCellStates[i].valid)
        {
            g_GridValidCellIdx = i;
            g_GridCellStates[i].GetSpawnPos(g_GridClosestValidPos);
            g_GridHasValidCell = true;
            return;
        }
    }
}

// ==========================================================================
// Post-spawn notification (same pattern as analog)
// ==========================================================================

void Grid_NotifySpawned(int entity)
{
    if (!g_bGridFlowUsed || !g_bGridHint) return;
    if (entity <= 0 || !IsValidEntity(entity)) return;

    if (g_bGridBatchMode)
    {
        g_bGridSurvivorBeamDrawn = true;
        mark_flow_survivor_and_zombie(-1, entity);
    }
    else
    {
        mark_flow_survivor_and_zombie(g_iGridTargetClient, entity);
    }
}

void Grid_EndSpawn()
{
    if (g_bGridBatchMode && g_bGridFlowUsed && g_bGridHint && g_bGridSurvivorBeamDrawn)
        mark_flow_survivor_and_zombie(g_iGridTargetClient, -1);
}
