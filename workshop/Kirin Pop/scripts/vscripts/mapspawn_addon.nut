// ============================================================================
// KIRIN PRECACHE FIX v3 - MAPSPAWN
//
// mapspawn_addon.nut is executed before director_base_addon.nut.
// Keep all map-load precache work here so round_start/director callbacks do not
// become the first code to register these resources.
// ============================================================================

if (!("Kirin_MapSpawnPrecache_v3" in getroottable()))
{
    ::Kirin_MapSpawnPrecache_v3 <- true;

    local modelAssets =
    [
        // Uncommon infected models.
        "models/infected/common_male_ceda.mdl",
        "models/infected/common_male_clown.mdl",
        "models/infected/common_male_fallen_survivor.mdl",
        "models/infected/common_male_jimmy.mdl",
        "models/infected/common_male_mud.mdl",
        "models/infected/common_male_riot.mdl",
        "models/infected/common_male_roadcrew.mdl",

        // Resources VSLib was late-precaching in the supplied console logs.
        "sprites/glow09.vmt",
        "particle/particle_smokegrenade1.vmt"
    ];

    foreach (asset in modelAssets)
    {
        if (!IsModelPrecached(asset))
        {
            PrecacheModel(asset);
        }
    }

    local soundAssets =
    [
        "npc/infected/action/die/ceda_suit_deflate.wav",
        "npc/infected/action/die/ceda_suit_deflate_02.wav",
        "npc/infected/action/die/ceda_suit_deflate_03.wav",

        "ambient/water/water_splash1.wav",
        "ambient/water/water_splash2.wav",
        "ambient/water/water_splash3.wav",

        "player/footsteps/clown/concrete1.wav",
        "player/footsteps/clown/concrete2.wav",
        "player/footsteps/clown/concrete3.wav",
        "player/footsteps/clown/concrete4.wav"
    ];

    foreach (soundPath in soundAssets)
    {
        if (!IsSoundPrecached(soundPath))
        {
            PrecacheSound(soundPath);
        }
    }

    printl("[Kirin] mapspawn precache v3 complete");
}

// ============================================================================
// END KIRIN PRECACHE FIX v3
// ============================================================================
