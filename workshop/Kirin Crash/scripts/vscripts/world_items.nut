// Squirrel
// World-Class Items
// Kirin Menu master gate. OFF means no weapon replacement and no WCI abilities.
KirinWCIEnabled <- false;

g_aWorldItems <- [];
g_aKirinWCIReplacedSpawns <- [];
g_aWorldProtectionUsers <- [];
g_aLonginusTargets <- [];
g_iWorldItemsAmount <- 0;
g_bFEOUsed <- false;
g_bAMUsed <- false;
g_tOuroborosAbility <- {
	hOwner = null
	flDuration = null
};

g_hBotOwner <- array(MAXCLIENTS + 1, null);

g_sWorldItems <-
[
	"Hygieia's Chalice"
	"Five Elements Overcoming"
	"Ginnungagap"
	"Longinus"
	"Caloric Stone"
	"Billion Blades"
	"Ouroboros"
	"Avarice and Generosity"
	"Downfall of Castle and Country"
	"Ahura Mazda"
	"Depiction of Nature and Society"
]

g_sWorldItemsBase <- g_sWorldItems.slice(0);

cvar("z_speed", 250);

function IsPointBetweenVectors(vec, vec1, vec2) // an original function in the sm_utilities file
{
    if (NumBetween(vec1.x, vec2.x, vec.x) && NumBetween(vec1.y, vec2.y, vec.y) && NumBetween(vec1.z, vec2.z, vec.z)) return true;
    return false;
}

function NumBetween(a, b, num)
{
    return (b > a ? num > a && num < b : num > b && num < a);
}

function Boom(vecOrigin, hInflictor)
{
	local hExplosive = SpawnEntityFromTable("prop_physics", {
		model = "models/props_junk/propanecanister001a.mdl"
		targetname = "inflictor_" + hInflictor.GetPlayerUserId()
		minhealthdmg = (1 << 30)
		spawnflags = (1 << 9)
		disableshadows = 1
		rendermode = 6
	});
	NetProps.SetPropInt(hExplosive, "m_fEffects", 32);
	NetProps.SetPropInt(hExplosive, "m_CollisionGroup", 1);
	CreateTimer(0.01, function(vecOrigin, hExplosive, hInflictor){
		if (hInflictor.IsValid())
		{
			hExplosive.SetOrigin(vecOrigin);
			CEntity(hExplosive).Hurt((1 << 30), DMG_GENERIC, hInflictor);
		}
		else
		{
			hExplosive.Kill();
		}
	}, vecOrigin, hExplosive, hInflictor);
}

function Blade(hPlayer, vecOrigin, flDamage, vecSoundOrigin, bEmitSound)
{
	CreateTimer((DoTraceLine(vecOrigin, Vector(0, 0, -1), eTrace.Type_Pos, eTrace.Distance, eTrace.Mask_Shot) - vecOrigin).Length()/5000.0, function(hPlayer, vecOrigin, flDamage, vecSoundOrigin, bEmitSound){
		if (hPlayer.IsValid())
		{
			local sClass;
			local bHitTarget = false;
			local hEntity = DoTraceLine(vecOrigin, Vector(0, 0, -1), eTrace.Type_Hit, eTrace.Distance, eTrace.Mask_Shot);
			local vecTrace = DoTraceLine(vecOrigin, Vector(0, 0, -1), eTrace.Type_Pos, eTrace.Distance, eTrace.Mask_Shot);
			if (bEmitSound) EmitSound(vecSoundOrigin, "FX_RicochetSound.Ricochet");
			if (hEntity != null)
			{
				sClass = hEntity.GetClassname();
				if (sClass == "player" || sClass == "infected" || sClass == "witch" || sClass == "prop_physics")
				{
					if (sClass == "prop_physics") AcceptEntityInput(hEntity, "Break", "", 0.0, hPlayer);
					else if (!IsWorldProtectionUser(hEntity) && hEntity.GetHealth() > 0)
					{
						CEntity(hEntity).Hurt(flDamage, sClass == "infected" ? DMG_STUMBLE : DMG_BLAST, hPlayer);
						if (sClass == "player" || sClass == "infected" || sClass == "witch")
						{
							if (hEntity.IsPlayer()) hEntity.Stagger(Vector());
							local hParticle = SpawnEntityFromTable("info_particle_system", {
								origin = hEntity.GetOrigin() + Vector(0, 0, 47)
								angles = Vector(0, RandomFloat(0.0, 360.0), 0)
								effect_name = "blood_gib_1"
								start_active = 1
							});
							AcceptEntityInput(hParticle, "Kill", "", 0.034);
							EmitSoundOn("Zombie.BulletImpact", hEntity);
						}
						bHitTarget = true;
					}
				}
			}
			if (!bHitTarget)
			{
				local flTakeDamage; hEntity = null;
				while (hEntity = Entities.FindInSphere(hEntity, vecTrace, 50.0))
				{
					sClass = hEntity.GetClassname();
					if (sClass == "player" || sClass == "infected" || sClass == "witch" || sClass == "prop_physics")
					{
						if (sClass == "prop_physics") AcceptEntityInput(hEntity, "Break", "", 0.0, hPlayer);
						else if (!IsWorldProtectionUser(hEntity) && hEntity.GetHealth() > 0)
						{
							flTakeDamage = flDamage - ((hEntity.GetOrigin() - vecTrace).LengthSqr()/2500.0) * flDamage;
							CEntity(hEntity).Hurt(flTakeDamage, sClass == "infected" ? DMG_STUMBLE : DMG_BLAST, hPlayer);
							if (flTakeDamage >= 1)
							{
								if (sClass == "player" || sClass == "infected" || sClass == "witch")
								{
									if (hEntity.IsPlayer()) hEntity.Stagger(Vector());
									local hParticle = SpawnEntityFromTable("info_particle_system", {
										origin = hEntity.GetOrigin() + Vector(0, 0, 47)
										angles = Vector(0, RandomFloat(0.0, 360.0), 0)
										effect_name = "blood_gib_1"
										start_active = 1
									});
									AcceptEntityInput(hParticle, "Kill", "", 0.034);
									EmitSoundOn("Zombie.BulletImpact", hEntity);
								}
							}
						}
					}
				}
				local hParticle = SpawnEntityFromTable("info_particle_system", {origin = vecTrace, effect_name = "impact_rock", start_active = 1});
				AcceptEntityInput(hParticle, "Kill", "", 0.034);
			}
		}
	}, hPlayer, vecOrigin, flDamage, vecSoundOrigin, bEmitSound);
}

