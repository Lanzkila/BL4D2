nanas_kamikaze <- 
{
    settings =
    {
        source_model_only = 1,
        kamikaze_chance = 10,
        explosion_damage = 25,
        explosion_radius = 150,
        pipebomb_drop_chance = 5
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
    // REGULAR COMMON FILTER
    //------------------------------------------------------------
    function IsRegularCommon(ent)
    {
        local m = ent.GetModelName();
        if (!m) return false;

        m = m.tolower();

        // Kirin: use one normal common model as this uncommon's source slot.
        if (settings.source_model_only == 1 && m != "models/infected/common_male_tanktop_jeans.mdl") return false;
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

            if ("IsKamikaze" in s)
            {
                if (!("WasAlive" in s))
                    s.WasAlive <- true;

                if (s.WasAlive && ent.GetHealth() <= 0)
                {
                    s.WasAlive = false;
                    DropPipeBomb(ent);
                }
                continue;
            }

            if (ent.GetHealth() <= 0)
                continue;

            if (!IsRegularCommon(ent))
                continue;

            if ("CheckedKamikaze" in s)
                continue;

            s.CheckedKamikaze <- true;

            if (RandomInt(1, settings.kamikaze_chance) == 1)
            {
                ent.ValidateScriptScope();
                s.WasAlive <- true; // set flag immediately for pipebombs

                // schedule conversion with delay
                EntFire(
                    "worldspawn",
                    "RunScriptCode",
                    "DirectorScript.nanas_kamikaze.ConvertDelayed(" + ent.GetEntityIndex() + ")",
                    0.3,
                    null
                );
            }
        }
    }

    //------------------------------------------------------------
    // DELAYED CONVERSION WITH MODEL CHECK
    //------------------------------------------------------------
    function ConvertDelayed(idx)
    {
        local ent = EntIndexToHScript(idx);
        if (!ent || ent.GetHealth() <= 0) return;

        local mdl = ent.GetModelName().tolower();
        if (mdl.find("corpseeater") != null || mdl.find("prisoner") != null || mdl.find("blood_man") != null)
            return;

        ent.ValidateScriptScope();
        local s = ent.GetScriptScope();

        if (!("KirinRareLocked" in s) || !("KirinRareKind" in s) || s.KirinRareKind != "kamikaze")
            return;

        if ("IsKamikaze" in s) return;

        s.IsKamikaze <- true;
        s.WasAlive <- true;

        ent.SetModel("models/kirin_uncommon/kamikaze/ku_kamikaze.mdl");
        NetProps.SetPropInt(ent, "m_iHealth", 50);
        NetProps.SetPropInt(ent, "m_iMaxHealth", 50);
    }

    //------------------------------------------------------------
    // EXPLOSION (MARK CHAIN KILLS)
    //------------------------------------------------------------
    function OnGameEvent_player_hurt(params)
    {
        local atk = null;
        try
        {
            if (!("attackerentid" in params)) return;
            atk = EntIndexToHScript(params.attackerentid);
            if (!atk || !atk.IsValid() || atk.GetClassname() != "infected" || atk.GetHealth() <= 0) return;
            if (!atk.ValidateScriptScope()) return;
        }
        catch (e) { return; }

        local atkScope = atk.GetScriptScope();
        if (!("IsKamikaze" in atkScope) || !atkScope.IsKamikaze) return;
        if ("KirinKamikazeTriggered" in atkScope && atkScope.KirinKamikazeTriggered) return;
        if ("KirinKamikazeTriggered" in atkScope) atkScope.KirinKamikazeTriggered = true;
        else atkScope.KirinKamikazeTriggered <- true;

        // mark nearby kamikaze as killed by kamikaze
        local ent = null;
        while (ent = Entities.FindByClassnameWithin(ent, "infected", atk.GetOrigin(), settings.explosion_radius))
        {
            if (!ent || !ent.IsValid()) continue;
            if (ent == atk) continue;

            ent.ValidateScriptScope();
            local s = ent.GetScriptScope();

            if ("IsKamikaze" in s)
                s.KilledByKamikaze <- true;
        }

        // spawn explosion
        local exp = SpawnEntityFromTable("env_explosion",
        {
            iMagnitude = settings.explosion_damage,
            iRadiusOverride = settings.explosion_radius,
            spawnflags = 2,
            origin = atk.GetOrigin() + Vector(0,0,40)
        });

        if (exp != null) DoEntFire("!self", "Explode", "", 0.0, atk, exp);

        // play explosion sound
        EmitAmbientSoundOn("weapons/hegrenade/explode3.wav", 1.0, 100, 100, atk);

        // Finish the current damage event before removing its attacker.
        DoEntFire("!self", "Kill", "", 0.05, null, atk);
    }

    //------------------------------------------------------------
    // PIPE BOMB DROP (NO CHAIN KILLS)
    //------------------------------------------------------------
    function DropPipeBomb(ent)
    {
        ent.ValidateScriptScope();
        local s = ent.GetScriptScope();

        // killed by another kamikaze → no drop
        if ("KilledByKamikaze" in s && s.KilledByKamikaze)
            return;

        if (settings.pipebomb_drop_chance <= 0)
            return;

        if (RandomInt(1, settings.pipebomb_drop_chance) != 1)
            return;

        local pos = ent.GetOrigin();
        SpawnEntityFromTable("weapon_pipe_bomb",
        {
            origin = pos + Vector(0,0,60)
        });
    }
}

//------------------------------------------------------------
DirectorScript.nanas_kamikaze <- nanas_kamikaze;
__CollectGameEventCallbacks(nanas_kamikaze);
try { nanas_kamikaze.LoadSettings(); } catch (e) {}
