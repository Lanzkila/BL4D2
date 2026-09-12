nanas_uncommon_soldier <-
{
    settings =
    {
        source_model_only = 1,
        uncommon_soldier_chance = 40,        // 1 in X commons become soldiers

        // Drop system: first roll 1 in drop_chance to get a weapon drop
        drop_chance = 10,                   // 1 in X chance for a weapon to drop
        // Then, if drop triggers, use these percentage chances (must sum to 100)
        autoshotgun_percent = 25,           // Chance to drop Auto Shotgun
        m16_percent = 25,                   // Chance to drop M16
        desert_rifle_percent = 25,          // Chance to drop Desert Rifle (SCAR)
        magnum_percent = 25,                // Chance to drop Magnum

        ammo_drop_chance = 10               // 1 in X chance to drop ammo pile (independent)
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


        // Precache weapon models
        PrecacheEntityFromTable({ classname = "weapon_autoshotgun" });
        PrecacheEntityFromTable({ classname = "weapon_rifle" });
        PrecacheEntityFromTable({ classname = "weapon_rifle_desert" });
        PrecacheEntityFromTable({ classname = "weapon_pistol_magnum" });
        PrecacheEntityFromTable({ classname = "weapon_ammo_spawn" });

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
        if (settings.source_model_only == 1 && m != "models/infected/common_military_male01.mdl") return false;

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
    // THINK LOOP - convert commons & handle death drops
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

            // death detection for soldier infected
            if ("IsSoldier" in s)
            {
                if (!("WasAlive" in s))
                    s.WasAlive <- true;

                if (s.WasAlive && ent.GetHealth() <= 0)
                {
                    s.WasAlive = false;
                    DropWeapon(ent);
                    DropAmmo(ent);
                }
                continue;
            }

            if (ent.GetHealth() <= 0)
                continue;

            if (!IsRegularCommon(ent))
                continue;

            if ("CheckedSoldier" in s)
                continue;

            s.CheckedSoldier <- true;

            if (RandomInt(1, settings.uncommon_soldier_chance) == 1)
            {
                EntFire(
                    "worldspawn",
                    "RunScriptCode",
                    "DirectorScript.nanas_uncommon_soldier.ConvertDelayed(" + ent.GetEntityIndex() + ")",
                    1.2,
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
        if (mdl.find("security") != null) return;
        if (mdl.find("sewer") != null) return;
        if (mdl.find("scientist") != null) return;
        if (mdl.find("cultist") != null) return;
        if (mdl.find("arsonist") != null) return;
        ent.ValidateScriptScope();
        local s = ent.GetScriptScope();

        if (!("KirinRareLocked" in s) || !("KirinRareKind" in s) || s.KirinRareKind != "soldier")
            return;

        if ("IsSoldier" in s)
            return;

        s.IsSoldier <- true;
        s.WasAlive <- true;

        ent.SetModel("models/kirin_uncommon/soldier/ku_soldier.mdl");
        NetProps.SetPropInt(ent, "m_iHealth", 100);
        NetProps.SetPropInt(ent, "m_iMaxHealth", 100);
    }

    //------------------------------------------------------------
    // GET GROUND POSITION (trace downward, ignore dynamic entities)
    //------------------------------------------------------------
    function GetGroundPosition(pos)
    {
        local trace = 
        {
            start = Vector(pos.x, pos.y, pos.z + 100),
            end = Vector(pos.x, pos.y, pos.z - 200),
            ignore = null,
            mask = 131073   // MASK_SOLID_BRUSHONLY - only world brushes, no entities
        };
        TraceLine(trace);
        if (trace.hit)
            return trace.pos;
        return Vector(pos.x, pos.y, pos.z - 100);
    }

    //------------------------------------------------------------
    // DROP WEAPON ON DEATH - with global drop chance + percentage distribution
    //------------------------------------------------------------
    function DropWeapon(ent)
    {
        // First roll: does any weapon drop?
        if (RandomInt(1, settings.drop_chance) != 1)
            return;

        local pos = ent.GetOrigin();
        // Spawn after 0.5 seconds to let corpse settle, with ground tracing
        EntFire("worldspawn", "RunScriptCode",
            "DirectorScript.nanas_uncommon_soldier.SpawnWeaponDelayed(" + pos.x + "," + pos.y + "," + pos.z + ")",
            0.5, null);
    }

    function SpawnWeaponDelayed(x, y, z)
    {
        local pos = GetGroundPosition(Vector(x, y, z));
        pos.z = pos.z + 5; // slight lift to avoid clipping

        local roll = RandomInt(1, 100);
        local autoPct = settings.autoshotgun_percent;
        local m16Pct = settings.m16_percent;
        local desertPct = settings.desert_rifle_percent;

        if (roll <= autoPct)
        {
            SpawnEntityFromTable("weapon_autoshotgun", { origin = pos });
        }
        else if (roll <= autoPct + m16Pct)
        {
            SpawnEntityFromTable("weapon_rifle", { origin = pos });
        }
        else if (roll <= autoPct + m16Pct + desertPct)
        {
            SpawnEntityFromTable("weapon_rifle_desert", { origin = pos });
        }
        else
        {
            SpawnEntityFromTable("weapon_pistol_magnum", { origin = pos });
        }
    }

    //------------------------------------------------------------
    // DROP AMMO PILE (independent drop chance)
    //------------------------------------------------------------
    function DropAmmo(ent)
    {
        if (RandomInt(1, settings.ammo_drop_chance) != 1)
            return;

        local pos = ent.GetOrigin();
        EntFire("worldspawn", "RunScriptCode",
            "DirectorScript.nanas_uncommon_soldier.SpawnAmmoDelayed(" + pos.x + "," + pos.y + "," + pos.z + ")",
            0.5, null);
    }

    function SpawnAmmoDelayed(x, y, z)
    {
        local pos = GetGroundPosition(Vector(x, y, z));
        SpawnEntityFromTable("weapon_ammo_spawn",
        {
            origin = pos,
            angles = Vector(0,0,0),
            spawnflags = 2
        });
    }
}

//------------------------------------------------------------
DirectorScript.nanas_uncommon_soldier <- nanas_uncommon_soldier;
__CollectGameEventCallbacks(nanas_uncommon_soldier);
try { nanas_uncommon_soldier.LoadSettings(); } catch (e) {}
