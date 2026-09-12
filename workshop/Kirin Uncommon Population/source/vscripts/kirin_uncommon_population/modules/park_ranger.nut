nanas_park_ranger <-
{
    settings =
    {
        source_model_only = 1,
        ranger_chance = 20,
        
		
        scout_chance    = 15,
        awp_chance      = 20,
        hunting_chance  = 10,
        military_chance = 5,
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
    // FILTER REGULAR COMMONS
    //------------------------------------------------------------
    function IsRegularCommon(ent)
    {
        local m = ent.GetModelName();
        if (!m) return false;

        m = m.tolower();

        // Kirin: use one normal common model as this uncommon's source slot.
        if (settings.source_model_only == 1 && m != "models/infected/common_male_rural01.mdl") return false;
        if (m.find("riot") || m.find("hazmat") || m.find("ceda") ||
            m.find("mud") || m.find("clown") || m.find("fallen") ||
            m.find("roadcrew") || m.find("jimmy"))
            return false;

        return true;
    }

    //------------------------------------------------------------
    // THINK LOOP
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

            // handle death
            if ("IsParkRanger" in s)
            {
                if (!("WasAlive" in s))
                    s.WasAlive <- true;

                if (s.WasAlive && ent.GetHealth() <= 0)
                {
                    s.WasAlive = false;
                    DropSniper(ent);
                }
                continue;
            }

            if (ent.GetHealth() <= 0)
                continue;

            if (!IsRegularCommon(ent))
                continue;

            if ("CheckedRanger" in s)
                continue;

            s.CheckedRanger <- true;

            if (RandomInt(1, settings.ranger_chance) == 1)
            {
                s.WasAlive <- true;

                EntFire(
                    "worldspawn",
                    "RunScriptCode",
                    "DirectorScript.nanas_park_ranger.ConvertDelayed(" + ent.GetEntityIndex() + ")",
                    0.5,
                    null
                );
            }
        }
    }

    //------------------------------------------------------------
    // DELAYED CONVERSION (COMPAT SAFE)
    //------------------------------------------------------------
    function ConvertDelayed(idx)
    {
        local ent = EntIndexToHScript(idx);
        if (!ent || ent.GetHealth() <= 0) return;

        local mdl = ent.GetModelName().tolower();
        if (mdl.find("corpseeater") != null || mdl.find("kamikaze") != null || mdl.find("prisoner") != null || mdl.find("blood_man") != null || mdl.find("rat") != null || mdl.find("common_male_fireman") != null || mdl.find("common_male_police_l4d2") != null)
            return;

        ent.ValidateScriptScope();
        local s = ent.GetScriptScope();

        if (!("KirinRareLocked" in s) || !("KirinRareKind" in s) || s.KirinRareKind != "park_ranger")
            return;

        if ("IsParkRanger" in s) return;

        s.IsParkRanger <- true;
        s.WasAlive <- true;

        ent.SetModel("models/kirin_uncommon/park_ranger/ku_park_ranger.mdl");
        NetProps.SetPropInt(ent, "m_iHealth", 70);
        NetProps.SetPropInt(ent, "m_iMaxHealth", 70);
    }

    //------------------------------------------------------------
    // SNIPER DROP WITH SAFE RARITY LOGIC
    //------------------------------------------------------------
    function DropSniper(ent)
    {
        local total =
            settings.scout_chance +
            settings.awp_chance +
            settings.hunting_chance +
            settings.military_chance;

        if (total <= 0) return;

        local roll = RandomInt(1, total);
        local pos = ent.GetOrigin() + Vector(0,0,60);

        if (roll <= settings.scout_chance)
        {
            SpawnEntityFromTable("weapon_sniper_scout", { origin = pos });
            return;
        }

        roll -= settings.scout_chance;
        if (roll <= settings.awp_chance)
        {
            SpawnEntityFromTable("weapon_sniper_awp", { origin = pos });
            return;
        }

        roll -= settings.awp_chance;
        if (roll <= settings.hunting_chance)
        {
            SpawnEntityFromTable("weapon_hunting_rifle", { origin = pos });
            return;
        }

        SpawnEntityFromTable("weapon_sniper_military", { origin = pos });
    }
}

//------------------------------------------------------------
DirectorScript.nanas_park_ranger <- nanas_park_ranger;
__CollectGameEventCallbacks(nanas_park_ranger);
try { nanas_park_ranger.LoadSettings(); } catch (e) {}
