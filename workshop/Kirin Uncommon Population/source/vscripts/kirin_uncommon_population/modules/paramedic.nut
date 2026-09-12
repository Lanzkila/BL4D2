nanas_paramedic <-
{
    settings =
    {
        source_model_only = 1,
        paramedic_chance = 30,        // 1 in X commons become paramedics

        drop_pills_chance = 5,        // 1 in X
        drop_adrenaline_chance = 6,
        drop_medkit_chance = 10,
        drop_defib_chance = 12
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
    // REGULAR COMMON FILTER (NO UNCOMMONS)
    //------------------------------------------------------------
    function IsRegularCommon(ent)
    {
        local m = ent.GetModelName();
        if (!m) return false;

        m = m.tolower();

        // Kirin: use one normal common model as this uncommon's source slot.
        if (settings.source_model_only == 1 && m != "models/infected/common_surgeon_male01.mdl") return false;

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

            // death detection
            if ("IsParamedic" in s)
            {
                if (!("WasAlive" in s))
                    s.WasAlive <- true;

                if (s.WasAlive && ent.GetHealth() <= 0)
                {
                    s.WasAlive = false;
                    DropItems(ent);
                }
                continue;
            }

            if (ent.GetHealth() <= 0)
                continue;

            if (!IsRegularCommon(ent))
                continue;

            if ("CheckedMedic" in s)
                continue;

            s.CheckedMedic <- true;

            if (RandomInt(1, settings.paramedic_chance) == 1)
            {
                s.WasAlive <- true;

                EntFire(
                    "worldspawn",
                    "RunScriptCode",
                    "DirectorScript.nanas_paramedic.ConvertDelayed(" + ent.GetEntityIndex() + ")",
                    0.6,
                    null
                );
            }
        }
    }

    //------------------------------------------------------------
    // DELAYED CONVERSION
    //------------------------------------------------------------
    function ConvertDelayed(idx)
    {
        local ent = EntIndexToHScript(idx);
        if (!ent || ent.GetHealth() <= 0)
            return;

        local mdl = ent.GetModelName().tolower();

        // compatibility with other mods
		if (mdl.find("corpseeater") != null) return;
		if (mdl.find("prisoner") != null) return;
		if (mdl.find("rat") != null) return;
		if (mdl.find("blood") != null) return;
		if (mdl.find("kamikaze") != null) return;
		if (mdl.find("fireman") != null) return;
		if (mdl.find("common_male_police_l4d2") != null) return;
		if (mdl.find("park_ranger") != null) return;
        ent.ValidateScriptScope();
        local s = ent.GetScriptScope();

        if (!("KirinRareLocked" in s) || !("KirinRareKind" in s) || s.KirinRareKind != "paramedic")
            return;

        if ("IsParamedic" in s)
            return;

        s.IsParamedic <- true;
        s.WasAlive <- true;

        ent.SetModel("models/kirin_uncommon/paramedic/ku_paramedic.mdl");
        NetProps.SetPropInt(ent, "m_iHealth", 120);
        NetProps.SetPropInt(ent, "m_iMaxHealth", 120);
    }

    //------------------------------------------------------------
    // ITEM DROPS
    //------------------------------------------------------------
    function DropItems(ent)
    {
        local pos = ent.GetOrigin() + Vector(0,0,60);

        if (settings.drop_pills_chance > 0 &&
            RandomInt(1, settings.drop_pills_chance) == 1)
        {
            SpawnEntityFromTable("weapon_pain_pills", { origin = pos });
        }

        if (settings.drop_adrenaline_chance > 0 &&
            RandomInt(1, settings.drop_adrenaline_chance) == 1)
        {
            SpawnEntityFromTable("weapon_adrenaline", { origin = pos });
        }

        if (settings.drop_medkit_chance > 0 &&
            RandomInt(1, settings.drop_medkit_chance) == 1)
        {
            SpawnEntityFromTable("weapon_first_aid_kit", { origin = pos });
        }

        if (settings.drop_defib_chance > 0 &&
            RandomInt(1, settings.drop_defib_chance) == 1)
        {
            SpawnEntityFromTable("weapon_defibrillator", { origin = pos });
        }
    }
}

//------------------------------------------------------------
DirectorScript.nanas_paramedic <- nanas_paramedic;
__CollectGameEventCallbacks(nanas_paramedic);
try { nanas_paramedic.LoadSettings(); } catch (e) {}
