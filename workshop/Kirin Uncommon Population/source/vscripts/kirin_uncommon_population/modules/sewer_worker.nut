nanas_sewer_worker <- 
{
    settings =
    {
        source_model_only = 1,
        sewer_chance = 12,        // 1 in X commons become sewer workers
        bile_chance  = 4          // 1 in X hits apply bile
    }

    //------------------------------------------------------------
    // SETTINGS
    //------------------------------------------------------------
    function LoadSettings()
    {
        local file = FileToString("kirin_uncommon_population/settings.cfg");
        if (!file)
        {
            SaveSettings();
            return;
        }

        foreach (line in split(file, "\n"))
        {
            line = strip(line);
            if (line == "" || line.find("//") == 0) continue;

            local p = split(line, "=");
            if (p.len() != 2) continue;

            local k = strip(p[0]);
            local v = strip(p[1]);

            if (k in settings)
                settings[k] = v.tointeger();
        }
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
    // THINK LOOP
    //------------------------------------------------------------
    function Think()
    {
        local ent = null;
        while (ent = Entities.FindByClassname(ent, "infected"))
        {
            if (!ent || ent.GetHealth() <= 0) continue;

            ent.ValidateScriptScope();
            local s = ent.GetScriptScope();

            if ("CheckedSewer" in s) continue;
            s.CheckedSewer <- true;

            if (RandomInt(1, settings.sewer_chance) == 1)
            {
                EntFire(
                    "worldspawn",
                    "RunScriptCode",
                    "DirectorScript.nanas_sewer_worker.ConvertDelayed(" + ent.GetEntityIndex() + ")",
                    0.7,
                    null
                );
            }
        }
    }

    //------------------------------------------------------------
    // DELAYED CONVERSION (ALL CHECKS HERE)
    //------------------------------------------------------------
    function ConvertDelayed(idx)
    {
        local ent = EntIndexToHScript(idx);
        if (!ent || ent.GetHealth() <= 0) return;

        local mdl = ent.GetModelName();
        if (!mdl) return;

        mdl = mdl.tolower();

        // Kirin: use one normal common model as this uncommon's source slot.
        if (settings.source_model_only == 1 && mdl != "models/infected/common_male_tanktop_overalls.mdl") return;

        // compatibility with other mods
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


        ent.ValidateScriptScope();
        local s = ent.GetScriptScope();

        if (!("KirinRareLocked" in s) || !("KirinRareKind" in s) || s.KirinRareKind != "sewer_worker")
            return;

        if ("IsSewerWorker" in s) return;

        s.IsSewerWorker <- true;

        ent.SetModel("models/kirin_uncommon/sewer_worker/ku_sewer_worker.mdl");
        NetProps.SetPropInt(ent, "m_iHealth", 60);
        NetProps.SetPropInt(ent, "m_iMaxHealth", 60);
    }

    //------------------------------------------------------------
    // BILE ON HIT
    //------------------------------------------------------------
    function OnGameEvent_player_hurt(params)
    {
        local victim = ("userid" in params) ? GetPlayerFromUserID(params.userid) : null;
        local atk    = ("attackerentid" in params) ? EntIndexToHScript(params.attackerentid) : null;

        if (!victim || !atk) return;
        if (!victim.IsSurvivor()) return;
        if (atk.GetClassname() != "infected") return;

        atk.ValidateScriptScope();
        local s = atk.GetScriptScope();

        if (!("IsSewerWorker" in s)) return;

        if (RandomInt(1, settings.bile_chance) != 1)
            return;

        victim.HitWithVomit();
    }
}

//------------------------------------------------------------
DirectorScript.nanas_sewer_worker <- nanas_sewer_worker;
__CollectGameEventCallbacks(nanas_sewer_worker);
try { nanas_sewer_worker.LoadSettings(); } catch (e) {}
