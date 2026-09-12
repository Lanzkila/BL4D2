nanas_scientist <- 
{
    settings =
    {
        source_model_only = 1,
        scientist_chance = 12,        // 1 in X commons become scientists
        acid_chance  = 4,             // 1 in X hits apply acid
        bile_jar_drop_chance = 5,     // 1 in X chance to drop bile jar on death
        acid_cooldown = 5             // Cooldown in seconds between acid attacks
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
            {
                if (k == "acid_cooldown" || k.find("chance") != null)
                    settings[k] = v.tointeger();
                else
                    settings[k] = v.tointeger();
            }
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
    // THINK LOOP - LIKE SEWER WORKER SCRIPT
    //------------------------------------------------------------
    function Think()
    {
        local ent = null;
        while (ent = Entities.FindByClassname(ent, "infected"))
        {
            if (!ent || ent.GetHealth() <= 0) continue;

            ent.ValidateScriptScope();
            local s = ent.GetScriptScope();

            // SEWER WORKER FIX: Only check each common once
            if ("CheckedScientist" in s) continue;
            s.CheckedScientist <- true;

            if (RandomInt(1, settings.scientist_chance) == 1)
            {
                EntFire(
                    "worldspawn",
                    "RunScriptCode",
                    "DirectorScript.nanas_scientist.ConvertDelayed(" + ent.GetEntityIndex() + ")",
                    0.8,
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
        if (settings.source_model_only == 1 && mdl != "models/infected/common_male_polo_jeans.mdl") return;

        // compatibility with other mods - same exclusions as sewer worker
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


        ent.ValidateScriptScope();
        local s = ent.GetScriptScope();

        if (!("KirinRareLocked" in s) || !("KirinRareKind" in s) || s.KirinRareKind != "scientist")
            return;

        if ("Isscientist" in s) return;

        s.Isscientist <- true;
        
        // Initialize last acid attack time
        s.last_acid_time <- 0;

        // Convert to scientist model
        ent.SetModel("models/kirin_uncommon/scientist/ku_scientist.mdl");
        NetProps.SetPropInt(ent, "m_iHealth", 60);
        NetProps.SetPropInt(ent, "m_iMaxHealth", 60);
    }

    //------------------------------------------------------------
    // ACID ON HIT (WITH COOLDOWN)
    //------------------------------------------------------------
    function OnGameEvent_player_hurt(params)
    {
        local victim = null;
        local atk = null;
        try
        {
            victim = ("userid" in params) ? GetPlayerFromUserID(params.userid) : null;
            atk = ("attackerentid" in params) ? EntIndexToHScript(params.attackerentid) : null;
            if (!victim || !victim.IsValid() || !atk || !atk.IsValid()) return;
            if (!victim.IsSurvivor() || atk.GetClassname() != "infected" || atk.GetHealth() <= 0) return;
            if (!atk.ValidateScriptScope()) return;
        }
        catch (e) { return; }

        local s = atk.GetScriptScope();

        if (!("Isscientist" in s)) return;
        
        // Get current time
        local current_time = Time();
        
        // Check cooldown
        if (current_time < s.last_acid_time + settings.acid_cooldown)
            return;

        // Check chance
        if (RandomInt(1, settings.acid_chance) != 1)
            return;

        // Update last acid attack time
        s.last_acid_time <- current_time;

        // Create acid spit at victim's position
        DropAcid(victim.GetOrigin() + Vector(0,0,10));
    }

    //------------------------------------------------------------
    // BILE JAR DROP ON DEATH
    //------------------------------------------------------------
    function DropBileJar(position)
    {
        if (settings.bile_jar_drop_chance <= 0)
            return;

        if (RandomInt(1, settings.bile_jar_drop_chance) != 1)
            return;

        // Spawn bile jar at position
        SpawnEntityFromTable("weapon_vomitjar",
        {
            origin = position + Vector(0,0,60)
        });
    }

    //------------------------------------------------------------
    // ACID ON DEATH
    //------------------------------------------------------------
    function OnGameEvent_player_death(params)
    {
        // Skip player deaths
        if ("userid" in params) return;

        local victim = null;
        try
        {
            victim = ("entityid" in params) ? EntIndexToHScript(params.entityid) : null;
            if (!victim || !victim.IsValid() || victim.GetClassname() != "infected") return;
            if (!victim.ValidateScriptScope()) return;
        }
        catch (e) { return; }

        local s = victim.GetScriptScope();
        
        if (!("Isscientist" in s)) return;
        
        // Create acid pool where scientist died
        DropAcid(victim.GetOrigin() + Vector(0,0,10));
        
        // Chance to drop bile jar
        DropBileJar(victim.GetOrigin());
    }
    
    //------------------------------------------------------------
    // ACID FUNCTION
    //------------------------------------------------------------
    function DropAcid(position)
    {
        // Create acid pool particle effect
        local ptc = SpawnEntityFromTable("info_particle_system", 
        {
            origin = position,
            effect_name = "spitter_areaofdenial",
            start_active = 1
        });
        
        if (ptc != null) DoEntFire("!self", "Kill", "", 3.0, null, ptc);
        
        // Play acid sound
        local snd = SpawnEntityFromTable("ambient_generic",
        {
            origin = position,
            message = "player/spitter/swarm/spitter_acid_loop_0" + RandomInt(1,2) + ".wav",
            health = 10,
            pitch = 100,
            pitchstart = 100,
            spawnflags = 16,
            radius = 1250
        });
        
        if (snd == null) return;
        EmitAmbientSoundOn("Blood.Splat", 10.0, 350, 100, snd);
        EmitAmbientSoundOn("PipeBomb.WetDebris", 10.0, 350, 100, snd);
        DoEntFire("!self", "PlaySound", "", 0.0, null, snd);
        
        // Start acid damage timer
        acidTimer(Time(), position.x, position.y, position.z, snd.GetEntityIndex());
    }
    
    function acidTimer(startTime, x, y, z, s)
    {
        local t = Time();
        local snd = null;
        try { snd = EntIndexToHScript(s); } catch (e) {}
        
        if(t > startTime + 7)
        {
            // Fade out and clean up
            if (snd && snd.IsValid())
            {
                EmitAmbientSoundOn("SpitterZombie.Acid.fadeout", 10.0, 350, 100, snd);
                DoEntFire("!self", "Volume", "0", 0.0, null, snd);
                DoEntFire("!self", "StopSound", "", 0.0, null, snd);
                DoEntFire("!self", "Kill", "", 0.1, null, snd);
            }
            return;
        }
        
        // Calculate acid damage based on time
        local dmg = calculateAcidDamage(t - startTime);
        if(dmg > 0)
        {
            // Apply damage to nearby survivors
            local player = null;
            while(player = Entities.FindByClassname(player, "player"))
            {
                if(player && player.IsValid() && player.IsSurvivor() && !player.IsDead() && !player.IsDying())
                {
                    local dist = (player.GetOrigin() - Vector(x, y, z)).Length();
                    if(dist < 75)
                    {
                        // Apply damage
                        player.TakeDamage(dmg, 263168, null);
                        
                        // Play acid hit sound
                        EmitSoundOnClient("PlayerZombie.AttackHit", player);
                        
                        // Also play pain sound occasionally
                        if(RandomInt(1, 3) == 1)
                        {
                            EmitSoundOnClient("Player.Pain", player);
                        }
                    }
                }
            }
        }
        
        // Continue timer - use worldspawn to run the script
        EntFire("worldspawn", "RunScriptCode", 
            "DirectorScript.nanas_scientist.acidTimer(" + startTime + "," + x + "," + y + "," + z + "," + s + ")", 
            0.25, null);
    }
    
    function calculateAcidDamage(t)
    {
        // Same damage curve as original script
        if(t < 1.4)
            return (0.5 * t * t);
        else if(t < 4)
            return (1.97 * t) - 1.91;
        else if(t < 5)
            return 6;
        else if(t < 7)  // Only damage for 7 seconds
            return (-2.27 * t) + 17.35;
        else
            return 0;
    }
}

//------------------------------------------------------------
DirectorScript.nanas_scientist <- nanas_scientist;
__CollectGameEventCallbacks(nanas_scientist);
try { nanas_scientist.LoadSettings(); } catch (e) {}