function BillionBlades(hPlayer, flStartDistance, flEndDistance, iPoints, iBladesPerPoint)
{
	local flTime = 0.2;
	local bEmitSound = true;
	local vecOrigin, vecDirection, dist, dir;
	local vecStartOrigin = DoTraceLine(hPlayer.EyePosition(), Vector(0, 0, 1), eTrace.Type_Pos, eTrace.Distance, eTrace.Mask_Shot, hPlayer) - Vector(0, 0, 10);
	local flDeltaDistance = (flEndDistance - flStartDistance) / iPoints;
	local flAngleDelta = 2*PI / iBladesPerPoint;
	local flAngleRotation = 0;
	local vecSoundOrigin = hPlayer.GetOrigin();
	for (dist = flStartDistance; dist < flEndDistance; dist += flDeltaDistance)
	{
		for (dir = 0; dir < 2*PI; dir += flAngleDelta)
		{
			vecDirection = Vector(cos(dir + flAngleRotation), sin(dir + flAngleRotation), 0);
			if ((vecStartOrigin - DoTraceLine(vecStartOrigin, vecDirection, eTrace.Type_Pos, dist, eTrace.Mask_Shot)).LengthSqr() >= dist * dist - 10)
			{
				vecOrigin = vecStartOrigin + vecDirection * dist;
				CreateTimer(flTime, Blade, hPlayer, vecOrigin, 150, vecSoundOrigin, bEmitSound);
				if (bEmitSound) bEmitSound = false;
			}
		}
		bEmitSound = true;
		flAngleRotation += 0.0872665; // PI/36, 5 deg
		flTime += 0.05;
	}
}

function Ginnungagap(hPlayer, flStartDistance, flEndDistance, iPoints, iBoomsPerPoint)
{
	local iCount = 0;
	local flTime = 0.25;
	local vecOrigin, flAngleDelta, dist, dir;
	local vecAngles = QAngle(Math.DegToRad(hPlayer.EyeAngles().x), Math.DegToRad(hPlayer.EyeAngles().y), 0);
	local flDeltaDistance = (flEndDistance - flStartDistance) / iPoints;
	while (vecAngles.y < 0) vecAngles.y += 2*PI;
	local flStartAngle = vecAngles.y + (2*PI - PI/4);
	local flEndAngle = vecAngles.y + (2*PI + PI/4);
	local flAngleDifference = flEndAngle - flStartAngle;
	local flAngleDelta = flAngleDifference / (iBoomsPerPoint - 1);
	for (dist = flStartDistance; dist < flEndDistance; dist += flDeltaDistance)
	{
		for (dir = flStartAngle; dir < flEndAngle + flStartAngle/10000.0; dir += flAngleDelta)
		{
			vecOrigin = hPlayer.EyePosition() + Vector(cos(vecAngles.x) * cos(dir), cos(vecAngles.x) * sin(dir), sin(-vecAngles.x)) * dist;
			CreateTimer(flTime, Boom, vecOrigin, hPlayer);
		}
		if (iCount % 2 == 0) iBoomsPerPoint++;
		flAngleDelta = flAngleDifference / (iBoomsPerPoint - 1);
		flTime += 0.2;
		iCount++;
	}
}

function RemoveProjectile(hProjectile)
{
	local hParticle = SpawnEntityFromTable("info_particle_system", {
		origin = hProjectile.GetOrigin()
		effect_name = "electrical_arc_01_cp0"
		start_active = 1
	});
	EmitSoundOn("ambient.electrical_random_zap_3", hParticle);
	AcceptEntityInput(hParticle, "Kill", "", 1.0);
	hProjectile.Kill();
}

function IsWorldProtectionUser(hPlayer)
{
	if (g_aWorldProtectionUsers.find(hPlayer) != null) return true;
	return false;
}

function ReloadWorldItem(hWorldItem, tWorldItem, flReloadTime)
{
	CreateTimer(flReloadTime, function(hWorldItem, tWorldItem){
		if (hWorldItem.IsValid())
		{
			local sMsg = "[WCI] " + tWorldItem["sClass"] + " has been reloaded";
			if (tWorldItem["hOwner"] != null) sMsg += format(" (Owner: %s)", tWorldItem["hOwner"].GetPlayerName());
			tWorldItem["bCanBeUsed"] = true;
			SayMsg(sMsg);
		}
	}, hWorldItem, tWorldItem);
	tWorldItem["bCanBeUsed"] = false;
}

function NotifyActionWorldItem(hWorldItem, tWorldItem, flNextNotifyTime, bIsTaken)
{
	if (tWorldItem["bNotifications"])
	{
		sayf("[WCI] %s %s %s", tWorldItem["hOwner"].GetPlayerName(), bIsTaken ? "took" : "dropped", tWorldItem["sClass"]);
		CreateTimer(flNextNotifyTime, function(hWorldItem, tWorldItem){
			if (hWorldItem.IsValid()) tWorldItem["bNotifications"] = true;
		}, hWorldItem, tWorldItem);
		tWorldItem["bNotifications"] = false;
	}
}

