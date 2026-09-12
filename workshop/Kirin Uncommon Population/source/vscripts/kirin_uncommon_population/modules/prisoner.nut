nanas_prisoner <-
{
	settings =
	{
        source_model_only = 1,
		prisoner_chance = 10,
		disarm_chance   = 33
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
			printl("[prisoner] Settings loaded");
		}
		else SaveSettings();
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
	// REGULAR COMMON CHECK (UNCOMMON FILTER ONLY)
	//------------------------------------------------------------
	function IsRegularCommon(common)
	{
		local mdl = common.GetModelName();
		if (!mdl) return false;

		mdl = mdl.tolower();

        // Kirin: use one normal common model as this uncommon's source slot.
        if (settings.source_model_only == 1 && mdl != "models/infected/common_male_tshirt_cargos.mdl") return false;

		if (mdl.find("riot")     != null) return false;
		if (mdl.find("hazmat")   != null) return false;
		if (mdl.find("mud")      != null) return false;
		if (mdl.find("clown")    != null) return false;
		if (mdl.find("ceda")     != null) return false;
		if (mdl.find("roadcrew") != null) return false;
		if (mdl.find("fallen")   != null) return false;
		if (mdl.find("jimmy")    != null) return false;

		return true;
	}

	//------------------------------------------------------------
	// MAIN SCAN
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

			if ("PrisonerChecked" in scope)
				continue;

			scope.PrisonerChecked <- 1;

			if (RandomInt(1, settings.prisoner_chance) == 1)
			{
				EntFire(
					"worldspawn",
					"RunScriptCode",
					"DirectorScript.nanas_prisoner.DelayedConvertPrisoner(" + common.GetEntityIndex() + ")",
					0.2,
					null
				);
			}
		}
	}

	//------------------------------------------------------------
	// DELAYED CONVERSION (CORPSE EATER SAFE)
	//------------------------------------------------------------
	function DelayedConvertPrisoner(ent_idx)
	{
		local common = EntIndexToHScript(ent_idx);
		if (!common || common.GetHealth() <= 0)
			return;

		local mdl = common.GetModelName();
        if (mdl.find("corpseeater") != null || mdl.find("rat") != null || mdl.find("blood") != null)
			return;

		common.ValidateScriptScope();
		local scope = common.GetScriptScope();

		if (!("KirinRareLocked" in scope) || !("KirinRareKind" in scope) || scope.KirinRareKind != "prisoner")
			return;

		if ("IsPrisoner" in scope)
			return;

		scope.IsPrisoner <- 1;

		common.SetModel("models/kirin_uncommon/prisoner/ku_prisoner.mdl");

		local hp = 100;
		NetProps.SetPropInt(common, "m_iMaxHealth", hp);
		NetProps.SetPropInt(common, "m_iHealth", hp);

		NetProps.SetPropInt(common,
			"m_fFlags",
			NetProps.GetPropInt(common, "m_fFlags") & ~256);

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
	// DISARM MECHANIC
	//------------------------------------------------------------
	function OnGameEvent_player_hurt(event)
	{
		local victim = null;
		if ("userid" in event)
			victim = GetPlayerFromUserID(event.userid);

		if (!victim || !victim.IsSurvivor())
			return;

		local attacker = null;
		if ("attackerentid" in event)
			attacker = EntIndexToHScript(event.attackerentid);

		if (!attacker || attacker.GetClassname() != "infected")
			return;

		try { attacker.ValidateScriptScope(); } catch (e) {}
		local scope = attacker.GetScriptScope();

		if (!scope || !("IsPrisoner" in scope))
			return;

		if (RandomInt(1, 100) > settings.disarm_chance)
			return;

		local inv = {};
		GetInvTable(victim, inv);

		if ("slot0" in inv && inv.slot0)
		{
			victim.DropItem(inv.slot0.GetClassname());
		}
	}
}

//------------------------------------------------------------
// REGISTER
//------------------------------------------------------------
DirectorScript.nanas_prisoner <- nanas_prisoner;
__CollectGameEventCallbacks(nanas_prisoner);
try { nanas_prisoner.LoadSettings(); } catch (e) {}
