printl("witch still gets her brain fucking ejected out her skull holy SHIET, but extended")

// KIRIN FIX:
// Precache once when this script is included.
// Do NOT wait for OnGameEvent_round_start, because that is already gameplay time.
if (!("ChCh_CrownAssetsPrecached" in getroottable()))
{
    ::ChCh_CrownAssetsPrecached <- true;

    if (!IsModelPrecached("models/infected/crowned_witch.mdl"))
    {
        PrecacheModel("models/infected/crowned_witch.mdl");
    }

    if (!IsModelPrecached("models/infected/witch_bride_crown.mdl"))
    {
        PrecacheModel("models/infected/witch_bride_crown.mdl");
    }

    for (local index = 1; index <= 8; index++)
    {
        local soundPath = "npc/infected/gore/bullets/bullet_impact_0" + index + ".wav";

        // Original script had this condition reversed:
        // it precached only when the sound was ALREADY precached.
        if (!IsSoundPrecached(soundPath))
        {
            PrecacheSound(soundPath);
        }
    }
}

ChCh_WitchCrownModel <-
{
    function OnGameEvent_witch_killed( params )
	{
		if (!("witchid" in params) || !params.witchid)
			return

		local witch = EntIndexToHScript(params.witchid)
		if (!witch)
			return

		// Solo crown real
		if (params.oneshot && witch.GetContext("ChCh_HasTakenHeadDamage") == "Yup")
		{
			// Guardar estado visual previo
			local prevAnim = witch.GetSequence()
			local prevSkin = NetProps.GetPropInt(witch, "m_nSkin")
			local prevBody = NetProps.GetPropInt(witch, "m_nBody")

			// DEBUG
			printl("[WITCH CROWN DEBUG] Body=" + prevBody + " Skin=" + prevSkin + " Anim=" + prevAnim)

			// Posición cabeza
			local headBone = witch.LookupBone("ValveBiped.Bip01_Head1")
			local bonepos  = (headBone != -1) ? witch.GetBoneOrigin(headBone) : witch.GetOrigin()

			// Cambiar modelo
			if ("bride" in params && params.bride)
				witch.SetModel("models/infected/witch_bride_crown.mdl")
			else
				witch.SetModel("models/infected/crowned_witch.mdl")

			// Restaurar bodygroups + skin + animación
			NetProps.SetPropInt(witch, "m_nBody", prevBody)
			NetProps.SetPropInt(witch, "m_nSkin", prevSkin)
			witch.SetSequence(prevAnim)

			// FX sangre
			local headbits = SpawnEntityFromTable(
				"info_particle_system",
				{
					origin = bonepos,
					angles = "0 0 0",
					effect_name = "blood_impact_headshot_01b",
					start_active = 1,
					flag_as_weather = 0
				}
			)

			EntFire("!activator", "Kill", "", 2, headbits)

			// Sonido gore
			EmitAmbientSoundOn(
				"npc/infected/gore/bullets/bullet_impact_0" + RandomInt(1,8).tostring() + ".wav",
				1,
				100,
				RandomInt(95,105),
				witch
			)
		}
	}

    function OnGameEvent_infected_hurt( params )
    {
        if("entityid" in params && "hitgroup" in params)
        {
            if(params.entityid)
            {
    			local witch = EntIndexToHScript(params.entityid)

				if(witch.GetClassname() == "witch")
				{
                    if(params.hitgroup == 1)
				    {
				    	witch.SetContext("ChCh_HasTakenHeadDamage", "Yup", -1)
				    }
				}
            }
        }
    }
}

__CollectGameEventCallbacks(ChCh_WitchCrownModel);