function ApplyWorldItemScriptScope(hWorldItem, tWorldItem, sWorldItem)
{
	switch (sWorldItem)
	{
		case "Billion Blades":
		{
			tWorldItem["bCanBeUsed"] <- true;
			break;
		}
		case "Ginnungagap":
		{
			tWorldItem["bCanBeUsed"] <- true;
			tWorldItem["flLastTimeUse"] <- 0.0;
			break;
		}
		case "Hygieia's Chalice":
		{
			tWorldItem["flNextThinkTime"] <- 0.0;
			tWorldItem["flAbilityDuration"] <- 0.0;
			tWorldItem["bCanBeUsed"] <- true;
			tWorldItem["hTarget"] <- null;
			break;
		}
		case "Avarice and Generosity":
		{
			tWorldItem["flNextThinkTime"] <- 0.0;
			tWorldItem["iHealthPoints"] <- 0;
			break;
		}
		case "Downfall of Castle and Country":
		{
			tWorldItem["flNextThinkTime"] <- 0.0;
			tWorldItem["bCanBeUsed"] <- true;
			tWorldItem["hTargetOwner"] <- null;
			tWorldItem["hTarget"] <- null;
			break;
		}
		case "Depiction of Nature and Society":
		{
			tWorldItem["flLastTimeUse"] <- 0.0;
			tWorldItem["bCanBeUsed"] <- true;
			tWorldItem["vecOrigin"] <- null;
			tWorldItem["aTargets"] <- [];
			break;
		}
	}
	CEntity(hWorldItem).SetScriptScopeVar("world_item", tWorldItem);
}

function ReplaceWeaponToWorldItem(hWeapon, sSpecifiedClass)
{
	if (g_sWorldItems.len() == 0 || hWeapon == null) return null;
	local idx = RandomInt(0, g_sWorldItems.len() - 1);
	local sWorldItem = g_sWorldItems[idx];
	local sClass = hWeapon.GetClassname();
	local tWorldItem = {
		sClass = sWorldItem
		hOwner = null
		bNotifications = true
	};
	local hWorldItem = SpawnEntityFromTable(sSpecifiedClass != null ? sSpecifiedClass : (sClass.find("_spawn") != null ? sClass.slice(0, -6) : sClass), {
		angles = split(hWeapon.GetAngles().ToKVString(), ")")[0]
		origin = hWeapon.GetOrigin()
		rendercolor = "0 0 0"
		count = 1
	});
	ApplyWorldItemScriptScope(hWorldItem, tWorldItem, sWorldItem);
	g_aWorldItems.append(hWorldItem);
	g_sWorldItems.remove(idx);
	g_iWorldItemsAmount++;
	g_aKirinWCIReplacedSpawns.append({
		classname = sClass,
		origin = hWeapon.GetOrigin(),
		angles = hWeapon.GetAngles(),
		spawnflags = NetProps.GetPropInt(hWeapon, "m_spawnflags"),
		count = NetProps.GetPropInt(hWeapon, "m_itemCount")
	});
	hWeapon.Kill();
	return hWorldItem;
}

