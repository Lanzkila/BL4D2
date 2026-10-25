
function EasyLogic::OnDamage::player( victim, attacker, damageDone, damageTable )
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return damageDone;

	if(victim == attacker || !victim || !attacker)
		return;
	if(victim.GetClassname() == "player" && attacker.GetClassname() == "player")
	{
		local base_vic = victim.GetBaseEntity();
		local base_atk = attacker.GetBaseEntity();
		if(victim.GetPlayerType() == 8 && attacker.GetPlayerType() == 9)//victim = tank, attacker = survivors
		{
			local TankScope = base_vic.GetScriptScope();
			if(("ovlclass" in TankScope))
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if(("Hellflame" in TankScope))
					{
						local amount = ceil(victim.GetMaxHealth() * 0.003);
						if(amount > 60)
							amount = 60;
						
						if(victim.GetHealth() + amount < victim.GetMaxHealth())
							victim.IncreaseHealth(victim.GetMaxHealth() * 0.003);
						else if(victim.GetHealth() + amount >= victim.GetMaxHealth())
							victim.SetHealth(victim.GetMaxHealth());
						
					}
					return 0;
				}
				if(damageTable.DamageType != 8 && damageTable.DamageType != 2056 && damageTable.DamageType != 268435464 && damageTable.DamageType != 1073741832)
				{
					if(("Exsive" in TankScope) && RandomInt(0, 100) > 90)
						ExplodeDetonator(base_vic);
					
					if(("ArcanaTank" in TankScope))
					{	
						if(TankScope.ArcanaTank == "Tower")
							return ceil(damageDone * 0.35);	
					}
					if(("MechOvl" in TankScope))
						return ceil(damageDone * 0.5);
				}
			}
			if(("dheadtank" in TankScope))
			{
				if(("autholive" in TankScope) && base_vic.GetHealth() < (base_vic.GetMaxHealth() * 0.15))
				{
					if(TankScope.autholive > 0)
						AuthoNirvana(base_vic);
					
					if(GetGlowColor(base_vic) == 52428)
					{
						base_atk.TakeDamage(1, 4, base_vic);
						return 0;
					}
					else
						return ceil(damageDone * 0.3);
				}
				if(RandomInt(0, 100) == 55)
				{
					local RanDefend = RandomInt(0, 2);
					if(RanDefend == 0)
						DropSpit(base_vic.GetOrigin() + Vector(0,0,-4));
					if(RanDefend == 1)
					{
						local _xplosion = 
						{
							classname = "info_particle_system",
							targetname = "ath_wave" + UniqueString(),
							origin = Vector(0, 0, 0),
							angles = Vector(0,0,0),
							effect_name = "explosion_silo",
							start_active = "1"
						}
						local xplode_hurt =
						{
							classname = "point_hurt",
							targetname = "xp_hurt" + UniqueString(),
							origin = Vector(0,0,0),
							angles = QAngle(0,0,0),
							damage = 20,
							DamageType = 64,
							DamageRadius = 600.0
						}
						local xplode = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(_xplosion);
						xplode.SetOrigin(victim.GetLocation());
						local hxplode = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(xplode_hurt);
						hxplode.SetOrigin(xplode.GetOrigin());
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, hxplode);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.7, null, xplode);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.7, null, hxplode);
						foreach(object in Objects.AroundRadius(victim.GetLocation(), 600.0))
						{
							if(object.GetClassname() == "player" && object.IsEntityValid() && object.GetPlayerType() != 8)
							{
								local direction = object.GetLocation() - victim.GetLocation() + Vector(0, 0, 90);
								local impulse = direction.Scale(700 / direction.Length());
								object.Push(impulse);
							}
						}
						EmitSoundOn("BaseGrenade.Explode", base_vic);
					}
					if(RanDefend == 2)
						DropFire(base_vic.GetOrigin() + Vector(0,0,-4));
					
					return ceil(damageDone * 0.3);
				}
				else
					return ceil(damageDone * 0.3);
			}
			if("TankClassString" in TankScope && "HasAbilities" in TankScope)
			{
				local final_dmg = damageDone;
				if("Fire" in TankScope.HasAbilities || TankScope.IsFireImmune)
				{
					if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
						return 0;
				}
				if("immortal" in TankScope.HasAbilities)
				{
					if(("ImmTimer" in TankScope) && TankScope.ImmTimer > 0)
					{
						if(("ovlclass" in TankScope) && !attacker.IsBot())
							IncreaseImmortalTimer(base_vic);
						return 0;
					}
					if("SamsaraTank" in TankScope && TankScope.TankLives >= 0)
					{
						if(!TankScope.SamsaraTank)	
							return 0;
					}
				}
				if("Shield" in TankScope.HasAbilities)
				{
					if("ShieldTank" in TankScope)
					{
						if("Shield" in TankScope && TankScope.Shield > 0)
						{
							if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
								return 0;
							CalculateShieldPoint(base_vic, base_vic.GetActiveWeapon());
							return 0;
						}
						else
						{
							if("Shield" in TankScope && TankScope.Shield <= 0 && ("shielddown" in TankScope))
							{
								TankScope.Shield = 0;
								if(!TankScope.shielddown)
									DeactivateShield(base_vic);
							}
						}
					}
					else if("IsFortress" in TankScope)
					{
						if(damageTable.DamageType != 8 && damageTable.DamageType != 2056 && damageTable.DamageType != 268435464)
							final_dmg *= 0.3;
					}
					else
					{
						if(TankScope.ShieldOvl > 0)
						{
							CalculateShieldPoint(base_vic, base_vic.GetActiveWeapon());
							return 0;
						}
						else 
							final_dmg *= 0.4
					}
				}
				if("reflect" in TankScope.HasAbilities)
				{
					if(("ReflectOvl" in TankScope) && TankScope.HasShield && TankScope.ShieldPoint > 0)
					{
						local weapon = attacker.GetActiveWeapon().GetClassname();
						if(weapon == "weapon_pistol")
						{
							if(TankScope.ShieldPoint - 2 > 0)
								TankScope.ShieldPoint -= 2;
							else
								TankScope.ShieldPoint = 0;
						}
						else if(weapon == "weapon_pistol_magnum")
						{
							if(TankScope.ShieldPoint - 6 > 0)
								TankScope.ShieldPoint -= 6;
							else
								TankScope.ShieldPoint = 0;
						}
						else if(weapon == "weapon_melee")
						{
							if(TankScope.ShieldPoint - 1 > 0)
								TankScope.ShieldPoint -= 0.2;
							else
								TankScope.ShieldPoint = 0;
						}
						else
						{
							local dmg = TankPowerSetting.Reflector.Overlord_Reflect_Damage;
							if(dmg < 1)
								dmg = 1;
							if(!attacker.IsBot())
								base_atk.TakeDamage(dmg, 4, base_vic);
						}
						return 0;
					}
					if(("Reflecting" in TankScope) && TankScope.Reflecting )
					{
						if(damageTable.DamageType != 8 && damageTable.DamageType != 2056 && damageTable.DamageType != 268435464)
						{
							local c_gun = base_atk.GetActiveWeapon().GetClassname();
							local weapon = GetPrimaryWeaponName(base_atk);
							if(c_gun == weapon)
							{
								local dmg = TankPowerSetting.Reflector.Reflector_Reflect_Damage;
								if(dmg < 1)
									dmg = 1;
								base_atk.TakeDamage(dmg, 4, base_vic);
								return 0;
							}
						}
					}
					if(("DisarmTank" in TankScope))
					{
						if(damageTable.DamageType != 8 && damageTable.DamageType != 2056 && damageTable.DamageType != 268435464)
						{
							local c_gun = base_atk.GetActiveWeapon().GetClassname();
							local weapon = GetPrimaryWeaponName(base_atk);
							local s_weapon = GetSecondaryWeaponName(base_atk);
							if(c_gun == weapon)
							{
								if(RandomInt(0, 100) > 20)
									base_atk.DropItem(weapon);
								return 0;
							}
							if(c_gun == s_weapon)
								final_dmg *= 2.0;
						}
						if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832)
							return 0;
					}
				}
				if("trick" in TankScope.HasAbilities)
				{
					if(RandomInt(0, 100) > 90)
					{
						local weaponTable = ["weapon_smg", "weapon_smg_mp5", "weapon_pumpshotgun", "weapon_rifle", "weapon_rifle_desert", "weapon_grenade_launcher", "weapon_autoshotgun", "weapon_smg_mp5", "weapon_shotgun_chrome", "weapon_hunting_rifle", "weapon_smg_silenced", "weapon_sniper_military"
						"weapon_rifle_ak47", "weapon_rifle_m60", "weapon_sniper_awp", "weapon_rifle_sg552", "weapon_sniper_scout", "weapon_shotgun_spas"];
						local aweapon = base_atk.GetActiveWeapon().GetClassname();
						local pweapon = GetPrimaryWeaponName(base_atk);
						if(pweapon == aweapon)
						{
							local pclip = RandomInt(20, 360);
							base_atk.GetActiveWeapon().Kill();
							attacker.Give(weaponTable[RandomInt(0, weaponTable.len() -1)]);
							local c_pclip = attacker.GetMaxPrimaryAmmo();
							if(pclip >= c_pclip)
								attacker.SetPrimaryAmmo(c_pclip);
							else
								attacker.SetPrimaryAmmo(pclip);
						}
					}
				}
				if("illusion" in TankScope.HasAbilities)
				{
					if("IsIllusioning" in TankScope)
					{
						if(damageTable.DamageType != 8 && damageTable.DamageType != 2056 && damageTable.DamageType != 268435464)
						{
							if(RandomInt(0, 100) > 90 && !TankScope.IsIllusioning)
							{
								local speed = TankPowerSetting.Illusion.Illusion_Speed;
								if(speed < 1.0)
									speed = 1.0;
								/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.65, false, ResetEffects, base_vic);
								/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(base_vic, "m_flLaggedMovementValue", speed);
								TankScope.IsIllusioning = true;
								/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, true, GhostEffect, {tank = base_vic, color = SplitColor(CustomTankTable[TankScope.TankClassString]["Skin_Color"])});
							}
							if(TankScope.IsIllusioning)
							{
								if(RandomInt(0, 100) > 50)
									return 0;
							}
						}
					}
				}
				if("blood" in TankScope.HasAbilities && !("HungerTank" in TankScope))
				{
					if(base_vic.GetHealth() <= base_vic.GetMaxHealth() * TankScope.bl_hpthereshore && TankScope.bl_hpthereshore > 0.2)
					{
						TankScope.bl_hpthereshore -= 0.2;
						TankScope.bl_atkboost += 0.05;
						TankScope.bl_speed += 0.15;
						/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(base_vic, "m_flLaggedMovementValue", TankScope.bl_speed);
					}
				}
				if("explosion" in TankScope.HasAbilities)
				{
					if(("NukeTank" in TankScope) && RandomInt(0, 99) == 44)
						ExplosiveDetonateOvl(base_vic.GetOrigin());
				}
				if("Vomit" in TankScope.HasAbilities)
				{
					if("CommonVomit" in TankScope && RandomInt(0, 100) > 90)
					{
						local VomitExplode = clone EffectTemplate;
						VomitExplode["effect_name"] = "boomer_explode";
						VomitExplode["targetname"] = "vomit_bomb" + UniqueString();
						local vomit_bomb = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", VomitExplode);
						vomit_bomb.SetOrigin(base_vic.GetOrigin());
						EmitSoundOn("BoomerZombie.Detonate", vomit_bomb);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 2.5, null, vomit_bomb);
						foreach(object in Players.All())
						{
							if(object.IsEntityValid() && object.GetPlayerType() != 8 && (object.GetLocation() - base_vic.GetOrigin()).Length() < 200)
								object.Vomit();
						}
					}
				}
				if("enrage" in TankScope.HasAbilities && ("Berserk" in TankScope))
				{
					if(TankScope.er_hptheshold > 0.4)
						final_dmg *= TankScope.er_hptheshold;
					else
						final_dmg *= 0.4;
				}
				if("binder" in TankScope.HasAbilities)
				{
					if(damageTable.DamageType != 8 && damageTable.DamageType != 2056 && damageTable.DamageType != 268435464 && damageTable.DamageType != 1073741832)
					{
						if(!("Linker" in TankScope) && TankScope.BinderVictim.len() > 0)
						{
							foreach(surv in TankScope.BinderVictim)
							{
								if(surv.IsValid() && ("BindVicCus" in surv.GetScriptScope()))
								{
									local dmg = TankPowerSetting.Binder.Binder_Transfer_Damage;
									if(dmg < 1)
										dmg = 1;
									surv.TakeDamage(dmg, 4, base_vic);
									return 0;
								}
							}
						}
						if(("Linker" in TankScope))
						{
							TankScope.Linker = TankScope.LinkerVictim.len() + 1;
							if(TankScope.Linker > 0)
								return ceil(final_dmg / TankScope.Linker);
						}
					}
				}
				return ceil(final_dmg);
			}
			if(GetEntityColor(base_vic) == 263173)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("SwatTank" in TankScope && TankSettingsTable.Police_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("SwatTank" in TankScope) && TankSettingsTable.Police_Tank.Fire_Immune)
						return 0;
				}
				if("SwatTank" in TankScope)
					return ceil(damageDone * 0.7);
			}
			if(GetEntityColor(base_vic) == 13369345)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("NukeTake" in TankScope && TankSettingsTable.Explosive_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("NukeTake" in TankScope) && TankSettingsTable.Explosive_Tank.Fire_Immune)
						return 0;
				}
				if(("NukeTank" in TankScope) && RandomInt(0, 99) == 44)
					ExplosiveDetonateOvl(base_vic.GetOrigin());
			}
			if(GetEntityColor(base_vic) == 16713472)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("Linker" in TankScope && TankSettingsTable.Binder_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("Linker" in TankScope) && TankSettingsTable.Binder_Tank.Fire_Immune)
						return 0;
				}
				else if(damageTable.DamageType != 8 && damageTable.DamageType != 2056 && damageTable.DamageType != 268435464 && damageTable.DamageType != 1073741832)
				{
					if(!("Linker" in TankScope) && BinderVictim.len() > 0)
					{
						foreach(surv in BinderVictim)
						{
							if(surv.IsValid() && ("BindVic" in surv.GetScriptScope()))
							{
								local dmg = TankPowerSetting.Binder.Binder_Transfer_Damage;
								if(dmg < 1)
									dmg = 1;
								surv.TakeDamage(dmg, 4, base_vic);
								return 0;
							}
						}
					}
					if(("Linker" in TankScope))
					{
						TankScope.Linker = LinkerVictim.len() + 1;
						if(TankScope.Linker > 0)
							return ceil(damageDone / TankScope.Linker);
					}
				}
			}
			if(GetEntityColor(base_vic) == 16757607)
			{	
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("Berserk" in TankScope && TankSettingsTable.Enrage_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("Berserk" in TankScope) && TankSettingsTable.Enrage_Tank.Fire_Immune)
						return 0;
				}
				if(("Berserk" in TankScope))
				{
					if(TankScope.er_hptheshold > 0.4)
						return ceil(damageDone * TankScope.er_hptheshold);
					else
						return ceil(damageDone * 0.4);
				}
				else
					return ceil(damageDone * 0.7);
			}
			if(("wraithtank" in TankScope))
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832)
					return 0;
			}
			if(GetEntityColor(base_vic) == 10066177)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832)
					return 0;
			}
			if(GetEntityColor(base_vic) == 6750055)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("JesterTank" in TankScope && TankSettingsTable.Trickster_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("JesterTank" in TankScope) && TankSettingsTable.Trickster_Tank.Fire_Immune)
						return 0;
				}
				else if(damageTable.DamageType != 8 && damageTable.DamageType != 2056 && damageTable.DamageType != 268435464)
				{
					if(RandomInt(0, 100) > 90)
					{
						local weaponTable = ["weapon_smg", "weapon_smg_mp5", "weapon_pumpshotgun", "weapon_rifle", "weapon_rifle_desert", "weapon_grenade_launcher", "weapon_autoshotgun", "weapon_smg_mp5", "weapon_shotgun_chrome", "weapon_hunting_rifle", "weapon_smg_silenced", "weapon_sniper_military"
						"weapon_rifle_ak47", "weapon_rifle_m60", "weapon_sniper_awp", "weapon_rifle_sg552", "weapon_sniper_scout", "weapon_shotgun_spas"];
						local aweapon = base_atk.GetActiveWeapon().GetClassname();
						local pweapon = GetPrimaryWeaponName(base_atk);
						if(pweapon == aweapon)
						{
							local pclip = RandomInt(20, 360);
							base_atk.GetActiveWeapon().Kill();
							attacker.Give(weaponTable[RandomInt(0, weaponTable.len() -1)]);
							local c_pclip = attacker.GetMaxPrimaryAmmo();
							if(pclip >= c_pclip)
								attacker.SetPrimaryAmmo(c_pclip);
							else
								attacker.SetPrimaryAmmo(pclip);
						}
					}
				}
			}
			if(GetEntityColor(base_vic) == 7829365 )
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if(!("LegionTank" in TankScope) && TankSettingsTable.Mech_Tank.Fire_Immune)
						return 0;		
				}
				if(("LegionTank" in TankScope))
					return ceil(damageDone * 0.7);
			}
			if(GetEntityColor(base_vic) == 16738048)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("NoxiousTank" in TankScope && TankSettingsTable.Acid_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("NoxiousTank" in TankScope) && TankSettingsTable.Acid_Tank.Fire_Immune)
						return 0;
				}
				if(RandomInt(0, 100) > 98 && !IsTankDying(base_vic))
					DropSpit(base_vic.GetOrigin());
			}
			if(GetEntityColor(base_vic) == 16777114 && ("ImmTimer" in TankScope) && TankScope.ImmTimer > 0)
			{
				if(("ovlclass" in TankScope) && !attacker.IsBot())
					IncreaseImmortalTimer(base_vic);
				return 0;
			}
			if(TankScope != null && ("SamsaraTank" in TankScope) && GetEntityColor(base_vic) == 16777114)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("SamsaraTank" in TankScope && TankSettingsTable.Immortal_Tank.Variant_Fire_Immune)
						return 0;
				}
				if(GetGlowColor(base_vic) == 0 && victim.GetHealth() < (victim.GetMaxHealth() * 0.15))
					return 0;
				else
					return ceil(damageDone * TankScope.DamageMulti);
			}
			if(TankScope != null && GetEntityColor(base_vic) == 4276546 && !IsTankDying(base_vic))
			{
				if(("ReflectOvl" in TankScope) && TankScope.HasShield && TankScope.ShieldPoint > 0)
				{
					if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832)
						return 0;
					
					local weapon = attacker.GetActiveWeapon().GetClassname();
					if(weapon == "weapon_pistol")
					{
						if(TankScope.ShieldPoint - 2 > 0)
						{
							TankScope.ShieldPoint -= 2;
						}
						else
							TankScope.ShieldPoint = 0;
					}
					else if(weapon == "weapon_pistol_magnum")
					{
						if(TankScope.ShieldPoint - 6 > 0)
						{
							TankScope.ShieldPoint -= 6;
						}
						else
							TankScope.ShieldPoint = 0;
					}
					else if(weapon == "weapon_melee")
					{
						if(TankScope.ShieldPoint - 1 > 0)
							TankScope.ShieldPoint -= 0.2;
						else
							TankScope.ShieldPoint = 0;
					}
					else
					{
						local dmg = TankPowerSetting.Reflector.Overlord_Reflect_Damage;
						if(dmg < 1)
							dmg = 1;
						if(!attacker.IsBot())
							base_atk.TakeDamage(dmg, 4, base_vic);
						return 0;
					}
					return 0;
				}
				if(("Reflecting" in TankScope) && TankScope.Reflecting )
				{
					if(damageTable.DamageType != 8 && damageTable.DamageType != 2056 && damageTable.DamageType != 268435464)
					{
						local c_gun = base_atk.GetActiveWeapon().GetClassname();
						local weapon = GetPrimaryWeaponName(base_atk);
						if(c_gun == weapon)
						{
							local dmg = TankPowerSetting.Reflector.Reflector_Reflect_Damage;
							if(dmg < 1)
								dmg = 1;
							base_atk.TakeDamage(dmg, 4, base_vic);
							return 0;
						}
					}
				}
				if(("DisarmTank" in TankScope))
				{
					if(damageTable.DamageType != 8 && damageTable.DamageType != 2056 && damageTable.DamageType != 268435464)
					{
						local c_gun = base_atk.GetActiveWeapon().GetClassname();
						local weapon = GetPrimaryWeaponName(base_atk);
						local s_weapon = GetSecondaryWeaponName(base_atk);
						if(c_gun == weapon)
						{
							if(RandomInt(0, 100) > 20)
								base_atk.DropItem(weapon);
							return 0;
						}
						if(c_gun == s_weapon)
							return ceil(damageDone * 2.0);
					}
					if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832)
						return 0;
				}
			}
			if(GetEntityColor(base_vic) == 39246 && !IsTankDying(base_vic))
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("CorruptedTank" in TankScope && TankSettingsTable.Boomer_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("CorruptedTank" in TankScope) && TankSettingsTable.Boomer_Tank.Fire_Immune)
						return 0;
				}
				if(!("CorruptedTank" in TankScope) && !("boomlord" in TankScope) && RandomInt(0, 100) > 90)
				{
					local VomitExplode = clone EffectTemplate;
					VomitExplode["effect_name"] = "boomer_explode";
					VomitExplode["targetname"] = "vomit_bomb" + UniqueString();
					local vomit_bomb = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", VomitExplode);
					vomit_bomb.SetOrigin(base_vic.GetOrigin());
					EmitSoundOn("BoomerZombie.Detonate", vomit_bomb);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 2.5, null, vomit_bomb);
					foreach(object in Players.All())
					{
						if(object.IsEntityValid() && object.GetPlayerType() != 8 && (object.GetLocation() - base_vic.GetOrigin()).Length() < 200)
							object.Vomit();
					}
				}
			}
			if(GetEntityColor(base_vic) == 10046721)
			{
				if(("ShieldOvl" in TankScope))
				{
					if(TankScope.ShieldOvl > 0)
					{
						CalculateShieldPoint(base_vic, base_atk.GetActiveWeapon());
						return 0;
					}
					else if(TankScope.ShieldOvl <= 0)
					{
						TankScope.ShieldOvl = 0;
						if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832)
							return 0;
						else
							return ceil(damageDone * 0.4);
					}
				}
				else if(("IsFortress" in TankScope))
				{
					if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
					{
						if(TankSettingsTable.Shield_Tank.Variant_Fire_Immune)
							return 0;
					}
					if(damageTable.DamageType != 8 && damageTable.DamageType != 2056 && damageTable.DamageType != 268435464)
						return ceil(damageDone * 0.3);
				}
				else if(("Shield" in TankScope))
				{
					if(TankScope.Shield > 0)
					{
						if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
								return 0;
						CalculateShieldPoint(base_vic, base_atk.GetActiveWeapon());
						return 0;
					}
					else
					{
						if(TankScope.Shield <= 0 && ("shielddown" in TankScope))
						{
							TankScope.Shield = 0;
							if(!TankScope.shielddown)
								DeactivateShield(base_vic);
						}
						return ceil(damageDone * 1.25);
					}
				}	
			}
			if(GetEntityColor(base_vic) == 26317 && "IsIllusioning" in TankScope)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if(TankSettingsTable.Illusion_Tank.Fire_Immune)
						return 0;
				}
				if(damageTable.DamageType != 8 && damageTable.DamageType != 2056 && damageTable.DamageType != 268435464)
				{
					if(RandomInt(0, 100) > 90 && !TankScope.IsIllusioning)
					{
						local speed = TankPowerSetting.Illusion.Illusion_Speed;
						if(speed < 1.0)
							speed = 1.0;
						/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.65, false, ResetEffects, base_vic);
						/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(base_vic, "m_flLaggedMovementValue", speed);
						TankScope.IsIllusioning <- KirinSTToggle_ScopeValue(TankScope, "IsIllusioning", true);
						/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, true, GhostEffect, {tank = base_vic, color = "51 153 255"});
					}
					if(TankScope.IsIllusioning)
					{
						if(RandomInt(0, 100) > 50)
							return 0;
						else
							return ceil(damageDone * 0.6);
					}
				}
			}
			if(GetEntityColor(base_vic) == 16777018 && TankScope != null)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("HungerTank" in TankScope && TankSettingsTable.Bloodlust_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("HungerTank" in TankScope) && TankSettingsTable.Bloodlust_Tank.Fire_Immune)
						return 0;
				}
				if(("bl_atkboost" in TankScope) && ("bl_hpthereshore" in TankScope) && ("bl_speed" in TankScope))
				{
					if(base_vic.GetHealth() <= base_vic.GetMaxHealth() * TankScope.bl_hpthereshore && TankScope.bl_hpthereshore > 0.2)
					{
						TankScope.bl_hpthereshore -= 0.2;
						TankScope.bl_atkboost += 0.05;
						TankScope.bl_speed += 0.15;
						/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(base_vic, "m_flLaggedMovementValue", TankScope.bl_speed);
					}
				}
				if(("HungerTank" in TankScope))
				{
					if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832)
						return ceil(damageDone * 1.25);
				}
			}
			if(GetEntityColor(base_vic) == 39322)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if(!("SwiftTank" in TankScope) && TankSettingsTable.Swift_Tank.Variant_Fire_Immune)
						return 0;
						
					else if("SwiftTank" in TankScope && TankSettingsTable.Swift_Tank.Fire_Immune)
						return 0;
				}
			}
			if(GetEntityColor(base_vic) == 12566464)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("SingularityTank" in TankScope && TankSettingsTable.Black_Hole_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("SingularityTank" in TankScope) && TankSettingsTable.Black_Hole_Tank.Fire_Immune)
						return 0;
				}
			}
			if(GetEntityColor(base_vic) == 3355648)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("ThunderTank" in TankScope && TankSettingsTable.Lightning_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("ThunderTank" in TankScope) && TankSettingsTable.Lightning_Tank.Fire_Immune)
						return 0;
				}
			}
			if(GetEntityColor(base_vic) == 8355712)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("VoidTank" in TankScope && TankSettingsTable.Death_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("VoidTank" in TankScope) && TankSettingsTable.Death_Tank.Fire_Immune)
						return 0;
				}
			}
			if(GetEntityColor(base_vic) == 10461088)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("GeneralTank" in TankScope && TankSettingsTable.Spawner_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("GeneralTank" in TankScope) && TankSettingsTable.Spawner_Tank.Fire_Immune)
						return 0;
				}
			}
			if(GetEntityColor(base_vic) == 52225)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("InfectTank" in TankScope && TankSettingsTable.Injury_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("InfectTank" in TankScope) && TankSettingsTable.Injury_Tank.Fire_Immune)
						return 0;
				}
			}
			if(GetEntityColor(base_vic) == 13395457)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("DisruptiveTank" in TankScope && TankSettingsTable.Earthquake_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("DisruptiveTank" in TankScope) && TankSettingsTable.Earthquake_Tank.Fire_Immune)
						return 0;
				}
			}
			if(GetEntityColor(base_vic) == 10027162)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("ElementTank" in TankScope && TankSettingsTable.Alchemist_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("ElementTank" in TankScope) && TankSettingsTable.Alchemist_Tank.Fire_Immune)
						return 0;
				}
			}
			if(GetEntityColor(base_vic) == 8453889)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("DoomsdayTank" in TankScope && TankSettingsTable.Meteor_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("DoomsdayTank" in TankScope) && TankSettingsTable.Meteor_Tank.Fire_Immune)
						return 0;
				}
			}
			if(GetEntityColor(base_vic) == 154)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
					return 0;
			}
			if(GetEntityColor(base_vic) == 16724890)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("ShamanTank" in TankScope && TankSettingsTable.Necromancer_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("ShamanTank" in TankScope) && TankSettingsTable.Necromancer_Tank.Fire_Immune)
						return 0;
				}
			}
			if(GetEntityColor(base_vic) == 19866)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("Abusive" in TankScope && TankSettingsTable.Admin_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("Abusive" in TankScope) && TankSettingsTable.Admin_Tank.Fire_Immune)
						return 0;
				}
			}
			if(GetEntityColor(base_vic) == 8388608)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("TempestTank" in TankScope && TankSettingsTable.Wind_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("TempestTank" in TankScope) && TankSettingsTable.Wind_Tank.Fire_Immune)
						return 0;
				}
			}
			if(GetEntityColor(base_vic) == 10395288)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("stforge" in TankScope && TankSettingsTable.Steelweaver_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("stforge" in TankScope) && TankSettingsTable.Steelweaver_Tank.Fire_Immune)
						return 0;
				}
			}
			if(GetEntityColor(base_vic) == 13436166)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("Purloiner" in TankScope && TankSettingsTable.Thief_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("Purloiner" in TankScope) && TankSettingsTable.Thief_Tank.Fire_Immune)
						return 0;
				}
			}
			if(GetEntityColor(base_vic) == 6750132)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if("VenomTank" in TankScope && TankSettingsTable.Poison_Tank.Variant_Fire_Immune)
						return 0;
						
					else if(!("VenomTank" in TankScope) && TankSettingsTable.Poison_Tank.Fire_Immune)
						return 0;
				}
			}
		}
		if(victim.GetPlayerType() == 9 && attacker.GetPlayerType() == 8) //victim = survivors, attacker = tank
		{
			if(TankSettingOption.Godmode > 0)
				return 0;
			
			if(victim.IsBot() && TankSettingOption.Godmode_Bots > 0)
				return 0;
			
			if(TankSettingOption.Godmode <= 0)
			{
				local TankScope = base_atk.GetScriptScope();
				local TankDamage = 0;
				if("TankClassString" in TankScope && "HasAbilities" in TankScope)
				{
					TankDamage = CustomTankTable[TankScope.TankClassString]["Base_Damage"];
					if(TankDamage == null || TankDamage < 0)
						TankDamage = 100;
					TankDamage = TankDamage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					local final_dmg = damageDone;
					final_dmg *= TankDamage;
					if("Death" in TankScope.HasAbilities)
					{
						if(("VoidTank" in TankScope) || ("deathlord" in TankScope))
						{
							victim.SetLastStrike();
							/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, VoidBody, base_atk);
							return ceil(damageDone + victim.GetHealth());
						}
						else
						{
							local diff = GetDifficultyString().tolower();
							if(diff == "easy")
							{
								if(!victim.IsIncapacitated())
									return ceil(damageDone = victim.GetMaxHealth() * 0.5);
								else
									return ceil(damageDone = (victim.GetMaxHealth() * 0.5) + 100);
							}
							else if(diff == "normal")
								return ceil(damageDone + victim.GetHealth());
							else if(diff == "hard" || diff == "impossible")
							{
								victim.SetLastStrike();
								return ceil(damageDone + victim.GetHealth());
							}
						}
					}
					if("binder" in TankScope.HasAbilities)
					{
						if(("Linker" in TankScope))
						{
							local dmg = damageDone * TankDamage;
							dmg = ceil(dmg * 0.5);
							foreach(player in Players.AliveSurvivors())
							{
								if(player == victim)
									continue;
								if(("LinkVicCus" in player.GetBaseEntity().GetScriptScope()))
									player.Hurt(dmg, 4);
							}
						}
					}
					if("poison" in TankScope.HasAbilities)
					{
						local maxdur = TankPowerSetting.Poison.Max_Poison_Duration;
						local pduration = TankPowerSetting.Poison.Poison_Duration;
						if(pduration < 1)
							pduration = 1;
						if(maxdur < pduration)
							maxdur = pduration;
						if(!("VenomTank" in TankScope))
						{
							if(GetEntityColor(base_vic) <= 1)
								/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "127 0 255", 0, null, base_vic);
							
							if(!("PoisonLite" in victim.GetScriptScope()))
							{
								local pdelay = TankPowerSetting.Poison.Poison_Damage_Interval;
								if(pdelay < 0.1)
									pdelay = 0.1;
								victim.GetScriptScope().PoisonLite <- KirinSTToggle_ScopeValue(victim.GetScriptScope(), "PoisonLite", pduration);
								/* Timers.AddTimer */ KirinSTToggle_AddTimer(pdelay, true, PoisonousHurt, {surv = victim, tank = attacker});
							}
							else if(("PoisonLite" in victim.GetScriptScope()) && victim.GetScriptScope().PoisonLite < maxdur)
							{
								if(victim.GetScriptScope().PoisonLite + pduration > maxdur)
									victim.GetScriptScope().PoisonLite = maxdur;
								else
									victim.GetScriptScope().PoisonLite += maxdur;
							}
						}
						else if(("VenomTank" in TankScope))
						{
							if(GetEntityColor(base_vic) <= 1)
							{
								/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "75 0 153", 0, null, base_vic);
								/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "DoEntFire(\"!self\",\"Color\",\"255 255 255\", 0, null, self)", 4, null, base_vic);
							}
							if(GetGlowColor(base_vic) <= 1)
							{
								/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_vic, "m_Glow.m_glowColorOverride", RGBtoINT(151,0,76));
								/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_vic, "m_Glow.m_nGlowRange", 9999);
								/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_vic, "m_Glow.m_iGlowType", 2);
								/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_glowColorOverride\", 0)" , 4, null, base_vic);
								/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_nGlowRange\", 0)" , 4, null, base_vic);
								/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_iGlowType\", 0)" , 4, null, base_vic);
							}
							victim.HurtTime(TankPowerSetting.Poison.Venom_Tank_Poison_Damage, 4, TankPowerSetting.Poison.Venom_Tank_Poison_Interval, TankPowerSetting.Poison.Venom_Tank_Poison_Duration);
						}
					}
					if("thief" in TankScope.HasAbilities)
					{
						local Table = {weapon_melee = 0, weapon_pistol = 0, weapon_pistol_magnum = 0};
						if(!("Purloiner" in TankScope))
						{
							local WeaponHeld = [];
							foreach(item in victim.GetHeldItems())
							{
								if(item.GetClassname() in Table)
									continue;
								else
									WeaponHeld.push(item.GetClassname());
							}
							if(WeaponHeld != null && WeaponHeld.len() > 0)
							{
								local RanIdx = RandomInt(0, WeaponHeld.len() - 1);
								local Index = WeaponHeld[RanIdx];
								if(typeof(Index) != "string")
									Index.tostring();
								
								if(damageTable.Inflictor.GetClassname() == "tank_claw")
									victim.Remove(Index);
								else
									victim.Drop(Index);
							}
						}
						else
						{
							if((victim.GetLocation() - attacker.GetLocation()).Length() <= 80)
							{
								foreach(item in victim.GetHeldItems())
								{
									if(item.GetClassname() in Table)
										continue;
									else
										victim.Remove(item.GetClassname());
								}
							}
							if(damageTable.Inflictor.GetClassname() == "tank_rock")
							{
								foreach(item in victim.GetHeldItems())
								{
									if(item.GetClassname() in Table)
										continue;
									else
										victim.Drop(item.GetClassname());
								}
							}
						}
					}
					if("phantom" in TankScope.HasAbilities)
					{
						if(("phantom" in TankScope))
						{
							TankDamage = TankSettingsTable.Phantom_Tank.Base_Damage * 0.01;
							if(TankDamage <= 0)
								TankDamage = 0.01;
							if(!("BleedEffect" in base_vic.GetScriptScope()))
								PhantomBleeding(base_vic);
						}
						if(("wraithtank" in TankScope))
						{
							TankDamage = TankSettingsTable.Phantom_Tank.Base_Damage * 0.01;
							if(TankDamage <= 0)
								TankDamage = 0.01;
							local visible = TankPowerSetting.Phantom.Wraith_Tank_Visible_Time;
							if(visible < 0.1)
								visible = 0.1;
							else if(visible > 10.0)
								visible = 10.0;
							
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "180", 0, null, base_atk);
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "30", visible, null, base_atk);
							victim.SetLastStrike();
						}
					}
					if("mecha" in TankScope.HasAbilities)
					{
						local direction = victim.GetLocation() - attacker.GetLocation() + Vector(0, 0, 30);
						local impulse = direction.Scale(650 / direction.Length());
						victim.Push(impulse);
					}
					if("alchemist" in TankScope.HasAbilities)
					{
						if(!("ElementTank" in TankScope))
							ElementReaction(base_vic);
					}
					if("blood" in TankScope.HasAbilities && "bl_atkboost" in TankScope)
					{
						if((base_atk.GetHealth() + (damageDone + (damageDone * TankDamage)) + (damageDone * TankScope.bl_atkboost) < base_atk.GetMaxHealth()))
							base_atk.SetHealth(base_atk.GetHealth() + (damageDone + (damageDone * TankDamage)) + (damageDone * TankScope.bl_atkboost));
						else if((base_atk.GetHealth() + damageDone) >= base_atk.GetMaxHealth())
							base_atk.SetHealth(base_atk.GetMaxHealth());
						
						final_dmg += final_dmg * TankScope.bl_atkboost;
					}
					if("injury" in TankScope.HasAbilities)
					{
						if(base_vic.GetHealth() > 1 && base_vic.GetHealthBuffer() < 99)
						{
							if(base_vic.GetHealthBuffer() + (damageDone * TankDamage) > 99)
								base_vic.SetHealthBuffer(100);
							else
								base_vic.SetHealthBuffer(base_vic.GetHealthBuffer() + (damageDone * TankDamage));
						}
					}
					if("explosion" in TankScope.HasAbilities)
					{
						local DmgExp = ceil(damageDone * TankDamage) ;
						local x_clone, xplosion, _hurt;
						x_clone = clone explosionHurt;
						x_clone["damage"] = DmgExp;
						x_clone["DamageRadius"] = 200.0;
						xplosion = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(ExplodeEffect);
						xplosion.SetOrigin(base_vic.GetOrigin() + Vector(0, 0, 24));
						_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(x_clone);
						_hurt.SetOrigin(base_vic.GetOrigin());;
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, _hurt);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.2, null, xplosion);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.2, null, _hurt);
						EmitSoundOn("BaseGrenade.Explode", base_vic);
					}
					if("ShiftTank" in TankScope && damageTable.Inflictor.GetClassname() == "tank_rock")
						return ceil(damageDone * (TankDamage * 0.5));
					if("Fire" in TankScope.HasAbilities)
						victim.HurtTime(RandomInt(1, 2), 8, 0.5, RandomFloat(1.0, 3.0));
					if("Vomit" in TankScope.HasAbilities)
					{
						if("CorruptedTank" in TankScope || "boomlord" in TankScope)
						{
							local VomitExplode = clone EffectTemplate;
							VomitExplode["effect_name"] = "boomer_explode";
							VomitExplode["targetname"] = "vomit_bomb" + UniqueString();
							local vomit_bomb = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", VomitExplode);
							vomit_bomb.SetOrigin(base_vic.GetOrigin());
							EmitSoundOn("BoomerZombie.Detonate", vomit_bomb);
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 2.5, null, vomit_bomb);
							foreach(object in Players.All())
							{
								if(object.IsEntityValid() && object.GetPlayerType() != 8 && (object.GetLocation() - base_vic.GetOrigin()).Length() < 200)
									object.Vomit();
							}
						}
						else
							base_vic.HitWithVomit();
					}
					if("enrage" in TankScope.HasAbilities)
						final_dmg += final_dmg * TankScope.er_atkboost;
					if("trick" in TankScope.HasAbilities)
						final_dmg += final_dmg * RandomFloat(0.2, 1.3);
					return ceil(final_dmg);
				}
				if(GetEntityColor(base_atk) == 16713472)
				{
					TankDamage = TankSettingsTable.Binder_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					if("Linker" in TankScope)
					{
						local dmg = damageDone * TankDamage;
						dmg = ceil(dmg * 0.5);
						foreach(player in Players.AliveSurvivors())
						{
							if(player == victim)
								continue;
							if(("LinkVic" in player.GetBaseEntity().GetScriptScope()))
								player.Hurt(dmg, 4);
						}
					}
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 6750132)
				{
					TankDamage = TankSettingsTable.Poison_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					local maxdur = TankPowerSetting.Poison.Max_Poison_Duration;
					local pduration = TankPowerSetting.Poison.Poison_Duration;
					if(pduration < 1)
						pduration = 1;
					if(maxdur < pduration)
						maxdur = pduration;
					if(!("VenomTank" in TankScope))
					{
						if(GetEntityColor(base_vic) <= 1)
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "127 0 255", 0, null, base_vic);
						
						if(!("PoisonLite" in victim.GetScriptScope()))
						{
							local pdelay = TankPowerSetting.Poison.Poison_Damage_Interval;
							if(pdelay < 0.1)
								pdelay = 0.1;
							victim.GetScriptScope().PoisonLite <- KirinSTToggle_ScopeValue(victim.GetScriptScope(), "PoisonLite", pduration);
							/* Timers.AddTimer */ KirinSTToggle_AddTimer(pdelay, true, PoisonousHurt, {surv = victim, tank = attacker});
						}
						else if(("PoisonLite" in victim.GetScriptScope()) && victim.GetScriptScope().PoisonLite < maxdur)
						{
							if(victim.GetScriptScope().PoisonLite + pduration > maxdur)
								victim.GetScriptScope().PoisonLite = maxdur;
							else
								victim.GetScriptScope().PoisonLite += maxdur;
						}
						return ceil(damageDone * TankDamage);
					}
					else if(("VenomTank" in TankScope))
					{
						if(GetEntityColor(base_vic) <= 1)
						{
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "75 0 153", 0, null, base_vic);
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "DoEntFire(\"!self\",\"Color\",\"255 255 255\", 0, null, self)", 4, null, base_vic);
						}
						if(GetGlowColor(base_vic) <= 1)
						{
							/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_vic, "m_Glow.m_glowColorOverride", RGBtoINT(151,0,76));
							/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_vic, "m_Glow.m_nGlowRange", 9999);
							/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_vic, "m_Glow.m_iGlowType", 2);
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_glowColorOverride\", 0)" , 4, null, base_vic);
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_nGlowRange\", 0)" , 4, null, base_vic);
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_iGlowType\", 0)" , 4, null, base_vic);
						}
						victim.HurtTime(TankPowerSetting.Poison.Venom_Tank_Poison_Damage, 4, TankPowerSetting.Poison.Venom_Tank_Poison_Interval, TankPowerSetting.Poison.Venom_Tank_Poison_Duration);
						return ceil(damageDone * TankDamage);
					}
				}
				if(GetEntityColor(base_atk) == 13436166)
				{
					TankDamage = TankSettingsTable.Thief_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					local Table = {weapon_melee = 0, weapon_pistol = 0, weapon_pistol_magnum = 0};
					if(!("Purloiner" in TankScope))
					{
						local WeaponHeld = [];
						foreach(item in victim.GetHeldItems())
						{
							if(item.GetClassname() in Table)
								continue;
							else
								WeaponHeld.push(item.GetClassname());
						}
						if(WeaponHeld != null && WeaponHeld.len() > 0)
						{
							local RanIdx = RandomInt(0, WeaponHeld.len() - 1);
							local Index = WeaponHeld[RanIdx];
							if(typeof(Index) != "string")
								Index.tostring();
							
							if((victim.GetLocation() - attacker.GetLocation()).Length() <= 80)
								victim.Remove(Index);
							else if((victim.GetLocation() - attacker.GetLocation()).Length() > 80)
								victim.Drop(Index);
						}
					}
					else
					{
						if((victim.GetLocation() - attacker.GetLocation()).Length() <= 80)
						{
							foreach(item in victim.GetHeldItems())
							{
								if(item.GetClassname() in Table)
									continue;
								else
									victim.Remove(item.GetClassname());
							}
						}
						if(damageTable.Inflictor.GetClassname() == "tank_rock")
						{
							foreach(item in victim.GetHeldItems())
							{
								if(item.GetClassname() in Table)
									continue;
								else
									victim.Drop(item.GetClassname());
							}
						}
					}
					return ceil(damageDone * TankDamage);
				}
				if(("ArcanaTank" in TankScope))
				{
					TankDamage = 0.4
					if(TankDamage <= 0)
						TankDamage = 0.01;
					if(TankScope.ArcanaTank == "Strenght")
					{
						local direction = victim.GetLocation() - attacker.GetLocation() + Vector(0, 0, 30);
						local impulse = direction.Scale(650 / direction.Length());
						victim.Push(impulse);
						return ceil(damageDone + (damageDone * TankDamage));
					}
					else if(TankScope.ArcanaTank == "Death")
					{
						victim.SetLastStrike();
						return ceil(damageDone + victim.GetHealth());
					}
					else
						return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 16757607)
				{
					TankDamage = TankSettingsTable.Enrage_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					return ceil((damageDone * TankDamage) + (damageDone * TankScope.er_atkboost));
				}
				if(("phantom" in TankScope))
				{
					TankDamage = TankSettingsTable.Phantom_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					if(!("BleedEffect" in base_vic.GetScriptScope()))
						PhantomBleeding(base_vic);
					
					return ceil(damageDone * TankDamage); 
				}
				if(("wraithtank" in TankScope))
				{
					TankDamage = TankSettingsTable.Phantom_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					local visible = TankPowerSetting.Phantom.Wraith_Tank_Visible_Time;
					if(visible < 0.1)
						visible = 0.1;
					else if(visible > 10.0)
						visible = 10.0;
					
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "180", 0, null, base_atk);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "30", visible, null, base_atk);
					victim.SetLastStrike();
					return ceil(damageDone * TankDamage); 
				}
				if(("deathlord" in TankScope))
				{
					victim.SetLastStrike();
					if(!victim.IsIncapacitated())
						return ceil(damageDone = (victim.GetMaxHealth() * 0.5));
					else
						return ceil(damageDone + victim.GetHealth() + victim.GetHealthBuffer());
				}
				if(("EvericeTank" in TankScope))
					return ceil(damageDone * 0.01);;

				if(("flashtank" in TankScope) && RandomInt(0, 100) > 60)
				{
					TankDamage = TankSettingsTable.Swift_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.8, false, ShiftToward, base_atk);
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 6750055 && ("JesterTank" in TankScope))
				{
					foreach(item in victim.GetHeldItems())
					{
						if(RandomInt(0, 100) > 49 && !(item.GetClassname().find("pistol") != null || item.GetClassname().find("melee") != null))
							victim.Drop(item.GetClassname());
					}
					return ceil(damageDone * RandomFloat(0.3, 1.3));
				}
				if(GetEntityColor(base_atk) == 7829365)
				{
					TankDamage = TankSettingsTable.Mech_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					local direction = victim.GetLocation() - attacker.GetLocation() + Vector(0, 0, 30);
					local impulse = direction.Scale(650 / direction.Length());
					victim.Push(impulse);
					return ceil(damageDone * TankDamage);
				}
				if(TankScope != null && "ImmTimer" in TankScope && TankScope.ImmTimer > 0 && GetEntityColor(base_atk) == 16777114)
				{
					TankDamage = TankSettingsTable.Immortal_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					if(!("ovlclass" in TankScope))
						TankScope.ImmTimer += 3.0;
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 39246)
				{
					TankDamage = TankSettingsTable.Boomer_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					if(("boomlord" in TankScope))
					{
						local VomitExplode =
						{
							targetname = "vomit_bomb" + UniqueString(),
							origin = "0 0 0",
							angles = "0 0 0",
							effect_name = "boomer_explode",
							start_active = "0"
						}
						local vomit_bomb = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", VomitExplode);
						vomit_bomb.SetOrigin(base_vic.GetOrigin());
						EmitSoundOn("BoomerZombie.Detonate", vomit_bomb);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.5, null, vomit_bomb);
						foreach(object in Players.All())
						{
							if(object.IsEntityValid() && object.GetPlayerType() != 8 && object.GetPlayerType() != 2 && (object.GetLocation() - base_vic.GetOrigin()).Length() < 200)
								object.Vomit();
						}
					}
					else
						base_vic.HitWithVomit();
					
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 3355648)
				{
					TankDamage = TankSettingsTable.Lightning_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					victim.EmitSound("ambient.electrical_zap_1");	
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 8355712)
				{
					if(!("VoidTank" in TankScope))
					{
						local diff = Convars.GetStr("z_difficulty").tolower();
						if(diff == "easy")
						{
							if(!victim.IsIncapacitated())
								return ceil(damageDone = victim.GetMaxHealth() * 0.5);
							else
								return ceil(damageDone = (victim.GetMaxHealth() * 0.5) + 100);
						}
						if(diff == "normal")
						{
								return ceil(damageDone + victim.GetHealth());
						}
						if(diff == "hard" || diff == "impossible")
						{
							victim.SetLastStrike();
							return ceil(damageDone + victim.GetHealth());
						}
					}
					if(("VoidTank" in TankScope) || ("deathlord" in TankScope))
					{
						victim.SetLastStrike();
						/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, VoidBody, base_atk);
						return ceil(damageDone + victim.GetHealth());
					}
				}
				if(GetEntityColor(base_atk) == 39322)
				{
					TankDamage = TankSettingsTable.Swift_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					if((attacker.GetLocation() - victim.GetLocation()).Length() <= 80)
						return ceil(damageDone * TankDamage);
					else
						return ceil(damageDone * 0.2);
				}
				if(GetEntityColor(base_atk) == 52225)
				{
					TankDamage = TankSettingsTable.Injury_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					if(base_vic.GetHealth() > 1 && base_vic.GetHealthBuffer() < 99)
					{
						if(base_vic.GetHealthBuffer() + (damageDone * TankDamage) > 99)
						{
							base_vic.SetHealthBuffer(100);
						}
						else
						{
							base_vic.SetHealthBuffer(base_vic.GetHealthBuffer() + (damageDone * TankDamage));
						}
						return ceil(damageDone * TankDamage);
					}
					else
						return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 13369345)
				{
					TankDamage = TankSettingsTable.Explosive_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					local DmgExp = ceil(damageDone * TankDamage) ;
					local x_clone, xplosion, _hurt;
					x_clone = clone explosionHurt;
					x_clone["damage"] = DmgExp;
					x_clone["DamageRadius"] = 200.0;
					xplosion = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(ExplodeEffect);
					xplosion.SetOrigin(base_vic.GetOrigin() + Vector(0, 0, 24));
					_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(x_clone);
					_hurt.SetOrigin(base_vic.GetOrigin());;
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, _hurt);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.2, null, xplosion);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.2, null, _hurt);
					EmitSoundOn("BaseGrenade.Explode", base_vic);
					return ceil(damageDone * 0.1);
				}
				if(GetEntityColor(base_atk) == 16777018 && TankScope != null && "bl_atkboost" in TankScope)
				{
					TankDamage = TankSettingsTable.Bloodlust_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					if((base_atk.GetHealth() + (damageDone + (damageDone * TankDamage)) + (damageDone * TankScope.bl_atkboost) < base_atk.GetMaxHealth()))
						base_atk.SetHealth(base_atk.GetHealth() + (damageDone + (damageDone * TankDamage)) + (damageDone * TankScope.bl_atkboost));
				
					if((base_atk.GetHealth() + damageDone) >= base_atk.GetMaxHealth())
						base_atk.SetHealth(base_atk.GetMaxHealth());
					
					return ceil((damageDone * TankDamage + (damageDone * TankScope.bl_atkboost)));
				}
				if(GetEntityColor(base_atk) == 10046721)
				{
					TankDamage = TankSettingsTable.Shield_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 12566464)
				{
					TankDamage = TankSettingsTable.Black_Hole_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 26317)
				{
					TankDamage = TankSettingsTable.Illusion_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 10066177)
				{
					TankDamage = TankSettingsTable.Fire_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 10461088)
				{
					TankDamage = TankSettingsTable.Spawner_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 13395457)
				{
					TankDamage = TankSettingsTable.Earthquake_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 10027162)
				{
					TankDamage = TankSettingsTable.Alchemist_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					if(!("ElementTank" in TankScope))
						ElementReaction(base_vic);
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 8453889)
				{
					TankDamage = TankSettingsTable.Meteor_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 4276546)
				{
					TankDamage = TankSettingsTable.Reflector_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 16738048)
				{
					TankDamage = TankSettingsTable.Acid_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 154)
				{
					TankDamage = TankSettingsTable.Freezing_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 16724890)
				{
					TankDamage = TankSettingsTable.Necromancer_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 19866)
				{
					TankDamage = TankSettingsTable.Admin_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 8388608)
				{
					TankDamage = TankSettingsTable.Wind_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 10395288)
				{
					TankDamage = TankSettingsTable.Steelweaver_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					return ceil(damageDone * TankDamage);
				}
				if(GetEntityColor(base_atk) == 263173)
				{
					TankDamage = TankSettingsTable.Police_Tank.Base_Damage * 0.01;
					if(TankDamage <= 0)
						TankDamage = 0.01;
					return ceil(damageDone * TankDamage);
				}
			}
		}
		if(attacker.GetPlayerType() == 9 && victim.GetPlayerType() == 9)
		{
			if(attacker.IsEntityValid() && victim.IsEntityValid())
			{
				if(damageTable.DamageType != 8 && damageTable.DamageType != 2056 && damageTable.DamageType != 268435464)
				{
					local _idx = GetEntIndexBot(attacker);
					if(_idx.find(BotID) != null || _idx.find("82895058") != null)
						return 0;
					else if(_idx.find(BotID) == null && _idx.find("82895058") == null)
					{
						if(GetEntIndexBot(victim).find(BotID) != null || GetEntIndexBot(victim).find("82895058") != null)
							return 0;
					}
				}
			}
		}
		if(attacker.GetPlayerType() == 9 && victim.GetPlayerType() != 9)
		{
			if(attacker.IsEntityValid() && victim.IsEntityValid())
			{
				if(!("ovlprotect" in victim.GetScriptScope()))
				{	
					local _idx = GetEntIndexBot(attacker);
					if((_idx.find(BotID) != null ||  _idx.find("82895058") != null) && damageTable.DamageType != 8 && damageTable.DamageType != 2056 && damageTable.DamageType != 268435464)
					{
						local weapons = attacker.GetActiveWeapon().GetClassname().tolower();
						if(victim.GetPlayerType() != 8)
						{
							if(weapons in arsmg)
								return ceil(damageDone + (victim.GetMaxHealth() * 0.065));
							
							if(weapons in shotguns)
								return ceil(damageDone + (victim.GetMaxHealth() * 0.045));

							if(weapons in snipers)
							{
								if(weapons != "weapon_sniper_awp" && weapons != "weapon_sniper_scout")
									return ceil(damageDone + (victim.GetMaxHealth() * 0.35));
								else
									return ceil(damageDone + (victim.GetMaxHealth() * 0.7));
							}
							else
								return ceil(damageDone + (victim.GetMaxHealth() * 0.05));
						}
						else if(victim.GetPlayerType() == 8)
						{
							if(weapons in arsmg)
								return ceil(damageDone + (victim.GetMaxHealth() * 0.003));
							
							if(weapons in shotguns)
								return ceil(damageDone + (victim.GetMaxHealth() * 0.002));

							if(weapons in snipers)
							{
								if(weapons != "weapon_sniper_awp" && weapons != "weapon_sniper_scout")
									return ceil(damageDone + (victim.GetMaxHealth() * 0.01));
								else
									return ceil(damageDone + (victim.GetMaxHealth() * 0.03));
							}
							else
								return ceil(damageDone + (victim.GetMaxHealth() * 0.003));
						}
					}
					if(victim.GetPlayerType() != 8 && _idx.find(BotID) == null && _idx.find("82895058") == null && attacker.GetActiveWeapon().GetClassname() != "weapon_melee")
					{
						if(attacker.GetActiveWeapon().GetClassname() == "weapon_sniper_awp" || attacker.GetActiveWeapon().GetClassname() == "weapon_sniper_scout")
							return ceil(damageDone * 1.45);
						else
							return ceil(damageDone * 0.90);
					}
				}
				if(("SpwOvlMinion" in victim.GetScriptScope()))
				{
					if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832)
						return 0;
				}
				if(("ovlprotect" in victim.GetScriptScope()))
				{
					local dmgred = TankPowerSetting.Shield.Overlord_SI_Damage_Reduction;
					if(dmgred > 99)
						dmgred = 99;
					dmgred = 1 - (dmgred * 0.01);
					return ceil(damageDone * dmgred);
				}
			}
		}
		if(attacker.GetPlayerType() != 8 && attacker.GetPlayerType() != 9 && victim.GetPlayerType() == 9)
		{
			if(TankSettingOption.Godmode > 0)
				return 0;
			
			if(victim.IsBot() && TankSettingOption.Godmode_Bots > 0)
				return 0
		}
	}
	if(attacker.GetClassname() != "player" && victim.GetClassname() == "player")
	{
		if(victim.GetPlayerType() == 8)
		{
			local base_vic = victim.GetBaseEntity();
			local TankScope = base_vic.GetScriptScope();
			if("TankClassString" in TankScope && "HasAbilities" in TankScope)
			{
				if("Fire" in TankScope.HasAbilities || TankScope.IsFireImmune)
				{
					if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
						return 0;
				}
				if("Shield" in TankScope.HasAbilities)
				{
					if("ShieldTank" in TankScope)
					{
						if(TankScope.Shield > 0)
						{
							if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
								return 0;
							return 0;
						}
						else
							return ceil(damageDone * 1.25);
					}
					else if("IsFortress" in TankScope)
					{
						if(damageTable.DamageType != 8 && damageTable.DamageType != 2056 && damageTable.DamageType != 268435464)
							return ceil(damageDone * 0.3);
					}
					else
					{
						if(TankScope.ShieldOvl > 0)
							return 0;
						else 
							return ceil(damageDone * 0.4);
					}
					
				}
				return ceil(damageDone * 1);
			}
			if(("wraithtank" in TankScope))
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832)
					return 0;
			}
			if(GetEntityColor(base_vic) == 3355648)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832)
					return 0;
			}
			if(GetEntityColor(base_vic) == 16777018 && TankScope != null)
			{
				if(("HungerTank" in TankScope))
				{
					if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 )
						return ceil(damageDone * 2.0);
				}
			}
			if(("ovlclass" in TankScope))
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
				{
					if(("Hellflame" in TankScope))
					{
						local amount = ceil(victim.GetMaxHealth() * 0.003);
						if(amount > 60)
							amount = 60;
						
						if(victim.GetHealth() + amount < victim.GetMaxHealth())
							victim.IncreaseHealth(victim.GetMaxHealth() * 0.003);
						else if(victim.GetHealth() + amount >= victim.GetMaxHealth())
							victim.SetHealth(victim.GetMaxHealth());
						
					}
					return 0;
				}
				if(damageTable.DamageType != 8 && damageTable.DamageType != 2056 && damageTable.DamageType != 268435464 && damageTable.DamageType != 1073741832)
				{
					if(("Exsive" in TankScope) && RandomInt(0, 100) > 93)
						ExplodeDetonator(base_vic);
					if(("ArcanaTank" in TankScope) && TankScope.ArcanaTank == "Tower")
						return ceil(damageDone * 0.35);
				}
			}
			if(("dheadtank" in TankScope))
			{
				return 0;
			}
			if(GetEntityColor(base_vic) == 10066177)
			{
				if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832 || damageTable.DamageType == 72)
					return 0;
			}
			if(TankScope != null && "ImmTimer" in TankScope && TankScope.ImmTimer > 0 && GetEntityColor(base_vic) == 16777114)
			{
				return 0;
			}
			if(TankScope != null && ("SamsaraTank" in TankScope) && GetEntityColor(base_vic) == 16777114)
			{
				if(GetGlowColor(base_vic) == 0 && victim.GetHealth() < (victim.GetMaxHealth() * 0.15))
				{
					return 0;
				}
				else
					return ceil(damageDone * TankScope.DamageMulti);
			}
			if(GetEntityColor(base_vic) == 10046721)
			{
				if(("Shield" in TankScope) && !("ovlclass" in TankScope))
				{
					if(TankScope.Shield > 0)
					{
						if(damageTable.DamageType == 8 || damageTable.DamageType == 2056 || damageTable.DamageType == 268435464 || damageTable.DamageType == 1073741832)
						{
							return 0;
						}
						if(damageTable.DamageType == 64)
						{
							TankScope.Shield -= 30;
							return 0;
						}
						else
						{
							TankScope.Shield -= RandomFloat(0.2, 0.35);
							return 0;
						}
					}
					if(TankScope.Shield <= 0)
						return ceil(damageDone * 1.2);
				}
			}
			if(GetEntityColor(base_vic) == 13369345 && damageTable.DamageType == 64)
				return 0;
			
			if(GetEntityColor(base_vic) == 13395457 && damageTable.DamageType == 33554432)
				return 0;
			
			if(GetEntityColor(base_vic) == 16738048 && damageTable.DamageType == 265216)
				return 0;
			
			if(GetEntityColor(base_vic) == 8453889 && damageTable.DamageType == 64)
				return 0;
		}
		if(victim.GetPlayerType() == 9)
		{
			if(TankSettingOption.Godmode > 0) 
				return 0;
			
			if(victim.IsBot() && TankSettingOption.Godmode_Bots > 0)
				return 0;
			
			if(TankSettingOption.Godmode == 0)
			{
				if(damageTable.DamageType == 265216)
				{
					if(victim.IsBot() && TankSettingOption.Godmode_Bots > 0)
						return 0;
					
					foreach(tank in Players.Infected())
					{
						if(tank.GetPlayerType() == 8 && tank.IsEntityValid())
						{
							local _tank = tank.GetBaseEntity();
							_tank.ValidateScriptScope();
							if(GetEntityColor(_tank) == 16738048 && ("NoxiousTank" in _tank.GetScriptScope()))
							{
								local base_vic = victim.GetBaseEntity();
								if(GetFriction(base_vic) == 1)
								{
									base_vic.SetFriction(2);
									/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "self.SetFriction(1)", 3.5, null, base_vic);
								}
								base_vic.TakeDamage(1, 265216, null);
							}
						}
					}
					return ceil(damageDone * 0.1);
				}
			}
		}
	}
	if(attacker.GetClassname() == "witch" && victim.GetClassname() == "player" && victim.GetPlayerType() == 9)
	{
		if(TankSettingOption.Godmode > 0)
			return 0;
		
		if(victim.IsBot() && TankSettingOption.Godmode_Bots > 0)
			return 0;
			
		local bwitch = attacker.GetBaseEntity();
		if(victim.GetPlayerType() == 9)
		{
			bwitch.ValidateScriptScope();
			local w_dmg = TankPowerSetting.Necromancer.Necro_Witch_damage;
			if(w_dmg < 0.01)
				w_dmg = 0.01;
			if(("NecroWitch" in bwitch.GetScriptScope()))
				return ceil(damageDone * w_dmg);
				
			if(("NecroWitchOvl" in bwitch.GetScriptScope()))
			{
				if(GetDifficultyString().tolower() == "impossible")
					return ceil(damageDone * 0.2);
				else
					return ceil(damageDone * 0.5);
			}	
		}
	}
}