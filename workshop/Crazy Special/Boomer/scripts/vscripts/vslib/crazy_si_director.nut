// ============================================================================
// CrazySI Director Core
// Version 1.0
// Generic weighted-tier roller with active-limit support.
// ============================================================================

if ("CrazySIDirector" in getroottable()) delete ::CrazySIDirector;
::CrazySIDirector <- { VERSION = "1.0" };

::CrazySIDirector.CanUseTier <- function(tier, activeCounts, limits)
{
    if (limits == null || !(tier in limits)) return true;
    local limit = limits[tier].tointeger();
    if (limit <= 0) return true;
    local active = (activeCounts != null && tier in activeCounts) ? activeCounts[tier].tointeger() : 0;
    return active < limit;
};

::CrazySIDirector.RollTier <- function(tiers, weights, activeCounts = null, limits = null)
{
    local available = [];
    local total = 0;
    foreach (tier in tiers)
    {
        local w = (weights != null && tier in weights) ? weights[tier].tointeger() : 0;
        if (w <= 0 || !::CrazySIDirector.CanUseTier(tier, activeCounts, limits)) continue;
        available.append({ tier = tier, weight = w });
        total += w;
    }
    if (available.len() <= 0 || total <= 0) return null;
    local roll = RandomInt(1, total);
    local cursor = 0;
    foreach (entry in available)
    {
        cursor += entry.weight;
        if (roll <= cursor) return entry.tier;
    }
    return available[available.len()-1].tier;
};
