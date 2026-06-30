SuperShoveUser <- 0
ShovePushbackPower <- 300
ShovePushbackSurvivor <- 0
ShovePushbackSI <- 0
ShovePushbackTank <- 0
ShovePushbackObject <- 0
SuperShoveDamage <- 30
SuperShoveGoreMode <- 1
SuperShoveExtraEffect <- 1
InfiniteShoveMode <- 0
ApplyDamageOnObject <- 0

SuperShoveCulprit <- 0
SuperShoveVictimSurv <- 0
SuperShoveVictimSI <- 0
SuperShoveVictimTank <- 0

PushBackTrigger <- 0

FireButton <- 1
JumpButton <- 2
DuckButton <- 4
ForwardButton <- 8
BackButton <- 16
UseButton <- 32
LeftButton <- 512
RightButton <- 1024
ShoveButton <- 2048
ReloadButton <- 8192
ScoreButton <- 65536
ZoomButton <- 524288
WalkButton <- 131072

function MercilessToggleFileCheck(filename)
{
	local files = FileToString(filename);
	if(!files)
	{
		return false;
	}
	return true;
}
function GenerateAmmoDealerFile()
{
	local DefaultToggleFile = "";
	
	local AcidEvasionToggleFile =
	[
		"SuperShoveUser 3",
		"SuperShoveDamage 30",
		"SuperShoveGoreMode 1",
		"SuperShoveExtraEffect 0",
		"ShovePushbackPower 300",
		"ShovePushbackSurvivor 0",
		"ShovePushbackSI 1",
		"ShovePushbackTank 1",
		"ShovePushbackObject 1",
		"InfiniteShoveMode 0",
		"ApplyDamageOnObject 0",
		".",
		".",
		"// ====== TOGGLE SETTING INFO ======",
		"//SuperShoveUser= Which type of survivor can use this.",
		"0= Off, no one.",
		"1= on, bots only.",
		"2= on, players only.",
		"3= on, all.",
		".",
		"//SuperShoveDamage= How much damage is applied on the shove. Minimum value is 1. Max value is no limit.",
		"1 or below= damage is 1.",
		"2 or above= damage is (1 * value).",
		".",
		"//SuperShoveGoreMode= When enabled, the common infected killed by shoving will be dismembered like being hit by explosion.",
		"1 or below= damage is 1.",
		"2 or above= damage is (1 * value).",
		".",
		"//SuperShoveExtraEffect= When enabled, there's a particle effect triggered when successfully shoving a target with 'Super Gore Shove'. The value controls the types of effect.",
		"0= Off.",
		"1= On, small debris effect.",
		"2= On, more debris effect.",
		"3= On, small shockwave effect.",
		"4= On, simple sparks effect.",
		"5= On, small sparks effect.",
		"6= On, firework explosion effect.",
		"7= On, alt firework explosion effect.",
		"8= On, small explosion effect.",
		"9= On, blood effect on zombies, firework explosion effect on objects.",
		".",
		"//ShovePushbackPower= This controls how strong the pushback power is applied on players & objects. This doesn't affect common infected & witch. Minimum value is 2.",
		"2 or below= pushback power is 2.",
		"3 or above= pushback power is (1 * value).",
		".",
		"//ShovePushbackSurvivor= When enabled, survivor can be pushed back when shoved. The value controls which type of survivor can be pushed back",
		"0= Off.",
		"1= On, only bots can be shoved.",
		"2= On, only players can be shoved.",
		"3= On, all survivors can be shoved.",
		".",
		"//ShovePushbackSI= When enabled, special infected can be pushed back when shoved. There's a chance that this might fail on special infected that stumble when shoved.",
		"0= Off.",
		"1= On, boomer is exckuded from taking damage from 'SuperShoveDamage'.",
		"2= On.",
		".",
		"//ShovePushbackTank= When enabled, tank can be pushed back when shoved.",
		"0= Off.",
		"1= On.",
		".",
		"//ShovePushbackObject= When enabled, objects can be pushed back when shoved. Note that some objects might be bugged when shoved & cause a velocity bug.",
		"0= Off.",
		"1= On.",
		".",
		"//InfiniteShoveMode= When enabled, survivors have no shoving fatigue (no cooldown on shoving).",
		"0= Off.",
		"1= On.",
		".",
		"//ApplyDamageOnObject= When enabled, damage from 'SuperShoveDamage' will be applied on objects the survivor shoves. The value on 'SuperShoveUser' affects which type of survivor can apply damage on objects. (NOTES: Custom enemies/ bosses in custom campaigns are categorized as objects, so this feature can deal damage to most custom enemies too)",
		"0= Off.",
		"1= On.",
		".",
		".",
		"// =================================",
		"//Notes: If you're riding a car or a moving platform & enable 'ShovePushbackObject', avoid shoving that car or moving platform to avoid velocity bug. Also, avoid shoving a saferoom door when using 'ShovePushbackObject'. Saferoom door is excluded as a shoved object, but it's better not to shove it after all.",
		"//Notes2: This file is generated automatically when using this mod for the first time. To reset the this toggle back to the default, delete the file & then reload your gun.",
		"."
		
	]
	
	foreach (line in AcidEvasionToggleFile)
	{
		DefaultToggleFile = DefaultToggleFile + line + "\n";
	}
	if(!MercilessToggleFileCheck("kurochama/super shove cfg/super shove.txt"))
	{
		
		StringToFile("kurochama/super shove cfg/super shove.txt", DefaultToggleFile);
		printl("The 'super shove.txt' file can't be found. Generating a new 'super shove.txt' file...");
		
	}
	
}
function LoadSpecificConfigFile(filename)
{
	local trigger = 0;
	local files = FileToString(filename);
	if(!files)
	{
		return trigger;
	}
	local toggles = split(files, "\r\n");
	foreach(toggle in toggles)
	{
		if(toggle && toggle != "")
		{
			toggle = strip(toggle);
			local idx = toggle.find(" ");
			if(idx != null)
			{
				local togglecommand = toggle.slice(0, idx);
				local togglevalue = toggle.slice(idx + 1);
				local togglevalue2 = null;
				if(RandomInt(0,100) <= 100)
				{
					if(togglecommand == "ApplyDamageOnObject")
					{
						ApplyDamageOnObject= togglevalue.tointeger();
						
					}
					if(togglecommand == "InfiniteShoveMode")
					{
						InfiniteShoveMode = togglevalue.tointeger();
						
					}
					if(togglecommand == "SuperShoveExtraEffect")
					{
						SuperShoveExtraEffect = togglevalue.tointeger();
						
					}
					if(togglecommand == "SuperShoveUser")
					{
						SuperShoveUser = togglevalue.tointeger();
						
					}
					if(togglecommand == "SuperShoveDamage")
					{
						SuperShoveDamage = togglevalue.tointeger();
						
					}
					if(togglecommand == "SuperShoveGoreMode")
					{
						SuperShoveGoreMode = togglevalue.tointeger();
						
					}
					if(togglecommand == "ShovePushbackPower")
					{
						ShovePushbackPower = togglevalue.tointeger();
						
					}
					if(togglecommand == "ShovePushbackSurvivor")
					{
						ShovePushbackSurvivor = togglevalue.tointeger();
						
					}
					if(togglecommand == "ShovePushbackSI")
					{
						ShovePushbackSI = togglevalue.tointeger();
						
					}
					if(togglecommand == "ShovePushbackTank")
					{
						ShovePushbackTank = togglevalue.tointeger();
						
					}
					if(togglecommand == "ShovePushbackObject")
					{
						ShovePushbackObject = togglevalue.tointeger();
						
					}
					else
					{
						trigger = 1;
					}
				}
			}
			
		}
	}
	
}
function VectorFromQAngle(angles, radius = 1.0)
{
	local function ToRad(angle)
	{
		return (angle * PI) / 180;
	}
	local yaw = ToRad(angles.Yaw());
	local pitch = ToRad(-angles.Pitch());
	local x = radius * cos(yaw) * cos(pitch);
	local y = radius * sin(yaw) * cos(pitch);
	local z = radius * sin(pitch);
	return Vector(x, y, z);
}
function SpawnParticleEffect(kent, target, origin, effectname, killtime)
{
	local entDamage = {};
	local traceEndpoint = kent.EyePosition() + VectorFromQAngle(kent.EyeAngles(), 66666);
	local traceTable =
	{
		start = kent.EyePosition()
		end = traceEndpoint
		ignore = kent
	}
	TraceLine(traceTable)
	if("enthit" in traceTable)
	{
		if(target == "notarget")
		{
			local blasttarget = SpawnEntityFromTable("grenade_launcher_projectile", {
			targetname = kent.GetPlayerName()
			
			});
			NetProps.SetPropEntity(blasttarget, "m_hOwnerEntity", kent);
			blasttarget.SetOrigin(traceTable.pos);
			
			local particletarget = SpawnEntityFromTable("info_particle_target", {
				origin = blasttarget.GetOrigin(),
				targetname = kent.GetPlayerName()
			});
			
			local particle = SpawnEntityFromTable("info_particle_system", {
				targetname = kent.GetPlayerName(),
				effect_name = effectname,
				cpoint1 = "#" + blasttarget.GetEntityIndex()
				
			});
			particle.SetOrigin(origin);
			
			DoEntFire("!self", "Start", "", 0, null, particle);
			DoEntFire("!self", "Kill", "", killtime, kent, particle);
			DoEntFire("!self", "Kill", "", killtime, kent, particletarget);
			DoEntFire("!self", "Kill", "", killtime, kent, blasttarget);
			
		}
		else if(target == "selftarget")
		{
			local particletarget = SpawnEntityFromTable("info_particle_target", {
				origin = kent.GetOrigin(),
				targetname = kent.GetPlayerName()
			});
			
			local particle = SpawnEntityFromTable("info_particle_system", {
				targetname = kent.GetPlayerName(),
				effect_name = effectname,
				cpoint1 = "#" + kent.GetEntityIndex()
				
			});
			particle.SetOrigin(origin);
			
			DoEntFire("!self", "Start", "", 0, null, particle);
			DoEntFire("!self", "Kill", "", killtime, kent, particle);
			DoEntFire("!self", "Kill", "", killtime, kent, particletarget);
			
		}
		else
		{
			local particletarget = SpawnEntityFromTable("info_particle_target", {
				origin = target.GetOrigin(),
				targetname = kent.GetPlayerName()
			});
			
			local particle = SpawnEntityFromTable("info_particle_system", {
				targetname = kent.GetPlayerName(),
				effect_name = effectname,
				cpoint1 = "#" + target.GetEntityIndex()
				
			});
			particle.SetOrigin(origin);
			
			DoEntFire("!self", "Start", "", 0, null, particle);
			DoEntFire("!self", "Kill", "", killtime, kent, particle);
			DoEntFire("!self", "Kill", "", killtime, kent, particletarget);
			
		}
		
		
	}
}

