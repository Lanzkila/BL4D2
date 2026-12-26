DirectorScript.kuro_holy_rest_area <-
{
	heal_amount = 1
	auto_revive_from_incap = 0
	auto_revive_from_death = 0
	auto_ammo_regen = 1
	medical_cabinet_sanctuary = 0
	finale_sanctuary = 0
	zombie_exorcism = 1
	sanctuary_marker = 1
	manual_restarea_anchors = []	// Runtime anchors for manually selected props.
	manual_restarea_limit = 16
	divine_protection = 0
	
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
	
	function MercilessToggleFileCheck(filename)
	{
		local files = FileToString(filename);
		if(!files)
		{
			return false;
		}
		return true;
	}
	function GenerateSanctuaryFile()
	{
		local DefaultToggleFile = "";
		
		local CfgToggleFile =
		[
			"heal_amount = 1",
			"auto_revive_from_incap = 0",
			"auto_revive_from_death = 0",
			"auto_ammo_regen = 1",
			"medical_cabinet_sanctuary = 1",
			"zombie_exorcism = 1",
			"sanctuary_marker = 1",
			"divine_protection = 0",
			"finale_sanctuary = 0",
			"."
			"."
			"."
			"// ====== TOGGLE SETTING INFO ======",
			"//heal_amount= How much heal amount per 0.5 second when staying in 'Holy Rest Area'. Black & white debuff is removed if health is restored above 75.",
			"0= Off, no healing.",
			"1 or above= On, heal amount is (1 * value) per 0.5 second.",
			".",
			"//auto_revive_from_incap= When enabled, the incapped survivors will stand up automatically when they're in the 'Holy Rest Area'.",
			"0= Off.",
			"1= On.",
			"2= On, & the revive count is reset to 0.",
			".",
			"//auto_revive_from_death= When enabled, survivors can rise from death without defib in 'Holy Rest Area'. However, it takes around 10-15 seconds after death before the dead survivor comes back to life.",
			"0= Off.",
			"1= On.",
			".",
			"//auto_ammo_regen= Ammo will be refilled automatically in the 'Holy Rest Area'. Shotguns= Random 1-5 ammo per 0.5 second, others= Random 5-25 ammo per 0.5 second.",
			"0= Off.",
			"1= On.",
			".",
			"//medical_cabinet_sanctuary= When enabled, medical cabinets can also deploy 'Holy Rest Area'.",
			"0= Off.",
			"1= On.",
			".",
			"//zombie_exorcism= When enabled, zombies entering the 'Holy Rest Area' will be burned. The burn damage is equal to 10% of zombie's remaining health every 0.5 second.",
			"0= Off.",
			"1= On.",
			".",
			"//sanctuary_marker= When enabled, the center point of the sanctuary will have some fireworks launched to the sky. This also affects the firework interval, in case if you want the firework to be fired less frequently",
			"0= Off.",
			"1= On, firework re-fire interval is (value * 0.5) second.",
			".",
			"//divine_protection= When enabled, survivors get damage resist from any attacks other than friendlyfire & self damage. It's ineffective against instant-death & instant-incap damage. Max value = 100 (100% damage resis, no damage)",
			"0= Off.",
			"1= On, damage resist is (value * 1%).",
			".",
			"//finale_sanctuary= When enabled, finale area near the radio/ switch to start the finale will become a sanctuary. You can also use 'sanctuary_marker' to mark the finale area with fireworks.",
			"0= Off.",
			"1= On.",
			"2= On, & scavenge spots (for gascan & cola) on the finale also become sanctuary spots.",
			".",
			".",
			".",
			"// =================================",
			"//Notes: This file is generated automatically when using this mod for the first time. To make the changes in the cfg file take effect, press TAB + RELOAD when reloading your gun. To reset the this toggle back to the default, delete the file & then press TAB + RELOAD to reload your gun.",
			"."
			
		]
		
		foreach (line in CfgToggleFile)
		{
			DefaultToggleFile = DefaultToggleFile + line + "\n";
		}
		if(!MercilessToggleFileCheck("kurochama/holy rest area/holy rest area.txt"))
		{
			
			StringToFile("kurochama/holy rest area/holy rest area.txt", DefaultToggleFile);
			printl("The 'holy rest area.txt' file can't be found. Generating a new 'holy rest area.txt' file...");
			
		}
		
	}
	function LoadSpecificConfigFile(filename)
	{
		local dir = DirectorScript.kuro_holy_rest_area;
		local trigger = 0;
		local files = FileToString(filename);
		if(!files)
		{
			return;
		}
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
					if(toggle.find("//") != null || toggle.find("===") != null)
					{
						trigger = 1;
					}
					else
					{
						if(togglecommand == "finale_sanctuary")
						{
							dir.finale_sanctuary = togglevalue.tointeger();
							
						}
						if(togglecommand == "divine_protection")
						{
							dir.divine_protection = togglevalue.tointeger();
							
						}
						if(togglecommand == "heal_amount")
						{
							dir.heal_amount = togglevalue.tointeger();
							
						}
						if(togglecommand == "auto_revive_from_incap")
						{
							dir.auto_revive_from_incap = togglevalue.tointeger();
							
						}
						if(togglecommand == "auto_revive_from_death")
						{
							dir.auto_revive_from_death = togglevalue.tointeger();
							
						}
						if(togglecommand == "auto_ammo_regen")
						{
							dir.auto_ammo_regen = togglevalue.tointeger();
							
						}
						if(togglecommand == "medical_cabinet_sanctuary")
						{
							dir.medical_cabinet_sanctuary = togglevalue.tointeger();
							
						}
						if(togglecommand == "zombie_exorcism")
						{
							dir.zombie_exorcism = togglevalue.tointeger();
							
						}
						if(togglecommand == "sanctuary_marker")
						{
							dir.sanctuary_marker = togglevalue.tointeger();
							
						}
						
					}
				}
				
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
	
	function SpawnRaphaelSanctuary()
	{
		local dir = DirectorScript.kuro_holy_rest_area;
		for(local owneditem; owneditem = Entities.FindByClassname(owneditem, "*"); )
		{
			if(NetProps.GetPropString(owneditem, "m_ModelName").find("medicalcabin") != null)
			{
				if(dir.medical_cabinet_sanctuary != 0)
				{
					if(owneditem.ValidateScriptScope())
					{
						local entity_entityscript = owneditem.GetScriptScope();
						entity_entityscript["SanctuaryThink"] <- function()
						{
							local dir2 = DirectorScript.kuro_holy_rest_area;
							local entDamage = {};
							
							function IsEntityNearby(kent, entity)
							{
								local playerweapon = null;
								while(playerweapon = Entities.FindByClassname(playerweapon, "*"))
								{
									if(playerweapon != kent)
									{
										if(entity == "special_inf")
										{
											if(playerweapon.GetClassname() == "player")
											{
												if(playerweapon.GetZombieType() <= 8)
												{
													if(!playerweapon.IsDead() && !playerweapon.IsDying())
													{
														if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
														{
															return true;
														}
														
													}
												}
											}
										}
										else if(entity == "survivor_team")
										{
											if(playerweapon.GetClassname() == "player")
											{
												if(playerweapon.GetZombieType() == 9)
												{
													if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
													{
														return true;
													}
													
												}
											}
										}
										else
										{
											if(playerweapon.GetClassname() == entity)
											{
												if(playerweapon.GetHealth() > 0)
												{
													if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
													{
														return true;
													}
												}
											}
										}
										
									}
									
								}
								return false;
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
							
							if(dir2.sanctuary_marker != 0)
							{
								local particletarget = SpawnEntityFromTable("info_particle_target", {
									origin = self.GetOrigin()
									
								});
								
								local particle = SpawnEntityFromTable("info_particle_system", {
									effect_name = "fireworks_01",
									cpoint1 = "#" + self.GetEntityIndex()
									
								});
								particle.SetOrigin((self.GetOrigin() + Vector(0,0,6)));
								
								DoEntFire("!self", "Start", "", 0, null, particle);
								DoEntFire("!self", "Kill", "", 0.25, null, particle);
								DoEntFire("!self", "Kill", "", 0.25, null, particletarget);
								
							}
							if(IsEntityNearby(self, "survivor_team"))
							{
								for(local owner; owner = Entities.FindByClassname(owner, "player"); )
								{
									if(owner.IsSurvivor())
									{
										if((self.GetOrigin() - owner.GetOrigin()).Length() <= 300)
										{
											if(dir2.auto_revive_from_death != 0)
											{
												if(owner.IsDead())
												{
													owner.ReviveByDefib();
												}
											}
											if(dir2.auto_revive_from_incap != 0)
											{
												if(owner.IsIncapacitated())
												{
													for(local common; common = Entities.FindByClassname(common, "player"); )
													{
														if(common.GetZombieType() <= 8)
														{
															if(common.GetZombieType() == 1)
															{
																common.Stagger(owner.GetOrigin());
															}
															else
															{
																if((owner.GetOrigin() - common.GetOrigin()).Length() <= 200)
																{
																	common.Stagger(owner.GetOrigin());
																}
															}
															
														}
													}
													owner.ReviveFromIncap();
													if(dir2.auto_revive_from_incap >= 2)
													{
														if(NetProps.GetPropInt(owner, "m_currentReviveCount") > 0)
														{
															owner.SetReviveCount(0);
															
														}
														
													}
												}
											}
											
											if(dir2.auto_ammo_regen != 0)
											{
												if(GetPrimarySlot(owner) != null)
												{
													if(RandomInt(0,100) <= 100)
													{
														if(GetPrimarySlot(owner) == "weapon_pumpshotgun" || GetPrimarySlot(owner) == "weapon_autoshotgun" || GetPrimarySlot(owner) == "weapon_shotgun_shrome" || GetPrimarySlot(owner) == "weapon_shotgun_spas")
														{
															owner.GiveAmmo(RandomInt(1,5));
														}
														else
														{
															owner.GiveAmmo(RandomInt(5,25));
															
														}
													}
													
												}
												
											}
											if(owner.GetHealth() < NetProps.GetPropInt(owner, "m_iMaxHealth"))
											{
												owner.SetHealth(owner.GetHealth() + dir2.heal_amount);
												
												if(owner.GetHealth() > 75)
												{
													if(NetProps.GetPropInt(owner, "m_currentReviveCount") > 0)
													{
														owner.SetReviveCount(0);
														
													}
													if(NetProps.GetPropInt(owner, "m_isGoingToDie") != 0)
													{
														NetProps.SetPropInt(owner, "m_isGoingToDie", 0);
													}
													
												}
												
											}
											
											if(dir2.zombie_exorcism != 0)
											{
												if(IsEntityNearby(self, "infected"))
												{
													for(local common; common = Entities.FindByClassname(common, "infected"); )
													{
														if(common.GetHealth() > 0)
														{
															if((self.GetOrigin() - common.GetOrigin()).Length() <= 300)
															{
																common.TakeDamage(1, 72, owner);
															}
														}
														
													}
													
												}
												if(IsEntityNearby(self, "witch"))
												{
													for(local common; common = Entities.FindByClassname(common, "witch"); )
													{
														if(common.GetHealth() > 0)
														{
															if((self.GetOrigin() - common.GetOrigin()).Length() <= 300)
															{
																common.TakeDamage(6 + (common.GetHealth() * 0.1), 13, owner);
															}
														}
														
													}
													
												}
												if(IsEntityNearby(self, "special_inf"))
												{
													for(local common; common = Entities.FindByClassname(common, "player"); )
													{
														if(common.GetZombieType() <= 8)
														{
															if(!common.IsDead() && !common.IsDying())
															{
																if((self.GetOrigin() - common.GetOrigin()).Length() <= 300)
																{
																	common.TakeDamage(6 + (common.GetHealth() * 0.1), 13, owner);
																}
															}
															
														}
														
													}
													
												}
												if(IsEntityNearby(self, "insect_swarm"))
												{
													for(local common; common = Entities.FindByClassname(common, "insect_swarm"); )
													{
														if((self.GetOrigin() - common.GetOrigin()).Length() <= 300)
														{
															common.Kill();
														}
														
													}
													
												}
												
											}
										}
									}
									
								}
							}
							return 0.5;
						}
					}
					AddThinkToEnt(owneditem, "SanctuaryThink");
					printl("Added 'THINKER' to " + owneditem);
					
				}
				else
				{
					AddThinkToEnt(owneditem, null);
					
				}
			}
			if(RandomInt(0,100) <= 100)
			{
				if(owneditem.GetClassname().find("info_landmar") != null)
				{
					if(owneditem.ValidateScriptScope())
					{
						local entity_entityscript = owneditem.GetScriptScope();
						entity_entityscript["SanctuaryThink"] <- function()
						{
							local dir2 = DirectorScript.kuro_holy_rest_area;
							local entDamage = {};
							
							function IsEntityNearby(kent, entity)
							{
								local playerweapon = null;
								while(playerweapon = Entities.FindByClassname(playerweapon, "*"))
								{
									if(playerweapon != kent)
									{
										if(entity == "special_inf")
										{
											if(playerweapon.GetClassname() == "player")
											{
												if(playerweapon.GetZombieType() <= 8)
												{
													if(!playerweapon.IsDead() && !playerweapon.IsDying())
													{
														if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
														{
															return true;
														}
														
													}
												}
											}
										}
										else if(entity == "survivor_team")
										{
											if(playerweapon.GetClassname() == "player")
											{
												if(playerweapon.GetZombieType() == 9)
												{
													if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
													{
														return true;
													}
													
												}
											}
										}
										else
										{
											if(playerweapon.GetClassname() == entity)
											{
												if(playerweapon.GetHealth() > 0)
												{
													if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
													{
														return true;
													}
												}
											}
										}
										
									}
									
								}
								return false;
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
							
							if(dir2.sanctuary_marker != 0)
							{
								local particletarget = SpawnEntityFromTable("info_particle_target", {
									origin = self.GetOrigin()
									
								});
								
								local particle = SpawnEntityFromTable("info_particle_system", {
									effect_name = "fireworks_01",
									cpoint1 = "#" + self.GetEntityIndex()
									
								});
								particle.SetOrigin((self.GetOrigin() + Vector(0,0,6)));
								
								DoEntFire("!self", "Start", "", 0, null, particle);
								DoEntFire("!self", "Kill", "", 0.25, null, particle);
								DoEntFire("!self", "Kill", "", 0.25, null, particletarget);
								
							}
							if(IsEntityNearby(self, "survivor_team"))
							{
								for(local owner; owner = Entities.FindByClassname(owner, "player"); )
								{
									if(owner.IsSurvivor())
									{
										if((self.GetOrigin() - owner.GetOrigin()).Length() <= 300)
										{
											if(dir2.auto_revive_from_death != 0)
											{
												if(owner.IsDead())
												{
													owner.ReviveByDefib();
												}
											}
											if(dir2.auto_revive_from_incap != 0)
											{
												if(owner.IsIncapacitated())
												{
													for(local common; common = Entities.FindByClassname(common, "player"); )
													{
														if(common.GetZombieType() <= 8)
														{
															if(common.GetZombieType() == 1)
															{
																common.Stagger(owner.GetOrigin());
															}
															else
															{
																if((owner.GetOrigin() - common.GetOrigin()).Length() <= 200)
																{
																	common.Stagger(owner.GetOrigin());
																}
															}
															
														}
													}
													owner.ReviveFromIncap();
													if(dir2.auto_revive_from_incap >= 2)
													{
														if(NetProps.GetPropInt(owner, "m_currentReviveCount") > 0)
														{
															owner.SetReviveCount(0);
															
														}
														
													}
												}
											}
											
											if(dir2.auto_ammo_regen != 0)
											{
												if(GetPrimarySlot(owner) != null)
												{
													if(RandomInt(0,100) <= 100)
													{
														if(GetPrimarySlot(owner) == "weapon_pumpshotgun" || GetPrimarySlot(owner) == "weapon_autoshotgun" || GetPrimarySlot(owner) == "weapon_shotgun_shrome" || GetPrimarySlot(owner) == "weapon_shotgun_spas")
														{
															owner.GiveAmmo(RandomInt(1,5));
														}
														else
														{
															owner.GiveAmmo(RandomInt(5,25));
															
														}
													}
													
												}
												
											}
											if(owner.GetHealth() < NetProps.GetPropInt(owner, "m_iMaxHealth"))
											{
												owner.SetHealth(owner.GetHealth() + dir2.heal_amount);
												
												if(owner.GetHealth() > 75)
												{
													if(NetProps.GetPropInt(owner, "m_currentReviveCount") > 0)
													{
														owner.SetReviveCount(0);
														
													}
													if(NetProps.GetPropInt(owner, "m_isGoingToDie") != 0)
													{
														NetProps.SetPropInt(owner, "m_isGoingToDie", 0);
													}
													
												}
												
											}
											
											if(dir2.zombie_exorcism != 0)
											{
												if(IsEntityNearby(self, "infected"))
												{
													for(local common; common = Entities.FindByClassname(common, "infected"); )
													{
														if(common.GetHealth() > 0)
														{
															if((self.GetOrigin() - common.GetOrigin()).Length() <= 300)
															{
																common.TakeDamage(1, 72, owner);
															}
														}
														
													}
													
												}
												if(IsEntityNearby(self, "witch"))
												{
													for(local common; common = Entities.FindByClassname(common, "witch"); )
													{
														if(common.GetHealth() > 0)
														{
															if((self.GetOrigin() - common.GetOrigin()).Length() <= 300)
															{
																common.TakeDamage(6 + (common.GetHealth() * 0.1), 13, owner);
															}
														}
														
													}
													
												}
												if(IsEntityNearby(self, "special_inf"))
												{
													for(local common; common = Entities.FindByClassname(common, "player"); )
													{
														if(common.GetZombieType() <= 8)
														{
															if(!common.IsDead() && !common.IsDying())
															{
																if((self.GetOrigin() - common.GetOrigin()).Length() <= 300)
																{
																	common.TakeDamage(6 + (common.GetHealth() * 0.1), 13, owner);
																}
															}
															
														}
														
													}
													
												}
												if(IsEntityNearby(self, "insect_swarm"))
												{
													for(local common; common = Entities.FindByClassname(common, "insect_swarm"); )
													{
														if((self.GetOrigin() - common.GetOrigin()).Length() <= 300)
														{
															common.Kill();
														}
														
													}
													
												}
												
											}
										}
									}
									
								}
							}
							return 0.5;
						}
					}
					AddThinkToEnt(owneditem, "SanctuaryThink");
					printl("Added 'THINKER' to " + owneditem);
					
				}
				
			}
			
		}
	}
	function SpawnRaphaelSanctuary2()
	{
		local dir = DirectorScript.kuro_holy_rest_area;
		local owneditem = null;
		while(owneditem = Entities.FindByClassname(owneditem, "*"))
		{
			if(NetProps.GetPropString(owneditem, "m_ModelName").find("medicalcabin") != null)
			{
				if(dir.medical_cabinet_sanctuary != 0)
				{
					if(owneditem.ValidateScriptScope())
					{
						if(!("firework_marker" in owneditem.GetScriptScope()))
						{
							owneditem.GetScriptScope()["firework_marker"] <- Time();
						}
						
						local entity_entityscript = owneditem.GetScriptScope();
						entity_entityscript["SanctuaryThink"] <- function()
						{
							local dir2 = DirectorScript.kuro_holy_rest_area;
							local entDamage = {};
							
							function IsEntityNearby(kent, entity)
							{
								local playerweapon = null;
								while(playerweapon = Entities.FindByClassname(playerweapon, "*"))
								{
									if(playerweapon != kent)
									{
										if(entity == "special_inf")
										{
											if(playerweapon.GetClassname() == "player")
											{
												if(playerweapon.GetZombieType() <= 8)
												{
													if(!playerweapon.IsDead() && !playerweapon.IsDying())
													{
														if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
														{
															return true;
														}
														
													}
												}
											}
										}
										else if(entity == "survivor_team")
										{
											if(playerweapon.GetClassname() == "player")
											{
												if(playerweapon.GetZombieType() == 9)
												{
													if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
													{
														return true;
													}
													
												}
											}
										}
										else
										{
											if(playerweapon.GetClassname() == entity)
											{
												if(playerweapon.GetHealth() > 0)
												{
													if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
													{
														return true;
													}
												}
											}
										}
										
									}
									
								}
								return false;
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
							
							if(dir2.sanctuary_marker > 0)
							{
								if(self.ValidateScriptScope())
								{
									if(("firework_marker" in self.GetScriptScope()) && Time() >= self.GetScriptScope().firework_marker + (dir2.sanctuary_marker * 0.5))
									{
										self.GetScriptScope().firework_marker = Time();
										local particletarget = SpawnEntityFromTable("info_particle_target", {
											origin = self.GetOrigin()
											
										});
										
										local particle = SpawnEntityFromTable("info_particle_system", {
											effect_name = "fireworks_01",
											cpoint1 = "#" + self.GetEntityIndex()
											
										});
										particle.SetOrigin((self.GetOrigin() + Vector(0,0,6)));
										
										DoEntFire("!self", "Start", "", 0, null, particle);
										DoEntFire("!self", "Kill", "", 0.25, null, particle);
										DoEntFire("!self", "Kill", "", 0.25, null, particletarget);
										
									}
								}
								
							}
							for(local owner; owner = Entities.FindByClassnameWithin(owner, "player", self.GetOrigin(), 300); )
							{
								if(owner.IsSurvivor())
								{
									if(dir2.auto_revive_from_death != 0)
									{
										if(owner.IsDead())
										{
											owner.ReviveByDefib();
										}
									}
									if(dir2.auto_revive_from_incap != 0)
									{
										if(owner.IsIncapacitated())
										{
											for(local common; common = Entities.FindByClassname(common, "player"); )
											{
												if(common.GetZombieType() <= 8)
												{
													if(common.GetZombieType() == 1)
													{
														common.Stagger(owner.GetOrigin());
													}
													else
													{
														if((owner.GetOrigin() - common.GetOrigin()).Length() <= 200)
														{
															common.Stagger(owner.GetOrigin());
														}
													}
													
												}
											}
											owner.ReviveFromIncap();
											if(dir2.auto_revive_from_incap >= 2)
											{
												if(NetProps.GetPropInt(owner, "m_currentReviveCount") > 0)
												{
													owner.SetReviveCount(0);
													
												}
												
											}
										}
									}
									
									if(dir2.auto_ammo_regen != 0)
									{
										if(GetPrimarySlot(owner) != null)
										{
											if(RandomInt(0,100) <= 100)
											{
												if(GetPrimarySlot(owner) == "weapon_pumpshotgun" || GetPrimarySlot(owner) == "weapon_autoshotgun" || GetPrimarySlot(owner) == "weapon_shotgun_shrome" || GetPrimarySlot(owner) == "weapon_shotgun_spas")
												{
													owner.GiveAmmo(RandomInt(1,5));
												}
												else
												{
													owner.GiveAmmo(RandomInt(5,25));
													
												}
											}
											
										}
										
									}
									if(dir2.heal_amount != 0)
									{
										if(owner.GetHealth() < NetProps.GetPropInt(owner, "m_iMaxHealth"))
										{
											owner.SetHealth(owner.GetHealth() + dir2.heal_amount);
											
											if(owner.GetHealth() > 75)
											{
												if(NetProps.GetPropInt(owner, "m_currentReviveCount") > 0)
												{
													owner.SetReviveCount(0);
													
												}
												if(NetProps.GetPropInt(owner, "m_isGoingToDie") != 0)
												{
													NetProps.SetPropInt(owner, "m_isGoingToDie", 0);
												}
												
											}
											
										}
										
									}
									
									if(dir2.zombie_exorcism != 0)
									{
										for(local common; common = Entities.FindByClassnameWithin(common, "*", self.GetOrigin(), 300); )
										{
											if(common.GetClassname() == "infected")
											{
												if(common.GetHealth() > 0)
												{
													common.TakeDamage(1, 72, owner);
												}
												
											}
											if(common.GetClassname() == "witch")
											{
												if(common.GetHealth() > 0)
												{
													common.TakeDamage(6 + (common.GetHealth() * 0.1), 13, owner);
												}
												
											}
											if(common.GetClassname() == "player")
											{
												if(common.GetZombieType() <= 8)
												{
													if(!common.IsDead() && !common.IsDying())
													{
														common.TakeDamage(6 + (common.GetHealth() * 0.1), 13, owner);
													}
													
												}
												
											}
											if(common.GetClassname().find("_swarm") != null)
											{
												common.Kill();
											}
											
										}
										
									}
								}
								
							}
							return 0.5;
						}
					}
					AddThinkToEnt(owneditem, "SanctuaryThink");
					printl("Added 'THINKER' to " + owneditem);
					
				}
				else
				{
					AddThinkToEnt(owneditem, null);
					
				}
			}
			if(owneditem.GetClassname().find("trigger_final") != null)
			{
				if(dir.finale_sanctuary > 0)
				{
					if(owneditem.ValidateScriptScope())
					{
						if(!("firework_marker" in owneditem.GetScriptScope()))
						{
							owneditem.GetScriptScope()["firework_marker"] <- Time();
						}
						for(local scavengetarget; scavengetarget = Entities.FindByClassname(scavengetarget, "point_prop_use_target"); )
						{
							if(dir.finale_sanctuary >= 2)
							{
								if(scavengetarget.ValidateScriptScope())
								{
									if(!("firework_marker" in scavengetarget.GetScriptScope()))
									{
										scavengetarget.GetScriptScope()["firework_marker"] <- Time();
									}
									
									local entity_entityscript = scavengetarget.GetScriptScope();
									entity_entityscript["SanctuaryThink"] <- function()
									{
										local dir2 = DirectorScript.kuro_holy_rest_area;
										local entDamage = {};
										
										function IsEntityNearby(kent, entity)
										{
											local playerweapon = null;
											while(playerweapon = Entities.FindByClassname(playerweapon, "*"))
											{
												if(playerweapon != kent)
												{
													if(entity == "special_inf")
													{
														if(playerweapon.GetClassname() == "player")
														{
															if(playerweapon.GetZombieType() <= 8)
															{
																if(!playerweapon.IsDead() && !playerweapon.IsDying())
																{
																	if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
																	{
																		return true;
																	}
																	
																}
															}
														}
													}
													else if(entity == "survivor_team")
													{
														if(playerweapon.GetClassname() == "player")
														{
															if(playerweapon.GetZombieType() == 9)
															{
																if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
																{
																	return true;
																}
																
															}
														}
													}
													else
													{
														if(playerweapon.GetClassname() == entity)
														{
															if(playerweapon.GetHealth() > 0)
															{
																if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
																{
																	return true;
																}
															}
														}
													}
													
												}
												
											}
											return false;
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
										
										if(dir2.sanctuary_marker > 0)
										{
											if(self.ValidateScriptScope())
											{
												if(("firework_marker" in self.GetScriptScope()) && Time() >= self.GetScriptScope().firework_marker + (dir2.sanctuary_marker * 0.5))
												{
													self.GetScriptScope().firework_marker = Time();
													local particletarget = SpawnEntityFromTable("info_particle_target", {
														origin = self.GetOrigin()
														
													});
													
													local particle = SpawnEntityFromTable("info_particle_system", {
														effect_name = "fireworks_01",
														cpoint1 = "#" + self.GetEntityIndex()
														
													});
													particle.SetOrigin((self.GetOrigin() + Vector(0,0,6)));
													
													DoEntFire("!self", "Start", "", 0, null, particle);
													DoEntFire("!self", "Kill", "", 0.25, null, particle);
													DoEntFire("!self", "Kill", "", 0.25, null, particletarget);
													
												}
											}
											
										}
										for(local owner; owner = Entities.FindByClassnameWithin(owner, "player", self.GetOrigin(), 300); )
										{
											if(owner.IsSurvivor())
											{
												if(dir2.auto_revive_from_death != 0)
												{
													if(owner.IsDead())
													{
														owner.ReviveByDefib();
													}
												}
												if(dir2.auto_revive_from_incap != 0)
												{
													if(owner.IsIncapacitated())
													{
														for(local common; common = Entities.FindByClassname(common, "player"); )
														{
															if(common.GetZombieType() <= 8)
															{
																if(common.GetZombieType() == 1)
																{
																	common.Stagger(owner.GetOrigin());
																}
																else
																{
																	if((owner.GetOrigin() - common.GetOrigin()).Length() <= 200)
																	{
																		common.Stagger(owner.GetOrigin());
																	}
																}
																
															}
														}
														owner.ReviveFromIncap();
														if(dir2.auto_revive_from_incap >= 2)
														{
															if(NetProps.GetPropInt(owner, "m_currentReviveCount") > 0)
															{
																owner.SetReviveCount(0);
																
															}
															
														}
													}
												}
												
												if(dir2.auto_ammo_regen != 0)
												{
													if(GetPrimarySlot(owner) != null)
													{
														if(RandomInt(0,100) <= 100)
														{
															if(GetPrimarySlot(owner) == "weapon_pumpshotgun" || GetPrimarySlot(owner) == "weapon_autoshotgun" || GetPrimarySlot(owner) == "weapon_shotgun_shrome" || GetPrimarySlot(owner) == "weapon_shotgun_spas")
															{
																owner.GiveAmmo(RandomInt(1,5));
															}
															else
															{
																owner.GiveAmmo(RandomInt(5,25));
																
															}
														}
														
													}
													
												}
												if(dir2.heal_amount != 0)
												{
													if(owner.GetHealth() < NetProps.GetPropInt(owner, "m_iMaxHealth"))
													{
														owner.SetHealth(owner.GetHealth() + dir2.heal_amount);
														
														if(owner.GetHealth() > 75)
														{
															if(NetProps.GetPropInt(owner, "m_currentReviveCount") > 0)
															{
																owner.SetReviveCount(0);
																
															}
															if(NetProps.GetPropInt(owner, "m_isGoingToDie") != 0)
															{
																NetProps.SetPropInt(owner, "m_isGoingToDie", 0);
															}
															
														}
														
													}
													
												}
												
												if(dir2.zombie_exorcism != 0)
												{
													for(local common; common = Entities.FindByClassnameWithin(common, "*", self.GetOrigin(), 300); )
													{
														if(common.GetClassname() == "infected")
														{
															if(common.GetHealth() > 0)
															{
																common.TakeDamage(1, 72, owner);
															}
															
														}
														if(common.GetClassname() == "witch")
														{
															if(common.GetHealth() > 0)
															{
																common.TakeDamage(6 + (common.GetHealth() * 0.1), 13, owner);
															}
															
														}
														if(common.GetClassname() == "player")
														{
															if(common.GetZombieType() <= 8)
															{
																if(!common.IsDead() && !common.IsDying())
																{
																	common.TakeDamage(6 + (common.GetHealth() * 0.1), 13, owner);
																}
																
															}
															
														}
														if(common.GetClassname().find("_swarm") != null)
														{
															common.Kill();
														}
														
													}
													
												}
											}
											
										}
										return 0.5;
									}
								}
								AddThinkToEnt(scavengetarget, "SanctuaryThink");
								printl("Added 'THINKER' to " + scavengetarget);
								
							}
							else
							{
								AddThinkToEnt(scavengetarget, null);
								
							}
						}
						local entity_entityscript = owneditem.GetScriptScope();
						entity_entityscript["SanctuaryThink"] <- function()
						{
							local dir2 = DirectorScript.kuro_holy_rest_area;
							local entDamage = {};
							
							function IsEntityNearby(kent, entity)
							{
								local playerweapon = null;
								while(playerweapon = Entities.FindByClassname(playerweapon, "*"))
								{
									if(playerweapon != kent)
									{
										if(entity == "special_inf")
										{
											if(playerweapon.GetClassname() == "player")
											{
												if(playerweapon.GetZombieType() <= 8)
												{
													if(!playerweapon.IsDead() && !playerweapon.IsDying())
													{
														if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
														{
															return true;
														}
														
													}
												}
											}
										}
										else if(entity == "survivor_team")
										{
											if(playerweapon.GetClassname() == "player")
											{
												if(playerweapon.GetZombieType() == 9)
												{
													if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
													{
														return true;
													}
													
												}
											}
										}
										else
										{
											if(playerweapon.GetClassname() == entity)
											{
												if(playerweapon.GetHealth() > 0)
												{
													if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
													{
														return true;
													}
												}
											}
										}
										
									}
									
								}
								return false;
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
							
							if(dir2.sanctuary_marker > 0)
							{
								if(self.ValidateScriptScope())
								{
									if(("firework_marker" in self.GetScriptScope()) && Time() >= self.GetScriptScope().firework_marker + (dir2.sanctuary_marker * 0.5))
									{
										self.GetScriptScope().firework_marker = Time();
										local particletarget = SpawnEntityFromTable("info_particle_target", {
											origin = self.GetOrigin()
											
										});
										
										local particle = SpawnEntityFromTable("info_particle_system", {
											effect_name = "fireworks_01",
											cpoint1 = "#" + self.GetEntityIndex()
											
										});
										particle.SetOrigin((self.GetOrigin() + Vector(0,0,6)));
										
										DoEntFire("!self", "Start", "", 0, null, particle);
										DoEntFire("!self", "Kill", "", 0.25, null, particle);
										DoEntFire("!self", "Kill", "", 0.25, null, particletarget);
										
									}
								}
								
							}
							for(local owner; owner = Entities.FindByClassnameWithin(owner, "player", self.GetOrigin(), 300); )
							{
								if(owner.IsSurvivor())
								{
									if(dir2.auto_revive_from_death != 0)
									{
										if(owner.IsDead())
										{
											owner.ReviveByDefib();
										}
									}
									if(dir2.auto_revive_from_incap != 0)
									{
										if(owner.IsIncapacitated())
										{
											for(local common; common = Entities.FindByClassname(common, "player"); )
											{
												if(common.GetZombieType() <= 8)
												{
													if(common.GetZombieType() == 1)
													{
														common.Stagger(owner.GetOrigin());
													}
													else
													{
														if((owner.GetOrigin() - common.GetOrigin()).Length() <= 200)
														{
															common.Stagger(owner.GetOrigin());
														}
													}
													
												}
											}
											owner.ReviveFromIncap();
											if(dir2.auto_revive_from_incap >= 2)
											{
												if(NetProps.GetPropInt(owner, "m_currentReviveCount") > 0)
												{
													owner.SetReviveCount(0);
													
												}
												
											}
										}
									}
									
									if(dir2.auto_ammo_regen != 0)
									{
										if(GetPrimarySlot(owner) != null)
										{
											if(RandomInt(0,100) <= 100)
											{
												if(GetPrimarySlot(owner) == "weapon_pumpshotgun" || GetPrimarySlot(owner) == "weapon_autoshotgun" || GetPrimarySlot(owner) == "weapon_shotgun_shrome" || GetPrimarySlot(owner) == "weapon_shotgun_spas")
												{
													owner.GiveAmmo(RandomInt(1,5));
												}
												else
												{
													owner.GiveAmmo(RandomInt(5,25));
													
												}
											}
											
										}
										
									}
									if(dir2.heal_amount != 0)
									{
										if(owner.GetHealth() < NetProps.GetPropInt(owner, "m_iMaxHealth"))
										{
											owner.SetHealth(owner.GetHealth() + dir2.heal_amount);
											
											if(owner.GetHealth() > 75)
											{
												if(NetProps.GetPropInt(owner, "m_currentReviveCount") > 0)
												{
													owner.SetReviveCount(0);
													
												}
												if(NetProps.GetPropInt(owner, "m_isGoingToDie") != 0)
												{
													NetProps.SetPropInt(owner, "m_isGoingToDie", 0);
												}
												
											}
											
										}
										
									}
									
									if(dir2.zombie_exorcism != 0)
									{
										for(local common; common = Entities.FindByClassnameWithin(common, "*", self.GetOrigin(), 300); )
										{
											if(common.GetClassname() == "infected")
											{
												if(common.GetHealth() > 0)
												{
													common.TakeDamage(1, 72, owner);
												}
												
											}
											if(common.GetClassname() == "witch")
											{
												if(common.GetHealth() > 0)
												{
													common.TakeDamage(6 + (common.GetHealth() * 0.1), 13, owner);
												}
												
											}
											if(common.GetClassname() == "player")
											{
												if(common.GetZombieType() <= 8)
												{
													if(!common.IsDead() && !common.IsDying())
													{
														common.TakeDamage(6 + (common.GetHealth() * 0.1), 13, owner);
													}
													
												}
												
											}
											if(common.GetClassname().find("_swarm") != null)
											{
												common.Kill();
											}
											
										}
										
									}
								}
								
							}
							return 0.5;
						}
					}
					AddThinkToEnt(owneditem, "SanctuaryThink");
					printl("Added 'THINKER' to " + owneditem);
					
				}
				else
				{
					AddThinkToEnt(owneditem, null);
					
				}
			}
			if(RandomInt(0,100) <= 100)
			{
				if(owneditem.GetClassname().find("info_landmar") != null)
				{
					if(owneditem.ValidateScriptScope())
					{
						if(!("firework_marker" in owneditem.GetScriptScope()))
						{
							owneditem.GetScriptScope()["firework_marker"] <- Time();
						}
						
						local entity_entityscript = owneditem.GetScriptScope();
						entity_entityscript["SanctuaryThink"] <- function()
						{
							// Manual anchors follow the selected prop, so their sanctuary moves with it.
							if ("kirin_manual_restarea_target" in self.GetScriptScope())
							{
								local manualTarget = null;
								try
								{
									manualTarget = self.GetScriptScope()["kirin_manual_restarea_target"];
									if (manualTarget == null || !manualTarget.IsValid())
									{
										AddThinkToEnt(self, null);
										DoEntFire("!self", "Kill", "", 0.0, null, self);
										return -1;
									}
									self.SetOrigin(manualTarget.GetOrigin());
								}
								catch (error)
								{
									AddThinkToEnt(self, null);
									DoEntFire("!self", "Kill", "", 0.0, null, self);
									return -1;
								}
							}
							local dir2 = DirectorScript.kuro_holy_rest_area;
							local entDamage = {};
							
							function IsEntityNearby(kent, entity)
							{
								local playerweapon = null;
								while(playerweapon = Entities.FindByClassname(playerweapon, "*"))
								{
									if(playerweapon != kent)
									{
										if(entity == "special_inf")
										{
											if(playerweapon.GetClassname() == "player")
											{
												if(playerweapon.GetZombieType() <= 8)
												{
													if(!playerweapon.IsDead() && !playerweapon.IsDying())
													{
														if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
														{
															return true;
														}
														
													}
												}
											}
										}
										else if(entity == "survivor_team")
										{
											if(playerweapon.GetClassname() == "player")
											{
												if(playerweapon.GetZombieType() == 9)
												{
													if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
													{
														return true;
													}
													
												}
											}
										}
										else
										{
											if(playerweapon.GetClassname() == entity)
											{
												if(playerweapon.GetHealth() > 0)
												{
													if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
													{
														return true;
													}
												}
											}
										}
										
									}
									
								}
								return false;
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
							
							if(dir2.sanctuary_marker > 0)
							{
								if(self.ValidateScriptScope())
								{
									if(("firework_marker" in self.GetScriptScope()) && Time() >= self.GetScriptScope().firework_marker + (dir2.sanctuary_marker * 0.5))
									{
										self.GetScriptScope().firework_marker = Time();
										local particletarget = SpawnEntityFromTable("info_particle_target", {
											origin = self.GetOrigin()
											
										});
										
										local particle = SpawnEntityFromTable("info_particle_system", {
											effect_name = "fireworks_01",
											cpoint1 = "#" + self.GetEntityIndex()
											
										});
										particle.SetOrigin((self.GetOrigin() + Vector(0,0,6)));
										
										DoEntFire("!self", "Start", "", 0, null, particle);
										DoEntFire("!self", "Kill", "", 0.25, null, particle);
										DoEntFire("!self", "Kill", "", 0.25, null, particletarget);
										
									}
								}
								
							}
							for(local owner; owner = Entities.FindByClassnameWithin(owner, "player", self.GetOrigin(), 300); )
							{
								if(owner.IsSurvivor())
								{
									if(dir2.auto_revive_from_death != 0)
									{
										if(owner.IsDead())
										{
											owner.ReviveByDefib();
										}
									}
									if(dir2.auto_revive_from_incap != 0)
									{
										if(owner.IsIncapacitated())
										{
											for(local common; common = Entities.FindByClassname(common, "player"); )
											{
												if(common.GetZombieType() <= 8)
												{
													if(common.GetZombieType() == 1)
													{
														common.Stagger(owner.GetOrigin());
													}
													else
													{
														if((owner.GetOrigin() - common.GetOrigin()).Length() <= 200)
														{
															common.Stagger(owner.GetOrigin());
														}
													}
													
												}
											}
											owner.ReviveFromIncap();
											if(dir2.auto_revive_from_incap >= 2)
											{
												if(NetProps.GetPropInt(owner, "m_currentReviveCount") > 0)
												{
													owner.SetReviveCount(0);
													
												}
												
											}
										}
									}
									
									if(dir2.auto_ammo_regen != 0)
									{
										if(GetPrimarySlot(owner) != null)
										{
											if(RandomInt(0,100) <= 100)
											{
												if(GetPrimarySlot(owner) == "weapon_pumpshotgun" || GetPrimarySlot(owner) == "weapon_autoshotgun" || GetPrimarySlot(owner) == "weapon_shotgun_shrome" || GetPrimarySlot(owner) == "weapon_shotgun_spas")
												{
													owner.GiveAmmo(RandomInt(1,5));
												}
												else
												{
													owner.GiveAmmo(RandomInt(5,25));
													
												}
											}
											
										}
										
									}
									if(dir2.heal_amount != 0)
									{
										if(owner.GetHealth() < NetProps.GetPropInt(owner, "m_iMaxHealth"))
										{
											owner.SetHealth(owner.GetHealth() + dir2.heal_amount);
											
											if(owner.GetHealth() > 75)
											{
												if(NetProps.GetPropInt(owner, "m_currentReviveCount") > 0)
												{
													owner.SetReviveCount(0);
													
												}
												if(NetProps.GetPropInt(owner, "m_isGoingToDie") != 0)
												{
													NetProps.SetPropInt(owner, "m_isGoingToDie", 0);
												}
												
											}
											
										}
										
									}
									
									if(dir2.zombie_exorcism != 0)
									{
										for(local common; common = Entities.FindByClassnameWithin(common, "*", self.GetOrigin(), 300); )
										{
											if(common.GetClassname() == "infected")
											{
												if(common.GetHealth() > 0)
												{
													common.TakeDamage(1, 72, owner);
												}
												
											}
											if(common.GetClassname() == "witch")
											{
												if(common.GetHealth() > 0)
												{
													common.TakeDamage(6 + (common.GetHealth() * 0.1), 13, owner);
												}
												
											}
											if(common.GetClassname() == "player")
											{
												if(common.GetZombieType() <= 8)
												{
													if(!common.IsDead() && !common.IsDying())
													{
														common.TakeDamage(6 + (common.GetHealth() * 0.1), 13, owner);
													}
													
												}
												
											}
											if(common.GetClassname().find("_swarm") != null)
											{
												common.Kill();
											}
											
										}
										
									}
								}
								
							}
							return 0.5;
						}
					}
					AddThinkToEnt(owneditem, "SanctuaryThink");
					printl("Added 'THINKER' to " + owneditem);
					
				}
				if(owneditem.GetClassname().find("info_player_sta") != null)
				{
					if(owneditem.ValidateScriptScope())
					{
						if(!("firework_marker" in owneditem.GetScriptScope()))
						{
							owneditem.GetScriptScope()["firework_marker"] <- Time();
						}
						if(!("landmark_removal_timer" in owneditem.GetScriptScope()))
						{
							owneditem.GetScriptScope()["landmark_removal_timer"] <- Time();
						}
						if(!("landmark_remover" in owneditem.GetScriptScope()) || owneditem.GetScriptScope().landmark_remover != 1)
						{
							owneditem.GetScriptScope()["landmark_remover"] <- 1;
						}
						
						local entity_entityscript = owneditem.GetScriptScope();
						entity_entityscript["SanctuaryThink"] <- function()
						{
							local dir2 = DirectorScript.kuro_holy_rest_area;
							local entDamage = {};
							
							function IsEntityNearby(kent, entity)
							{
								local playerweapon = null;
								while(playerweapon = Entities.FindByClassname(playerweapon, "*"))
								{
									if(playerweapon != kent)
									{
										if(entity == "special_inf")
										{
											if(playerweapon.GetClassname() == "player")
											{
												if(playerweapon.GetZombieType() <= 8)
												{
													if(!playerweapon.IsDead() && !playerweapon.IsDying())
													{
														if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
														{
															return true;
														}
														
													}
												}
											}
										}
										else if(entity == "survivor_team")
										{
											if(playerweapon.GetClassname() == "player")
											{
												if(playerweapon.GetZombieType() == 9)
												{
													if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
													{
														return true;
													}
													
												}
											}
										}
										else
										{
											if(playerweapon.GetClassname() == entity)
											{
												if(playerweapon.GetHealth() > 0)
												{
													if((kent.GetOrigin() - playerweapon.GetOrigin()).Length() <= 300)
													{
														return true;
													}
												}
											}
										}
										
									}
									
								}
								return false;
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
							
							if(self.ValidateScriptScope())
							{
								if(("landmark_remover" in self.GetScriptScope()) && self.GetScriptScope().landmark_remover == 1)
								{
									if(("landmark_removal_timer" in self.GetScriptScope()) && Time() >= self.GetScriptScope().landmark_removal_timer + 0.13)
									{
										for(local checklandmark; checklandmark = Entities.FindByClassnameWithin(checklandmark, "info_landmark", self.GetOrigin(), 1000); )
										{
											self.GetScriptScope().landmark_remover = 0;
											local preserveManualAnchor = false;
											if (checklandmark.ValidateScriptScope())
											{
												local checkScope = checklandmark.GetScriptScope();
												preserveManualAnchor = (
													"kirin_manual_restarea_manual" in checkScope &&
													checkScope["kirin_manual_restarea_manual"] == true
												);
											}
											if (!preserveManualAnchor)
												AddThinkToEnt(checklandmark, null);
											
										}
										
										
									}
									
								}
								if(dir2.sanctuary_marker > 0)
								{
									if(("firework_marker" in self.GetScriptScope()) && Time() >= self.GetScriptScope().firework_marker + (dir2.sanctuary_marker * 0.5))
									{
										self.GetScriptScope().firework_marker = Time();
										local particletarget = SpawnEntityFromTable("info_particle_target", {
											origin = self.GetOrigin()
											
										});
										
										local particle = SpawnEntityFromTable("info_particle_system", {
											effect_name = "fireworks_01",
											cpoint1 = "#" + self.GetEntityIndex()
											
										});
										particle.SetOrigin((self.GetOrigin() + Vector(0,0,6)));
										
										DoEntFire("!self", "Start", "", 0, null, particle);
										DoEntFire("!self", "Kill", "", 0.25, null, particle);
										DoEntFire("!self", "Kill", "", 0.25, null, particletarget);
										
									}
								}
							
							}
							for(local owner; owner = Entities.FindByClassnameWithin(owner, "player", self.GetOrigin(), 300); )
							{
								if(owner.IsSurvivor())
								{
									if(dir2.auto_revive_from_death != 0)
									{
										if(owner.IsDead())
										{
											owner.ReviveByDefib();
										}
									}
									if(dir2.auto_revive_from_incap != 0)
									{
										if(owner.IsIncapacitated())
										{
											for(local common; common = Entities.FindByClassname(common, "player"); )
											{
												if(common.GetZombieType() <= 8)
												{
													if(common.GetZombieType() == 1)
													{
														common.Stagger(owner.GetOrigin());
													}
													else
													{
														if((owner.GetOrigin() - common.GetOrigin()).Length() <= 200)
														{
															common.Stagger(owner.GetOrigin());
														}
													}
													
												}
											}
											owner.ReviveFromIncap();
											if(dir2.auto_revive_from_incap >= 2)
											{
												if(NetProps.GetPropInt(owner, "m_currentReviveCount") > 0)
												{
													owner.SetReviveCount(0);
													
												}
												
											}
										}
									}
									
									if(dir2.auto_ammo_regen != 0)
									{
										if(GetPrimarySlot(owner) != null)
										{
											if(RandomInt(0,100) <= 100)
											{
												if(GetPrimarySlot(owner) == "weapon_pumpshotgun" || GetPrimarySlot(owner) == "weapon_autoshotgun" || GetPrimarySlot(owner) == "weapon_shotgun_shrome" || GetPrimarySlot(owner) == "weapon_shotgun_spas")
												{
													owner.GiveAmmo(RandomInt(1,5));
												}
												else
												{
													owner.GiveAmmo(RandomInt(5,25));
													
												}
											}
											
										}
										
									}
									if(dir2.heal_amount != 0)
									{
										if(owner.GetHealth() < NetProps.GetPropInt(owner, "m_iMaxHealth"))
										{
											owner.SetHealth(owner.GetHealth() + dir2.heal_amount);
											
											if(owner.GetHealth() > 75)
											{
												if(NetProps.GetPropInt(owner, "m_currentReviveCount") > 0)
												{
													owner.SetReviveCount(0);
													
												}
												if(NetProps.GetPropInt(owner, "m_isGoingToDie") != 0)
												{
													NetProps.SetPropInt(owner, "m_isGoingToDie", 0);
												}
												
											}
											
										}
										
									}
									
									if(dir2.zombie_exorcism != 0)
									{
										for(local common; common = Entities.FindByClassnameWithin(common, "*", self.GetOrigin(), 300); )
										{
											if(common.GetClassname() == "infected")
											{
												if(common.GetHealth() > 0)
												{
													common.TakeDamage(1, 72, owner);
												}
												
											}
											if(common.GetClassname() == "witch")
											{
												if(common.GetHealth() > 0)
												{
													common.TakeDamage(6 + (common.GetHealth() * 0.1), 13, owner);
												}
												
											}
											if(common.GetClassname() == "player")
											{
												if(common.GetZombieType() <= 8)
												{
													if(!common.IsDead() && !common.IsDying())
													{
														common.TakeDamage(6 + (common.GetHealth() * 0.1), 13, owner);
													}
													
												}
												
											}
											if(common.GetClassname().find("_swarm") != null)
											{
												common.Kill();
											}
											
										}
										
									}
								}
								
							}
							return 0.5;
						}
					}
					AddThinkToEnt(owneditem, "SanctuaryThink");
					printl("Added 'THINKER' to " + owneditem);
					
				}
				
			}
			
		}
	}
	

	function ManualRestAreaPrune()
	{
		local dir = DirectorScript.kuro_holy_rest_area;
		for (local i = dir.manual_restarea_anchors.len() - 1; i >= 0; i--)
		{
			local anchor = dir.manual_restarea_anchors[i];
			local valid = false;
			try
			{
				valid = (anchor != null && anchor.IsValid());
				if (valid && ("kirin_manual_restarea_target" in anchor.GetScriptScope()))
				{
					local target = anchor.GetScriptScope()["kirin_manual_restarea_target"];
					valid = (target != null && target.IsValid());
				}
			}
			catch (error)
			{
				valid = false;
			}
			if (!valid)
				dir.manual_restarea_anchors.remove(i);
		}
	}


	function ManualRestAreaToggle(entityIndex)
	{
		local dir = DirectorScript.kuro_holy_rest_area;
		local target = null;
		try
		{
			target = EntIndexToHScript(entityIndex);
		}
		catch (error)
		{
			return "invalid";
		}
		if (target == null || !target.IsValid())
			return "invalid";

		local classname = target.GetClassname();
		if (classname.find("prop_") != 0 && classname != "func_physbox" && classname != "func_breakable")
			return "unsupported";
		if (!target.ValidateScriptScope())
			return "failed";

		local targetScope = target.GetScriptScope();
		if ("kirin_manual_restarea_anchor" in targetScope)
		{
			local oldAnchor = targetScope["kirin_manual_restarea_anchor"];
			delete targetScope["kirin_manual_restarea_anchor"];
			local oldAnchorValid = false;
			try
			{
				oldAnchorValid = (oldAnchor != null && oldAnchor.IsValid());
				if (oldAnchorValid)
				{
					AddThinkToEnt(oldAnchor, null);
					DoEntFire("!self", "Kill", "", 0.0, null, oldAnchor);
				}
			}
			catch (error)
			{
				oldAnchorValid = false;
			}
			if (oldAnchorValid)
			{
				for (local i = dir.manual_restarea_anchors.len() - 1; i >= 0; i--)
				{
					if (dir.manual_restarea_anchors[i] == oldAnchor)
						dir.manual_restarea_anchors.remove(i);
				}
				return "off";
			}
			dir.ManualRestAreaPrune();
		}

		dir.ManualRestAreaPrune();
		if (dir.manual_restarea_anchors.len() >= dir.manual_restarea_limit)
			return "limit";

		local anchor = null;
		try
		{
			anchor = SpawnEntityFromTable("info_landmark", { origin = target.GetOrigin() });
		}
		catch (error)
		{
			return "failed";
		}
		if (anchor == null || !anchor.IsValid() || !anchor.ValidateScriptScope())
		{
			if (anchor != null && anchor.IsValid())
				DoEntFire("!self", "Kill", "", 0.0, null, anchor);
			return "failed";
		}

		// Parent first for frame-accurate movement; the thinker also validates and tracks it as a fallback.
		try
		{
			DoEntFire("!self", "SetParent", "!activator", 0.0, target, anchor);
		}
		catch (error) {}
		anchor.GetScriptScope()["kirin_manual_restarea_target"] <- target;
		anchor.GetScriptScope()["kirin_manual_restarea_manual"] <- true;
		targetScope["kirin_manual_restarea_anchor"] <- anchor;
		dir.manual_restarea_anchors.append(anchor);

		try
		{
			dir.GenerateSanctuaryFile();
			dir.LoadSpecificConfigFile("kurochama/holy rest area/holy rest area.txt");
			dir.SpawnRaphaelSanctuary2();
		}
		catch (error)
		{
			delete targetScope["kirin_manual_restarea_anchor"];
			dir.manual_restarea_anchors.remove(dir.manual_restarea_anchors.len() - 1);
			AddThinkToEnt(anchor, null);
			DoEntFire("!self", "Kill", "", 0.0, null, anchor);
			return "failed";
		}

		if (!("SanctuaryThink" in anchor.GetScriptScope()))
		{
			delete targetScope["kirin_manual_restarea_anchor"];
			dir.manual_restarea_anchors.remove(dir.manual_restarea_anchors.len() - 1);
			AddThinkToEnt(anchor, null);
			DoEntFire("!self", "Kill", "", 0.0, null, anchor);
			return "failed";
		}
		return "on";
	}

	function ManualRestAreaClearAll()
	{
		local dir = DirectorScript.kuro_holy_rest_area;
		local removed = 0;
		for (local i = dir.manual_restarea_anchors.len() - 1; i >= 0; i--)
		{
			local anchor = dir.manual_restarea_anchors[i];
			try
			{
				if (anchor != null && anchor.IsValid())
				{
					local anchorScope = anchor.GetScriptScope();
					if ("kirin_manual_restarea_target" in anchorScope)
					{
						local target = anchorScope["kirin_manual_restarea_target"];
						if (target != null && target.IsValid() && target.ValidateScriptScope())
						{
							local targetScope = target.GetScriptScope();
							if ("kirin_manual_restarea_anchor" in targetScope && targetScope["kirin_manual_restarea_anchor"] == anchor)
								delete targetScope["kirin_manual_restarea_anchor"];
						}
					}
					AddThinkToEnt(anchor, null);
					DoEntFire("!self", "Kill", "", 0.0, null, anchor);
					removed++;
				}
			}
			catch (error) {}
		}
		dir.manual_restarea_anchors = [];
		return removed;
	}

	function OnGameEvent_player_hurt(event)
	{
		local dir = DirectorScript.kuro_holy_rest_area;
		local entDamage = {}
		local victim = null;
		if(("userid" in event))
		{
			victim = GetPlayerFromUserID(event.userid);
		}
		local striker = null;
		if(("attacker" in event))
		{
			striker = GetPlayerFromUserID(event.attacker);
		}
		local striker2 = null
		if(("attackerentid" in event))
		{
			striker2 = EntIndexToHScript(event.attackerentid);
		}
		
		local damagetype = -1;
		if(("type" in event))
		{
			damagetype = event["type"];
		}
		local damagetaken = null;
		if(("dmg_health" in event))
		{
			damagetaken = event["dmg_health"];
		}
		local damagetaken2 = null;
		if(("dmg_armor" in event))
		{
			damagetaken2 = event["dmg_armor"];
		}
		local currenthealth = null;
		if(("health" in event))
		{
			currenthealth = event["health"];
		}
		local survweapon = null;
		if(("weapon" in event))
		{
			survweapon = event["weapon"];
		}
		
		if(IsAvailableEntity(victim))
		{
			if(dir.divine_protection > 0)
			{
				if(NetProps.GetPropInt(victim, "m_zombieClass") == 9)
				{
					local damageresistrate = dir.divine_protection * 0.01;
					for(local sanctuary; sanctuary = Entities.FindByClassnameWithin(sanctuary, "*", victim.GetOrigin(), 300); )
					{
						if(sanctuary.GetClassname().find("info_landmar") != null)
						{
							if(NetProps.GetPropInt(striker, "m_zombieClass") == 9)
							{
								return;
							}
							else
							{
								if(victim.GetHealth() <= NetProps.GetPropInt(victim, "m_iMaxHealth"))
								{
									victim.SetHealth(victim.GetHealth() + (damagetaken * damageresistrate));
								}
							}
							
						}
						if(dir.medical_cabinet_sanctuary != 0)
						{
							if(NetProps.GetPropString(sanctuary, "m_ModelName").find("medicalcabin") != null)
							{
								if(NetProps.GetPropInt(striker, "m_zombieClass") == 9)
								{
									return;
								}
								else
								{
									if(victim.GetHealth() <= NetProps.GetPropInt(victim, "m_iMaxHealth"))
									{
										victim.SetHealth(victim.GetHealth() + (damagetaken * damageresistrate));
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
		local dir = DirectorScript.kuro_holy_rest_area;
		local kent = null;
		if(("userid" in event))
		{
			kent = GetPlayerFromUserID(event.userid);
			
		}
		if(kent.IsSurvivor())
		{
			if(!IsPlayerABot(kent))
			{
				GenerateSanctuaryFile();
				LoadSpecificConfigFile("kurochama/holy rest area/holy rest area.txt");
				SpawnRaphaelSanctuary2();
			}
			if(dir.divine_protection > 100)
			{
				dir.divine_protection = 100;
			}
		}
	}
	function OnGameEvent_player_spawn(event)
	{
		local dir = DirectorScript.kuro_holy_rest_area;
		local kent = null;
		if(("userid" in event))
		{
			kent = GetPlayerFromUserID(event.userid);
			
		}
		if(kent.IsSurvivor())
		{
			if(kent.ValidateScriptScope())
			{
				if(!("sanctuary_activator" in kent.GetScriptScope()) || kent.GetScriptScope().sanctuary_activator != 1)
				{
					kent.GetScriptScope()["sanctuary_activator"] <- 1;
				}
				
			}
			SpawnRaphaelSanctuary2();
			
			if(!IsPlayerABot(kent))
			{
				if(dir.auto_ammo_regen != 0)
				{
					ClientPrint(kent, 5, "The " + "\x01" + "HOLY SAFE AREA " + "\x04" + "now activates " + "\x03" + "AUTO AMMO REGEN");
				}
				if(dir.auto_revive_from_death != 0)
				{
					ClientPrint(kent, 5, "The " + "\x01" + "HOLY SAFE AREA " + "\x04" + "now activates " + "\x03" + "AUTO REVIVE FROM DEATH");
				}
				if(dir.auto_revive_from_incap != 0)
				{
					ClientPrint(kent, 5, "The " + "\x01" + "HOLY SAFE AREA " + "\x04" + "now activates " + "\x03" + "AUTO REVIVE FROM INCAP");
				}
				if(dir.zombie_exorcism != 0)
				{
					ClientPrint(kent, 5, "The " + "\x01" + "HOLY SAFE AREA " + "\x04" + "now activates " + "\x03" + "ZOMBIE EXORCISM");
				}
				if(dir.medical_cabinet_sanctuary != 0)
				{
					ClientPrint(kent, 5, "The " + "\x01" + "HOLY SAFE AREA " + "\x04" + "is now also deployed on " + "\x03" + "MEDICAL CABINETS");
				}
				if(dir.finale_sanctuary != 0)
				{
					ClientPrint(kent, 5, "The " + "\x01" + "HOLY SAFE AREA " + "\x04" + "is now also deployed on " + "\x03" + "FINALE AREA");
				}
				
			}
			
		}
	}
	function OnGameEvent_player_transitioned(event)
	{
		local dir = DirectorScript.kuro_holy_rest_area;
		local kent = null;
		if(("userid" in event))
		{
			kent = GetPlayerFromUserID(event.userid);
			
		}
		if(kent.IsSurvivor())
		{
			if(kent.ValidateScriptScope())
			{
				if(!("sanctuary_activator" in kent.GetScriptScope()) || kent.GetScriptScope().sanctuary_activator != 1)
				{
					kent.GetScriptScope()["sanctuary_activator"] <- 1;
				}
				
			}
			
		}
	}
	
	function OnGameEvent_round_start_post_nav(event)
	{
		local dir = DirectorScript.kuro_holy_rest_area;
		GenerateSanctuaryFile();
		LoadSpecificConfigFile("kurochama/holy rest area/holy rest area.txt");
		
	}
}
printl("HOLY REST AREA mod is loaded");
__CollectGameEventCallbacks(DirectorScript.kuro_holy_rest_area);