function WorldItemAbility(hPlayer, hWorldItem, bButtonPressed)
{
	local tWorldItem = CEntity(hWorldItem).GetScriptScopeVar("world_item");
	switch (tWorldItem["sClass"])
	{
		case "Hygieia's Chalice":
		{
			if (bButtonPressed)
			{
				if (tWorldItem["bCanBeUsed"])
				{
					tWorldItem["hTarget"] = hPlayer;
					tWorldItem["flAbilityDuration"] = Time() + 12.5;
					ReloadWorldItem(hWorldItem, tWorldItem, 120.0);
					sayf("[WCI] %s used Hygieia's Chalice", hPlayer.GetPlayerName());
				}
			}
			break;
		}
		case "Depiction of Nature and Society":
		{
			if (bButtonPressed)
			{
				if (tWorldItem["bCanBeUsed"])
				{
					tWorldItem["aTargets"].clear();
					local hEntity, sClass;
					local vecOrigin = CPlayer(hPlayer).DoTraceLine(eTrace.Type_Pos, 1000.0, eTrace.Mask_Shot);
					while (hEntity = Entities.FindInSphere(hEntity, vecOrigin, 400.0))
					{
						sClass = hEntity.GetClassname();
						if (sClass == "player" || sClass == "infected" || sClass == "witch")
						{
							if (!IsWorldProtectionUser(hEntity))
							{
								tWorldItem["aTargets"].append(hEntity);
							}
						}
					}
					if (tWorldItem["aTargets"].len() > 0)
					{
						local hParticle = SpawnEntityFromTable("info_particle_system", {
							origin = vecOrigin
							effect_name = "electrical_arc_01_cp0"
							start_active = 1
						});
						EmitSoundOn("ambient.electrical_random_zap_3", hParticle);
						AcceptEntityInput(hParticle, "Kill", "", 1.0);
						for (local dir = 0; dir < 2*PI; dir += PI/6)
						{
							hParticle = SpawnEntityFromTable("info_particle_system", {
								origin = vecOrigin + Vector(cos(dir), sin(dir), 0) * 400 + Vector(0, 0, 5)
								effect_name = "electrical_arc_01_cp0"
								start_active = 1
							});
							AcceptEntityInput(hParticle, "Kill", "", 1.0);
						}
						tWorldItem["vecOrigin"] = vecOrigin;
						tWorldItem["flLastTimeUse"] = Time();
						ReloadWorldItem(hWorldItem, tWorldItem, 120.0);
						sayf("[WCI] %s used Depiction of Nature and Society", hPlayer.GetPlayerName());
					}
				}
			}
			break;
		}
		case "Five Elements Overcoming":
		{
			if (bButtonPressed)
			{
				g_bFEOUsed = true;
				hWorldItem.Kill();
				sayf("[WCI] %s used Five Elements Overcoming", hPlayer.GetPlayerName());
			}
			break;
		}
		case "Ahura Mazda":
		{
			if (bButtonPressed)
			{
				g_bAMUsed = true;
				hWorldItem.Kill();
				cvar("z_speed", 225); // 90 %
				sayf("[WCI] %s used Ahura Mazda", hPlayer.GetPlayerName());
			}
			break;
		}
		case "Caloric Stone":
		{
			if (bButtonPressed)
			{
				hWorldItem.Kill();
				NetProps.SetPropInt(hPlayer, "m_iMaxHealth", NetProps.GetPropInt(hPlayer, "m_iMaxHealth") + 100);
				hPlayer.SetHealth(NetProps.GetPropInt(hPlayer, "m_iMaxHealth"));
				hPlayer.SetHealthBuffer(0.0);
				sayf("[WCI] %s used Caloric Stone", hPlayer.GetPlayerName());
			}
			break;
		}
		case "Billion Blades":
		{
			if (bButtonPressed)
			{
				if (tWorldItem["bCanBeUsed"])
				{
					BillionBlades(hPlayer, 150, 1150, 25, 25);
					ReloadWorldItem(hWorldItem, tWorldItem, 120.0);
					sayf("[WCI] %s used Billion Blades", hPlayer.GetPlayerName());
				}
			}
			break;
		}
		case "Ginnungagap":
		{
			if (bButtonPressed)
			{
				if (tWorldItem["bCanBeUsed"])
				{
					Ginnungagap(hPlayer, 300, 1200, 5, 3);
					ReloadWorldItem(hWorldItem, tWorldItem, 120.0);
					sayf("[WCI] %s used Ginnungagap", hPlayer.GetPlayerName());
					tWorldItem["flLastTimeUse"] = Time();
				}
			}
			break;
		}
		case "Longinus":
		{
			if (bButtonPressed)
			{
				local hEntity = CPlayer(hPlayer).DoTraceLine(eTrace.Type_Hit, 150.0, eTrace.Mask_Shot);
				if (hEntity != null)
				{
					local sClass = hEntity.GetClassname();
					if (NetProps.GetPropInt(hEntity, "m_iTeamNum") == TEAM_INFECTED && (sClass == "player" || sClass == "infected" || sClass == "witch"))
					{
						if (!IsWorldProtectionUser(hEntity))
						{
							local tInv = {};
							local hParticle = SpawnEntityFromTable("info_particle_system", {origin = hPlayer.GetOrigin() + Vector(0, 0, 47), effect_name = "electrical_arc_01_system", start_active = 1});
							EmitSoundOn("ambient.electrical_random_zap_1", hParticle);
							AcceptEntityInput(hParticle, "Kill", "", 1.0);
							hParticle = SpawnEntityFromTable("info_particle_system", {origin = hEntity.GetOrigin() + Vector(0, 0, 47), effect_name = "electrical_arc_01_system", start_active = 1});
							EmitSoundOn("ambient.electrical_random_zap_1", hParticle);
							AcceptEntityInput(hParticle, "Kill", "", 1.0);
							GetInvTable(hPlayer, tInv);
							foreach (weapon in tInv) weapon.Kill();
							if (sClass != "player" || (sClass == "player" && IsPlayerABot(hEntity)))
							{
								hEntity.Kill();
							}
							else
							{
								g_aLonginusTargets.append(hEntity);
								CPlayer(hEntity).Kill(hPlayer);
							}
							CPlayer(hPlayer).Kill();
							g_aLonginusTargets.append(hPlayer);
							sayf("[WCI] %s used Longinus", hPlayer.GetPlayerName());
							while (hEntity = Entities.FindByClassname(hEntity, "survivor_death_model"))
							{
								if (NetProps.GetPropInt(hEntity, "m_nCharacterType") == NetProps.GetPropInt(hPlayer, "m_survivorCharacter"))
								{
									hEntity.Kill();
								}
							}
						}
					}
				}
			}
			break;
		}
		case "Ouroboros":
		{
			if (bButtonPressed)
			{
				hWorldItem.Kill();
				g_tOuroborosAbility["hOwner"] = hPlayer;
				g_tOuroborosAbility["flDuration"] = Time() + 5.0;
				sayf("[WCI] %s used Ouroboros", hPlayer.GetPlayerName());
			}
			break;
		}
		case "Avarice and Generosity":
		{
			if (!bButtonPressed)
			{
				if (tWorldItem["flNextThinkTime"] <= Time())
				{
					if (hPlayer.GetHealth() < NetProps.GetPropInt(hPlayer, "m_iMaxHealth") && tWorldItem["iHealthPoints"] > 0)
					{
						if (hPlayer.GetHealth() + hPlayer.GetHealthBuffer() >= NetProps.GetPropInt(hPlayer, "m_iMaxHealth"))
						{
							hPlayer.SetHealthBuffer(hPlayer.GetHealthBuffer() - 1.0);
						}
						hPlayer.SetHealth(hPlayer.GetHealth() + 1);
						tWorldItem["flNextThinkTime"] = Time() + 0.2;
						tWorldItem["iHealthPoints"]--;
					}
				}
			}
			break;
		}
		case "Downfall of Castle and Country":
		{
			if (bButtonPressed)
			{
				if (tWorldItem["bCanBeUsed"])
				{
					local hTarget = CPlayer(hPlayer).DoTraceLine(eTrace.Type_Hit, 500.0, eTrace.Mask_Shot);
					if (hTarget != null && hTarget != tWorldItem["hTarget"])
					{
						local sClass = hTarget.GetClassname();
						if (NetProps.GetPropInt(hTarget, "m_iTeamNum") == TEAM_INFECTED && (sClass == "infected" || sClass == "player"))
						{
							if (!IsWorldProtectionUser(hTarget))
							{
								if (sClass == "player")
								{
									if (IsPlayerABot(hTarget))
									{
										if (NetProps.GetPropInt(hTarget, "m_zombieClass") == ZOMBIE_SPITTER) NetProps.SetPropInt(hTarget, "m_fFlags", NetProps.GetPropInt(hTarget, "m_fFlags") | FL_FROZEN);
										else hTarget.SetSenseFlags(BOT_CANT_SEE | BOT_CANT_HEAR | BOT_CANT_FEEL);
										if (tWorldItem["hTarget"] != null)
										{
											if (tWorldItem["hTarget"].IsValid())
											{
												if (NetProps.GetPropInt(tWorldItem["hTarget"], "m_zombieClass") == ZOMBIE_SPITTER)
												{
													NetProps.SetPropInt(tWorldItem["hTarget"], "m_fFlags", NetProps.GetPropInt(tWorldItem["hTarget"], "m_fFlags") & ~FL_FROZEN);
												}
												else 
												{
													tWorldItem["hTarget"].SetSenseFlags(0);
												}
											}
										}
									}
									else return;
								}
								else
								{
									ReapplyInfectedFlags(INFECTED_FLAG_CANT_SEE_SURVIVORS | INFECTED_FLAG_CANT_HEAR_SURVIVORS | INFECTED_FLAG_CANT_FEEL_SURVIVORS, hTarget);
									if (tWorldItem["hTarget"] != null) if (tWorldItem["hTarget"].IsValid()) ReapplyInfectedFlags(0, hTarget);
								}
								tWorldItem["hTarget"] = hTarget;
								tWorldItem["hTargetOwner"] = hPlayer;
								ReloadWorldItem(hWorldItem, tWorldItem, 120.0);
								sayf("[WCI] %s used Downfall of Castle and Country", hPlayer.GetPlayerName());
							}
						}
					}
				}
			}
			break;
		}
	}
}

