::CWShoveGlitchFix <- {
	OnGameEvent_entity_shoved = function(params) {
		local victim = EntIndexToHScript(params.entityid);
		if("GetClassname" in victim && (victim.GetClassname() == "infected" || victim.GetClassname() == "witch")) {
			local sequenceName = victim.GetSequenceName(victim.GetSequence()).tolower();
			if(sequenceName.find("shoved") != null) {
				NetProps.SetPropFloat(victim, "m_sequenceStartTime", Time());
			}
		}
	},
}
__CollectGameEventCallbacks(::CWShoveGlitchFix);
/*==================================================================================
::CWShoveGlitchFix <- {
	OnGameEvent_entity_shoved = function(params) {
		local victim = EntIndexToHScript(params.entityid);
		if("GetClassname" in victim && (victim.GetClassname() == "infected" || victim.GetClassname() == "witch")) {
			local sequenceName = victim.GetSequenceName(victim.GetSequence()).tolower();
			if(sequenceName.find("shoved") != null) {
				victim.SetSequence(1);
				local strValue = format(@"
					::CWShoveGlitchFix.CheckShove(GetPlayerFromUserID(%d), EntIndexToHScript(%d));
				", params.attacker, params.entityid);
				DoEntFire("!self", "RunScriptCode", strValue, 0.03, null, victim);
			}
		}
	},
	CheckShove = function(attacker, victim) {
		if(attacker.IsValid() && victim.IsValid() && NetProps.GetPropInt(victim, "m_lifeState") == 0) {
			local sequenceName = victim.GetSequenceName(victim.GetSequence()).tolower();
			if(sequenceName.find("shoved") == null) {
				if(victim.GetClassname() == "infected") {
					victim.TakeDamage(0.0, (1 << 25), attacker);
				} else {
					local maxHealth = victim.GetMaxHealth();
					local health = victim.GetHealth();
					//printl("maxHealth1: "+ maxHealth);
					//printl("health1: "+ health);
					local damage = (maxHealth/5).tointeger();
					victim.SetMaxHealth(maxHealth + damage);
					victim.SetHealth(health + damage);
					victim.TakeDamage(damage, (1 << 6), attacker);
					victim.SetMaxHealth(maxHealth);
				}
			}
		}
	},
}
__CollectGameEventCallbacks(::CWShoveGlitchFix);
男Shoved_Backward_04j
女Shoved_Backward_03
==================================================================================*/