function GetButtonPressed(kent, keyvalue)
{
	if(kent.GetButtonMask() & keyvalue)
	{
		return true;
	}
	return false;
}
function IsAvailableEntity(kent)
{
	if(kent)
	{
		return true;
	}
	return false;
	
}
function GetActiveMainWeapon(player)
{
	local weapon = player.GetActiveWeapon();
	
	if(weapon)
		return weapon.GetClassname();
		
	return null;
}
function IsCapturedBySI(player)
{
	local infected = null;
	while(infected = Entities.FindByClassname(infected, "player"))
	{
		if(infected.GetZombieType() != 9)
		{
			if(NetProps.GetPropEntity(infected, "m_pummelVictim") == player || NetProps.GetPropEntity(infected, "m_carryVictim") == player || NetProps.GetPropEntity(infected, "m_pounceVictim") == player || NetProps.GetPropEntity(infected, "m_jockeyVictim") == player || NetProps.GetPropEntity(infected, "m_tongueVictim") == player)
			{
				return true;
			}
			
		}
	}
	return false;
}
function IsCapturingSurvivor(player)
{
	local infected = null;
	while(infected = Entities.FindByClassname(infected, "player"))
	{
		if(infected.GetZombieType() == 9)
		{
			if(NetProps.GetPropEntity(player, "m_pummelVictim") == infected || NetProps.GetPropEntity(player, "m_carryVictim") == infected || NetProps.GetPropEntity(player, "m_pounceVictim") == infected || NetProps.GetPropEntity(player, "m_jockeyVictim") == infected || NetProps.GetPropEntity(player, "m_tongueVictim") == infected)
			{
				return true;
			}
			
		}
	}
	return false;
}