function WorldItems_Think()
{
	
	if (!KirinWCIEnabled) return;
local hPlayer, bNotify, tWorldItem;
	g_aWorldProtectionUsers.clear();
	for (local i = 0; i < g_aWorldItems.len(); i++)
	{
		if (g_aWorldItems[i].IsValid())
		{
			hPlayer = NetProps.GetPropEntity(g_aWorldItems[i], "m_hOwner");
			tWorldItem = CEntity(g_aWorldItems[i]).GetScriptScopeVar("world_item");
			if (hPlayer != null)
			{
				if (tWorldItem["sClass"] == "Downfall of Castle and Country")
				{
					local hTarget = tWorldItem["hTarget"];
					if (hTarget != null && tWorldItem["hTargetOwner"] != null)
					{
						if (tWorldItem["hTargetOwner"] == hPlayer)
						{
							if (hTarget.IsValid() && tWorldItem["hTargetOwner"].IsValid())
							{
								if ((hTarget.GetClassname() == "player" && (!IsPlayerABot(hTarget) || hTarget.IsIncapacitated() || NetProps.GetPropInt(hTarget, "m_iObserverMode") != 0)) ||
									(hTarget.GetClassname() == "infected" && (hTarget.GetHealth() <= 0 && NetProps.GetPropInt(hTarget, "movetype") == MOVETYPE_NONE))){
										tWorldItem["hTarget"] = null;
										tWorldItem["hTargetOwner"] = null;
								}
								else if (tWorldItem["flNextThinkTime"] <= Time() && NetProps.GetPropInt(hTarget, "m_zombieClass") != ZOMBIE_SPITTER)
								{
									if (IsPointBetweenVectors(hTarget.GetOrigin(), hPlayer.GetOrigin() - Vector(275, 275, 275), hPlayer.GetOrigin() + Vector(275, 275, 275)))
									{
										if (hTarget.GetVelocity().Length2DSqr() > 1500)
										{
											SendCommandToBot(BOT_CMD_RESET, hTarget);
										}
									}
									else if (hPlayer.GetActiveWeapon() == g_aWorldItems[i])
									{
										SendCommandToBot(BOT_CMD_RESET, hTarget);
										CreateTimer(0.01, SendCommandToBot, BOT_CMD_MOVE, hTarget, hPlayer);
										tWorldItem["flNextThinkTime"] = Time() + 2.0;
									}
								}
							}
							else
							{
								tWorldItem["hTarget"] = null;
								tWorldItem["hTargetOwner"] = null;
							}
						}
					}
				}
				else if (tWorldItem["sClass"] == "Hygieia's Chalice")
				{
					if (tWorldItem["hTarget"] != null)
					{
						if (!tWorldItem["hTarget"].IsValid() || tWorldItem["hTarget"] != hPlayer)
						{
							tWorldItem["hTarget"] = null;
							tWorldItem["flAbilityDuration"] = 0.0;
						}
						else if (tWorldItem["flNextThinkTime"] <= Time() && tWorldItem["flAbilityDuration"] >= Time())
						{
							if (hPlayer.GetHealth() < NetProps.GetPropInt(hPlayer, "m_iMaxHealth"))
							{
								if (hPlayer.GetHealth() + hPlayer.GetHealthBuffer() >= NetProps.GetPropInt(hPlayer, "m_iMaxHealth"))
								{
									hPlayer.SetHealthBuffer(hPlayer.GetHealthBuffer() - 1.0);
								}
								hPlayer.SetHealth(hPlayer.GetHealth() + 1);
								tWorldItem["flNextThinkTime"] = Time() + 0.1;
							}
						}
					}
				}
				else if (tWorldItem["sClass"] == "Depiction of Nature and Society")
				{
					if (tWorldItem["flLastTimeUse"] + 30.0 >= Time() && tWorldItem["aTargets"].len() > 0)
					{
						local bValid = true;
						local hEntity, iClass, vecDir;
						for (local j = 0; j < tWorldItem["aTargets"].len(); j++)
						{
							if (tWorldItem["aTargets"][j].IsValid())
							{
								hEntity = tWorldItem["aTargets"][j];
								if (hEntity.IsPlayer())
								{
									if (IsWorldProtectionUser(hEntity) || !CPlayer(hEntity).IsAlive() || hEntity.GetHealth() <= 0 || NetProps.GetPropInt(hEntity, "m_iObserverMode") != 0)
									{
										bValid = false;
									}
								}
								else if (hEntity.GetHealth() <= 0 || NetProps.GetPropInt(hEntity, "movetype") == MOVETYPE_NONE)
								{
									bValid = false;
								}
								if (bValid)
								{
									vecDir = hEntity.GetOrigin() - tWorldItem["vecOrigin"];
									if (vecDir.Length2DSqr() > 160000)
									{
										vecDir = VMath.Normalize2(vecDir);
										hEntity.__KeyValueFromVector("origin", tWorldItem["vecOrigin"] + vecDir * 395);
										if (hEntity.IsPlayer()) hEntity.SetVelocity(vecDir * -400);
									}
									iClass = NetProps.GetPropInt(hEntity, "m_zombieClass");
									if (iClass == ZOMBIE_SMOKER)
									{
										if (NetProps.GetPropEntity(hEntity, "m_tongueVictim") != null) hEntity.Stagger(Vector());
									}
									else if (iClass == ZOMBIE_SPITTER)
									{
										local hProjectile;
										while (hProjectile = Entities.FindByClassname(hProjectile, "spitter_projectile"))
											if (NetProps.GetPropEntity(hProjectile, "m_hThrower") == hEntity)
												if ((hProjectile.GetOrigin() - tWorldItem["vecOrigin"]).Length2DSqr() > 160000) RemoveProjectile(hProjectile);
									}
									else if (iClass == ZOMBIE_TANK)
									{
										local hProjectile;
										if (hEntity.IsSurvivor())
										{
											while (hProjectile = Entities.FindByClassname(hProjectile, "grenade_launcher_projectile"))
												if (NetProps.GetPropEntity(hProjectile, "m_hThrower") == hEntity)
													if ((hProjectile.GetOrigin() - tWorldItem["vecOrigin"]).Length2DSqr() > 160000) RemoveProjectile(hProjectile);
											while (hProjectile = Entities.FindByClassname(hProjectile, "pipe_bomb_projectile"))
												if (NetProps.GetPropEntity(hProjectile, "m_hThrower") == hEntity)
													if ((hProjectile.GetOrigin() - tWorldItem["vecOrigin"]).Length2DSqr() > 160000) RemoveProjectile(hProjectile);
											while (hProjectile = Entities.FindByClassname(hProjectile, "vomitjar_projectile"))
												if (NetProps.GetPropEntity(hProjectile, "m_hThrower") == hEntity)
													if ((hProjectile.GetOrigin() - tWorldItem["vecOrigin"]).Length2DSqr() > 160000) RemoveProjectile(hProjectile);
											while (hProjectile = Entities.FindByClassname(hProjectile, "molotov_projectile"))
												if (NetProps.GetPropEntity(hProjectile, "m_hThrower") == hEntity)
													if ((hProjectile.GetOrigin() - tWorldItem["vecOrigin"]).Length2DSqr() > 160000) RemoveProjectile(hProjectile);
										}
										else
										{
											while (hProjectile = Entities.FindByClassname(hProjectile, "tank_rock"))
												if (NetProps.GetPropEntity(hProjectile, "m_hThrower") == hEntity)
													if ((hProjectile.GetOrigin() - tWorldItem["vecOrigin"]).Length2DSqr() > 160000) RemoveProjectile(hProjectile);
										}
									}
								}
							}
							else bValid = false;
							if (!bValid)
							{
								tWorldItem["aTargets"].remove(j);
								j--;
							}
						}
					}
				}
				if (hPlayer.GetActiveWeapon() == g_aWorldItems[i])
				{
					if (NetProps.GetPropFloat(g_aWorldItems[i], "m_flNextPrimaryAttack") != (1 << 30))
					{
						NetProps.SetPropFloat(g_aWorldItems[i], "m_flNextPrimaryAttack", (1 << 30));
					}
				}
				if (tWorldItem["hOwner"] != hPlayer)
				{
					bNotify = true;
					tWorldItem["hOwner"] = hPlayer;
					foreach (val in g_hBotOwner)
					{
						if (val == hPlayer)
						{
							bNotify = false;
							break;
						}
					}
					if (!IsPlayerABot(hPlayer) && bNotify) NotifyActionWorldItem(g_aWorldItems[i], tWorldItem, 15.0, true);
				}
				if (!IsWorldProtectionUser(hPlayer)) g_aWorldProtectionUsers.append(hPlayer);
			}
			else if (tWorldItem["hOwner"] != hPlayer)
			{
				tWorldItem["hOwner"] = null;
			}
		}
		else
		{
			g_aWorldItems.remove(i);
			i--;
		}
	}
	if (g_tOuroborosAbility["flDuration"] != null && g_tOuroborosAbility["hOwner"] != null)
	{
		if (!g_tOuroborosAbility["hOwner"].IsValid() || g_tOuroborosAbility["flDuration"] < Time())
		{
			g_tOuroborosAbility["hOwner"] = null;
			g_tOuroborosAbility["flDuration"] = null;
		}
		else if (g_tOuroborosAbility["flDuration"] >= Time())
		{
			local hEntity; hPlayer = null;
			while (hPlayer = Entities.FindByClassname(hPlayer, "player"))
			{
				if (!hPlayer.IsSurvivor())
				{
					if (!NetProps.GetPropInt(hPlayer, "m_isGhost") && NetProps.GetPropInt(hPlayer, "m_iObserverMode") == 0 && !hPlayer.IsIncapacitated())
					{
						CEntity(hPlayer).Hurt(hPlayer.GetHealth(), DMG_GENERIC, g_tOuroborosAbility["hOwner"]);
					}
				}
			}
			while (hEntity = Entities.FindByClassname(hEntity, "infected"))
			{
				if (hEntity.GetHealth() > 0 && NetProps.GetPropInt(hEntity, "movetype") != MOVETYPE_NONE)
				{
					CEntity(hEntity).Hurt(hEntity.GetHealth(), DMG_GENERIC, g_tOuroborosAbility["hOwner"]);
				}
			}
			while (hEntity = Entities.FindByClassname(hEntity, "witch"))
			{
				if (hEntity.GetHealth() > 0)
				{
					CEntity(hEntity).Hurt(hEntity.GetHealth(), DMG_GENERIC, g_tOuroborosAbility["hOwner"]);
				}
			}
		}
	}
}

