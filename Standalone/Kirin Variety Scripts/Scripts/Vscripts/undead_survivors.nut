AutoReviveTimer <- 0
AutoReviveInFullHealth <- 0
ItemAutoGrab <- 0
AutoReviveMode <- 0
AutoReviveUser <- 0
AutoReviveNotification <- 0
AutoReviveInterval <- 10

NickTimer <- 0
CoachTimer <- 0
EllisTimer <- 0
RochelleTimer <- 0
BillTimer <- 0
LouisTimer <- 0
FrancisTimer <- 0
ZoeyTimer <- 0

SpecificWarp <- Vector(0,0,0);
NickModel <- "models/survivors/survivor_gambler.mdl";
CoachModel <- "models/survivors/survivor_coach.mdl";
EllisModel <- "models/survivors/survivor_mechanic.mdl";
RochelleModel <- "models/survivors/survivor_producer.mdl";
BillModel <- "models/survivors/survivor_namvet.mdl";
LouisModel <- "models/survivors/survivor_manager.mdl";
FrancisModel <- "models/survivors/survivor_biker.mdl";
ZoeyModel <- "models/survivors/survivor_teenangst.mdl";

function IsAvailableEntity(kent)
{
	if(kent)
	{
		return true;
	}
	return false;
	
}

function CfgFileCheck(filename)
{
	local files = FileToString(filename);
	if(!files)
	{
		return false;
	}
	return true;
}

function GenerateUndeadSurvivorsFile()
{
	local DefaultToggleFile = "";
	
	local CfgToggleFile =
	[
		"AutoReviveMode 1",
		"AutoReviveUser 3",
		"AutoReviveInterval 10",
		"AutoReviveInFullHealth 0",
		"ItemAutoGrab 0",
		"AutoReviveNotification 0",
		".",
		".",
		"// ====== TOGGLE SETTING INFO ======",
		"//AutoReviveMode = This controls which auto revive mode is used.",
		"0-1= Auto reset mode. Like a clock that keeps ticking, the timer will be reset automatically based on the duration of 'AutoReviveInterval'.",
		"2= Death timer is reset based on survivor's death. (Examples: if a survivor dies, the timer is reset. But if another survivor dies in 30 seconds after the first survivor's death, the death timer will be reset again to follow the 2nd survivor's death instead)",
		"3= Similar to no.2 but each survivor has their own auto revive timer. For example, if Nick dies, & then 5 seconds later Coach dies, Nick will revive after the timer reaches 0, & then 5 seconds later Coach will revive.",
		".",
		"//AutoReviveUser = This controls which type of survivor can use auto revival.",
		"0= Off.",
		"1= On, bots only.",
		"2= On, players only.",
		"3= On, all (bots & players).",
		".",
		"//AutoReviveInterval = This controls how many seconds until the dead survivors come back to life at the location of the living survivors. The value affects the duration.",
		"0-1= 1 second of revive interval.",
		"2 or higher= The revive interval is (1 * value) seconds.",
		".",
		"//AutoReviveInFullHealth = When enabled, the dead survivors will come back to life in full health.",
		"0= Off.",
		"1= On.",
		".",
		"//ItemAutoGrab = When enabled, as the dead survivors come back to life, they will automatically grab items based on the value set.",
		"0= Off.",
		"1= On, the revived survivors grab T1 guns if T1 guns are available on the map (if there's no T1 gun, they get nothing).",
		"2= On, the revived survivors grab T2 guns if T2 guns are available on the map. If there's no T2 guns on the map, they'll grab T1 guns",
		"3= On, same as no. 2 + survivors automatically grab throwable",
		"4= On, same as no. 3 + survivors automatically grab pills/ adrenaline shot",
		"5= On, same as no. 4 + survivors automatically grab first aid kit/ defib",
		".",
		"//AutoReviveNotification = When enabled, a chat notification will show up to indicate how long until a survivor revives again. (NOTE: Because survivor's death animation takes few second before the dead state is confirmed, like probably around 10 seconds, if the notification show the value less than 10 seconds, it means that the survivor will be revived on the next turn of 'AutoReviveInterval' instead, like if 'AutoReviveInterval' is set to 15, then the next turn will be on the next 15th second)",
		"0= Off.",
		"1= On, the revived survivors grab T1 guns if T1 guns are available on the map (if there's no T1 gun, they get nothing).",
		".",
		".",
		".",
		"// =================================",
		"//Notes: This file is generated automatically when using this mod for the first time. To reset the this toggle back to the default, delete the file & then reload your gun.",
		"."
		
	]
	
	foreach (line in CfgToggleFile)
	{
		DefaultToggleFile = DefaultToggleFile + line + "\n";
	}
	if(!CfgFileCheck("kurochama/undead survivors cfg/undead survivors.txt"))
	{
		
		StringToFile("kurochama/undead survivors cfg/undead survivors.txt", DefaultToggleFile);
		printl("The 'undead survivors.txt' file can't be found. Generating a new 'undead survivors.txt' file...");
		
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
			if (idx != null)
			{
				local togglecommand = toggle.slice(0, idx);
				local togglevalue = toggle.slice(idx + 1);
				if(togglecommand == "AutoReviveMode")
				{
					if(togglevalue.tointeger() <= 1)
					{
						AutoReviveMode = 1;
						
					}
					if(togglevalue.tointeger() > 1)
					{
						AutoReviveMode = togglevalue.tointeger();
						
					}
					
				}
				if(togglecommand == "AutoReviveInterval")
				{
					if(togglevalue.tointeger() <= 1)
					{
						AutoReviveInterval = 1;
						
					}
					if(togglevalue.tointeger() > 1)
					{
						AutoReviveInterval = togglevalue.tointeger();
						
					}
					
				}
				if(togglecommand == "AutoReviveUser")
				{
					AutoReviveUser = togglevalue.tointeger();
					
				}
				if(togglecommand == "ItemAutoGrab")
				{
					ItemAutoGrab = togglevalue.tointeger();
					
				}
				if(togglecommand == "AutoReviveInFullHealth")
				{
					AutoReviveInFullHealth = togglevalue.tointeger();
					
				}
				if(togglecommand == "AutoReviveNotification")
				{
					AutoReviveNotification = togglevalue.tointeger();
					
				}
				
			}
		}
	}
}