function IsLookingAtPlayerType(kent)
{
	local traceEndpoint = kent.EyePosition() + VectorFromQAngle(kent.EyeAngles(), 666666);
	local traceTable =
	{
		start = kent.EyePosition()
		end = traceEndpoint
		ignore = kent
	}
	if(TraceLine(traceTable))
	{
		if("enthit" in traceTable)
		{
			if(traceTable.enthit.GetClassname() == "player")
			{
				if(!traceTable.enthit.IsDead())
				{
					return traceTable.enthit.GetZombieType();
				}
				
			}
			
		}
		
	}
	return null;
}
function PushbackShove(kent, range)
{
	if(PushBackTrigger != 0)
	{
		PushBackTrigger = 0
		
		local entDamage = {};
		local returner = 0;
		local traceEndpoint = kent.EyePosition() + VectorFromQAngle(kent.EyeAngles(), 666666);
		local traceTable =
		{
			start = kent.EyePosition()
			end = traceEndpoint
			ignore = kent
		}
		if(TraceLine(traceTable))
		{
			if("enthit" in traceTable)
			{
				if(traceTable.enthit.GetClassname() == "player")
				{
					if(!traceTable.enthit.IsDead())
					{
						local direction = (kent.GetOrigin() - traceTable.enthit.GetOrigin());
						local direction2 = Vector(direction.x, direction.y, 0);;
						local distanceFactor = (1 + direction.Length() / 500);
						
						if(direction.Length() <= range)
						{
							if(traceTable.enthit.GetZombieType() == 9)
							{
								if(IsCapturedBySI(traceTable.enthit))
								{
									returner = 1;
								}
								else
								{
									if(ShovePushbackSurvivor == 1)
									{
										if(IsPlayerABot(traceTable.enthit))
										{
											if(SuperShoveExtraEffect != 0)
											{
												if(SuperShoveExtraEffect == 1)
												{
													SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "charger_wall_impact_debris", 0.2);
													
												}
												else if(SuperShoveExtraEffect == 2)
												{
													SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "tank_rock_throw_impact", 0.2);
													
												}
												else if(SuperShoveExtraEffect == 3)
												{
													SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "charger_wall_impact", 0.2);
													
												}
												else if(SuperShoveExtraEffect == 4)
												{
													SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "ibeam_break", 0.2);
													
												}
												else if(SuperShoveExtraEffect == 5)
												{
													SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "sline_sparks", 0.2);
													
												}
												else if(SuperShoveExtraEffect == 6)
												{
													SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "firework_crate_shower_01b", 0.2);
													
												}
												else if(SuperShoveExtraEffect == 7)
												{
													SpawnParticleEffect(kent, traceTable.enthit, kent.GetOrigin(), "firework_crate_explosion_01", 0.2);
													
												}
												else if(SuperShoveExtraEffect == 8)
												{
													SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "gas_explosion_initialburst_blast", 0.2);
													
												}
												else if(SuperShoveExtraEffect >= 9)
												{
													SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "firework_crate_shower_01b", 0.2);
													
												}
												
											}
											traceTable.enthit.SetOrigin(traceTable.enthit.GetOrigin() + Vector(0,0,1));
											traceTable.enthit.SetVelocity((traceTable.enthit.GetVelocity() + Vector(0,0,(ShovePushbackPower * 0.5))) + (direction2 * (1 / direction.Length()) * (1 - ShovePushbackPower) * distanceFactor));
											
										}
									}
									else if(ShovePushbackSurvivor == 2)
									{
										if(!IsPlayerABot(traceTable.enthit))
										{
											if(SuperShoveExtraEffect != 0)
											{
												if(SuperShoveExtraEffect == 1)
												{
													SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "charger_wall_impact_debris", 0.2);
													
												}
												else if(SuperShoveExtraEffect == 2)
												{
													SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "tank_rock_throw_impact", 0.2);
													
												}
												else if(SuperShoveExtraEffect == 3)
												{
													SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "charger_wall_impact", 0.2);
													
												}
												else if(SuperShoveExtraEffect == 4)
												{
													SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "ibeam_break", 0.2);
													
												}
												else if(SuperShoveExtraEffect == 5)
												{
													SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "sline_sparks", 0.2);
													
												}
												else if(SuperShoveExtraEffect == 6)
												{
													SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "firework_crate_shower_01b", 0.2);
													
												}
												else if(SuperShoveExtraEffect == 7)
												{
													SpawnParticleEffect(kent, traceTable.enthit, kent.GetOrigin(), "firework_crate_explosion_01", 0.2);
													
												}
												else if(SuperShoveExtraEffect == 8)
												{
													SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "gas_explosion_initialburst_blast", 0.2);
													
												}
												else if(SuperShoveExtraEffect >= 9)
												{
													SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "firework_crate_shower_01b", 0.2);
													
												}
												
											}
											traceTable.enthit.SetOrigin(traceTable.enthit.GetOrigin() + Vector(0,0,1));
											traceTable.enthit.SetVelocity((traceTable.enthit.GetVelocity() + Vector(0,0,(ShovePushbackPower * 0.5))) + (direction2 * (1 / direction.Length()) * (1 - ShovePushbackPower) * distanceFactor));
											
										}
									}
									else if(ShovePushbackSurvivor >= 3)
									{
										if(SuperShoveExtraEffect != 0)
										{
											if(SuperShoveExtraEffect == 1)
											{
												SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "charger_wall_impact_debris", 0.2);
												
											}
											else if(SuperShoveExtraEffect == 2)
											{
												SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "tank_rock_throw_impact", 0.2);
												
											}
											else if(SuperShoveExtraEffect == 3)
											{
												SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "charger_wall_impact", 0.2);
												
											}
											else if(SuperShoveExtraEffect == 4)
											{
												SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "ibeam_break", 0.2);
												
											}
											else if(SuperShoveExtraEffect == 5)
											{
												SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "sline_sparks", 0.2);
												
											}
											else if(SuperShoveExtraEffect == 6)
											{
												SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "firework_crate_shower_01b", 0.2);
												
											}
											else if(SuperShoveExtraEffect == 7)
											{
												SpawnParticleEffect(kent, traceTable.enthit, kent.GetOrigin(), "firework_crate_explosion_01", 0.2);
												
											}
											else if(SuperShoveExtraEffect == 8)
											{
												SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "gas_explosion_initialburst_blast", 0.2);
												
											}
											else if(SuperShoveExtraEffect >= 9)
											{
												SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "firework_crate_shower_01b", 0.2);
												
											}
											
										}
										traceTable.enthit.SetOrigin(traceTable.enthit.GetOrigin() + Vector(0,0,1));
										traceTable.enthit.SetVelocity((traceTable.enthit.GetVelocity() + Vector(0,0,(ShovePushbackPower * 0.5))) + (direction2 * (1 / direction.Length()) * (1 - ShovePushbackPower) * distanceFactor));
										
									}
									
								}
								
							}
							else if(traceTable.enthit.GetZombieType() <= 8)
							{
								if(SuperShoveExtraEffect != 0)
								{
									if(SuperShoveExtraEffect == 1)
									{
										SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "charger_wall_impact_debris", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 2)
									{
										SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "tank_rock_throw_impact", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 3)
									{
										SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "charger_wall_impact", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 4)
									{
										SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "ibeam_break", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 5)
									{
										SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "sline_sparks", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 6)
									{
										SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "firework_crate_shower_01b", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 7)
									{
										SpawnParticleEffect(kent, traceTable.enthit, kent.GetOrigin(), "firework_crate_explosion_01", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 8)
									{
										SpawnParticleEffect(kent, "selftarget", traceTable.enthit.GetOrigin(), "gas_explosion_initialburst_blast", 0.2);
										
									}
									else if(SuperShoveExtraEffect >= 9)
									{
										SpawnParticleEffect(kent, traceTable.enthit, kent.GetOrigin(), "blood_atomized_fallback_3", 0.2);
										
									}
									
								}
								traceTable.enthit.SetOrigin(traceTable.enthit.GetOrigin() + Vector(0,0,1));
								traceTable.enthit.SetVelocity((traceTable.enthit.GetVelocity() + Vector(0,0,(ShovePushbackPower * 1))) + (direction2 * (1 / direction.Length()) * (1 - (ShovePushbackPower * 1)) * distanceFactor));
								if(IsCapturingSurvivor(traceTable.enthit))
								{
									traceTable.enthit.Stagger(kent.GetOrigin());
								}
								if(ShovePushbackSI == 1)
								{
									if(traceTable.enthit.GetZombieType() != 2)
									{
										traceTable.enthit.TakeDamage(SuperShoveDamage, 18, kent);
									}
									
								}
								if(ShovePushbackSI < 1 || ShovePushbackSI >= 2)
								{
									traceTable.enthit.TakeDamage(SuperShoveDamage, 18, kent);
								}
								
							}
						}
						
					}
				}
				
			}	
		}
		
	}
	
}
	