function WorldItems_Think2()
{
	
	if (!KirinWCIEnabled) return;
if (g_bAMUsed)
	{
		local hPlayer;
		while (hPlayer = Entities.FindByClassname(hPlayer, "player"))
		{
			if (!hPlayer.IsSurvivor())
			{
				if (!IsWorldProtectionUser(hPlayer) && IsPlayerABot(hPlayer))
				{
					if (NetProps.GetPropFloat(hPlayer, "m_flLaggedMovementValue") != 0.9)
					{
						NetProps.SetPropFloat(hPlayer, "m_flLaggedMovementValue", 0.9);
					}
				}
				else
				{
					if (NetProps.GetPropFloat(hPlayer, "m_flLaggedMovementValue") != 1.0)
					{
						NetProps.SetPropFloat(hPlayer, "m_flLaggedMovementValue", 1.0);
					}
				}
			}
		}
	}
	if (g_aLonginusTargets.len() > 0)
	{
		local hEntity;
		for (local i = 0; i < g_aLonginusTargets.len(); i++)
		{
			if (g_aLonginusTargets[i].IsValid())
			{
				if (CPlayer(g_aLonginusTargets[i]).IsAlive() && NetProps.GetPropInt(g_aLonginusTargets[i], "m_iObserverMode") == 0)
				{
					CPlayer(g_aLonginusTargets[i]).Kill();
					if (g_aLonginusTargets[i].IsSurvivor())
					{
						while (hEntity = Entities.FindByClassname(hEntity, "survivor_death_model"))
						{
							if (NetProps.GetPropInt(hEntity, "m_nCharacterType") == NetProps.GetPropInt(g_aLonginusTargets[i], "m_survivorCharacter"))
							{
								hEntity.Kill();
							}
						}
					}
				}
			}
			else
			{
				g_aLonginusTargets.remove(i);
				i--;
			}
		}
	}
}

