nanas_uncommon_cultist <-
{
    settings =
    {
        source_model_only = 1,
        uncommon_cultist_chance = 25,        // 1 in X commons become cultists
        
        smoke_radius = 160,
        smoke_duration = 15,
        smoke_interval = 0.5,
        smoke_slow_amount = 0.75  // 75% movement speed
    }

    // Track which survivors are in smoke and their original speeds
    survivorsInSmoke = {}
    smokeAreas = []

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
        if (settings.source_model_only == 1 && m != "models/infected/common_male_formal.mdl") return false;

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
            if ("IsCultist" in s)
            {
                if (!("WasAlive" in s))
                    s.WasAlive <- true;

                if (s.WasAlive && ent.GetHealth() <= 0)
                {
                    s.WasAlive = false;
                    SpawnSmokeCloud(ent); // Add smoke cloud on death
                }
                continue;
            }

            if (ent.GetHealth() <= 0)
                continue;

            if (!IsRegularCommon(ent))
                continue;

            if ("CheckedCultist" in s)
                continue;

            s.CheckedCultist <- true;

            if (RandomInt(1, settings.uncommon_cultist_chance) == 1)
            {
                s.WasAlive <- true;

                EntFire(
                    "worldspawn",
                    "RunScriptCode",
                    "DirectorScript.nanas_uncommon_cultist.ConvertDelayed(" + ent.GetEntityIndex() + ")",
                    0.9,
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
        if (mdl.find("sewer") != null) return;
        if (mdl.find("scientist") != null) return;
        ent.ValidateScriptScope();
        local s = ent.GetScriptScope();

        if (!("KirinRareLocked" in s) || !("KirinRareKind" in s) || s.KirinRareKind != "cultist")
            return;

        if ("IsCultist" in s)
            return;

        s.IsCultist <- true;
        s.WasAlive <- true;

        ent.SetModel("models/kirin_uncommon/cultist/ku_cultist.mdl");
        NetProps.SetPropInt(ent, "m_iHealth", 120);
        NetProps.SetPropInt(ent, "m_iMaxHealth", 120);
    }

    //------------------------------------------------------------
    // SMOKE CLOUD SPAWNING
    //------------------------------------------------------------
    function SpawnSmokeCloud(ent)
    {
        local pos = ent.GetOrigin();
        
        // Spawn smoke particles
        local ptc = SpawnEntityFromTable("info_particle_system", {
            origin = pos - Vector(0,0,20),
            effect_name = "smoker_smokecloud",
            cpoint1 = "!self",
            start_active = 1
        });
        DoEntFire("!self", "Kill", "", settings.smoke_duration, null, ptc);
        
        local ptc2 = SpawnEntityFromTable("info_particle_system", {
            origin = pos,
            effect_name = "smoker_smokecloud_camera",
            cpoint1 = "!self",
            start_active = 1
        });
        DoEntFire("!self", "Kill", "", settings.smoke_duration, null, ptc2);
        
        // Emit sound
        EmitAmbientSoundOn("SmokerZombie.Explode", 1.0, 350, 100, ent);
        
        // Start the smoke area effect
        local ticks = (settings.smoke_duration / settings.smoke_interval).tointeger();
        if (ticks < 1) ticks = 1;
        
        EntFire("worldspawn", "RunScriptCode",
            "DirectorScript.nanas_uncommon_cultist.SmokeAreaTick(" + pos.x + "," + pos.y + "," + pos.z + "," + ticks + ")",
            0, null);
        
        // Add to smoke areas list for tracking
        smokeAreas.append({
            pos = pos,
            spawnTime = Time(),
            duration = settings.smoke_duration
        });
    }

    //------------------------------------------------------------
    // SMOKE AREA TICK FUNCTION
    //------------------------------------------------------------
    function SmokeAreaTick(x, y, z, ticks)
    {
        local pos = Vector(x.tofloat(), y.tofloat(), z.tofloat());
        
        // Check all survivors in the area
        local survivor = null;
        while (survivor = Entities.FindByClassnameWithin(survivor, "player", pos, settings.smoke_radius))
        {
            if (survivor && survivor.IsValid())
            {
                // Check if it's a survivor (not infected)
                local zombieType = survivor.GetZombieType();
                if (zombieType == 9) // Survivor
                {
                    if (!survivor.IsDead() && !survivor.IsDying() && !survivor.IsIncapacitated())
                    {
                        // Get survivor ID for tracking
                        local survivorId = survivor.GetEntityIndex().tostring();
                        
                        // If not already tracked, store original speed and apply slowdown
                        if (!(survivorId in survivorsInSmoke))
                        {
                            // Store original movement value
                            survivorsInSmoke[survivorId] <- {
                                survivor = survivor,
                                originalSpeed = NetProps.GetPropFloat(survivor, "m_flLaggedMovementValue"),
                                smokePos = pos
                            };
                            
                            // Apply slowdown
                            NetProps.SetPropFloat(survivor, "m_flLaggedMovementValue", settings.smoke_slow_amount);
                            
                            // Play cough sound occasionally
                            if (RandomInt(1, 4) == 1) // 25% chance per tick
                            {
                                EmitSoundOn("Player.Cough", survivor);
                            }
                            // REMOVED: Spitter slime trail visual effect
                        }
                    }
                }
            }
        }
        
        // Clean up survivors who left the smoke area
        foreach(survivorId, data in survivorsInSmoke)
        {
            // Check if survivor is still valid
            if (!data.survivor || !data.survivor.IsValid())
            {
                delete survivorsInSmoke[survivorId];
                continue;
            }
            
            // Check if survivor left this specific smoke area
            if ((data.survivor.GetOrigin() - pos).Length() > settings.smoke_radius)
            {
                // Check if survivor is in ANY other smoke area
                local inAnySmoke = false;
                foreach(area in smokeAreas)
                {
                    if ((data.survivor.GetOrigin() - area.pos).Length() <= settings.smoke_radius)
                    {
                        inAnySmoke = true;
                        break;
                    }
                }
                
                // If not in any smoke area, restore original speed
                if (!inAnySmoke)
                {
                    NetProps.SetPropFloat(data.survivor, "m_flLaggedMovementValue", data.originalSpeed);
                    delete survivorsInSmoke[survivorId];
                }
            }
        }
        
        // Schedule next tick if needed
        ticks--;
        if (ticks > 0)
        {
            EntFire("worldspawn", "RunScriptCode",
                "DirectorScript.nanas_uncommon_cultist.SmokeAreaTick(" + x + "," + y + "," + z + "," + ticks + ")",
                settings.smoke_interval, null);
        }
        else
        {
            // Final cleanup for this smoke area
            CleanupSmokeArea(x, y, z);
            
            // Force restore ALL survivors' speeds after 0.5 seconds, no matter what
            EntFire("worldspawn", "RunScriptCode",
                "DirectorScript.nanas_uncommon_cultist.ForceRestoreAllSpeeds()",
                0.5, null);
        }
    }
    
    //------------------------------------------------------------
    // CLEANUP SMOKE AREA - Restore speeds for survivors in this area
    //------------------------------------------------------------
    function CleanupSmokeArea(x, y, z)
    {
        local pos = Vector(x.tofloat(), y.tofloat(), z.tofloat());
        
        // Remove from smoke areas list
        for (local i = smokeAreas.len() - 1; i >= 0; i--)
        {
            if (smokeAreas[i].pos == pos)
            {
                smokeAreas.remove(i);
                break;
            }
        }
        
        // Clean up survivors who were in this smoke area
        foreach(survivorId, data in survivorsInSmoke)
        {
            if (!data.survivor || !data.survivor.IsValid())
            {
                delete survivorsInSmoke[survivorId];
                continue;
            }
            
            // Check if survivor was in this specific smoke area
            if (data.smokePos == pos)
            {
                // Don't restore speed here - let ForceRestoreAllSpeeds handle it
                // Just mark for removal
                delete survivorsInSmoke[survivorId];
            }
        }
    }
    
    //------------------------------------------------------------
    // FORCE RESTORE ALL SPEEDS - Restores ALL survivors to normal speed
    //------------------------------------------------------------
    function ForceRestoreAllSpeeds()
    {
        // First, restore speeds for all tracked survivors
        foreach(survivorId, data in survivorsInSmoke)
        {
            if (data.survivor && data.survivor.IsValid())
            {
                NetProps.SetPropFloat(data.survivor, "m_flLaggedMovementValue", data.originalSpeed);
            }
        }
        
        // Clear the tracking table
        survivorsInSmoke.clear();
        
        // Also check ALL survivors in the game and make sure they're not slowed
        local survivor = null;
        while (survivor = Entities.FindByClassname(survivor, "player"))
        {
            if (survivor && survivor.IsValid())
            {
                local zombieType = survivor.GetZombieType();
                if (zombieType == 9) // Survivor
                {
                    // If they're still at the slowed speed, restore to normal (1.0)
                    local currentSpeed = NetProps.GetPropFloat(survivor, "m_flLaggedMovementValue");
                    if (currentSpeed == settings.smoke_slow_amount)
                    {
                        NetProps.SetPropFloat(survivor, "m_flLaggedMovementValue", 1.0);
                    }
                }
            }
        }
    }
}

//------------------------------------------------------------
DirectorScript.nanas_uncommon_cultist <- nanas_uncommon_cultist;
__CollectGameEventCallbacks(nanas_uncommon_cultist);
try { nanas_uncommon_cultist.LoadSettings(); } catch (e) {}