function ShowSpecialHint(kent, customhint, iconname, colorR, colorG, colorB, delay, duration)
{
	local traceEndpoint = kent.EyePosition() + VectorFromQAngle(kent.EyeAngles(), 666666);
	local traceTable =
	{
		start = kent.EyePosition()
		end = traceEndpoint
		ignore = kent
	}
	TraceLine(traceTable)
	if("enthit" in traceTable)
	{
		if(!kent.IsDead())
		{
			local spechintentity = SpawnEntityFromTable("env_instructor_hint", {
				hint_name = "special_hint",
				hint_caption = customhint,
				hint_auto_start = 0,
				hint_target = "",
				hint_timeout = 5,
				hint_static = 1,
				hint_forcecaption = 1,
				hint_icon_onscreen = iconname,
				hint_instance_type = 2,
				hint_shakeoption = 1,
				hint_color = Vector(colorR, colorG, colorB)
			});
			
			DoEntFire("!self", "ShowHint", "!activator", delay, kent, spechintentity);
			DoEntFire("!self", "kill", "", duration, spechintentity, spechintentity);
			
		}
		
	}
	return null;
}

function OnGameEvent_entity_shoved(event)
{
	local entDamage = {};
	local kent = GetPlayerFromUserID(event.attacker);
	local returner = 0;
	local entity = null;
	if(("entityid" in event))
	{
		entity = EntIndexToHScript(event.entityid);
		if(kent.IsSurvivor())
		{
			if(SuperShoveUser == 1 || SuperShoveUser >= 3)
			{
				if(IsPlayerABot(kent))
				{
					if(IsAvailableEntity(entity))
					{
						if(ShovePushbackObject > 0)
						{
							if(entity.GetClassname().find("prop_physi") != null || entity.GetClassname().find("prop_car") != null || entity.GetClassname().find("weapon") != null || entity.GetClassname().find("physbox") != null || entity.GetClassname().find("scripted_item") != null || entity.GetClassname().find("ragdo") != null)
							{
								local direction = (kent.GetOrigin() - entity.GetOrigin());
								local distanceFactor = (1 + direction.Length() / 500);
								
								if(entity.GetClassname().find("door") != null)
								{
									return;
								}
								else
								{
									if(SuperShoveExtraEffect != 0)
									{
										if(SuperShoveExtraEffect == 1)
										{
											SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "charger_wall_impact_debris", 0.2);
											
										}
										else if(SuperShoveExtraEffect == 2)
										{
											SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "tank_rock_throw_impact", 0.2);
											
										}
										else if(SuperShoveExtraEffect == 3)
										{
											SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "charger_wall_impact", 0.2);
											
										}
										else if(SuperShoveExtraEffect == 4)
										{
											SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "ibeam_break", 0.2);
											
										}
										else if(SuperShoveExtraEffect == 5)
										{
											SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "sline_sparks", 0.2);
											
										}
										else if(SuperShoveExtraEffect == 6)
										{
											SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "firework_crate_shower_01b", 0.2);
											
										}
										else if(SuperShoveExtraEffect == 7)
										{
											SpawnParticleEffect(kent, entity, kent.GetOrigin(), "firework_crate_explosion_01", 0.2);
											
										}
										else if(SuperShoveExtraEffect == 8)
										{
											SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "gas_explosion_initialburst_blast", 0.2);
											
										}
										else if(SuperShoveExtraEffect >= 9)
										{
											SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "firework_crate_shower_01b", 0.2);
											
										}
										
									}
									entity.ApplyAbsVelocityImpulse(direction * (1 / direction.Length()) * (1 - ShovePushbackPower) * distanceFactor);
									
								}
								
							}
							
						}
						if(ApplyDamageOnObject > 0)
						{
							if(entity.GetClassname() != "infected")
							{
								if(entity.GetClassname() != "witch")
								{
									if(entity.GetClassname() != "player")
									{
										if(SuperShoveExtraEffect != 0)
										{
											if(entity.GetEntityIndex() > 0)
											{
												if(ShovePushbackObject > 0)
												{
													if(entity.GetClassname() != entity.GetClassname().find("prop_physi") && entity.GetClassname() != entity.GetClassname().find("prop_car") && entity.GetClassname() != entity.GetClassname().find("weapon") && entity.GetClassname() != entity.GetClassname().find("physbox") && entity.GetClassname() != entity.GetClassname().find("scripted_item") && entity.GetClassname() != entity.GetClassname().find("ragdo"))
													{
														if(SuperShoveExtraEffect == 1)
														{
															SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "charger_wall_impact_debris", 0.2);
															
														}
														else if(SuperShoveExtraEffect == 2)
														{
															SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "tank_rock_throw_impact", 0.2);
															
														}
														else if(SuperShoveExtraEffect == 3)
														{
															SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "charger_wall_impact", 0.2);
															
														}
														else if(SuperShoveExtraEffect == 4)
														{
															SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "ibeam_break", 0.2);
															
														}
														else if(SuperShoveExtraEffect == 5)
														{
															SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "sline_sparks", 0.2);
															
														}
														else if(SuperShoveExtraEffect == 6)
														{
															SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "firework_crate_shower_01b", 0.2);
															
														}
														else if(SuperShoveExtraEffect == 7)
														{
															SpawnParticleEffect(kent, entity, kent.GetOrigin(), "firework_crate_explosion_01", 0.2);
															
														}
														else if(SuperShoveExtraEffect == 8)
														{
															SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "gas_explosion_initialburst_blast", 0.2);
															
														}
														else if(SuperShoveExtraEffect >= 9)
														{
															SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "firework_crate_shower_01b", 0.2);
															
														}
														
													}
													
												}
												else if(ShovePushbackObject <= 0)
												{
													if(SuperShoveExtraEffect == 1)
													{
														SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "charger_wall_impact_debris", 0.2);
														
													}
													else if(SuperShoveExtraEffect == 2)
													{
														SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "tank_rock_throw_impact", 0.2);
														
													}
													else if(SuperShoveExtraEffect == 3)
													{
														SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "charger_wall_impact", 0.2);
														
													}
													else if(SuperShoveExtraEffect == 4)
													{
														SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "ibeam_break", 0.2);
														
													}
													else if(SuperShoveExtraEffect == 5)
													{
														SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "sline_sparks", 0.2);
														
													}
													else if(SuperShoveExtraEffect == 6)
													{
														SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "firework_crate_shower_01b", 0.2);
														
													}
													else if(SuperShoveExtraEffect == 7)
													{
														SpawnParticleEffect(kent, entity, kent.GetOrigin(), "firework_crate_explosion_01", 0.2);
														
													}
													else if(SuperShoveExtraEffect == 8)
													{
														SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "gas_explosion_initialburst_blast", 0.2);
														
													}
													else if(SuperShoveExtraEffect >= 9)
													{
														SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "firework_crate_shower_01b", 0.2);
														
													}
													
												}
												
											}
										}
										if(entity.GetHealth() > 0)
										{
											entity.TakeDamage(SuperShoveDamage, 18, kent);
										}
									}
									
								}
								
							}
							
						}
						if(entity.GetClassname() == "infected" || entity.GetClassname() == "witch" )
						{
							if(entity.GetHealth() > 0)
							{
								if(SuperShoveExtraEffect != 0)
								{
									if(SuperShoveExtraEffect == 1)
									{
										SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "charger_wall_impact_debris", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 2)
									{
										SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "tank_rock_throw_impact", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 3)
									{
										SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "charger_wall_impact", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 4)
									{
										SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "ibeam_break", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 5)
									{
										SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "sline_sparks", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 6)
									{
										SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "firework_crate_shower_01b", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 7)
									{
										SpawnParticleEffect(kent, entity, kent.GetOrigin(), "firework_crate_explosion_01", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 8)
									{
										SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "gas_explosion_initialburst_blast", 0.2);
										
									}
									else if(SuperShoveExtraEffect >= 9)
									{
										SpawnParticleEffect(kent, entity, kent.GetOrigin(), "blood_atomized", 0.2);
										
									}
									
								}
								entity.TakeDamage(SuperShoveDamage, 18, kent);
							}
						}
					}
				}
			}
			if(SuperShoveUser >= 2)
			{
				if(!IsPlayerABot(kent))
				{
					if(IsAvailableEntity(entity))
					{
						if(ShovePushbackObject > 0)
						{
							if(entity.GetClassname().find("prop_physi") != null || entity.GetClassname().find("prop_car") != null || entity.GetClassname().find("weapon") != null || entity.GetClassname().find("physbox") != null || entity.GetClassname().find("scripted_item") != null || entity.GetClassname().find("ragdo") != null)
							{
								local direction = (kent.GetOrigin() - entity.GetOrigin());
								local distanceFactor = (1 + direction.Length() / 500);
								
								if(entity.GetClassname().find("door") != null)
								{
									return;
								}
								else
								{
									if(SuperShoveExtraEffect != 0)
									{
										if(SuperShoveExtraEffect == 1)
										{
											SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "charger_wall_impact_debris", 0.2);
											
										}
										else if(SuperShoveExtraEffect == 2)
										{
											SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "tank_rock_throw_impact", 0.2);
											
										}
										else if(SuperShoveExtraEffect == 3)
										{
											SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "charger_wall_impact", 0.2);
											
										}
										else if(SuperShoveExtraEffect == 4)
										{
											SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "ibeam_break", 0.2);
											
										}
										else if(SuperShoveExtraEffect == 5)
										{
											SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "sline_sparks", 0.2);
											
										}
										else if(SuperShoveExtraEffect == 6)
										{
											SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "firework_crate_shower_01b", 0.2);
											
										}
										else if(SuperShoveExtraEffect == 7)
										{
											SpawnParticleEffect(kent, entity, kent.GetOrigin(), "firework_crate_explosion_01", 0.2);
											
										}
										else if(SuperShoveExtraEffect == 8)
										{
											SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "gas_explosion_initialburst_blast", 0.2);
											
										}
										else if(SuperShoveExtraEffect >= 9)
										{
											SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "firework_crate_shower_01b", 0.2);
											
										}
										
									}
									entity.ApplyAbsVelocityImpulse(direction * (1 / direction.Length()) * (1 - ShovePushbackPower) * distanceFactor);
									
								}
								
							}
							
						}
						if(ApplyDamageOnObject > 0)
						{
							if(entity.GetClassname() != "infected")
							{
								if(entity.GetClassname() != "witch")
								{
									if(entity.GetClassname() != "player")
									{
										if(SuperShoveExtraEffect != 0)
										{
											if(entity.GetEntityIndex() > 0)
											{
												if(ShovePushbackObject > 0)
												{
													if(entity.GetClassname() != entity.GetClassname().find("prop_physi") && entity.GetClassname() != entity.GetClassname().find("prop_car") && entity.GetClassname() != entity.GetClassname().find("weapon") && entity.GetClassname() != entity.GetClassname().find("physbox") && entity.GetClassname() != entity.GetClassname().find("scripted_item") && entity.GetClassname() != entity.GetClassname().find("ragdo"))
													{
														if(SuperShoveExtraEffect == 1)
														{
															SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "charger_wall_impact_debris", 0.2);
															
														}
														else if(SuperShoveExtraEffect == 2)
														{
															SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "tank_rock_throw_impact", 0.2);
															
														}
														else if(SuperShoveExtraEffect == 3)
														{
															SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "charger_wall_impact", 0.2);
															
														}
														else if(SuperShoveExtraEffect == 4)
														{
															SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "ibeam_break", 0.2);
															
														}
														else if(SuperShoveExtraEffect == 5)
														{
															SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "sline_sparks", 0.2);
															
														}
														else if(SuperShoveExtraEffect == 6)
														{
															SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "firework_crate_shower_01b", 0.2);
															
														}
														else if(SuperShoveExtraEffect == 7)
														{
															SpawnParticleEffect(kent, entity, kent.GetOrigin(), "firework_crate_explosion_01", 0.2);
															
														}
														else if(SuperShoveExtraEffect == 8)
														{
															SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "gas_explosion_initialburst_blast", 0.2);
															
														}
														else if(SuperShoveExtraEffect >= 9)
														{
															SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "firework_crate_shower_01b", 0.2);
															
														}
														
													}
													
												}
												else if(ShovePushbackObject <= 0)
												{
													if(SuperShoveExtraEffect == 1)
													{
														SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "charger_wall_impact_debris", 0.2);
														
													}
													else if(SuperShoveExtraEffect == 2)
													{
														SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "tank_rock_throw_impact", 0.2);
														
													}
													else if(SuperShoveExtraEffect == 3)
													{
														SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "charger_wall_impact", 0.2);
														
													}
													else if(SuperShoveExtraEffect == 4)
													{
														SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "ibeam_break", 0.2);
														
													}
													else if(SuperShoveExtraEffect == 5)
													{
														SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "sline_sparks", 0.2);
														
													}
													else if(SuperShoveExtraEffect == 6)
													{
														SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "firework_crate_shower_01b", 0.2);
														
													}
													else if(SuperShoveExtraEffect == 7)
													{
														SpawnParticleEffect(kent, entity, kent.GetOrigin(), "firework_crate_explosion_01", 0.2);
														
													}
													else if(SuperShoveExtraEffect == 8)
													{
														SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "gas_explosion_initialburst_blast", 0.2);
														
													}
													else if(SuperShoveExtraEffect >= 9)
													{
														SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "firework_crate_shower_01b", 0.2);
														
													}
													
												}
												
											}
										}
										if(entity.GetHealth() > 0)
										{
											entity.TakeDamage(SuperShoveDamage, 18, kent);
										}
									}
									
								}
								
							}
							
						}
						if(entity.GetClassname() == "infected" || entity.GetClassname() == "witch" )
						{
							if(entity.GetHealth() > 0)
							{
								if(SuperShoveExtraEffect != 0)
								{
									if(SuperShoveExtraEffect == 1)
									{
										SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "charger_wall_impact_debris", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 2)
									{
										SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "tank_rock_throw_impact", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 3)
									{
										SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "charger_wall_impact", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 4)
									{
										SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "ibeam_break", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 5)
									{
										SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "sline_sparks", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 6)
									{
										SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "firework_crate_shower_01b", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 7)
									{
										SpawnParticleEffect(kent, entity, kent.GetOrigin(), "firework_crate_explosion_01", 0.2);
										
									}
									else if(SuperShoveExtraEffect == 8)
									{
										SpawnParticleEffect(kent, "selftarget", entity.GetOrigin(), "gas_explosion_initialburst_blast", 0.2);
										
									}
									else if(SuperShoveExtraEffect >= 9)
									{
										SpawnParticleEffect(kent, entity, kent.GetOrigin(), "blood_atomized", 0.2);
										
									}
									
								}
								entity.TakeDamage(SuperShoveDamage, 18, kent);
							}
						}
					}
				}
			}
			
		}
	}
}
function OnGameEvent_player_shoved(event)
{
	local shove_target = GetPlayerFromUserID(event.userid);
	local kent = GetPlayerFromUserID(event.attacker);
	
	if(kent.IsSurvivor())
	{
		if(SuperShoveUser == 1 || SuperShoveUser == 3)
		{
			if(IsPlayerABot(kent))
			{
				if(ShovePushbackSurvivor != 0)
				{
					if(shove_target.IsSurvivor())
					{
						PushBackTrigger = 1;
					}
				}
				
			}
		}
		if(SuperShoveUser >= 2)
		{
			if(!IsPlayerABot(kent))
			{
				if(ShovePushbackSurvivor != 0)
				{
					if(shove_target.IsSurvivor())
					{
						PushBackTrigger = 1;
					}
				}
				
			}
		}
		
	}
}