function AutoRevive()
{
	if(AutoReviveUser != 0)
	{
		local SurvDead = null;
		local SurvAlive = null;
		if(AutoReviveMode < 3)
		{
			if(Time() > AutoReviveTimer + AutoReviveInterval)
			{
				if(AutoReviveMode <= 1)
				{
					AutoReviveTimer = Time();
					
				}
				
				while(SurvDead = Entities.FindByClassname(SurvDead, "player"))
				{
					if(SurvDead.IsSurvivor() && SurvDead.IsDead())
					{
						while(SurvAlive = Entities.FindByClassname(SurvAlive, "player"))
						{
							if(SurvAlive.IsSurvivor() && SurvDead != SurvAlive)
							{
								if(AutoReviveUser == 1)
								{
									if(IsPlayerABot(SurvDead))
									{
										if(!SurvAlive.IsDead() && !SurvAlive.IsHangingFromLedge())
										{
											SurvDead.ReviveByDefib();
											SurvDead.SetOrigin(SurvAlive.GetOrigin());
											
											if(AutoReviveInFullHealth != 0)
											{
												SurvDead.SetHealth(NetProps.GetPropInt(SurvDead, "m_iMaxHealth"));
												
											}
											
											if(ItemAutoGrab != 0)
											{
												if(ItemAutoGrab == 1)
												{
													if(GetPrimarySlot(SurvDead) == null)
													{
														if(IsCertainItemAvailable(SurvDead, "weapon_smg_mp"))
														{
															AutoPickItemNearby(SurvDead, "weapon_smg_mp")
														}
														else if(IsCertainItemAvailable(SurvDead, "weapon_smg_silenc"))
														{
															AutoPickItemNearby(SurvDead, "weapon_smg_silenc")
														}
														else if(IsCertainItemAvailable(SurvDead, "weapon_smg"))
														{
															AutoPickItemNearby(SurvDead, "weapon_smg")
														}
														else
														{
															if(IsCertainItemAvailable(SurvDead, "weapon_shotgun_chro"))
															{
																AutoPickItemNearby(SurvDead, "weapon_shotgun_chro")
															}
															else if(IsCertainItemAvailable(SurvDead, "weapon_pumpshot"))
															{
																AutoPickItemNearby(SurvDead, "weapon_pumpshot")
															}
															
														}
													}
												}
												else if(ItemAutoGrab > 1)
												{
													if(ItemAutoGrab >= 5)
													{
														if(GetMedicSlot(SurvDead) == null)
														{
															if(IsCertainItemAvailable(SurvDead, "weapon_first_ai"))
															{
																AutoPickItemNearby(SurvDead, "weapon_first_ai")
															}
															
														}
													}
													if(ItemAutoGrab >= 4)
													{
														if(GetPillSlot(SurvDead) == null)
														{
															if(IsCertainItemAvailable(SurvDead, "weapon_pain_pi"))
															{
																AutoPickItemNearby(SurvDead, "weapon_pain_pi")
															}
															else
															{
																if(IsCertainItemAvailable(SurvDead, "weapon_adrenali"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_adrenali")
																}
																
															}
														}
													}
													if(ItemAutoGrab >= 3)
													{
														if(GetThrowableSlot(SurvDead) == null)
														{
															if(IsCertainItemAvailable(SurvDead, "weapon_vomitja"))
															{
																AutoPickItemNearby(SurvDead, "weapon_vomitja")
															}
															else
															{
																if(IsCertainItemAvailable(SurvDead, "weapon_pipe_bo"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_pipe_bo")
																}
																else
																{
																	if(IsCertainItemAvailable(SurvDead, "weapon_moloto"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_moloto")
																	}
																	
																}
																
															}
														}
														
													}
													if(ItemAutoGrab >= 2)
													{
														if(GetPrimarySlot(SurvDead) == null)
														{
															if(IsCertainItemAvailable(SurvDead, "rifl") || IsCertainItemAvailable(SurvDead, "weapon_shotgun_spa") || IsCertainItemAvailable(SurvDead, "weapon_autoshotg") || IsCertainItemAvailable(SurvDead, "weapon_snipe"))
															{
																if(IsCertainItemAvailable(SurvDead, "weapon_rifle_ak"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_rifle_ak")
																}
																else if(IsCertainItemAvailable(SurvDead, "weapon_rifle_dese"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_rifle_dese")
																}
																else if(IsCertainItemAvailable(SurvDead, "weapon_rifle_sg55"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_rifle_sg55")
																}
																else if(IsCertainItemAvailable(SurvDead, "weapon_rifle"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_rifle")
																}
																else
																{
																	if(IsCertainItemAvailable(SurvDead, "weapon_hunti"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_hunti")
																	}
																	else if(IsCertainItemAvailable(SurvDead, "weapon_sniper_milita"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_sniper_milita")
																	}
																	else if(IsCertainItemAvailable(SurvDead, "weapon_sniper_aw"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_sniper_aw")
																	}
																	else if(IsCertainItemAvailable(SurvDead, "weapon_sniper_sco"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_sniper_sco")
																	}
																	else
																	{
																		if(IsCertainItemAvailable(SurvDead, "weapon_autoshotg"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_autoshotg")
																		}
																		else if(IsCertainItemAvailable(SurvDead, "weapon_shotgun_spa"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_shotgun_spa")
																		}
																		
																	}
																}
																
															}
															else
															{
																if(IsCertainItemAvailable(SurvDead, "weapon_smg_mp"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_smg_mp")
																}
																else if(IsCertainItemAvailable(SurvDead, "weapon_smg_silenc"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_smg_silenc")
																}
																else if(IsCertainItemAvailable(SurvDead, "weapon_smg"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_smg")
																}
																else
																{
																	if(IsCertainItemAvailable(SurvDead, "weapon_shotgun_chro"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_shotgun_chro")
																	}
																	else if(IsCertainItemAvailable(SurvDead, "weapon_pumpshot"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_pumpshot")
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
								else if(AutoReviveUser == 2)
								{
									if(!IsPlayerABot(SurvDead))
									{
										if(!SurvAlive.IsDead() && !SurvAlive.IsHangingFromLedge())
										{
											SurvDead.ReviveByDefib();
											SurvDead.SetOrigin(SurvAlive.GetOrigin());
											
											if(AutoReviveInFullHealth != 0)
											{
												SurvDead.SetHealth(NetProps.GetPropInt(SurvDead, "m_iMaxHealth"));
												
											}
											
											if(ItemAutoGrab != 0)
											{
												if(ItemAutoGrab == 1)
												{
													if(GetPrimarySlot(SurvDead) == null)
													{
														if(IsCertainItemAvailable(SurvDead, "weapon_smg_mp"))
														{
															AutoPickItemNearby(SurvDead, "weapon_smg_mp")
														}
														else if(IsCertainItemAvailable(SurvDead, "weapon_smg_silenc"))
														{
															AutoPickItemNearby(SurvDead, "weapon_smg_silenc")
														}
														else if(IsCertainItemAvailable(SurvDead, "weapon_smg"))
														{
															AutoPickItemNearby(SurvDead, "weapon_smg")
														}
														else
														{
															if(IsCertainItemAvailable(SurvDead, "weapon_shotgun_chro"))
															{
																AutoPickItemNearby(SurvDead, "weapon_shotgun_chro")
															}
															else if(IsCertainItemAvailable(SurvDead, "weapon_pumpshot"))
															{
																AutoPickItemNearby(SurvDead, "weapon_pumpshot")
															}
															
														}
													}
												}
												else if(ItemAutoGrab > 1)
												{
													if(ItemAutoGrab >= 5)
													{
														if(GetMedicSlot(SurvDead) == null)
														{
															if(IsCertainItemAvailable(SurvDead, "weapon_first_ai"))
															{
																AutoPickItemNearby(SurvDead, "weapon_first_ai")
															}
															
														}
													}
													if(ItemAutoGrab >= 4)
													{
														if(GetPillSlot(SurvDead) == null)
														{
															if(IsCertainItemAvailable(SurvDead, "weapon_pain_pi"))
															{
																AutoPickItemNearby(SurvDead, "weapon_pain_pi")
															}
															else
															{
																if(IsCertainItemAvailable(SurvDead, "weapon_adrenali"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_adrenali")
																}
																
															}
														}
													}
													if(ItemAutoGrab >= 3)
													{
														if(GetThrowableSlot(SurvDead) == null)
														{
															if(IsCertainItemAvailable(SurvDead, "weapon_vomitja"))
															{
																AutoPickItemNearby(SurvDead, "weapon_vomitja")
															}
															else
															{
																if(IsCertainItemAvailable(SurvDead, "weapon_pipe_bo"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_pipe_bo")
																}
																else
																{
																	if(IsCertainItemAvailable(SurvDead, "weapon_moloto"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_moloto")
																	}
																	
																}
																
															}
														}
														
													}
													if(ItemAutoGrab >= 2)
													{
														if(GetPrimarySlot(SurvDead) == null)
														{
															if(IsCertainItemAvailable(SurvDead, "rifl") || IsCertainItemAvailable(SurvDead, "weapon_shotgun_spa") || IsCertainItemAvailable(SurvDead, "weapon_autoshotg") || IsCertainItemAvailable(SurvDead, "weapon_snipe"))
															{
																if(IsCertainItemAvailable(SurvDead, "weapon_rifle_ak"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_rifle_ak")
																}
																else if(IsCertainItemAvailable(SurvDead, "weapon_rifle_dese"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_rifle_dese")
																}
																else if(IsCertainItemAvailable(SurvDead, "weapon_rifle_sg55"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_rifle_sg55")
																}
																else if(IsCertainItemAvailable(SurvDead, "weapon_rifle"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_rifle")
																}
																else
																{
																	if(IsCertainItemAvailable(SurvDead, "weapon_hunti"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_hunti")
																	}
																	else if(IsCertainItemAvailable(SurvDead, "weapon_sniper_milita"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_sniper_milita")
																	}
																	else if(IsCertainItemAvailable(SurvDead, "weapon_sniper_aw"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_sniper_aw")
																	}
																	else if(IsCertainItemAvailable(SurvDead, "weapon_sniper_sco"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_sniper_sco")
																	}
																	else
																	{
																		if(IsCertainItemAvailable(SurvDead, "weapon_autoshotg"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_autoshotg")
																		}
																		else if(IsCertainItemAvailable(SurvDead, "weapon_shotgun_spa"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_shotgun_spa")
																		}
																		
																	}
																}
																
															}
															else
															{
																if(IsCertainItemAvailable(SurvDead, "weapon_smg_mp"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_smg_mp")
																}
																else if(IsCertainItemAvailable(SurvDead, "weapon_smg_silenc"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_smg_silenc")
																}
																else if(IsCertainItemAvailable(SurvDead, "weapon_smg"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_smg")
																}
																else
																{
																	if(IsCertainItemAvailable(SurvDead, "weapon_shotgun_chro"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_shotgun_chro")
																	}
																	else if(IsCertainItemAvailable(SurvDead, "weapon_pumpshot"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_pumpshot")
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
								else if(AutoReviveUser >= 3)
								{
									if(!SurvAlive.IsDead() && !SurvAlive.IsHangingFromLedge())
									{
										SurvDead.ReviveByDefib();
										SurvDead.SetOrigin(SurvAlive.GetOrigin());
										
										if(AutoReviveInFullHealth != 0)
										{
											SurvDead.SetHealth(NetProps.GetPropInt(SurvDead, "m_iMaxHealth"));
											
										}
										
										if(ItemAutoGrab != 0)
										{
											if(ItemAutoGrab == 1)
											{
												if(GetPrimarySlot(SurvDead) == null)
												{
													if(IsCertainItemAvailable(SurvDead, "weapon_smg_mp"))
													{
														AutoPickItemNearby(SurvDead, "weapon_smg_mp")
													}
													else if(IsCertainItemAvailable(SurvDead, "weapon_smg_silenc"))
													{
														AutoPickItemNearby(SurvDead, "weapon_smg_silenc")
													}
													else if(IsCertainItemAvailable(SurvDead, "weapon_smg"))
													{
														AutoPickItemNearby(SurvDead, "weapon_smg")
													}
													else
													{
														if(IsCertainItemAvailable(SurvDead, "weapon_shotgun_chro"))
														{
															AutoPickItemNearby(SurvDead, "weapon_shotgun_chro")
														}
														else if(IsCertainItemAvailable(SurvDead, "weapon_pumpshot"))
														{
															AutoPickItemNearby(SurvDead, "weapon_pumpshot")
														}
														
													}
												}
											}
											else if(ItemAutoGrab > 1)
											{
												if(ItemAutoGrab >= 5)
												{
													if(GetMedicSlot(SurvDead) == null)
													{
														if(IsCertainItemAvailable(SurvDead, "weapon_first_ai"))
														{
															AutoPickItemNearby(SurvDead, "weapon_first_ai")
														}
														
													}
												}
												if(ItemAutoGrab >= 4)
												{
													if(GetPillSlot(SurvDead) == null)
													{
														if(IsCertainItemAvailable(SurvDead, "weapon_pain_pi"))
														{
															AutoPickItemNearby(SurvDead, "weapon_pain_pi")
														}
														else
														{
															if(IsCertainItemAvailable(SurvDead, "weapon_adrenali"))
															{
																AutoPickItemNearby(SurvDead, "weapon_adrenali")
															}
															
														}
													}
												}
												if(ItemAutoGrab >= 3)
												{
													if(GetThrowableSlot(SurvDead) == null)
													{
														if(IsCertainItemAvailable(SurvDead, "weapon_vomitja"))
														{
															AutoPickItemNearby(SurvDead, "weapon_vomitja")
														}
														else
														{
															if(IsCertainItemAvailable(SurvDead, "weapon_pipe_bo"))
															{
																AutoPickItemNearby(SurvDead, "weapon_pipe_bo")
															}
															else
															{
																if(IsCertainItemAvailable(SurvDead, "weapon_moloto"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_moloto")
																}
																
															}
															
														}
													}
													
												}
												if(ItemAutoGrab >= 2)
												{
													if(GetPrimarySlot(SurvDead) == null)
													{
														if(IsCertainItemAvailable(SurvDead, "rifl") || IsCertainItemAvailable(SurvDead, "weapon_shotgun_spa") || IsCertainItemAvailable(SurvDead, "weapon_autoshotg") || IsCertainItemAvailable(SurvDead, "weapon_snipe"))
														{
															if(IsCertainItemAvailable(SurvDead, "weapon_rifle_ak"))
															{
																AutoPickItemNearby(SurvDead, "weapon_rifle_ak")
															}
															else if(IsCertainItemAvailable(SurvDead, "weapon_rifle_dese"))
															{
																AutoPickItemNearby(SurvDead, "weapon_rifle_dese")
															}
															else if(IsCertainItemAvailable(SurvDead, "weapon_rifle_sg55"))
															{
																AutoPickItemNearby(SurvDead, "weapon_rifle_sg55")
															}
															else if(IsCertainItemAvailable(SurvDead, "weapon_rifle"))
															{
																AutoPickItemNearby(SurvDead, "weapon_rifle")
															}
															else
															{
																if(IsCertainItemAvailable(SurvDead, "weapon_hunti"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_hunti")
																}
																else if(IsCertainItemAvailable(SurvDead, "weapon_sniper_milita"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_sniper_milita")
																}
																else if(IsCertainItemAvailable(SurvDead, "weapon_sniper_aw"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_sniper_aw")
																}
																else if(IsCertainItemAvailable(SurvDead, "weapon_sniper_sco"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_sniper_sco")
																}
																else
																{
																	if(IsCertainItemAvailable(SurvDead, "weapon_autoshotg"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_autoshotg")
																	}
																	else if(IsCertainItemAvailable(SurvDead, "weapon_shotgun_spa"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_shotgun_spa")
																	}
																	
																}
															}
															
														}
														else
														{
															if(IsCertainItemAvailable(SurvDead, "weapon_smg_mp"))
															{
																AutoPickItemNearby(SurvDead, "weapon_smg_mp")
															}
															else if(IsCertainItemAvailable(SurvDead, "weapon_smg_silenc"))
															{
																AutoPickItemNearby(SurvDead, "weapon_smg_silenc")
															}
															else if(IsCertainItemAvailable(SurvDead, "weapon_smg"))
															{
																AutoPickItemNearby(SurvDead, "weapon_smg")
															}
															else
															{
																if(IsCertainItemAvailable(SurvDead, "weapon_shotgun_chro"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_shotgun_chro")
																}
																else if(IsCertainItemAvailable(SurvDead, "weapon_pumpshot"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_pumpshot")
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
						}
					}
				}
			}
		}
		else if(AutoReviveMode >= 3)
		{
			while(SurvDead = Entities.FindByClassname(SurvDead, "player"))
			{
				if(SurvDead.IsSurvivor() && SurvDead.IsDead())
				{
					while(SurvAlive = Entities.FindByClassname(SurvAlive, "player"))
					{
						if(SurvDead.ValidateScriptScope() && SurvAlive.ValidateScriptScope())
						{
							if(SurvAlive.IsSurvivor() && SurvDead != SurvAlive)
							{
								if(("kuro_revival_timer" in SurvDead.GetScriptScope()))
								{
									if(Time() > SurvDead.GetScriptScope().kuro_revival_timer + AutoReviveInterval)
									{
										if(AutoReviveUser == 1)
										{
											if(IsPlayerABot(SurvDead))
											{
												if(!SurvAlive.IsDead() && !SurvAlive.IsHangingFromLedge())
												{
													SurvDead.ReviveByDefib();
													SurvDead.SetOrigin(SurvAlive.GetOrigin());
													
													if(AutoReviveInFullHealth != 0)
													{
														SurvDead.SetHealth(NetProps.GetPropInt(SurvDead, "m_iMaxHealth"));
														
													}
													
													if(ItemAutoGrab != 0)
													{
														if(ItemAutoGrab == 1)
														{
															if(GetPrimarySlot(SurvDead) == null)
															{
																if(IsCertainItemAvailable(SurvDead, "weapon_smg_mp"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_smg_mp")
																}
																else if(IsCertainItemAvailable(SurvDead, "weapon_smg_silenc"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_smg_silenc")
																}
																else if(IsCertainItemAvailable(SurvDead, "weapon_smg"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_smg")
																}
																else
																{
																	if(IsCertainItemAvailable(SurvDead, "weapon_shotgun_chro"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_shotgun_chro")
																	}
																	else if(IsCertainItemAvailable(SurvDead, "weapon_pumpshot"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_pumpshot")
																	}
																	
																}
															}
														}
														else if(ItemAutoGrab > 1)
														{
															if(ItemAutoGrab >= 5)
															{
																if(GetMedicSlot(SurvDead) == null)
																{
																	if(IsCertainItemAvailable(SurvDead, "weapon_first_ai"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_first_ai")
																	}
																	
																}
															}
															if(ItemAutoGrab >= 4)
															{
																if(GetPillSlot(SurvDead) == null)
																{
																	if(IsCertainItemAvailable(SurvDead, "weapon_pain_pi"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_pain_pi")
																	}
																	else
																	{
																		if(IsCertainItemAvailable(SurvDead, "weapon_adrenali"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_adrenali")
																		}
																		
																	}
																}
															}
															if(ItemAutoGrab >= 3)
															{
																if(GetThrowableSlot(SurvDead) == null)
																{
																	if(IsCertainItemAvailable(SurvDead, "weapon_vomitja"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_vomitja")
																	}
																	else
																	{
																		if(IsCertainItemAvailable(SurvDead, "weapon_pipe_bo"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_pipe_bo")
																		}
																		else
																		{
																			if(IsCertainItemAvailable(SurvDead, "weapon_moloto"))
																			{
																				AutoPickItemNearby(SurvDead, "weapon_moloto")
																			}
																			
																		}
																		
																	}
																}
																
															}
															if(ItemAutoGrab >= 2)
															{
																if(GetPrimarySlot(SurvDead) == null)
																{
																	if(IsCertainItemAvailable(SurvDead, "rifl") || IsCertainItemAvailable(SurvDead, "weapon_shotgun_spa") || IsCertainItemAvailable(SurvDead, "weapon_autoshotg") || IsCertainItemAvailable(SurvDead, "weapon_snipe"))
																	{
																		if(IsCertainItemAvailable(SurvDead, "weapon_rifle_ak"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_rifle_ak")
																		}
																		else if(IsCertainItemAvailable(SurvDead, "weapon_rifle_dese"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_rifle_dese")
																		}
																		else if(IsCertainItemAvailable(SurvDead, "weapon_rifle_sg55"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_rifle_sg55")
																		}
																		else if(IsCertainItemAvailable(SurvDead, "weapon_rifle"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_rifle")
																		}
																		else
																		{
																			if(IsCertainItemAvailable(SurvDead, "weapon_hunti"))
																			{
																				AutoPickItemNearby(SurvDead, "weapon_hunti")
																			}
																			else if(IsCertainItemAvailable(SurvDead, "weapon_sniper_milita"))
																			{
																				AutoPickItemNearby(SurvDead, "weapon_sniper_milita")
																			}
																			else if(IsCertainItemAvailable(SurvDead, "weapon_sniper_aw"))
																			{
																				AutoPickItemNearby(SurvDead, "weapon_sniper_aw")
																			}
																			else if(IsCertainItemAvailable(SurvDead, "weapon_sniper_sco"))
																			{
																				AutoPickItemNearby(SurvDead, "weapon_sniper_sco")
																			}
																			else
																			{
																				if(IsCertainItemAvailable(SurvDead, "weapon_autoshotg"))
																				{
																					AutoPickItemNearby(SurvDead, "weapon_autoshotg")
																				}
																				else if(IsCertainItemAvailable(SurvDead, "weapon_shotgun_spa"))
																				{
																					AutoPickItemNearby(SurvDead, "weapon_shotgun_spa")
																				}
																				
																			}
																		}
																		
																	}
																	else
																	{
																		if(IsCertainItemAvailable(SurvDead, "weapon_smg_mp"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_smg_mp")
																		}
																		else if(IsCertainItemAvailable(SurvDead, "weapon_smg_silenc"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_smg_silenc")
																		}
																		else if(IsCertainItemAvailable(SurvDead, "weapon_smg"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_smg")
																		}
																		else
																		{
																			if(IsCertainItemAvailable(SurvDead, "weapon_shotgun_chro"))
																			{
																				AutoPickItemNearby(SurvDead, "weapon_shotgun_chro")
																			}
																			else if(IsCertainItemAvailable(SurvDead, "weapon_pumpshot"))
																			{
																				AutoPickItemNearby(SurvDead, "weapon_pumpshot")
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
										else if(AutoReviveUser == 2)
										{
											if(!IsPlayerABot(SurvDead))
											{
												if(!SurvAlive.IsDead() && !SurvAlive.IsHangingFromLedge())
												{
													SurvDead.ReviveByDefib();
													SurvDead.SetOrigin(SurvAlive.GetOrigin());
													
													if(AutoReviveInFullHealth != 0)
													{
														SurvDead.SetHealth(NetProps.GetPropInt(SurvDead, "m_iMaxHealth"));
														
													}
													
													if(ItemAutoGrab != 0)
													{
														if(ItemAutoGrab == 1)
														{
															if(GetPrimarySlot(SurvDead) == null)
															{
																if(IsCertainItemAvailable(SurvDead, "weapon_smg_mp"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_smg_mp")
																}
																else if(IsCertainItemAvailable(SurvDead, "weapon_smg_silenc"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_smg_silenc")
																}
																else if(IsCertainItemAvailable(SurvDead, "weapon_smg"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_smg")
																}
																else
																{
																	if(IsCertainItemAvailable(SurvDead, "weapon_shotgun_chro"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_shotgun_chro")
																	}
																	else if(IsCertainItemAvailable(SurvDead, "weapon_pumpshot"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_pumpshot")
																	}
																	
																}
															}
														}
														else if(ItemAutoGrab > 1)
														{
															if(ItemAutoGrab >= 5)
															{
																if(GetMedicSlot(SurvDead) == null)
																{
																	if(IsCertainItemAvailable(SurvDead, "weapon_first_ai"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_first_ai")
																	}
																	
																}
															}
															if(ItemAutoGrab >= 4)
															{
																if(GetPillSlot(SurvDead) == null)
																{
																	if(IsCertainItemAvailable(SurvDead, "weapon_pain_pi"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_pain_pi")
																	}
																	else
																	{
																		if(IsCertainItemAvailable(SurvDead, "weapon_adrenali"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_adrenali")
																		}
																		
																	}
																}
															}
															if(ItemAutoGrab >= 3)
															{
																if(GetThrowableSlot(SurvDead) == null)
																{
																	if(IsCertainItemAvailable(SurvDead, "weapon_vomitja"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_vomitja")
																	}
																	else
																	{
																		if(IsCertainItemAvailable(SurvDead, "weapon_pipe_bo"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_pipe_bo")
																		}
																		else
																		{
																			if(IsCertainItemAvailable(SurvDead, "weapon_moloto"))
																			{
																				AutoPickItemNearby(SurvDead, "weapon_moloto")
																			}
																			
																		}
																		
																	}
																}
																
															}
															if(ItemAutoGrab >= 2)
															{
																if(GetPrimarySlot(SurvDead) == null)
																{
																	if(IsCertainItemAvailable(SurvDead, "rifl") || IsCertainItemAvailable(SurvDead, "weapon_shotgun_spa") || IsCertainItemAvailable(SurvDead, "weapon_autoshotg") || IsCertainItemAvailable(SurvDead, "weapon_snipe"))
																	{
																		if(IsCertainItemAvailable(SurvDead, "weapon_rifle_ak"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_rifle_ak")
																		}
																		else if(IsCertainItemAvailable(SurvDead, "weapon_rifle_dese"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_rifle_dese")
																		}
																		else if(IsCertainItemAvailable(SurvDead, "weapon_rifle_sg55"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_rifle_sg55")
																		}
																		else if(IsCertainItemAvailable(SurvDead, "weapon_rifle"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_rifle")
																		}
																		else
																		{
																			if(IsCertainItemAvailable(SurvDead, "weapon_hunti"))
																			{
																				AutoPickItemNearby(SurvDead, "weapon_hunti")
																			}
																			else if(IsCertainItemAvailable(SurvDead, "weapon_sniper_milita"))
																			{
																				AutoPickItemNearby(SurvDead, "weapon_sniper_milita")
																			}
																			else if(IsCertainItemAvailable(SurvDead, "weapon_sniper_aw"))
																			{
																				AutoPickItemNearby(SurvDead, "weapon_sniper_aw")
																			}
																			else if(IsCertainItemAvailable(SurvDead, "weapon_sniper_sco"))
																			{
																				AutoPickItemNearby(SurvDead, "weapon_sniper_sco")
																			}
																			else
																			{
																				if(IsCertainItemAvailable(SurvDead, "weapon_autoshotg"))
																				{
																					AutoPickItemNearby(SurvDead, "weapon_autoshotg")
																				}
																				else if(IsCertainItemAvailable(SurvDead, "weapon_shotgun_spa"))
																				{
																					AutoPickItemNearby(SurvDead, "weapon_shotgun_spa")
																				}
																				
																			}
																		}
																		
																	}
																	else
																	{
																		if(IsCertainItemAvailable(SurvDead, "weapon_smg_mp"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_smg_mp")
																		}
																		else if(IsCertainItemAvailable(SurvDead, "weapon_smg_silenc"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_smg_silenc")
																		}
																		else if(IsCertainItemAvailable(SurvDead, "weapon_smg"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_smg")
																		}
																		else
																		{
																			if(IsCertainItemAvailable(SurvDead, "weapon_shotgun_chro"))
																			{
																				AutoPickItemNearby(SurvDead, "weapon_shotgun_chro")
																			}
																			else if(IsCertainItemAvailable(SurvDead, "weapon_pumpshot"))
																			{
																				AutoPickItemNearby(SurvDead, "weapon_pumpshot")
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
										else if(AutoReviveUser >= 3)
										{
											if(!SurvAlive.IsDead() && !SurvAlive.IsHangingFromLedge())
											{
												SurvDead.ReviveByDefib();
												SurvDead.SetOrigin(SurvAlive.GetOrigin());
												
												if(AutoReviveInFullHealth != 0)
												{
													SurvDead.SetHealth(NetProps.GetPropInt(SurvDead, "m_iMaxHealth"));
													
												}
												
												if(ItemAutoGrab != 0)
												{
													if(ItemAutoGrab == 1)
													{
														if(GetPrimarySlot(SurvDead) == null)
														{
															if(IsCertainItemAvailable(SurvDead, "weapon_smg_mp"))
															{
																AutoPickItemNearby(SurvDead, "weapon_smg_mp")
															}
															else if(IsCertainItemAvailable(SurvDead, "weapon_smg_silenc"))
															{
																AutoPickItemNearby(SurvDead, "weapon_smg_silenc")
															}
															else if(IsCertainItemAvailable(SurvDead, "weapon_smg"))
															{
																AutoPickItemNearby(SurvDead, "weapon_smg")
															}
															else
															{
																if(IsCertainItemAvailable(SurvDead, "weapon_shotgun_chro"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_shotgun_chro")
																}
																else if(IsCertainItemAvailable(SurvDead, "weapon_pumpshot"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_pumpshot")
																}
																
															}
														}
													}
													else if(ItemAutoGrab > 1)
													{
														if(ItemAutoGrab >= 5)
														{
															if(GetMedicSlot(SurvDead) == null)
															{
																if(IsCertainItemAvailable(SurvDead, "weapon_first_ai"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_first_ai")
																}
																
															}
														}
														if(ItemAutoGrab >= 4)
														{
															if(GetPillSlot(SurvDead) == null)
															{
																if(IsCertainItemAvailable(SurvDead, "weapon_pain_pi"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_pain_pi")
																}
																else
																{
																	if(IsCertainItemAvailable(SurvDead, "weapon_adrenali"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_adrenali")
																	}
																	
																}
															}
														}
														if(ItemAutoGrab >= 3)
														{
															if(GetThrowableSlot(SurvDead) == null)
															{
																if(IsCertainItemAvailable(SurvDead, "weapon_vomitja"))
																{
																	AutoPickItemNearby(SurvDead, "weapon_vomitja")
																}
																else
																{
																	if(IsCertainItemAvailable(SurvDead, "weapon_pipe_bo"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_pipe_bo")
																	}
																	else
																	{
																		if(IsCertainItemAvailable(SurvDead, "weapon_moloto"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_moloto")
																		}
																		
																	}
																	
																}
															}
															
														}
														if(ItemAutoGrab >= 2)
														{
															if(GetPrimarySlot(SurvDead) == null)
															{
																if(IsCertainItemAvailable(SurvDead, "rifl") || IsCertainItemAvailable(SurvDead, "weapon_shotgun_spa") || IsCertainItemAvailable(SurvDead, "weapon_autoshotg") || IsCertainItemAvailable(SurvDead, "weapon_snipe"))
																{
																	if(IsCertainItemAvailable(SurvDead, "weapon_rifle_ak"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_rifle_ak")
																	}
																	else if(IsCertainItemAvailable(SurvDead, "weapon_rifle_dese"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_rifle_dese")
																	}
																	else if(IsCertainItemAvailable(SurvDead, "weapon_rifle_sg55"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_rifle_sg55")
																	}
																	else if(IsCertainItemAvailable(SurvDead, "weapon_rifle"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_rifle")
																	}
																	else
																	{
																		if(IsCertainItemAvailable(SurvDead, "weapon_hunti"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_hunti")
																		}
																		else if(IsCertainItemAvailable(SurvDead, "weapon_sniper_milita"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_sniper_milita")
																		}
																		else if(IsCertainItemAvailable(SurvDead, "weapon_sniper_aw"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_sniper_aw")
																		}
																		else if(IsCertainItemAvailable(SurvDead, "weapon_sniper_sco"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_sniper_sco")
																		}
																		else
																		{
																			if(IsCertainItemAvailable(SurvDead, "weapon_autoshotg"))
																			{
																				AutoPickItemNearby(SurvDead, "weapon_autoshotg")
																			}
																			else if(IsCertainItemAvailable(SurvDead, "weapon_shotgun_spa"))
																			{
																				AutoPickItemNearby(SurvDead, "weapon_shotgun_spa")
																			}
																			
																		}
																	}
																	
																}
																else
																{
																	if(IsCertainItemAvailable(SurvDead, "weapon_smg_mp"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_smg_mp")
																	}
																	else if(IsCertainItemAvailable(SurvDead, "weapon_smg_silenc"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_smg_silenc")
																	}
																	else if(IsCertainItemAvailable(SurvDead, "weapon_smg"))
																	{
																		AutoPickItemNearby(SurvDead, "weapon_smg")
																	}
																	else
																	{
																		if(IsCertainItemAvailable(SurvDead, "weapon_shotgun_chro"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_shotgun_chro")
																		}
																		else if(IsCertainItemAvailable(SurvDead, "weapon_pumpshot"))
																		{
																			AutoPickItemNearby(SurvDead, "weapon_pumpshot")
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

function IsSurvivorInGeneral(kent)
{
	local player = null
	while(player = Entities.FindByClassname(player, "player"))
	{
		if(player.IsSurvivor())
		{
			if(kent == player)
			{
				return true;
			}
			
		}
		
	}
	return false;
	
}

function AutoPickItemNearby(kent, item)
{
	local spawneditem = null;
	while(spawneditem = Entities.Next(spawneditem))
	{
		if(spawneditem.GetClassname().find( item ) != null)
		{
			if(spawneditem.GetOwnerEntity() == null)
			{
				DoEntFire("!self", "Use", "", 0.1, kent, spawneditem);
				
			}
			
		}
		
	}
	return false;
}
function IsCertainItemAvailable(kent, item)
{
	local spawneditem = null;
	while(spawneditem = Entities.FindByClassname(spawneditem, "*"))
	{
		if(spawneditem.GetClassname().find( item ) != null)
		{
			if(spawneditem.GetOwnerEntity() == null)
			{
				return true;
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
function GetPrimaryRemoved(player)
{
	local invTable = {};
	GetInvTable(player, invTable);

	if(!("slot0" in invTable))
		return null;
		
	local weapon = invTable.slot0;
	
	if(weapon)
		return weapon.Kill();
		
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
function GetSecondaryRemoved(player)
{
	local invTable = {};
	GetInvTable(player, invTable);

	if(!("slot1" in invTable))
		return null;
		
	local weapon = invTable.slot1;
	
	if(weapon)
		return weapon.Kill();
		
	return null;
}
function GetThrowableSlot(player)
{
	local invTable = {};
	GetInvTable(player, invTable);

	if(!("slot2" in invTable))
		return null;
		
	local weapon = invTable.slot2;
	
	if(weapon)
		return weapon.GetClassname();
		
	return null;
}
function GetThrowableRemoved(player)
{
	local invTable = {};
	GetInvTable(player, invTable);

	if(!("slot2" in invTable))
		return null;
		
	local weapon = invTable.slot2;
	
	if(weapon)
		return weapon.Kill();
		
	return null;
}
function GetMedicSlot(player)
{
	local invTable = {};
	GetInvTable(player, invTable);

	if(!("slot3" in invTable))
		return null;
		
	local weapon = invTable.slot3;
	
	if(weapon)
		return weapon.GetClassname();
		
	return null;
}
function GetMedicRemoved(player)
{
	local invTable = {};
	GetInvTable(player, invTable);

	if(!("slot3" in invTable))
		return null;
		
	local weapon = invTable.slot3;
	
	if(weapon)
		return weapon.Kill();
		
	return null;
}
function GetPillSlot(player)
{
	local invTable = {};
	GetInvTable(player, invTable);

	if(!("slot4" in invTable))
		return null;
		
	local weapon = invTable.slot4;
	
	if(weapon)
		return weapon.GetClassname();
		
	return null;
}
function GetPillRemoved(player)
{
	local invTable = {};
	GetInvTable(player, invTable);

	if(!("slot4" in invTable))
		return null;
		
	local weapon = invTable.slot4;
	
	if(weapon)
		return weapon.Kill();
		
	return null;
}

function OnGameEvent_weapon_reload(event)
{
	local kent = GetPlayerFromUserID(event.userid);
	if(kent.IsSurvivor())
	{
		if(!IsPlayerABot(kent))
		{
			GenerateUndeadSurvivorsFile();
			LoadSpecificConfigFile("kurochama/undead survivors cfg/undead survivors.txt");
			
		}
	}
}

function OnGameEvent_player_death(event)
{
	if(AutoReviveNotification != 0)
	{
		if(("userid" in event))
		{
			local victim = GetPlayerFromUserID(event.userid);
			
			if(IsAvailableEntity(victim))
			{
				if(NetProps.GetPropInt(victim, "m_zombieClass") == 9)
				{
					if(victim.ValidateScriptScope())
					{
						if(AutoReviveMode < 3)
						{
							if(AutoReviveUser == 1)
							{
								if(IsPlayerABot(victim))
								{
									if(AutoReviveMode == 2)
									{
										AutoReviveTimer = Time();
									}
									if(Time() < AutoReviveTimer + AutoReviveInterval)
									{
										ClientPrint(null, 5, "Time until " + "dead survivors revive = " + "\x05" + ((AutoReviveTimer + AutoReviveInterval) - Time()).tointeger() + " seconds.");
										
									}
									
								}
							}
							else if(AutoReviveUser == 2)
							{
								if(!IsPlayerABot(victim))
								{
									if(AutoReviveMode == 2)
									{
										AutoReviveTimer = Time();
									}
									if(Time() < AutoReviveTimer + AutoReviveInterval)
									{
										ClientPrint(null, 5, "Time until " + "dead survivors revive = " + "\x05" + ((AutoReviveTimer + AutoReviveInterval) - Time()).tointeger() + " seconds.");
										
									}
									
								}
							}
							else if(AutoReviveUser >= 3)
							{
								if(AutoReviveMode == 2)
								{
									AutoReviveTimer = Time();
								}
								if(Time() < AutoReviveTimer + AutoReviveInterval)
								{
									ClientPrint(null, 5, "Time until " + "dead survivors revive = " + "\x05" + ((AutoReviveTimer + AutoReviveInterval) - Time()).tointeger() + " seconds.");
									
								}
								
							}
							
						}
						else if(AutoReviveMode >= 3)
						{
							if(("kuro_revival_timer" in victim.GetScriptScope()))
							{
								if(AutoReviveUser == 1 || AutoReviveUser >= 3)
								{
									if(IsPlayerABot(victim))
									{
										if(("kuro_revival_timer" in victim.GetScriptScope()))
										{
											victim.GetScriptScope().kuro_revival_timer = Time();
											
											if(Time() < victim.GetScriptScope().kuro_revival_timer + AutoReviveInterval)
											{
												ClientPrint(null, 5, "Time until " + victim.GetPlayerName() + " revives = " + "\x05" + ((victim.GetScriptScope().kuro_revival_timer + AutoReviveInterval) - Time()).tointeger() + " seconds.");
												
											}
											
										}
										
									}
								}
								if(AutoReviveUser >= 3)
								{
									if(!IsPlayerABot(victim))
									{
										if(("kuro_revival_timer" in victim.GetScriptScope()))
										{
											victim.GetScriptScope().kuro_revival_timer = Time();
											
											if(Time() < victim.GetScriptScope().kuro_revival_timer + AutoReviveInterval)
											{
												ClientPrint(null, 5, "Time until " + victim.GetPlayerName() + " revives = " + "\x05" + ((victim.GetScriptScope().kuro_revival_timer + AutoReviveInterval) - Time()).tointeger() + " seconds.");
												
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
		
	}
	
}
function OnGameEvent_player_first_spawn(event)
{
	local kent = null;
	if(("userid" in event))
	{
		kent = GetPlayerFromUserID(event.userid);
		
	}
	if(kent.IsSurvivor())
	{
		SpecificWarp <- kent.GetOrigin();
	}
}
function OnGameEvent_player_transitioned(event)
{
	local kent = null;
	if(("userid" in event))
	{
		kent = GetPlayerFromUserID(event.userid);
		
	}
	if(kent.IsSurvivor())
	{
		SpecificWarp <- kent.GetOrigin();
	}
}
function OnGameEvent_player_spawn(event)
{
	local kent = null;
	if(("userid" in event))
	{
		kent = GetPlayerFromUserID(event.userid);
		
	}
	if(kent.IsSurvivor())
	{
		if(kent.ValidateScriptScope())
		{
			if(!("kuro_revival_timer" in kent.GetScriptScope()))
			{
				kent.GetScriptScope()["kuro_revival_timer"] <- 0;
			}
			
		}
		AddThinkToEnt(self, "AutoRevive");
	}
}
function OnGameEvent_player_entered_checkpoint(event)
{
	local kent = null;
	if(("userid" in event))
	{
		kent = GetPlayerFromUserID(event.userid);
		
	}
	if(IsAvailableEntity(kent))
	{
		if(NetProps.GetPropInt(kent, "m_zombieClass") == 9)
		{
			SpecificWarp <- kent.GetOrigin();
		}
	}
	
}
function OnGameEvent_player_left_checkpoint(event)
{
	local kent = null;
	if(("userid" in event))
	{
		kent = GetPlayerFromUserID(event.userid);
		
	}
	if(IsAvailableEntity(kent))
	{
		if(NetProps.GetPropInt(kent, "m_zombieClass") == 9)
		{
			SpecificWarp <- kent.GetOrigin();
		}
	}
	
}

function OnGameEvent_round_start_post_nav(event)
{
	printl("The 'UN-DEAD SURVIVORS' mode is started...");
	GenerateUndeadSurvivorsFile();
	LoadSpecificConfigFile("kurochama/undead survivors cfg/undead survivors.txt");
}