function AllowTakeDamage(tDamageInfo)
{
	
	if (!KirinWCIEnabled) return true;
if (tDamageInfo["Attacker"] != null && tDamageInfo["Victim"] != null)
	{
		local tWorldItem;
		local bWorldItemFound = false;
		if (tDamageInfo["Attacker"].IsPlayer())
		{
			foreach (hWorldItem in g_aWorldItems)
			{
				if (hWorldItem.IsValid())
				{
					switch (CEntity(hWorldItem).GetScriptScopeVar("world_item")["sClass"])
					{
						case "Ginnungagap":
						case "Avarice and Generosity":
						{
							bWorldItemFound = true;
							break;
						}
					}
					if (bWorldItemFound) break;
				}
			}
			if (bWorldItemFound)
			{
				if (tDamageInfo["Attacker"].IsSurvivor() && tDamageInfo["Weapon"] == null)
				{
					foreach (hWorldItem in g_aWorldItems)
					{
						if (hWorldItem.IsValid())
						{
							tWorldItem = CEntity(hWorldItem).GetScriptScopeVar("world_item");
							if (tWorldItem["hOwner"] == tDamageInfo["Attacker"] && tWorldItem["sClass"] == "Ginnungagap")
							{
								if (!tWorldItem["bCanBeUsed"] && tWorldItem["flLastTimeUse"] + 1.26 >= Time())
								{
									if (IsWorldProtectionUser(tDamageInfo["Victim"])) return false;
									tDamageInfo["DamageDone"] *= 20;
									return true;
								}
							}
						}
					}
				}
				if (IsWorldProtectionUser(tDamageInfo["Attacker"]))
				{
					if (NetProps.GetPropInt(tDamageInfo["Victim"], "m_iTeamNum") == TEAM_INFECTED)
					{
						if (!IsWorldProtectionUser(tDamageInfo["Victim"]))
						{
							foreach (hWorldItem in g_aWorldItems)
							{
								if (hWorldItem.IsValid())
								{
									tWorldItem = CEntity(hWorldItem).GetScriptScopeVar("world_item");
									if (tWorldItem["hOwner"] == tDamageInfo["Attacker"] && tWorldItem["sClass"] == "Avarice and Generosity")
									{
										if (tWorldItem["iHealthPoints"] < 100)
										{
											if (RandomInt(1, 10) == 1) // 10% chance
											{
												tWorldItem["iHealthPoints"]++;
											}
										}
										break;
									}
								}
							}
						}
					}
				}
			}
			if (g_bFEOUsed)
			{
				if (tDamageInfo["Attacker"].IsSurvivor() && !IsWorldProtectionUser(tDamageInfo["Attacker"]) && !IsWorldProtectionUser(tDamageInfo["Victim"]))
				{
					tDamageInfo["DamageDone"] *= 1.25;
				}
			}
		}
	}
	return true;
}

