::custom_infected_model <- // Nama Custom Model
{
    custom_model = "models/infected/path_model_kau.mdl",

    function OnGameEvent_round_start(params)
    {
        if (!IsModelPrecached(custom_model))
        {
            PrecacheModel(custom_model);
        }
    },

    function OnGameEvent_player_spawn(params)
    {
        if (!("userid" in params))
            return;

        local player = GetPlayerFromUserID(params.userid);

        if (player == null || !player.IsValid())
            return;

        /* 
           ==================================================
           SENARAI ZOMBIE TYPE (L4D2) UNTUK RUJUKAN:
           ==================================================
           1 = Smoker
           2 = Boomer
           3 = Hunter
           4 = Spitter
           5 = Jockey
           6 = Charger
           7 = Witch
           8 = Tank
           ==================================================
        */

        // Gantikan nombor di bawah ikut Special Infected yang kau nak:
        if (player.GetZombieType() != 3) // Contoh: 3 = Hunter
            return;

        // 50% peluang untuk guna custom model.
        // Jika tidak, dia kekal guna model asal.
        if (RandomInt(1, 100) <= 50)
        {
            player.SetModel(custom_model);
        }
    }
}

__CollectGameEventCallbacks(custom_infected_model);
