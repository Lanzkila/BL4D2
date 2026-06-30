printl("worker bile fix")

ChCh_WorkerBile <-
{
    function OnGameEvent_round_start(params) 
    {
        g_MapScript.ScriptedMode_AddUpdate(WorkerBileThinkee)
    }

    function WorkerBileThinkee()
    {
        for (local common; common = Entities.FindByClassname(common, "infected"); )
        {
            if(NetProps.GetPropInt(common, "m_Gender") == 13 && !DirectorScript.ChCh_WorkerBile.IsAnyoneBiled())
            {
                local goal = DirectorScript.ChCh_WorkerBile.GetTarget(common)
                if(goal)
                {
                    CommandABot( { bot = common, cmd = 0, target = goal } )
                }
            }
        }
    }

    function GetTarget(who)
    {
        local possibles = []
        for (local goal; goal = Entities.FindByClassnameWithin(goal, "info_goal_infected_chase", who.GetOrigin(), 4096); )
        {
            if((NetProps.GetPropInt(goal, "m_iEFlags") & 1<<22) == 0)
            {
                if(!Entities.FindByClassnameWithin(null, "pipe_bomb_projectile", goal.GetOrigin(), 64))
                {
                    possibles.append(goal)
                }
            }
        }

        if(possibles.len() > 0)
        {
            return possibles[possibles.len()-1]
        }
        else
        {
            return
        }
    }

    function IsAnyoneBiled()
    {
        local isit = false
        for (local player; player = Entities.FindByClassname(player, "player"); )
        {
            if(player.IsIT())
            {
                isit = true
            }
        }
        if(isit)
        {
            return true
        }
        return false
    }
}

__CollectEventCallbacks(ChCh_WorkerBile, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);

//for (local player; player = Entities.FindByClassname(player, "player"); )
//{
//    if(player.IsSurvivor() && IsPlayerABot(player))
//    {
//        switch(ResponseCriteria.GetValue(player, "who").tolower())
//        {
//            case "gambler": //Nick
//                CommandABot( { bot = player, } )
//            case "producer": //Rochelle
//                CommandABot( { bot = player, } )
//            case "coach": //Coach
//                CommandABot( { bot = player, } )
//            case "mechanic": //Ellis
//                CommandABot( { bot = player, } )
//            case "namvet": //Bill
//                CommandABot( { bot = player, } )
//            case "teengirl": //Zoey
//                CommandABot( { bot = player, } )
//            case "manager": //Louis
//                CommandABot( { bot = player, } )
//            case "biker": //Francis
//                CommandABot( { bot = player, } )
//        }
//    }
//}