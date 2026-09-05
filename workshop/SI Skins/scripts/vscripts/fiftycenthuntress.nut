if (!("CUSTOM_HUNTER_MODEL" in getroottable()))
{
    ::CUSTOM_HUNTER_MODEL <- "models/infected/fiftycenthuntress_391892.mdl";
}

// KIRIN FIX:
// Precache once at include time. Removed duplicate round_start precache.
if (!IsModelPrecached(::CUSTOM_HUNTER_MODEL))
{
    PrecacheModel(::CUSTOM_HUNTER_MODEL);
}

::fiftycenthuntress_391892 <-
{
    function OnGameEvent_player_spawn(params)
    {
        if (!("userid" in params))
            return;

        local player = GetPlayerFromUserID(params.userid);

        if (player == null || !player.IsValid())
            return;

        // Hunter = Zombie Type 3
        if (player.GetZombieType() == 3)
        {
            if (RandomInt(1, 100) <= 50)
            {
                // Kelewatan 0.1s untuk elak game override model
                EntFireByHandle(player, "SetModel", ::CUSTOM_HUNTER_MODEL, 0.1, null, null);
            }
        }
    }
}

__CollectGameEventCallbacks(fiftycenthuntress_391892);