function DropWorldItem(hPlayer)
{
	
	if (!KirinWCIEnabled) return;
if (hPlayer.IsSurvivor())
	{
		if (CPlayer(hPlayer).IsAlive() && !hPlayer.IsIncapacitated())
		{
			if (g_aWorldItems.find(hPlayer.GetActiveWeapon()) != null)
			{
				local tInv = {};
				local hWeapon = hPlayer.GetActiveWeapon();
				NotifyActionWorldItem(hWeapon, CEntity(hWeapon).GetScriptScopeVar("world_item"), 15.0, false);
				GetInvTable(hPlayer, tInv);
				foreach (slot, weapon in tInv)
				{
					if (weapon == hWeapon)
					{
						local sWeapon;
						switch (slot)
						{
							case "slot0":
								sWeapon = "rifle";
								break;
							case "slot1":
								sWeapon = "pistol_magnum";
								break;
							case "slot2":
								sWeapon = "pipe_bomb";
								break;
							case "slot3":
								sWeapon = "first_aid_kit";
								break;
							case "slot4":
								sWeapon = "pain_pills";
								break;
							case "slot5":
								sWeapon = "gascan";
								break;
						}
						hPlayer.GiveItem(sWeapon);
						sWeapon = "weapon_" + sWeapon;
						for (local i = 0; i < NetProps.GetPropArraySize(hPlayer, "m_hMyWeapons"); i++)
						{
							if (NetProps.GetPropEntityArray(hPlayer, "m_hMyWeapons", i) != null)
							{
								if (NetProps.GetPropEntityArray(hPlayer, "m_hMyWeapons", i).GetClassname() == sWeapon)
								{
									NetProps.GetPropEntityArray(hPlayer, "m_hMyWeapons", i).Kill();
									break;
								}
							}
						}
						break;
					}
				}
			}
		}
	}
}

function OnGameplayStart()
{
	
	if (!KirinWCIEnabled) return;
CreateTimer(0.1, function(){
		local hEntity;
		while (hEntity = Entities.FindByClassname(hEntity, "weapon_upgradepack_incendiary_spawn")) ReplaceWeaponToWorldItem(hEntity, null);
		while (hEntity = Entities.FindByClassname(hEntity, "weapon_upgradepack_explosive_spawn")) ReplaceWeaponToWorldItem(hEntity, null);
		while (hEntity = Entities.FindByClassname(hEntity, "weapon_grenade_launcher_spawn")) ReplaceWeaponToWorldItem(hEntity, "weapon_upgradepack_incendiary");
		while (hEntity = Entities.FindByClassname(hEntity, "weapon_rifle_m60_spawn")) ReplaceWeaponToWorldItem(hEntity, "weapon_upgradepack_explosive");
		while (hEntity = Entities.FindByClassname(hEntity, "weapon_chainsaw_spawn")) ReplaceWeaponToWorldItem(hEntity, "weapon_upgradepack_incendiary");
		printf("[WCI] Spawned %d world items", g_iWorldItemsAmount);
	});
}

function OnAttackPressed(hPlayer)
{
	
	if (!KirinWCIEnabled) return;
if (!IsPlayerABot(hPlayer))
	{
		local hWeapon = hPlayer.GetActiveWeapon();
		if (hWeapon != null)
		{
			if (g_aWorldItems.find(hWeapon) != null)
			{
				if (hWeapon.IsValid())
				{
					WorldItemAbility(hPlayer, hWeapon, true);
				}
			}
		}
	}
}

function OnAttackHold(hPlayer)
{
	
	if (!KirinWCIEnabled) return;
if (!IsPlayerABot(hPlayer))
	{
		local hWeapon = hPlayer.GetActiveWeapon();
		if (hWeapon != null)
		{
			if (g_aWorldItems.find(hWeapon) != null)
			{
				if (hWeapon.IsValid())
				{
					WorldItemAbility(hPlayer, hWeapon, false);
				}
			}
		}
	}
}

function OnBotPlayerReplace(tParams)
{
	g_hBotOwner[GetPlayerFromUserID(tParams["bot"]).GetEntityIndex()] = GetPlayerFromUserID(tParams["player"]);
}


function KirinWCI_Cleanup()
{
    for (local i = g_aWorldItems.len() - 1; i >= 0; i--)
    {
        local item = g_aWorldItems[i];
        if (item != null && item.IsValid()) item.Kill();
        g_aWorldItems.remove(i);
    }

    // Restore every original map spawn that WCI replaced while enabled.
    foreach (info in g_aKirinWCIReplacedSpawns)
    {
        SpawnEntityFromTable(info.classname, {
            origin = info.origin,
            angles = info.angles,
            spawnflags = info.spawnflags,
            count = info.count
        });
    }
    g_aKirinWCIReplacedSpawns.clear();

    g_aWorldProtectionUsers.clear();
    g_aLonginusTargets.clear();
    g_iWorldItemsAmount = 0;
    g_bFEOUsed = false;
    g_bAMUsed = false;
    g_tOuroborosAbility["hOwner"] = null;
    g_tOuroborosAbility["flDuration"] = null;
    g_sWorldItems.clear();
    foreach (name in g_sWorldItemsBase) g_sWorldItems.append(name);

    cvar("z_speed", 250);
    local player = null;
    while (player = Entities.FindByClassname(player, "player"))
    {
        if (!player.IsSurvivor() && NetProps.GetPropFloat(player, "m_flLaggedMovementValue") != 1.0)
            NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 1.0);
    }
}

function KirinWCI_SetEnabled(enabled)
{
    KirinWCIEnabled = enabled ? true : false;
    if (KirinWCIEnabled)
    {
        if (g_sWorldItems.len() == 0)
            foreach (name in g_sWorldItemsBase) g_sWorldItems.append(name);
        OnGameplayStart();
    }
    else
    {
        KirinWCI_Cleanup();
    }
    return KirinWCIEnabled;
}

function KirinWCI_GetEnabled()
{
    return KirinWCIEnabled;
}

RegisterOnTickFunction("WorldItems_Think");
RegisterLoopFunction("WorldItems_Think2", 0.1);

RegisterButtonListener(IN_ATTACK, "OnAttackHold", eButtonType.Hold, eTeam.Survivor);
RegisterButtonListener(IN_ATTACK, "OnAttackPressed", eButtonType.Pressed, eTeam.Survivor);

RegisterChatCommand("!drop", DropWorldItem, true);

HookEvent("bot_player_replace", OnBotPlayerReplace);