function OnGameEvent_infected_hurt(event)
{
	if(SuperShoveGoreMode != 0)
	{
		local entDamage = {};
		
		local kent = GetPlayerFromUserID(event.attacker);
		local damagetaken = null;
		if(("amount" in event))
		{
			damagetaken = event["amount"];
		}
		local damagetype = null;
		if(("type" in event))
		{
			damagetype = event["type"];
		}
		
		local zombie = null;
		if(("entityid" in event))
		{
			zombie = EntIndexToHScript(event.entityid);
		}
		
		if(IsAvailableEntity(kent) && IsAvailableEntity(zombie))
		{
			if(NetProps.GetPropInt(kent, "m_zombieClass") == 9)
			{
				if(SuperShoveUser == 1 || SuperShoveUser >= 3)
				{
					if(IsPlayerABot(kent))
					{
						if(zombie.GetClassname() == "infected")
						{
							if(damagetype == 18)
							{
								if((zombie.GetHealth() - damagetaken) < 1)
								{
									if(NetProps.GetPropInt(zombie, "m_iRequestedWound1") == -1)
									{
										NetProps.SetPropInt(zombie, "m_iRequestedWound1", 22);
									}
									
								}
							}
						}
					}
				}
				if(SuperShoveUser >= 2)
				{
					if(!IsPlayerABot(kent))
					{
						if(zombie.GetClassname() == "infected")
						{
							if(damagetype == 18)
							{
								if((zombie.GetHealth() - damagetaken) < 1)
								{
									if(NetProps.GetPropInt(zombie, "m_iRequestedWound1") == -1)
									{
										NetProps.SetPropInt(zombie, "m_iRequestedWound1", 22);
									}
									
								}
							}
						}
					}
				}
				
			}
		}
	}
}
function OnGameEvent_weapon_reload(event)
{
	local kent = GetPlayerFromUserID(event.userid);
	if(kent.IsSurvivor())
	{
		if(!IsPlayerABot(kent))
		{
			if(!MercilessToggleFileCheck("kurochama/super shove cfg/super shove.txt"))
			{
				GenerateAmmoDealerFile();
				
			}
			LoadSpecificConfigFile("kurochama/super shove cfg/super shove.txt");
			
		}
		if(SuperShoveDamage < 1)
		{
			SuperShoveDamage = 1;
		}
		if(ShovePushbackPower < 2)
		{
			ShovePushbackPower = 2;
		}
	}
}
function OnGameEvent_round_start_post_nav(event)
{
	printl("The 'SUPER GORE SHOVE' mod is launched.");
	AddThinkToEnt(self, "SuperShoveScript");
	if(!MercilessToggleFileCheck("kurochama/super shove cfg/super shove.txt"))
	{
		GenerateAmmoDealerFile();
		
	}
	LoadSpecificConfigFile("kurochama/super shove cfg/super shove.txt");
	
}

