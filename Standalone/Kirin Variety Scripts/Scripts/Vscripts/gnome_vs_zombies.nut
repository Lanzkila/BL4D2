Entities.First().PrecacheScriptSound("Moustachio_STRENGTHATTRACT_RANDOMLAUGH");
Entities.First().PrecacheScriptSound("Moustachio_STRENGTHATTRACT_RANDOM");

DirectorScript.kuro_GnomeVSZombies <-
{
	gnome_reaction = 0
	gnome_attack_damage = 50
	gnome_attack_cooldown = 0.5
	gnome_attack_force = 250
	gnome_attack_range = 1000
	gnome_ammo_consumption = 1
	dissapearing_gnome_ball = 0
	
	FireButton = 1
	JumpButton = 2
	DuckButton = 4
	ForwardButton = 8
	BackButton = 16
	UseButton = 32
	LeftButton = 512
	RightButton = 1024
	ShoveButton = 2048
	ReloadButton = 8192
	ScoreButton = 65536
	ZoomButton = 524288
	WalkButton = 131072
	
	function GetButtonPressed(kent, keyvalue)
	{
		if(kent.GetButtonMask() & keyvalue)
		{
			return true;
		}
		return false;
	}
	function MercilessToggleFileCheck(filename)
	{
		local files = FileToString(filename);
		if(!files)
		{
			return false;
		}
		return true;
	}
	function GetColorInt(col)
	{
		if(typeof(col) == "Vector")
		{
			local color = col.x
			color += 256 * col.y
			color += 65536 * col.z
			return color
		}
		else if(typeof(col) == "string")
		{
			local colorArray = split(col, " ")
			local r = colorArray[0].tointeger()
			local g = colorArray[1].tointeger()
			local b = colorArray[2].tointeger()
			local color = r
			color += 256 * g
			color += 65536 * b
			return color
		}
	}
	function EnableGlow(kent)
	{
		local SIGlowColor = GetColorInt(Vector(255,150,50));
		if(kent)
		{
			NetProps.SetPropInt(kent, "m_Glow.m_glowColorOverride", SIGlowColor);
			NetProps.SetPropInt(kent, "m_Glow.m_nGlowRangeMin", 32);
			NetProps.SetPropInt(kent, "m_Glow.m_nGlowRange", 8192);
			NetProps.SetPropInt(kent, "m_Glow.m_iGlowType", 3);
			NetProps.SetPropInt(kent, "m_Glow.m_bFlashing", 1);
		}
	}
	
	function SpawnGnomeVsZombie(kent)
	{
		local dir = DirectorScript.kuro_GnomeVSZombies;
		local traceEndpoint = kent.EyePosition() + VectorFromQAngle(kent.EyeAngles(), 6666);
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
				if(!Entities.FindByNameWithin(null, (kent.GetPlayerName() + "kuro_gnome_vs_zombie_main"), kent.GetOrigin(), 150))
				{
					local gnomewarrior = SpawnEntityFromTable("prop_dynamic_override", {
						classname = "prop_dynamic_override",
						targetname = kent.GetPlayerName() + "kuro_gnome_vs_zombie_main",
						parentname = "",
						fademindist = "-1",
						fadescale = "0",
						model = "models/props_junk/gnome.mdl",
						origin = Vector(0, 0, 0),
						angles = Vector(0, 0, 0)
					});
					NetProps.SetPropEntity(gnomewarrior, "m_hOwnerEntity", kent);
					NetProps.SetPropFloat(gnomewarrior, "m_flModelScale", 2.5);
					if((kent.EyePosition() - traceTable.pos).Length() >= 150)
					{
						gnomewarrior.SetOrigin(kent.GetOrigin() + Vector(0,0,13) + VectorFromQAngle(kent.GetAngles(), 50));
					}
					if((kent.EyePosition() - traceTable.pos).Length() < 150)
					{
						gnomewarrior.SetOrigin(traceTable.pos  + Vector(0,0,13) - VectorFromQAngle(kent.EyeAngles(), 6));
					}
					EmitSoundOn("Moustachio_STRENGTHATTRACT_RANDOM", gnomewarrior);
					
					if(gnomewarrior.ValidateScriptScope())
					{
						if(!("gnome_vszom_target" in gnomewarrior.GetScriptScope()))
						{
							gnomewarrior.GetScriptScope()["gnome_vszom_target"] <- 0;
						}
						if(!("gnome_vszom_targetorigin" in gnomewarrior.GetScriptScope()))
						{
							gnomewarrior.GetScriptScope()["gnome_vszom_targetorigin"] <- Vector(0,0,0);
						}
						if(!("gnome_vszom_ammo" in gnomewarrior.GetScriptScope()))
						{
							gnomewarrior.GetScriptScope()["gnome_vszom_ammo"] <- 0;
						}
						if(!("gnome_vszom_cooldown" in gnomewarrior.GetScriptScope()))
						{
							gnomewarrior.GetScriptScope()["gnome_vszom_cooldown"] <- 0;
						}
						
						local entity_entityscript = gnomewarrior.GetScriptScope();
						entity_entityscript["GnomeMiniLauncher"] <- function()
						{
							local dir2 = DirectorScript.kuro_GnomeVSZombies;
							
							if(NetProps.GetPropEntity(gnomewarrior, "m_hOwnerEntity") != null)
							{
								local owner = NetProps.GetPropEntity(gnomewarrior, "m_hOwnerEntity");
								if(self.ValidateScriptScope())
								{
									if(("gnome_vszom_target" in self.GetScriptScope()) && ("gnome_vszom_cooldown" in self.GetScriptScope()) && ("gnome_vszom_ammo" in self.GetScriptScope()) && ("gnome_vszom_targetorigin" in self.GetScriptScope()))
									{
										local targetorigin = Vector(0,0,0);
										local velocity = Vector(0,0,0);
										
										if(Entities.FindByClassnameWithin(null, "infected", self.GetOrigin(), dir.gnome_attack_range))
										{
											local victim = null;
											while(victim = Entities.FindByClassname(victim, "infected"))
											{
												if(victim.GetHealth() > 0 && (self.GetOrigin() - victim.GetOrigin()).Length() <= dir.gnome_attack_range)
												{
													local direction = (self.GetOrigin() - victim.GetOrigin());
													local distanceFactor = (1 + direction.Length() / 500);
													
													velocity = ((self.GetVelocity() + Vector(0,0,166)) + (direction * (1 / direction.Length()) * (1 - dir2.gnome_attack_force) * distanceFactor));
													
													if((self.GetOrigin() - victim.GetOrigin()).Length() < (dir2.gnome_attack_range * 0.35))
													{
														targetorigin = victim.GetOrigin();
														self.GetScriptScope().gnome_vszom_targetorigin = victim.GetOrigin();
														if(self.GetScriptScope().gnome_vszom_target != 1) self.GetScriptScope().gnome_vszom_target = 1;
														self.SetForwardVector(RotateOrientation(self.GetAngles(), (victim.GetAngles() - self.GetAngles())).Forward());
													}
													else
													{
														targetorigin = victim.GetOrigin() + Vector(0,0,1.3);
														self.GetScriptScope().gnome_vszom_targetorigin = victim.GetOrigin();
														if(self.GetScriptScope().gnome_vszom_target != 1) self.GetScriptScope().gnome_vszom_target = 1;
														self.SetForwardVector(RotateOrientation(self.GetAngles(), (victim.GetAngles() - self.GetAngles())).Forward());
													}
													
												}
											}
											
										}
										if(Entities.FindByClassnameWithin(null, "player", self.GetOrigin(), dir.gnome_attack_range))
										{
											local victim = null;
											while(victim = Entities.FindByClassname(victim, "player"))
											{
												if(victim.GetZombieType() <= 8 && (self.GetOrigin() - victim.GetOrigin()).Length() <= dir.gnome_attack_range)
												{
													local direction = (self.GetOrigin() - victim.GetOrigin());
													local distanceFactor = (1 + direction.Length() / 500);
													
													if(!victim.IsDead() && !victim.IsDying())
													{
														velocity = ((self.GetVelocity() + Vector(0,0,166)) + (direction * (1 / direction.Length()) * (1 - dir2.gnome_attack_force) * distanceFactor));
														
														if((self.GetOrigin() - victim.GetOrigin()).Length() < (dir2.gnome_attack_range * 0.35))
														{
															targetorigin = victim.GetOrigin();
															self.GetScriptScope().gnome_vszom_targetorigin = victim.GetOrigin();
															if(self.GetScriptScope().gnome_vszom_target != 1) self.GetScriptScope().gnome_vszom_target = 1;
															self.SetForwardVector(RotateOrientation(self.GetAngles(), (victim.GetAngles() - self.GetAngles())).Forward());
														}
														else
														{
															targetorigin = victim.GetOrigin() + Vector(0,0,1.3);
															self.GetScriptScope().gnome_vszom_targetorigin = victim.GetOrigin();
															if(self.GetScriptScope().gnome_vszom_target != 1) self.GetScriptScope().gnome_vszom_target = 1;
															self.SetForwardVector(RotateOrientation(self.GetAngles(), (victim.GetAngles() - self.GetAngles())).Forward());
														}
														
													}
													
													
												}
											}
											
										}
										if(Entities.FindByClassnameWithin(null, "witch", self.GetOrigin(), dir.gnome_attack_range))
										{
											local victim = null;
											while(victim = Entities.FindByClassname(victim, "witch"))
											{
												if(victim.GetHealth() > 0 && (self.GetOrigin() - victim.GetOrigin()).Length() <= dir.gnome_attack_range)
												{
													local direction = (self.GetOrigin() - victim.GetOrigin());
													local distanceFactor = (1 + direction.Length() / 500);
													
													if(NetProps.GetPropFloat(victim, "m_rage") >= 1 || NetProps.GetPropFloat(victim, "m_wanderrage") >= 1)
													{
														velocity = ((self.GetVelocity() + Vector(0,0,166)) + (direction * (1 / direction.Length()) * (1 - dir2.gnome_attack_force) * distanceFactor));
														
														if((self.GetOrigin() - victim.GetOrigin()).Length() < (dir2.gnome_attack_range * 0.35))
														{
															targetorigin = victim.GetOrigin();
															self.GetScriptScope().gnome_vszom_targetorigin = victim.GetOrigin();
															if(self.GetScriptScope().gnome_vszom_target != 1) self.GetScriptScope().gnome_vszom_target = 1;
															self.SetForwardVector(RotateOrientation(self.GetAngles(), (victim.GetAngles() - self.GetAngles())).Forward());
														}
														else
														{
															targetorigin = victim.GetOrigin() + Vector(0,0,1.3);
															self.GetScriptScope().gnome_vszom_targetorigin = victim.GetOrigin();
															if(self.GetScriptScope().gnome_vszom_target != 1) self.GetScriptScope().gnome_vszom_target = 1;
															self.SetForwardVector(RotateOrientation(self.GetAngles(), (victim.GetAngles() - self.GetAngles())).Forward());
														}
														
													}
													
												}
											}
											
										}
										
										
										if(self.GetScriptScope().gnome_vszom_target != 0)
										{
											if(Time() >= self.GetScriptScope().gnome_vszom_cooldown + dir2.gnome_attack_cooldown)
											{
												self.GetScriptScope().gnome_vszom_target = 0;
												self.GetScriptScope().gnome_vszom_cooldown = Time();
												dir2.SpawnMiniGnome(self, velocity);
												if(dir2.gnome_ammo_consumption > 0)
												{
													if(Time() >= self.GetScriptScope().gnome_vszom_ammo + dir2.gnome_ammo_consumption)
													{
														self.GetScriptScope().gnome_vszom_ammo = Time();
														if(dir2.GetPrimarySlot(owner) != null)
														{
															if(dir2.GetPrimaryAmmo(owner) > 0)
															{
																dir2.SetPrimaryAmmo(owner, dir2.GetPrimaryAmmo(owner) - 1);
																
															}
															else
															{
																owner.TakeDamage(1,6,owner);
															}
															
														}
														else
														{
															
															owner.TakeDamage(1,6,owner);
														}
														
													}
													
												}
												
											}
											
										}
										
									}
								}
								
							}
							return 0.1;
						}
					}
					AddThinkToEnt(gnomewarrior, "GnomeMiniLauncher");
					printl("Added 'THINKER' to " + gnomewarrior);
					
				}
				
			}
		}
		
		
	}
	function GenerateAmmoDealerFile()
	{
		local DefaultToggleFile = "";
		
		local AcidEvasionToggleFile =
		[
			"gnome_reaction = 0",
			"gnome_attack_damage = 50",
			"gnome_attack_cooldown = 0.5",
			"gnome_attack_force = 250",
			"gnome_attack_range = 1000",
			"gnome_ammo_consumption = 1",
			"dissapearing_gnome_ball = 0",
			".",
			".",
			"// ====== TOGGLE SETTING INFO ======",
			"//gnome_reaction= This controls gnome's reaction when a survivor is approaching him.",
			"0= Default. Gnome will move & turn around in one place randomly.",
			"1= Gnome will look at the survivor approaching him.",
			".",
			"//gnome_attack_damage= The damage of mini gnome launcher.",
			"1 or below= The damage is 1.",
			"2 or above= The damage is (1 * value).",
			".",
			"//gnome_attack_cooldown= The attack cooldown. Min value is 0.1",
			"0.1 or below= The cooldown is 0.1 second per attack.",
			"0.1 or above= The cooldown is (1 * value) second(s).",
			".",
			"//gnome_attack_range= The attack range of mini gnome launcher. Min valus is 1, & max is 2000",
			"1 or below= The range is 1.",
			"2 or above= The range is (1 * value).",
			".",
			"//gnome_ammo_consumption= How much primary ammo will be consumed.If there's no primary ammo or no primary gun at all, health will be consumed instead. The value can be in decimals.",
			"0= Off, no ammo consumption.",
			"above 0= The ammo consumption is 1 ammo per value (second). (Examples: If the value is set to 0.5, it consumes 1 ammo per 0.5 second. If the value is set to 2, 1 ammo will be consumed every 2 second)",
			".",
			"//dissapearing_gnome_ball= When enabled, the gnome ball will disappear immediately after it successfully hits a zombie. It still bounces normally if it doesn't hit zombie.",
			"0= Off.",
			"1= On.",
			".",
			".",
			"// =================================",
			"//Notes: This file is generated automatically when using this mod for the first time. To reset the this toggle back to the default, delete the file & then reload your gun.",
			"."
			
		]
		
		foreach (line in AcidEvasionToggleFile)
		{
			DefaultToggleFile = DefaultToggleFile + line + "\n";
		}
		if(!MercilessToggleFileCheck("kurochama/gnome vs zombies cfg/gnome vs zombies.txt"))
		{
			
			StringToFile("kurochama/gnome vs zombies cfg/gnome vs zombies.txt", DefaultToggleFile);
			printl("The 'gnome vs zombies.txt' file can't be found. Generating a new 'gnome vs zombies.txt' file...");
			
		}
		
	}
	function LoadSpecificConfigFile(filename)
	{
		local dir = DirectorScript.kuro_GnomeVSZombies;
		local trigger = 0;
		if(!FileToString(filename))
		{
			return;
		}
		local files = FileToString(filename);
		local toggles = split(files, "\r\n");
		foreach(toggle in toggles)
		{
			if(toggle && toggle != "")
			{
				toggle = strip(toggle);
				local idx = toggle.find(" = ");
				if(idx != null)
				{
					local togglecommand = toggle.slice(0, idx);
					local togglevalue = toggle.slice(idx + 3);
					local togglevalue2 = null;
					if(togglecommand == "dissapearing_gnome_ball")
					{
						dissapearing_gnome_ball = togglevalue.tointeger();
						
					}
					if(togglecommand == "gnome_reaction")
					{
						gnome_reaction = togglevalue.tointeger();
						
					}
					if(togglecommand == "gnome_attack_damage")
					{
						gnome_attack_damage = togglevalue.tointeger();
						
					}
					if(togglecommand == "gnome_attack_force")
					{
						gnome_attack_force = togglevalue.tointeger();
						
					}
					if(togglecommand == "gnome_attack_range")
					{
						gnome_attack_range = togglevalue.tointeger();
						
					}
					if(togglecommand == "gnome_attack_cooldown")
					{
						gnome_attack_cooldown = togglevalue.tofloat();
						
					}
					if(togglecommand == "gnome_ammo_consumption")
					{
						gnome_ammo_consumption = togglevalue.tofloat();
						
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
	function VectorFromQAngle2(angles, radiusx, radiusy, radiusz)
	{
		local function ToRad(angle)
		{
			return (angle * PI) / 180;
		}
		local yaw = ToRad(angles.Yaw());
		local pitch = ToRad(-angles.Pitch());
		local x = radiusx * cos(yaw) * cos(pitch);
		local y = radiusy * sin(yaw) * cos(pitch);
		local z = radiusz * sin(pitch);
		return Vector(x, y, z);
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
	function GetPrimaryAmmo(kent)
	{
		local primary = GetPrimarySlot(kent);
		if(primary != null)
		{
			local playerweapon = null;
			while(playerweapon = Entities.FindByClassname(playerweapon, primary))
			{
				if(playerweapon.GetOwnerEntity() == kent)
				{
					return NetProps.GetPropIntArray(kent, "m_iAmmo", NetProps.GetPropInt(playerweapon, "m_iPrimaryAmmoType"));
				}
				
			}
			
		}
		return null;
	}
	function SetPrimaryAmmo(kent, ammo)
	{
		local primary = GetPrimarySlot(kent);
		if(primary != null)
		{
			local playerweapon = null;
			while(playerweapon = Entities.FindByClassname(playerweapon, primary))
			{
				if(playerweapon.GetOwnerEntity() == kent)
				{
					return NetProps.SetPropIntArray(kent, "m_iAmmo", ammo, NetProps.GetPropInt(playerweapon, "m_iPrimaryAmmoType"));
				}
				
			}
			
		}
		return null;
	}
	
	function SetSecondaryLaserUpgrade(kent)
	{
		local primary = GetSecondarySlot(kent);
		if(primary != null)
		{
			if(primary != "weapon_melee")
			{
				local playerweapon = null;
				while(playerweapon = Entities.FindByClassname(playerweapon, primary))
				{
					if(playerweapon.GetOwnerEntity() == kent)
					{
						return NetProps.SetPropInt(playerweapon, "m_upgradeBitVec", 4);
					}
					
				}
				
			}
			
		}
		return null;
	}
	function GetPrimarySlot(player)
	{
		local invTable = {};
		GetInvTable(player, invTable);

		if(!("slot0" in invTable))
			return null;
			
		local weapon = invTable.slot0;
		
		if(weapon)
			return weapon.GetClassname();
			
		return null;
	}
	function GetSecondarySlot(player)
	{
		local invTable = {};
		GetInvTable(player, invTable);

		if(!("slot1" in invTable))
			return null;
			
		local weapon = invTable.slot1;
		
		if(weapon)
			return weapon.GetClassname();
			
		return null;
	}
	function SpawnMiniGnome(kent, velocity)
	{
		local dir = DirectorScript.kuro_GnomeVSZombies;
		local minignome = SpawnEntityFromTable("pipe_bomb_projectile", {
			targetname = "kurognome_mini"
			
		});
		NetProps.SetPropEntity(minignome, "m_hOwnerEntity", NetProps.GetPropEntity(kent, "m_hOwnerEntity"));
		NetProps.SetPropFloat(minignome, "m_flModelScale", 0.5);
		NetProps.SetPropInt(minignome, "m_iWorldModelIndex", NetProps.GetPropInt(kent, "m_iWorldModelIndex"));
		NetProps.SetPropInt(minignome, "m_nModelIndex", NetProps.GetPropInt(kent, "m_nModelIndex"));
		NetProps.SetPropString(minignome, "m_ModelName", NetProps.GetPropString(kent, "m_ModelName"));
		minignome.SetOrigin(kent.GetOrigin() + Vector(0,0,36));
		
		minignome.ApplyAbsVelocityImpulse(velocity);
		DoEntFire("!self", "ignite", "", 0, null, minignome);
		DoEntFire("!self", "kill", "", 2.0, null, minignome);
		
		if(minignome.ValidateScriptScope())
		{
			if(!("minignome_teleport_delay" in minignome.GetScriptScope()))
			{
				minignome.GetScriptScope()["minignome_teleport_delay"] <- Time();
			}
			
			local entity_entityscript = minignome.GetScriptScope();
			entity_entityscript["GnomeProjectileThink"] <- function()
			{
				local dir2 = DirectorScript.kuro_GnomeVSZombies;
				
				if(self.ValidateScriptScope() && kent.ValidateScriptScope())
				{
					if(NetProps.GetPropEntity(self, "m_hOwnerEntity") != null)
					{
						local owner = NetProps.GetPropEntity(kent, "m_hOwnerEntity");
						
						if(Entities.FindByClassnameWithin(null, "player", self.GetOrigin(), 100))
						{
							local victim = Entities.FindByClassnameWithin(null, "player", self.GetOrigin(), 100);
							
							if(victim.GetZombieType() <= 8)
							{
								if(!victim.IsDead() && !victim.IsDying())
								{
									if(victim.GetZombieType() == 8)
									{
										if(RandomInt(1,100) <= 20)
										{
											victim.Stagger(self.GetOrigin());
										}
									}
									if(victim.GetZombieType() < 7)
									{
										victim.Stagger(self.GetOrigin());
									}
									victim.TakeDamage(dir2.gnome_attack_damage, 6, owner);
									if(dir2.dissapearing_gnome_ball) self.Kill();
								}
							}
						}
						if(Entities.FindByClassnameWithin(null, "infected", self.GetOrigin(), 100))
						{
							local victim = Entities.FindByClassnameWithin(null, "infected", self.GetOrigin(), 100);
							
							if(victim.GetHealth() > 0)
							{
								victim.TakeDamage(dir2.gnome_attack_damage, ((1 << 24) + (1 << 25)), owner);
								if(dir2.dissapearing_gnome_ball) self.Kill();
							}
						}
						if(Entities.FindByClassnameWithin(null, "witch", self.GetOrigin(), 100))
						{
							local victim = Entities.FindByClassnameWithin(null, "witch", self.GetOrigin(), 100);
							
							if(victim.GetHealth() > 0)
							{
								if(RandomInt(1,100) <= 30)
								{
									victim.TakeDamage(dir2.gnome_attack_damage, 66, owner);
									if(dir2.dissapearing_gnome_ball) self.Kill();
								}
								else
								{
									victim.TakeDamage(dir2.gnome_attack_damage, 6, owner);
									if(dir2.dissapearing_gnome_ball) self.Kill();
								}
								
							}
						}
						if(Entities.FindByClassnameWithin(null, "prop_*", self.GetOrigin(), 100))
						{
							local victim = Entities.FindByClassnameWithin(null, "prop_*", self.GetOrigin(), 100);
							
							victim.TakeDamage(dir2.gnome_attack_damage, (1 << 25), owner);
							
						}
						if(Entities.FindByClassnameWithin(null, "func_*", self.GetOrigin(), 100))
						{
							local victim = Entities.FindByClassnameWithin(null, "func_*", self.GetOrigin(), 100);
							
							victim.TakeDamage(dir2.gnome_attack_damage, (1 << 25), owner);
							
						}
						
						if(("gnome_vszom_targetorigin" in kent.GetScriptScope()) && ("minignome_teleport_delay" in self.GetScriptScope()))
						{
							if(kent.GetScriptScope().gnome_vszom_targetorigin !=Vector(0,0,0) && Time() >= self.GetScriptScope().minignome_teleport_delay + 1.5)
							{
								self.GetScriptScope().minignome_teleport_delay = Time();
								self.SetOrigin(kent.GetScriptScope().gnome_vszom_targetorigin);
							}
						}
					}
				}
				return 0.1;
			}
		}
		AddThinkToEnt(minignome, "GnomeProjectileThink");
		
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
	
	function DelayedNotif()
	{
		ClientPrint(null, 5, "\x05" + "Gnome Ammo Dealer" + "\x04" + " has spawned somewhere...");
	}
	function OnGameEvent_player_use(event)
	{
		local dir = DirectorScript.kuro_GnomeVSZombies;
		local kent = GetPlayerFromUserID(event.userid);
		local entity = null;
		if("targetid" in event)
		{
			entity = EntIndexToHScript(event.targetid);
		}
		if(kent.IsSurvivor())
		{
			if(IsAvailableEntity(entity))
			{
				if(entity.GetClassname().find("weapon_amm") != null)
				{
					if(NetProps.GetPropString(entity, "m_ModelName").find("gnome") != null)
					{
						if(GetPrimarySlot(kent) != null)
						{
							if(!IsPlayerABot(kent)) kent.GiveItem("gnome");
							kent.GiveUpgrade(DirectorScript.UPGRADE_LASER_SIGHT);
							if(GetPrimarySlot(kent) == "weapon_grenade_launcher")
							{
								if(GetPrimaryAmmo(kent) < Convars.GetFloat("ammo_grenadelauncher_max"))
								{
									SetPrimaryAmmo(kent, Convars.GetFloat("ammo_grenadelauncher_max"));
									EmitSoundOn("BaseCombatCharacter.AmmoPickup", kent);
								}
								
							}
							if(GetPrimarySlot(kent) == "weapon_rifle_m60")
							{
								if(GetPrimaryAmmo(kent) < 300)
								{
									SetPrimaryAmmo(kent, 300);
									EmitSoundOn("BaseCombatCharacter.AmmoPickup", kent);
								}
								
							}
							
						}
						if(GetSecondarySlot(kent) != null)
						{
							if(GetSecondarySlot(kent) != "weapon_melee" && GetSecondarySlot(kent) != "weapon_chainsaw")
							{
								SetSecondaryLaserUpgrade(kent);
							}
						}
						
					}
				}
			}
		}
		
	}
	
	function OnGameEvent_entity_shoved(event)
	{
		local dir = DirectorScript.kuro_GnomeVSZombies;
		local entDamage = {}
		local kent = GetPlayerFromUserID(event.attacker);
		
		if(kent.IsSurvivor())
		{
			if(GetButtonPressed(kent, dir.ScoreButton))
			{
				local entity = null;
				while(entity = Entities.FindByClassnameWithin(entity,"prop_*", kent.GetOrigin(), 150))
				{
					if(entity.GetName().find("kuro_gnome_vs_zombie_main") != null)
					{
						EmitSoundOn("Moustachio_STRENGTHATTRACT_RANDOMLAUGH", entity);
						entity.Kill();
						kent.GiveItem("gnome");
					}
				}
				
			}
		}
	}
	function OnGameEvent_weapon_fire(event)
	{
		local dir = DirectorScript.kuro_GnomeVSZombies;
		local entDamage = {}
		local kent = GetPlayerFromUserID(event.userid);
		
		if(kent.IsSurvivor())
		{
			if(GetActiveMainWeapon(kent) == "weapon_gnome")
			{
				if(GetButtonPressed(kent, dir.ScoreButton))
				{
					kent.DropItem(GetActiveMainWeapon(kent));
				}
			}
		}
	}
	function OnGameEvent_weapon_drop(event)
	{
		local dir = DirectorScript.kuro_GnomeVSZombies;
		local entDamage = {}
		local kent = GetPlayerFromUserID(event.userid);
		local entity = null;
		if("propid" in event)
		{
			entity = EntIndexToHScript(event.propid);
		}
		
		if(kent.IsSurvivor())
		{
			if(IsAvailableEntity(entity))
			{
				if(NetProps.GetPropString(entity, "m_ModelName").find("gnome") != null)
				{
					if(GetButtonPressed(kent, dir.ScoreButton))
					{
						entity.Kill();
						
						SpawnGnomeVsZombie(kent);
					}
					
				}
				
			}
		}
	}
	
	function OnGameEvent_player_left_checkpoint(event)
	{
		local dir = DirectorScript.kuro_GnomeVSZombies;
		local kent = null;
		if("userid" in event)
		{
			kent = GetPlayerFromUserID(event.userid);
		}
		
		if(IsAvailableEntity(kent))
		{
			if(NetProps.GetPropInt(kent, "m_zombieClass") == 9)
			{
				SpawnGnomeSupplier(kent);
				
			}
		}
		
	}
	function OnGameEvent_player_spawn(event)
	{
		local dir = DirectorScript.kuro_GnomeVSZombies;
		local kent = GetPlayerFromUserID(event.userid);
		if(kent.IsSurvivor())
		{
			SpawnGnomeSupplier(kent);
		}
		
	}
	
	function OnGameEvent_weapon_reload(event)
	{
		local dir = DirectorScript.kuro_GnomeVSZombies;
		
		local kent = GetPlayerFromUserID(event.userid);
		if(kent.IsSurvivor())
		{
			if(!IsPlayerABot(kent))
			{
				if(!MercilessToggleFileCheck("gnome vs zombies cfg/gnome vs zombies.txt")) GenerateAmmoDealerFile();
				LoadSpecificConfigFile("gnome vs zombies cfg/gnome vs zombies.txt");
				
			}
			if(dir.gnome_attack_damage < 1) gnome_attack_damage = 1;
			if(dir.gnome_attack_range < 1) gnome_attack_range = 1;
			if(dir.gnome_attack_range > 2000) gnome_attack_range = 2000;
			if(dir.gnome_attack_cooldown < 0.1) gnome_attack_cooldown = 0.1;
			if(dir.gnome_attack_force < 150) gnome_attack_force = 150;
		}
	}
	function OnGameEvent_round_start_post_nav(event)
	{
		if(!MercilessToggleFileCheck("gnome vs zombies cfg/gnome vs zombies.txt")) GenerateAmmoDealerFile();
		LoadSpecificConfigFile("gnome vs zombies cfg/gnome vs zombies.txt");
		
	}
	function GetEntityNumber(player, target, range)
	{
		local table = {};
		local i = -1;
		if((player.GetOrigin() - target.GetOrigin()).Length() > range)
		{
			table[++i] <- target;
		}
		return table;
	}
	function SpawnGnomeSupplier(kent)
	{
		if(!Entities.FindByName(null, "kuro_gnome_vs_zombie_base"))
		{
			local gnome_ammo_dealer = SpawnEntityFromTable("weapon_ammo_spawn", {
				model = "models/props_junk/gnome.mdl",
				targetname = "kuro_gnome_vs_zombie_base",
				count = 1,
				spawnflags = 9,
				solid = 6,
				skin = 0,
				body = 0,
				angles = Vector(0, RandomFloat(0, 360), 0)
				
			});
			gnome_ammo_dealer.SetOrigin(kent.EyePosition() + VectorFromQAngle(kent.EyeAngles(), 3.6));
			EnableGlow(gnome_ammo_dealer);
			
			if(gnome_ammo_dealer.ValidateScriptScope())
			{
				local entity_entityscript = gnome_ammo_dealer.GetScriptScope();
				entity_entityscript["GnomeOnBase"] <- function()
				{
					local dir2 = DirectorScript.kuro_GnomeVSZombies;
					
					if(!Entities.FindByClassnameWithin(null, "player", self.GetOrigin(), 150))
					{
						return;
					}
					else
					{
						for(local zombienearby; zombienearby = Entities.FindByClassnameWithin(zombienearby, "player", self.GetOrigin(), 150); )
						{
							if(zombienearby.IsSurvivor())
							{
								if(!zombienearby.IsDead())
								{
									if(dir2.gnome_reaction == 0)
									{
										self.SetForwardVector(RotateOrientation(self.GetAngles(), (zombienearby.GetAngles() + self.GetAngles())).Forward());
										
									}
									else
									{
										self.SetForwardVector(RotateOrientation(self.GetAngles(), (zombienearby.GetAngles() - self.GetAngles())).Forward());
										
									}
									
								}
								
							}
							
						}
						
					}
					return 0.3;
				}
			}
			AddThinkToEnt(gnome_ammo_dealer, "GnomeOnBase");
			printl("Added 'THINKER' to " + gnome_ammo_dealer);
			
			for(local zombienearby; zombienearby = Entities.FindByClassname(zombienearby, "player"); )
			{
				if(zombienearby.IsSurvivor())
				{
					if(!IsPlayerABot(zombienearby))
					{
						ShowSpecialHint(zombienearby, ("Gnome Army Supplier " + gnome_ammo_dealer.GetEntityIndex() + " has spawned near you... Look around..."), "icon_tip", 255, 255, 0, 6.6, 9);
						
					}
				}
			}
			
		}
		
		
	}
}
printl("The 'GNOME VS ZOMBIES' mod is launched.");
__CollectGameEventCallbacks(DirectorScript.kuro_GnomeVSZombies);