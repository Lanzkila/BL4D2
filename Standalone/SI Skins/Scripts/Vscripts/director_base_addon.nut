Convars.SetValue("mp_weapon_famas_price", Director.GetSurvivorSet()) //Frame 1 Online
Convars.SetValue("mp_weapon_fiveseven_price", 1 - Director.GetSurvivorSet()) //Frame 0 Online
IncludeScript ("crown_gibbing_extended")
IncludeScript("interneted_relentlesswitch", getroottable());
IncludeScript("fiftycenthuntress")

ChCh_SpecialBile <-
{
    listOspecials = []
    function OnGameEvent_round_start(params) 
    {
        g_MapScript.ScriptedMode_AddUpdate(SpecialBileThinkorz)
    }

    function SpecialBileThinkorz()
    {
        if(!DirectorScript.ChCh_SpecialBile.IsAnyoneBiled())
        {
            local goal = DirectorScript.ChCh_SpecialBile.GetTarget()
            if(goal)
            {
                for (local player; player = Entities.FindByClassname(player, "player"); )
                {
                    if(!player.IsSurvivor() && player.GetZombieType() != 8)
                    {
                        CommandABot( { bot = player, cmd = 1, pos = goal.GetOrigin() } )
                        if(DirectorScript.ChCh_SpecialBile.listOspecials.find(player.GetPlayerUserId()) == null)
                        {
                            DirectorScript.ChCh_SpecialBile.listOspecials.append(player.GetPlayerUserId())
                        }

                        if(Entities.FindByClassnameWithin(null, "info_goal_infected_chase", player.GetOrigin(), 64))
                        {
                            NetProps.SetPropInt(player, "m_afButtonForced",  NetProps.GetPropInt(player, "m_afButtonForced") | 2048)
                            EntFire("worldspawn", "runscriptcode", "NetProps.SetPropInt(GetPlayerFromUserID(" + player.GetPlayerUserId() + "), \"m_afButtonForced\", NetProps.GetPropInt(GetPlayerFromUserID(" + player.GetPlayerUserId() + "), \"m_afButtonForced\") & ~ 2048)", 0.5, null)
                        }
                    }
                }
            }
            else
            {
                foreach(playerid in DirectorScript.ChCh_SpecialBile.listOspecials)
                {
                    local playa = GetPlayerFromUserID(playerid)
                    if(playa)
                    {
                        CommandABot( { bot = playa, cmd = 3 } )
                    }
                }
                DirectorScript.ChCh_SpecialBile.listOspecials = []
            }
        }
    }

    function GetTarget()
    {
        local possibles = []
        for (local goal; goal = Entities.FindByClassname(goal, "info_goal_infected_chase"); )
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
                return true
            }
        }
        return false
    }
}

__CollectEventCallbacks(ChCh_SpecialBile, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);
