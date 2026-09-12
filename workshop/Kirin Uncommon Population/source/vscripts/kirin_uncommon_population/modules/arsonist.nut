nanas_uncommon_arsonist <-
{
    settings =
    {
        source_model_only = 1,
        uncommon_arsonist_chance = 50,
        molotov_drop_chance_on_hit = 1,
        molotov_drop_chance_on_death = 5
    }

    //------------------------------------------------------------
    // SETTINGS
    //------------------------------------------------------------
    function LoadSettings()
    {
        local path = "kirin_uncommon_population/settings.cfg";
        local file = FileToString(path);

        if (file != null)
        {
            foreach (line in split(file, "\n"))
            {
                line = strip(line);
                if (line == "" || line.find("//") == 0) continue;

                local p = split(line, "=");
                if (p.len() != 2) continue;

                local k = strip(p[0]);
                local v = strip(p[1]);

                if (k in settings)
                    settings[k] = (v.find(".") != null) ? v.tofloat() : v.tointeger();
            }
        }
        else SaveSettings();
    }

    function SaveSettings()
    {
        local out = "";
        foreach (k,v in settings)
            out += k + " = " + v + "\n";

        StringToFile("kirin_uncommon_population/settings.cfg", out);
    }

    //------------------------------------------------------------
    function OnGameEvent_round_start(params)
    {
        LoadSettings();
        // RareSafe v2: the single central controller owns all population rolls.
    }

    //------------------------------------------------------------
    function IsRegularCommon(ent)
    {
        local m = ent.GetModelName();
        if (!m) return false;

        m = m.tolower();

        // Kirin: use one normal common model as this uncommon's source slot.
        if (settings.source_model_only == 1 && m != "models/infected/common_male_dressshirt_jeans.mdl") return false;

        if (m.find("riot")      != null) return false;
        if (m.find("hazmat")    != null) return false;
        if (m.find("ceda")      != null) return false;
        if (m.find("mud")       != null) return false;
        if (m.find("clown")     != null) return false;
        if (m.find("fallen")    != null) return false;
        if (m.find("roadcrew")  != null) return false;
        if (m.find("jimmy")     != null) return false;

        return true;
    }

    //------------------------------------------------------------
    function Think()
    {
        local ent = null;

        while (ent = Entities.FindByClassname(ent, "infected"))
        {
            if (!ent || !ent.IsValid())
                continue;

            ent.ValidateScriptScope();
            local s = ent.GetScriptScope();

            if ("IsArsonist" in s)
            {
                if (!("WasAlive" in s))
                    s.WasAlive <- true;

                if (s.WasAlive && ent.GetHealth() <= 0)
                {
                    s.WasAlive = false;
                    
                    if (!("HasHit" in s) || !s.HasHit)
                    {
                        if (RandomInt(1, settings.molotov_drop_chance_on_death) == 1)
                        {
                            SpawnEntityFromTable("weapon_molotov",
                            {
                                origin = ent.GetOrigin() + Vector(0,0,60)
                            });
                        }
                    }
                }
                continue;
            }

            if (ent.GetHealth() <= 0)
                continue;

            if (!IsRegularCommon(ent))
                continue;

            if ("CheckedArsonist" in s)
                continue;

            s.CheckedArsonist <- true;

            if (RandomInt(1, settings.uncommon_arsonist_chance) == 1)
            {
                s.WasAlive <- true;

                EntFire(
                    "worldspawn",
                    "RunScriptCode",
                    "DirectorScript.nanas_uncommon_arsonist.ConvertDelayed(" + ent.GetEntityIndex() + ")",
                    1,
                    null
                );
            }
        }
    }

    //------------------------------------------------------------
    function ConvertDelayed(idx)
    {
        local ent = EntIndexToHScript(idx);
        if (!ent || ent.GetHealth() <= 0)
            return;

        local mdl = ent.GetModelName().tolower();

        if (mdl.find("corpseeater") != null) return;
        if (mdl.find("prisoner") != null) return;
        if (mdl.find("rat") != null) return;
        if (mdl.find("blood") != null) return;
        if (mdl.find("kamikaze") != null) return;
        if (mdl.find("fireman") != null) return;
        if (mdl.find("park_ranger") != null) return;
		if (mdl.find("common_male_police_l4d2") != null) return;
        if (mdl.find("paramedic") != null) return;
        if (mdl.find("riot") != null) return;
        if (mdl.find("hazmat") != null) return;
        if (mdl.find("ceda") != null) return;
        if (mdl.find("clown") != null) return;
        if (mdl.find("mud") != null) return;
        if (mdl.find("fallen") != null) return;
        if (mdl.find("roadcrew") != null) return;
        if (mdl.find("jimmy") != null) return;
        if (mdl.find("sewer") != null) return;
        if (mdl.find("scientist") != null) return;
        if (mdl.find("cultist") != null) return;
        
        ent.ValidateScriptScope();
        local s = ent.GetScriptScope();

        if (!("KirinRareLocked" in s) || !("KirinRareKind" in s) || s.KirinRareKind != "arsonist")
            return;

        if ("IsArsonist" in s)
            return;

        s.IsArsonist <- true;
        s.WasAlive <- true;
        s.HasHit <- false;

        ent.SetModel("models/kirin_uncommon/arsonist/ku_arsonist.mdl");
        NetProps.SetPropInt(ent, "m_iHealth", 75);
        NetProps.SetPropInt(ent, "m_iMaxHealth", 75);
    }
    
    //------------------------------------------------------------
    function OnGameEvent_player_hurt(event)
    {
        local victim = null;
        if(("userid" in event))
            victim = GetPlayerFromUserID(event.userid);
        
        local attacker = null
        if(("attackerentid" in event))
            attacker = EntIndexToHScript(event.attackerentid);
        
        if(!attacker || !victim) return;
        if(attacker.GetClassname() != "infected") return;
        if(!victim.IsSurvivor()) return;
        
        attacker.ValidateScriptScope();
        local s = attacker.GetScriptScope();
        
        if(!("IsArsonist" in s) || !s.IsArsonist) return;
        if("HasHit" in s && s.HasHit) return;
        
        s.HasHit = true;
        
        if (DropFire)
        {
            DropFire(victim.GetOrigin() + Vector(0,0,5));
        }
    }
    
    //------------------------------------------------------------
    function OnGameEvent_player_death(event)
    {
        local victim = null
        if(("entityid" in event))
            victim = EntIndexToHScript(event.entityid);
        
        if(victim && victim.GetClassname() == "infected")
        {
            victim.ValidateScriptScope();
            if(("IsArsonist" in victim.GetScriptScope()) && victim.GetScriptScope().IsArsonist)
            {
                // No fire on death
            }
        }
    }
}

//------------------------------------------------------------
DirectorScript.nanas_uncommon_arsonist <- nanas_uncommon_arsonist;
__CollectGameEventCallbacks(nanas_uncommon_arsonist);
try { nanas_uncommon_arsonist.LoadSettings(); } catch (e) {}
