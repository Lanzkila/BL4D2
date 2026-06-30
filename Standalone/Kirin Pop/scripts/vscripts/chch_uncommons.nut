printl("generally stronger uncommon infected")

SuperUncommons <-
{
Settings = 
{
    IncreasedHP = 1
    CedaHP = 250
    MudManHP = 200
    WorkerHP = 400
    RiotHP = 200
    ClownHP = 300
    CedaBurnEnabled = 1
    CedaBurnTime = 10
    CedaBurnDMGNormal = 2
    CedaBurnDMGExpert = 5
    ClownSwarmEnabled = 1
    ClownSwarmRange = 1000
    MudManWaterEnabled = 1
    WorkerNoShove = 1
    NewDeathSounds = 1
}

function ParseSettings()
{
    local SettingsFileName = "kirin crash/stronguncommon/Settings.cfg"
    local file = FileToString(SettingsFileName)

    local tData;
    local function SerializeSettings() {
        local sData = "{"
        foreach (key, val in Settings) {
            if (type(val) == "string") {
                val = "\"" + val + "\""
            } else if (type(val) == "array") {
                local newValue = "["
                for (local i = 0; i < val.len(); i++) {
                    if (type(val[i]) == "string") {
                        newValue += "\"" + val[i] + "\""
                    } else {
                        newValue += val[i].tostring()
                    }
                    if (i < val.len() - 1) {
                        newValue += ", "
                    }
                }
                newValue += "]"
                val = newValue
            }
            sData += "\n\t" + key + " = " + val
        }
        sData += "\n}"
        StringToFile(SettingsFileName, sData)
    }
    if (tData = file){
        try {
            tData = compilestring("return " + tData)()
            local hasMissingKey = false
            foreach (key, val in Settings){
                if (key in tData){
                    Settings[key] = tData[key]
                }
                else if (!hasMissingKey){
                    hasMissingKey = true 
                }
            }
            if (hasMissingKey)
            { SerializeSettings() }
        }
        catch (error) {
            SerializeSettings()
        }
    }
    else{
        SerializeSettings();
    }
    
}

CEDA = 11
MUDMAN = 12
WORKER = 13
RIOT = 15
CLOWN = 16 //you
function MakeGuySuper(who,hp)
{
    if(who.GetHealth() == who.GetMaxHealth())
    {
        who.SetMaxHealth(hp)
        who.SetHealth(hp)
    }
}
function UncommonThinker()
{
    local infected = null
    while(infected = Entities.FindByClassname(infected, "infected"))
    {
        local WhichIs = NetProps.GetPropInt(infected, "m_Gender")

        if(Settings.IncreasedHP >= 1)
        {
            //increased maxhp
            switch(WhichIs)
            {
                case CEDA:
                    MakeGuySuper(infected,Settings.CedaHP)
                    break;
                case MUDMAN:
                    MakeGuySuper(infected,Settings.MudManHP)
                    break;
                case WORKER:
                    MakeGuySuper(infected,Settings.WorkerHP)
                    break;
                case RIOT:
                    MakeGuySuper(infected,Settings.RiotHP)
                    break;
                case CLOWN:
                    MakeGuySuper(infected,Settings.ClownHP)
                    break;
            }
        }
    }
}

function OnGameEvent_round_start(params) 
{
    //g_MapScript.ScriptedMode_AddUpdate(UncommonThinker)
    PrecacheSound("npc/infected/action/die/ceda_suit_deflate.wav")
    PrecacheSound("npc/infected/action/die/ceda_suit_deflate_02.wav")
    PrecacheSound("npc/infected/action/die/ceda_suit_deflate_03.wav")
    PrecacheSound("ambient/water/water_splash1.wav")
    PrecacheSound("ambient/water/water_splash2.wav")
    PrecacheSound("ambient/water/water_splash3.wav")
    PrecacheSound("player/footsteps/clown/concrete1.wav")
    PrecacheSound("player/footsteps/clown/concrete2.wav")
    PrecacheSound("player/footsteps/clown/concrete3.wav")
    PrecacheSound("player/footsteps/clown/concrete4.wav")

    SpawnEntityFromTable("logic_timer", {RefireTime = 0.03, OnTimer = "!self,runscriptcode,DirectorScript.SuperUncommons.UncommonThinker()"});
}

function OnGameEvent_infected_hurt(params) 
{
    if("entityid" in params && "type" in params)
    {
        if(params.entityid)
        {
            if(params.type == 8)
            {
                EntIndexToHScript(params.entityid).SetContext("chch_wasburned", "1", Settings.CedaBurnTime)
            }
        }
    }
}

function OnGameEvent_player_hurt(params) 
{
    if("userid" in params && "attackerentid" in params && "dmg_health" in params && "type" in params)
    {
        if(params.userid && params.attackerentid)
        {
            local hurted = GetPlayerFromUserID(params.userid)
            local zambo = EntIndexToHScript(params.attackerentid)
            local hurtmount = params.dmg_health
            local typish = params.type

            if(NetProps.GetPropInt(zambo, "m_Gender") == CEDA && Settings.CedaBurnEnabled >= 1) //temp health on hit - nvm its brun damage now
            {
                //if((hurted.GetHealth() + hurted.GetHealthBuffer()) - hurtmount / 2 >= 1 && !hurted.IsIncapacitated())
                //{
                //    hurted.SetHealthBuffer(hurted.GetHealthBuffer() + hurtmount / 2)
                //    hurted.SetHealth(hurted.GetHealth() - hurtmount / 2)
                //}   
                if(ResponseCriteria.GetValue(zambo, "chch_wasburned") == "1")
                {
                    local burnamount = Settings.CedaBurnDMGNormal
                    if(GetDifficulty() == 3)
                    {
                        burnamount = Settings.CedaBurnDMGHard
                    }
                    hurted.TakeDamage(burnamount, 8, null)
                }
            }

            if(NetProps.GetPropInt(zambo, "m_Gender") == CLOWN && Settings.ClownSwarmEnabled >= 1) //swarm on hit
            {
                RushVictim(hurted, Settings.ClownSwarmRange)
            }

            if(NetProps.GetPropInt(zambo, "m_Gender") == MUDMAN && Settings.MudManWaterEnabled >= 1) //stronger in water
            {
                if(NetProps.GetPropInt(zambo, "m_nWaterLevel") >= 1)
                {
                    //I SPENT THE LAST 5 MINUTES WRITING THIS WHILE FORGETTING THERES A FUNCTION THAT DOES THIS ALREADY
                    //WHY AM I SO STUPID
                    //if(hurted.GetHealthBuffer() >= 1)
                    //{
                    //    local amounttohurt = hurted.GetHealthBuffer() - (hurtmount / 2)
                    //    if(amounttohurt < 0)
                    //    {
                    //        amounttohurt = amounttohurt - hurted.GetHealthBuffer()
                    //        hurted.SetHealthBuffer(0)
                    //        hurted.SetHealth()
                    //    }
                    //    else
                    //    {
                    //        if(hurted.GetHealth() - (amounttohurt) < 1)
                    //        {
                    //            hurted.SetHealth(0)
                    //        }
                    //        else
                    //        {
                    //            hurted.SetHealth(hurted.GetHealth() - (amounttohurt / 2))
                    //        }
                    //    }
                    //}
                    //else
                    //{
                    //    if(hurted.GetHealth() - (hurtmount / 2) < 1)
                    //    {
                    //        hurted.SetHealth(1)
                    //    }
                    //    else
                    //    {
                    //        hurted.SetHealth(hurted.GetHealth() - (hurtmount / 2))
                    //    }
                    //}
                    hurted.TakeDamage(hurtmount / 2, typish, null) //ITS THAT FUCKIN EASY CHIMI WHAT IS WRONG WITH YOU
                }
            }
        }
    }
}

function OnGameEvent_zombie_death( params ) //more death sounds
{
    if("victim" in params && Settings.NewDeathSounds >= 1)
    {
        if(params.victim)
        {
            local poorguy = EntIndexToHScript(params.victim)
			if(poorguy.GetClassname() == "infected")
			{
                local WhichIs = NetProps.GetPropInt(poorguy, "m_Gender")

                switch(WhichIs)
                {
                    case CEDA:
                        local whichsoundnum = RandomInt(1,3)
                        local whichsound = null
                        if(whichsoundnum == 1)
                        {
                            whichsound = "npc/infected/action/die/ceda_suit_deflate.wav"
                        }
                        else
                        {
                            whichsound = "npc/infected/action/die/ceda_suit_deflate_0" + whichsoundnum.tostring() + ".wav"
                        }
                        EmitAmbientSoundOn(whichsound, 0.3, 85, 100, poorguy)
                        break;
                    case MUDMAN:
                        local whichsoundnum = RandomInt(1,3)
                        EmitAmbientSoundOn("ambient/water/water_splash" + whichsoundnum.tostring() + ".wav", 1.0, 85, 100, poorguy)
                        EmitAmbientSoundOn("ambient/water/water_splash" + whichsoundnum.tostring() + ".wav", 1.0, 85, 100, poorguy)
                        EmitAmbientSoundOn("ambient/water/water_splash" + whichsoundnum.tostring() + ".wav", 1.0, 85, 100, poorguy)
                        break;
                    case CLOWN:
                        local whichsoundnum = RandomInt(1,4)
                        EmitAmbientSoundOn("player/footsteps/clown/concrete" + whichsoundnum.tostring() + ".wav", 1.0, 120, 100, poorguy)
                        EmitAmbientSoundOn("player/footsteps/clown/concrete" + whichsoundnum.tostring() + ".wav", 1.0, 85, 100, poorguy)
                        break;
                }
			}
        }
    }
}

function OnGameEvent_entity_shoved(params) 
{
    if("entityid" in params)
    {
        if(params.entityid)
        {
            local zambo = EntIndexToHScript(params.entityid)
            if(NetProps.GetPropInt(zambo, "m_Gender") == WORKER && Settings.WorkerNoShove >= 1)
            {
                EntFire("worldspawn", "RunScriptCode", "DirectorScript.SuperUncommons.ResetModel(" + zambo.GetEntityIndex().tostring() + ")", 0.1, null)
				NetProps.SetPropFloatArray( zambo, "m_flCycle", 1000.0, 0) //highway robbery
            }
        }
    }
}

function ResetModel(who1)
{
    local who = EntIndexToHScript(who1)
	NetProps.SetPropFloatArray( who, "m_flCycle", 1.0, 0) //highway robbery
	who.SetModel(who.GetModelName()) //i hear this makes shove recover instantly
	who.SetSequence(48) //highway robbery
}
}

__CollectEventCallbacks(SuperUncommons, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);
SuperUncommons.ParseSettings()