function SuperShoveScript()
{
	if(ShovePushbackSurvivor != 0 || ShovePushbackSI != 0 || ShovePushbackTank != 0 || InfiniteShoveMode != 0)
	{
		for(local survteam; survteam = Entities.FindByClassname(survteam, "player"); )
		{
			if(survteam.IsSurvivor())
			{
				if(!survteam.IsDead())
				{
					if(GetButtonPressed(survteam, ShoveButton))
					{
						if(InfiniteShoveMode > 0)
						{
							if(NetProps.GetPropInt(survteam, "m_iShovePenalty") >= (Convars.GetFloat("z_gun_swing_vs_min_penalty") - 0))
							{
								NetProps.SetPropInt(survteam, "m_iShovePenalty", 0);
							}
						}
						if(ShovePushbackSurvivor > 0)
						{
							if(IsLookingAtPlayerType(survteam) == 9)
							{
								PushbackShove(survteam, (Convars.GetFloat("z_gun_range") * 1.5));
							}
						}
						if(ShovePushbackSI > 0)
						{
							if(IsLookingAtPlayerType(survteam) < 7)
							{
								PushBackTrigger = 1;
								PushbackShove(survteam, (Convars.GetFloat("z_gun_range") * 1.5));
							}
						}
						if(ShovePushbackTank > 0)
						{
							if(IsLookingAtPlayerType(survteam) == 8)
							{
								PushBackTrigger = 1;
								PushbackShove(survteam, (Convars.GetFloat("z_gun_range") * 1.5));
							}
						}
						
					}
					
				}
			}
		}
		
	}
	return 0.04
}