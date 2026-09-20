/**
 * Grid Cell State
 */

#if defined _zm_grid_cell_state_included
 #endinput
#endif
#define _zm_grid_cell_state_included

#define GRID_MAX_CELLS      25

// One slot of the grid the ZM is looking at, as resolved by the last timer update.
enum struct GridCellState
{
    int   cellIdx;           // GridLib cell index
    bool  valid;             // passed every validation check
    int   context;           // SPAWNER_* rejection reason
    float pos[3];
    float normal[3];
    int   cluster;
    bool  occluded;          // underwater or out of the ZM's direct sight, will be drawn through geometry

    // Overrides are written by obstruction rescue
    bool  hasOverride;
    float overridePos[3];
    bool  overrideFlat;
    float overrideNormal[3];

    void Reset()
    {
        this.cellIdx = -1;
        this.valid = false;
        this.context = SPAWNER_INVALID;
        this.cluster = -1;
        this.occluded = false;
        this.hasOverride = false;
        this.overrideFlat = false;
    }

    // Where and how the cell should be drawn with the rescue override taken into account.
    void GetRenderTransform(float position[3], float normal[3])
    {
        if (!this.hasOverride)
        {
            position = this.pos;
            normal = this.normal;
            return;
        }
        position = this.overridePos;
        if (this.overrideFlat) normal = view_as<float>({ 0.0, 0.0, 1.0 });
        else normal = this.overrideNormal;
    }

    // Where a unit actually spawns for this cell.
    void GetSpawnPos(float position[3])
    {
        if (this.hasOverride) position = this.overridePos;
        else position = this.pos;
    }
}

GridCellState g_GridCellStates[GRID_MAX_CELLS];
int    g_GridCellCount;
int    g_GridValidCellCount;
float  g_GridClosestValidPos[3];
bool   g_GridHasValidCell;
int    g_GridValidCellIdx;

// Record a rescued spawn position for a cell, as resolved by Grid_TryRescueObstruction.
void Grid_SetCellOverride(int idx, const float pos[3], const float normal[3])
{
    g_GridCellStates[idx].pos = pos;
    g_GridCellStates[idx].overridePos = pos;
    g_GridCellStates[idx].hasOverride = true;
    // within 11 degrees
    g_GridCellStates[idx].overrideFlat = (normal[2] >= 0.98);
    g_GridCellStates[idx].overrideNormal = normal;
}

// Drop the cached pick without clearing the cells themselves, for when the spawner
// changes zombie class and the previous choice no longer applies.
void Grid_InvalidateValidCells()
{
    g_GridHasValidCell = false;
    g_GridValidCellCount = 0;
}
