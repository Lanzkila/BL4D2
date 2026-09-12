nanas_corpse_eater <-
{
	settings =
	{
        source_model_only = 1,
		corpse_eater_chance = 10, 
		bleed_amount = 10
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
			local lines = split(file, "\n");
			foreach (line in lines)
			{
				line = strip(line);
				if (line == "" || line.find("//") == 0) continue;

				local parts = split(line, "=");
				if (parts.len() == 2)
				{
					local key = strip(parts[0]);
					local val = strip(parts[1]);

					if (key in settings)
					{
						if (val.find(".") != null)
							settings[key] = val.tofloat();
						else
							settings[key] = val.tointeger();
					}
				}
			}
			printl("[corpse_eater] Settings loaded");
		}
		else
		{
			SaveSettings();
		}
	}

	function SaveSettings()
	{
		local path = "kirin_uncommon_population/settings.cfg";
		local content = "";
		foreach (key, val in settings)
			content += key + " = " + val.tostring() + "\n";
		StringToFile(path, content);
	}

	//------------------------------------------------------------
	// ROUND START
	//------------------------------------------------------------
	function OnGameEvent_round_start(params)
	{
		LoadSettings();
		// RareSafe v2: the single central controller owns all population rolls.
	}

	//------------------------------------------------------------
	// REGULAR COMMON CHECK (EXCLUDES UNCOMMONS)
	//------------------------------------------------------------
	function IsRegularCommon(common)
	{
		local mdl = common.GetModelName();
		if (!mdl) return false;

		mdl = mdl.tolower();

        // Kirin: use one normal common model as this uncommon's source slot.
        if (settings.source_model_only == 1 && mdl != "models/infected/common_male_biker.mdl") return false;

		if (mdl.find("riot")   != null) return false;
		if (mdl.find("hazmat") != null) return false;
		if (mdl.find("mud")    != null) return false;
		if (mdl.find("clown")  != null) return false;
		if (mdl.find("ceda")   != null) return false;
		if (mdl.find("roadcrew") != null) return false;
	    if (mdl.find("fallen")   != null) return false;
		if (mdl.find("jimmy")   != null) return false;

		return true;
	}

	//------------------------------------------------------------
	// MAIN SCAN (CALLED BY logic_timer)
	//------------------------------------------------------------
	function ScanCommons()
	{
		local common = null;

		while (common = Entities.FindByClassname(common, "infected"))
		{
			if (!common || common.GetHealth() <= 0)
				continue;

			if (!IsRegularCommon(common))
				continue;

			if (!common.ValidateScriptScope())
				continue;

			local scope = common.GetScriptScope();

			// one roll per common
			if ("CorpseEaterChecked" in scope)
				continue;

			scope.CorpseEaterChecked <- 1;

			if (RandomInt(1, settings.corpse_eater_chance) == 1)
			{
				DelayedConvertCorpse_Eater(common.GetEntityIndex());
			}
		}
	}

	//------------------------------------------------------------
	// CONVERSION
	//------------------------------------------------------------
	function DelayedConvertCorpse_Eater(ent_idx)
	{
		local common = EntIndexToHScript(ent_idx);
		if (!common || common.GetClassname() != "infected" || common.GetHealth() <= 0)
			return;

		common.ValidateScriptScope();
		local scope = common.GetScriptScope();

		if (!("KirinRareLocked" in scope) || !("KirinRareKind" in scope) || scope.KirinRareKind != "corpse_eater")
			return;

		if ("IsCorpse_Eater" in scope)
			return;

		scope.IsCorpse_Eater <- 1;

		// model
		common.SetModel("models/kirin_uncommon/corpse_eater/ku_corpse_eater.mdl");

		// health (netprops so it sticks)
		local hp = 100;
		NetProps.SetPropInt(common, "m_iMaxHealth", hp);
		NetProps.SetPropInt(common, "m_iHealth", hp);

		NetProps.SetPropInt(
			common,
			"m_fFlags",
			NetProps.GetPropInt(common, "m_fFlags") & ~256
		);

		NetProps.SetPropIntArray(common,
			"m_NetGestureSequence",
			common.LookupSequence("ACT_RUN"), 6);
		NetProps.SetPropIntArray(common,
			"m_NetGestureActivity",
			common.LookupActivity("ACT_RUN"), 6);
		NetProps.SetPropFloatArray(common,
			"m_NetGestureStartTime",
			Time(), 6);
	}

	//------------------------------------------------------------
	// BLEED MECHANIC
	//------------------------------------------------------------
	function OnGameEvent_player_hurt(params)
	{
		local victim = null;
		if ("userid" in params)
			victim = GetPlayerFromUserID(params.userid);

		if (!victim || !victim.IsSurvivor())
			return;

		local attacker = null;
		if ("attackerentid" in params)
			attacker = EntIndexToHScript(params.attackerentid);

		if (!attacker || attacker.GetClassname() != "infected")
			return;

		try { attacker.ValidateScriptScope(); } catch (e) {}
		local scope = attacker.GetScriptScope();

		if (!scope || !("IsCorpse_Eater" in scope))
			return;

		local bleed = settings.bleed_amount;
		local curHealth = victim.GetHealth();

		if (curHealth > bleed)
		{
			victim.SetHealth(curHealth - bleed);

			local curBuf = 0;
			try { curBuf = victim.GetHealthBuffer(); }
			catch (e) { curBuf = NetProps.GetPropFloat(victim, "m_healthBuffer"); }

			try { victim.SetHealthBuffer(curBuf + bleed); }
			catch (e) { NetProps.SetPropFloat(victim, "m_healthBuffer", curBuf + bleed); }
		}
		else
		{
			victim.TakeDamage(curHealth, 0, attacker);
		}
	}
}

//------------------------------------------------------------
// REGISTER
//------------------------------------------------------------
DirectorScript.nanas_corpse_eater <- nanas_corpse_eater;
__CollectGameEventCallbacks(nanas_corpse_eater);
try { nanas_corpse_eater.LoadSettings(); } catch (e) {}
