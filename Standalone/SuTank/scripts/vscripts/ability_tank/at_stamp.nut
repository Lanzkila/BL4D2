if ("at_stamp" in getroottable())
	getroottable().rawdelete("at_stamp");

::at_stamp <-
{
	ConfigPath = "kirin crash/ability_tank/stamp.txt"
	TankCeilingHeight = 170
	SurvivorCeilingHeight = 300
	
	SettingDefs =
	[
		{ key = "spawn_weight", value = 100, decimal = 0 },
		{ key = "tank_health_value", value = 6000, decimal = 0 },
		{ key = "tank_damage_multiply", value = 1.0, decimal = 1 },
		{ key = "tank_damage_multiply_expert", value = 1.0, decimal = 1 }
		{ key = "auto_burning", value = 1, decimal = 0 }
	]
	Settings = {}
	
	EarthShake =
	{
		classname = "env_shake",
		amplitude = 10,
		duration = 4,
		frequency = 45,
		radius = 9000.0,
		targetname = "at_stamp_shake",
		origin = Vector(0,0,0),
		angles = QAngle(0,0,0)
	}

	function Precache()
	{
		PrecacheSound("player/tank/voice/pain/Tank_Fire_06.wav");
		PrecacheSound("player/tank/voice/pain/Tank_Fire_08.wav");
		PrecacheSound("player/tank/hit/hulk_punch_1.wav");
		PrecacheSound("player/tank/hit/hulk_punch_2.wav");
		PrecacheSound("player/tank/hit/hulk_punch_3.wav");
		PrecacheSound("player/tank/hit/hulk_punch_4.wav");
		PrecacheSound("player/tank/voice/yell/hulk_yell_1.wav");
		PrecacheSound("player/tank/voice/yell/hulk_yell_2.wav");
		PrecacheSound("animation/jets/jet_by_05_lr.wav");
		PrecacheSound("ambient/explosions/explode_1.wav");
		PrecacheSound("ambient/explosions/explode_2.wav");
		PrecacheSound("level/pointscored.wav");
		PrecacheSound("weapons/minigun/gunfire/minigun_spinup.wav");
		PrecacheSound("weapons/hegrenade/explode3.wav");
		PrecacheModel("models/props_junk/gascan001a.mdl");
		PrecacheEntityFromTable(::at_stamp.EarthShake);
		PrecacheEntityFromTable({ classname = "env_explosion", fireballsprite = "sprites/zerogxplode.spr" });
		PrecacheEntityFromTable({ classname = "info_particle_system", effect_name = "weapon_pipebomb" });
		PrecacheEntityFromTable({ classname = "info_particle_system", effect_name = "weapon_grenade_explosion" });
		PrecacheEntityFromTable({ classname = "info_particle_system", effect_name = "tank_rock_throw_impact_chunks" });
		PrecacheEntityFromTable({ classname = "info_particle_system", effect_name = "explosion_huge" });
		PrecacheEntityFromTable({ classname = "info_particle_system", effect_name = "env_fire_large_b" });
		PrecacheEntityFromTable({ classname = "info_particle_system", effect_name = "blood_impact_arterial_spray_drippy" });
	}

	function OnGameEvent_round_start(event)
	{
		::at_stamp.LoadSettings();
	}

	function CanUseAbilityTank(tank)
	{
		// spawn_weight が 100 でも、天井不足なら候補から外す。

		local enoughSurvivorCount = 0;
		for (local surv; surv = Entities.FindByClassname(surv, "player");)
		{
			if (surv == null || !surv.IsValid() || surv.IsDead() || surv.IsDying() || NetProps.GetPropInt(surv, "m_iTeamNum") != 2)
				continue;

			if (::at_stamp.IsEnoughCeiling(surv, ::at_stamp.SurvivorCeilingHeight))
				enoughSurvivorCount++;
		}

		return enoughSurvivorCount > 1;
	}

	function OnAbilityTankSpawn(tank)
	{
		::at_stamp.LoadSettings();

		if (!::at_stamp.IsValidTank(tank) || !::at_stamp.CanUseAbilityTank(tank))
		{
			if ("ability_tank_core" in getroottable())
				::ability_tank_core.ReleaseTank(tank);
			return;
		}

		::at_stamp.MakeStampTank(tank);
	}

	function MakeStampTank(tank)
	{
		tank.ValidateScriptScope();
		local scope = tank.GetScriptScope();
		scope.StampTank <- true;
		scope.AbilityTankName <- "Stamp";
		scope.StampJumpUp <- false;
		scope.StampInterval <- 0.1;
		scope.StampMaxHeight <- 0.0;
		scope.IsEnraged <- false;

		tank.SetMaxHealth(::at_stamp.Settings.tank_health_value.tointeger());
		tank.SetHealth(::at_stamp.Settings.tank_health_value.tointeger());
		DoEntFire("!self", "Color", "45 54 95", 0, null, tank);

		if(::at_stamp.Settings.auto_burning)
			Timers.AddTimer(0.5, true, ::at_stamp.EnrageMeter, tank);
		
		Timers.AddTimer(2.0, false, ::at_stamp.StampReady, tank);
		ClientPrint(null, 5, "\x04" + "[Ability Tank] " + "\x03" + "Stamp Tank " + "\x01" + "has been spawned");
	}

	function StampReady(tank)
	{
		if (!::at_stamp.IsValidTank(tank))
			return false;

		local scope = tank.GetScriptScope();
		if (!::at_stamp.IsStampTank(tank))
			return false;

		if (!scope.StampJumpUp && ::at_stamp.IsOnGround(tank) && !::at_stamp.IsTankUsingThrow(tank) && ::at_stamp.IsEnoughCeiling(tank, ::at_stamp.TankCeilingHeight) && tank.GetHealth() > 300 && tank.GetSequence() == 9)
		{
			local dist = ::at_stamp.GetNearSurvivorDist(tank, false);
			if (::at_stamp.GetNearSurvivorVisible(tank, true) != null && dist <= 1050 && dist >= 120)
			{
				local speed = NetProps.GetPropFloatArray(tank, "m_flGroundSpeed", 0);
				local fv = tank.GetForwardVector();
				local pushVec = Vector(fv.x * (speed + 5), fv.y * (speed + 5), 700);
				tank.SetVelocity(pushVec);

				local dummyEnt = SpawnEntityFromTable("info_target", { origin = tank.GetOrigin() });
				EmitAmbientSoundOn("HulkZombie.PainFire", 1.0, 350, 50, dummyEnt);
				DoEntFire("!self", "Kill", "", 0.1, null, dummyEnt);
				tank.SetSequence(RandomInt(20, 23));

				// 着地直後の岩投げを防ぐ。
				NetProps.SetPropInt(tank, "m_afButtonDisabled", NetProps.GetPropInt(tank, "m_afButtonDisabled") | 2048);

				scope.StampJumpUp <- true;
				scope.StampMaxHeight <- 0.0;

				Timers.AddTimer(0.1, false, ::at_stamp.StampImpact, tank);
				Timers.AddTimer(0.9, false, ::at_stamp.StampBotsAction, {});
				return;
			}
		}

		Timers.AddTimer(0.5, false, ::at_stamp.StampReady, tank);
	}

	function StampImpact(tank)
	{
		if (!::at_stamp.IsValidTank(tank))
			return false;

		local velocity = tank.GetVelocity();
		local scope = tank.GetScriptScope();

		if (!::at_stamp.IsOnGround(tank) || velocity.z != 0.0)
		{
			Timers.AddTimer(0.1, false, ::at_stamp.StampImpact, tank);

			if (velocity.z < 0.0)
			{
				tank.SetSequence(57);
				tank.SetVelocity(Vector(0, 0, -1000));
			}
			else
			{
				local height = ::at_stamp.GetDistanceToGround(tank.GetOrigin(), tank);
				if (height > scope.StampMaxHeight)
					scope.StampMaxHeight <- height;
			}
			return;
		}

		if (!::at_stamp.IsTankClimbing(tank) && !::at_stamp.IsTankDancing(tank) && scope.StampMaxHeight > 160.0)
		{
			EmitAmbientSoundOn("HulkZombie.ThrownProjectileHit", 1.0, 450, 120, tank);
			EmitAmbientSoundOn("HulkZombie.PunchIncap", 1.0, 500, 100, tank);
			EmitAmbientSoundOn("explode_" + RandomInt(1, 2).tostring(), 0.5, 300, 80, tank);

			local tankOrigin = tank.GetOrigin();
			local onfire = tank.IsOnFire();
			::at_stamp.SpawnExplosionAtFrom(tank, tankOrigin, 500, 10, onfire);
			::at_stamp.DoEarthShake(tankOrigin, 1500, 2.0);
			::at_stamp.DoEarthShake(tankOrigin, 1500, 2.0);

			DoEntFire("!self", "RunScriptCode", @"NetProps.SetPropInt(self, ""m_afButtonDisabled"", NetProps.GetPropInt(self, ""m_afButtonDisabled"") & ~2048)", 0.0, null, tank);
			::at_stamp.HitSurvivorsByStamp(tank, tankOrigin, onfire);
		}

		scope.StampJumpUp <- false;
		local nextIv = RandomFloat(6.0 - scope.StampInterval, 6.0);
		scope.StampInterval <- nextIv;
		Timers.AddTimer(nextIv, false, ::at_stamp.StampReady, tank);
	}

	function HitSurvivorsByStamp(tank, tankOrigin, onfire)
	{
		local eqRange = 1000;
		local knockbackRange = 200;

		for (local surv; surv = Entities.FindByClassname(surv, "player");)
		{
			if (surv == null || !surv.IsValid() || surv.IsDead() || surv.IsDying() || NetProps.GetPropInt(surv, "m_iTeamNum") != 2)
				continue;

			local survPos = surv.GetOrigin();
			local dist = (survPos - tankOrigin).Length();
			if (dist >= eqRange)
				continue;

			local onGround = (NetProps.GetPropInt(surv, "m_fFlags") & 1) != 0;
			local see = ::at_stamp.CanSee(tank, surv, 1174421507);

			if (dist < knockbackRange)
			{
				local impulseVec = ::at_stamp.GetLookAtAngle(surv, tankOrigin).Forward().Scale(-800);
				impulseVec.z = 265;
				surv.SetVelocity(Vector(0, 0, 0));
				surv.ApplyAbsVelocityImpulse(impulseVec);
				::at_stamp.FakeTPAnim(surv);
				surv.TakeDamage(50, 0, tank);
				continue;
			}

			if (onGround)
				surv.Stagger(tankOrigin);

			if (onGround || (!onGround && onfire && see))
			{
				local dmg = 0;
				if (onGround)
					dmg += 16;
				if (onfire)
					dmg += 4;
				if (dist > 600)
					dmg -= 5;
				if (fabs(survPos.z - tankOrigin.z) > 300)
					dmg -= 5;
				if (!see)
					dmg = ceil(dmg * 0.5);
				if (dmg > 0)
					surv.TakeDamage(dmg, 0, tank);
			}
		}
	}

	function StampBotsAction(params)
	{
		for (local surv; surv = Entities.FindByClassname(surv, "player");)
		{
			if (surv == null || !surv.IsValid() || surv.GetZombieType() != 9 || surv.IsDead() || surv.IsDying() || surv.IsIncapacitated())
				continue;

			if (IsPlayerABot(surv))
			{
				NetProps.SetPropInt(surv, "m_afButtonForced", NetProps.GetPropInt(surv, "m_afButtonForced") | 2);
				DoEntFire("!self", "RunScriptCode", @"NetProps.SetPropInt(self, ""m_afButtonForced"", NetProps.GetPropInt(self, ""m_afButtonForced"") & ~2)", 0.01, null, surv);
			}
		}
	}

	function EnrageMeter(tank)
	{
		if (!::at_stamp.IsValidTank(tank) || !::at_stamp.IsStampTank(tank))
			return false;

		local scope = tank.GetScriptScope();
		if (!scope.IsEnraged && (tank.GetHealth() <= tank.GetMaxHealth() * 0.5 || tank.IsOnFire()))
		{
			scope.IsEnraged <- true;
			EmitAmbientSoundOn("Minigun.SpinUp", 1.0, 300, 75, tank);
			::at_stamp.EmitAmbientSoundOnAll("Scavenge.point_scored", 0.75, 550, 40);
			Timers.AddTimer(1.5, true, ::at_stamp.BloodEffect, tank);

			tank.TakeDamage(1, 8, null);
			local effect = g_ModeScript.CreateSingleSimpleEntityFromTable({ classname = "info_particle_system", effect_name = "env_fire_large_b", targetname = "at_stamp_enrage" + UniqueString(), origin = tank.GetOrigin(), start_active = 1 });
			DoEntFire("!self", "SetParent", "!activator", 0, tank, effect);
			Timers.AddTimer(60, false, ::at_stamp.TankForceKill, tank);
			return;
		}
		else if (scope.IsEnraged && !tank.IsOnFire())
		{
			tank.TakeDamage(1, 8, null);
		}
	}

	function OnTakeDamage(damageTable)
	{
		if (!("Victim" in damageTable) || !("Attacker" in damageTable))
			return;

		local victim = damageTable.Victim;
		local attacker = damageTable.Attacker;
		if (victim == null || attacker == null || !victim.IsValid() || !attacker.IsValid())
			return;

		local dmgType = ("DamageType" in damageTable) ? damageTable.DamageType : 0;

		// Stamp Tank が生存者を殴ったときの基本ダメージ倍率。
		if (attacker.GetClassname() == "player" && attacker.GetZombieType() == 8 && ::at_stamp.IsStampTank(attacker))
		{
			if ((dmgType == 128 || dmgType == 129) && victim.GetClassname() == "player" && victim.GetZombieType() == 9)
			{
				local multiplier = (Convars.GetStr("z_difficulty").tolower() == "impossible") ? ::at_stamp.Settings.tank_damage_multiply_expert : ::at_stamp.Settings.tank_damage_multiply;
				damageTable.DamageDone = ceil(damageTable.DamageDone * multiplier);
			}
		}
	}

	function SpawnExplosionAtFrom(tank, at, rad, dam, onfire = false)
	{
		local kaboom = SpawnEntityFromTable("env_explosion", { origin = at, spawnflags = 1, iMagnitude = 0, iRadiusOverride = rad, rendermode = 5 });
		DoEntFire("!self", "Explode", "", 0.0, tank, kaboom);
		DoEntFire("!self", "Kill", "", 0.1, null, kaboom);

		local effect1 = SpawnEntityFromTable("info_particle_system", { origin = at, effect_name = "weapon_pipebomb", start_active = 1 });
		local effect2 = SpawnEntityFromTable("info_particle_system", { origin = at, effect_name = "weapon_grenade_explosion", start_active = 1 });
		local effect3 = SpawnEntityFromTable("info_particle_system", { origin = at, effect_name = "tank_rock_throw_impact_chunks", start_active = 1 });
		DoEntFire("!self", "Start", "", 0.05, null, effect1);
		DoEntFire("!self", "Start", "", 0.1, null, effect2);
		DoEntFire("!self", "Start", "", 0.15, null, effect3);
		DoEntFire("!self", "Kill", "", 3.0, null, effect1);
		DoEntFire("!self", "Kill", "", 3.0, null, effect2);
		DoEntFire("!self", "Kill", "", 3.0, null, effect3);

		if (onfire)
		{
			::at_stamp.CreateFire(tank, at, 10);
			local effect4 = g_ModeScript.CreateSingleSimpleEntityFromTable({ classname = "info_particle_system", effect_name = "explosion_huge", targetname = "at_stamp_huge" + UniqueString(), origin = at, start_active = 1 });
			DoEntFire("!self", "Start", "", 0.05, null, effect4);
			DoEntFire("!self", "Kill", "", 5.0, null, effect4);
		}

		for (local ent; ent = Entities.FindByClassnameWithin(ent, "prop*", at, rad);)
			ent.TakeDamage(dam, -2147483648, tank);
		for (local ent; ent = Entities.FindByClassnameWithin(ent, "func*", at, rad);)
			ent.TakeDamage(dam, -2147483648, tank);
		for (local ent; ent = Entities.FindByClassnameWithin(ent, "player", at, rad);)
		{
			if (ent != tank && ent.GetZombieType() != 9)
			{
				ent.TakeDamage(dam, -2147483648, tank);
				ent.Stagger(at);
			}
		}
		for (local ent; ent = Entities.FindByClassnameWithin(ent, "infected", at, rad);)
			ent.TakeDamage(dam, (1 << 29), tank);
	}

	function CreateFire(attacker, at, killtime = -1)
	{
		local gascan = g_ModeScript.CreateSingleSimpleEntityFromTable({ classname = "prop_physics", model = "models/props_junk/gascan001a.mdl", targetname = "at_stamp_gascan", origin = at, disableshadows = 1, start_active = true });
		gascan.ValidateScriptScope();
		gascan.__KeyValueFromInt("rendermode", 10);
		NetProps.SetPropInt(gascan, "movetype", 0);
		DoEntFire("!self", "RunScriptCode", "self.TakeDamage(999.9, DMG_GENERIC, caller);", 0.05, attacker, gascan);

		if (killtime != -1)
			Timers.AddTimer(killtime, false, ::at_stamp.InfernoKill, { origin = at });
	}

	function InfernoKill(params)
	{
		for (local fire; fire = Entities.FindByClassnameWithin(fire, "inferno", params.origin, 50);)
			DoEntFire("!self", "Kill", "", 0.0, null, fire);
	}

	function BloodEffect(tank)
	{
		if (!::at_stamp.IsValidTank(tank) || !::at_stamp.IsStampTank(tank))
			return false;

		local effects = [];
		effects.append(g_ModeScript.CreateSingleSimpleEntityFromTable({ classname = "info_particle_system", effect_name = "blood_impact_arterial_spray_drippy", origin = tank.GetOrigin(), start_active = 1 }));
		effects.append(g_ModeScript.CreateSingleSimpleEntityFromTable({ classname = "info_particle_system", effect_name = "blood_impact_arterial_spray_drippy", origin = tank.GetOrigin() + Vector(0, 0, 50), start_active = 1 }));
		foreach (eff in effects)
		{
			DoEntFire("!self", "SetParent", "!activator", 0, tank, eff);
			DoEntFire("!self", "Kill", "", 1.0, null, eff);
		}
	}

	function TankForceKill(tank)
	{
		if (tank == null || !tank.IsValid() || tank.IsDead() || tank.IsDying() || tank.IsIncapacitated())
			return false;

		tank.TakeDamage(999999, 0, null);
		Timers.AddTimer(0.05, false, ::at_stamp.TankForceKill, tank);
	}

	function FakeTPAnim(player, isFast = true)
	{
		if (player == null || !player.IsValid())
			return;

		local anim = isFast ? "ACT_TERROR_TANKPUNCH_LAND" : "ACT_TERROR_CHARGERHIT_LAND_SLOW";
		local slot = 6;
		local seq = player.LookupSequence(anim);
		if (seq < 0)
			return;

		NetProps.SetPropIntArray(player, "m_NetGestureSequence", seq, slot);
		NetProps.SetPropIntArray(player, "m_NetGestureActivity", player.LookupActivity(anim), slot);
		NetProps.SetPropFloatArray(player, "m_NetGestureStartTime", Time(), slot);
	}

	function IsStampTank(tank)
	{
		if (tank == null || !tank.IsValid() || tank.GetZombieType() != 8)
			return false;

		tank.ValidateScriptScope();
		local scope = tank.GetScriptScope();
		return ("StampTank" in scope) || (("AbilityTankName" in scope) && scope.AbilityTankName == "Stamp");
	}

	function IsValidTank(tank)
	{
		return tank != null && tank.IsValid() && tank.GetClassname() == "player" && tank.GetZombieType() == 8 && !::at_stamp.IsTankDying(tank);
	}

	function IsTankDying(tank)
	{
		local seq = NetProps.GetPropInt(tank, "m_nSequence");
		return seq == 73 || seq == 74 || tank.IsDead() || tank.IsDying() || tank.IsIncapacitated();
	}

	function IsTankUsingThrow(tank)
	{
		local seq = NetProps.GetPropInt(tank, "m_nSequence");
		return seq == 49 || seq == 50 || seq == 51;
	}

	function IsOnGround(player)
	{
		local flag = NetProps.GetPropInt(player, "m_fFlags");
		return flag == (flag | 1);
	}

	function IsTankDancing(tank)
	{
		local seq = NetProps.GetPropInt(tank, "m_nSequence");
		return seq >= 52 && seq <= 60;
	}

	function IsTankClimbing(tank)
	{
		local act = tank.GetSequenceActivityName(tank.GetSequence());
		return act.find("ACT_TERROR_CLIMB") != null;
	}

	function IsEnoughCeiling(ent, height)
	{
		if (ent == null || !ent.IsValid())
			return false;

		local finish = ent.EyePosition();
		local begin = ent.EyePosition();
		begin.z += height;

		local upTrace = { start = finish, end = begin, ignore = ent, mask = 33636363 };
		TraceLine(upTrace);
		local downTrace = { start = begin, end = finish, ignore = ent, mask = 33636363 };
		TraceLine(downTrace);

		return !upTrace.hit && !downTrace.hit;
	}

	function GetDistanceToGround(location, entity)
	{
		local tr = { start = location, end = location + Vector(0, 0, -99999), ignore = entity, mask = 1174421507 };
		TraceLine(tr);
		if (!tr.hit)
			return 0.0;
		return (location - tr.pos).Length();
	}

	function GetNearSurvivorVisible(self, incapContain = true, traceMask = 1174421507)
	{
		local target = null;
		local minDist = 100000.0;
		for (local client; client = Entities.FindByClassname(client, "player");)
		{
			if (self == client || !client.IsValid() || client.IsDead() || client.IsDying() || NetProps.GetPropInt(client, "m_iTeamNum") != 2)
				continue;

			if (!incapContain && (client.IsIncapacitated() || client.IsHangingFromLedge()))
				continue;

			if (::at_stamp.CanSee(self, client, traceMask))
			{
				local dist = (client.GetOrigin() - self.GetOrigin()).Length();
				if (dist < minDist)
				{
					minDist = dist;
					target = client;
				}
			}
		}
		return target;
	}

	function GetNearSurvivorDist(self, incapContain = true)
	{
		local minDist = 100000.0;
		for (local client; client = Entities.FindByClassname(client, "player");)
		{
			if (self == client || !client.IsValid() || client.IsDead() || client.IsDying() || NetProps.GetPropInt(client, "m_iTeamNum") != 2)
				continue;

			if (!incapContain && (client.IsIncapacitated() || client.IsHangingFromLedge()))
				continue;

			local dist = (client.GetOrigin() - self.GetOrigin()).Length();
			if (dist < minDist)
				minDist = dist;
		}
		return minDist;
	}

	function CanSee(ent, target, traceMask = 33636363)
	{
		local tr = { start = ent.EyePosition(), end = target.EyePosition(), ignore = ent, mask = traceMask };
		TraceLine(tr);
		return tr.hit == false || tr.enthit == target;
	}

	function GetLookAtAngle(si, targetPos)
	{
		local eyeVector = si.GetOrigin();
		if ("EyePosition" in si)
			eyeVector = si.EyePosition();

		local vector = targetPos - eyeVector;
		local qy = Quaternion();
		local qx = Quaternion();
		qy.SetPitchYawRoll(0, 90 - atan2(vector.x, vector.y) * 180 / 3.14159265, 0);
		qx.SetPitchYawRoll(atan2(vector.z, sqrt(vector.x * vector.x + vector.y * vector.y)) * -180 / 3.14159265, 0, 0);
		local qr = Quaternion(
			qy.x * qx.x - qy.y * qx.y - qy.z * qx.z - qy.w * qx.w,
			qy.x * qx.y + qy.y * qx.x + qy.z * qx.w - qy.w * qx.z,
			qy.x * qx.z - qy.y * qx.w + qy.z * qx.x + qy.w * qx.y,
			qy.x * qx.w + qy.y * qx.z + qy.z * qx.y + qy.w * qx.x
		).ToQAngle();

		return QAngle(qr.x, qr.y * -1, 0);
	}

	function DoEarthShake(origin, radius, duration, amplitude = 10)
	{
		local shakeTemplate = clone ::at_stamp.EarthShake;
		shakeTemplate.targetname = "at_stamp_shake" + UniqueString();
		shakeTemplate.radius = radius;
		shakeTemplate.amplitude = amplitude;
		shakeTemplate.duration = duration;
		local shake = g_ModeScript.CreateSingleSimpleEntityFromTable(shakeTemplate);
		shake.SetOrigin(origin);
		DoEntFire("!self", "StartShake", "", 0, null, shake);
		DoEntFire("!self", "Kill", "", duration, null, shake);
	}

	function EmitAmbientSoundOnAll(soundname, volume = 1.0, soundlevel = 350, pitch = 100)
	{
		for (local player; player = Entities.FindByClassname(player, "player");)
		{
			if (player != null && player.IsValid() && !IsPlayerABot(player))
				EmitAmbientSoundOn(soundname, volume, soundlevel, pitch, player);
		}
	}

	function IsBurnDamage(dmgType)
	{
		return dmgType == 8 || dmgType == 72 || dmgType == 2056 || dmgType == 2120 || dmgType == 268435464 || dmgType == 1073741832;
	}

	function ResetSettingsToDefault()
	{
		::at_stamp.Settings.clear();
		foreach (def in ::at_stamp.SettingDefs)
			::at_stamp.Settings[def.key] <- def.value;
	}

	function ParseSettingsText(contents)
	{
		local parsed = {};
		if (contents == null)
			return parsed;

		local lines = split(contents, "\r\n");
		foreach (line in lines)
		{
			line = strip(line);
			if (line == "")
				continue;
			if (line.len() >= 1 && line.slice(0, 1) == "#")
				continue;
			if (line.len() >= 2 && line.slice(0, 2) == "//")
				continue;

			local eqpos = line.find("=");
			if (eqpos == null)
				continue;

			local key = strip(line.slice(0, eqpos));
			local value = strip(line.slice(eqpos + 1));
			parsed[key] <- value;
		}
		return parsed;
	}

	function ParseSettingKeys(contents)
	{
		local keys = [];
		if (contents == null)
			return keys;

		local lines = split(contents, "\r\n");
		foreach (line in lines)
		{
			line = strip(line);
			if (line == "")
				continue;
			if (line.len() >= 1 && line.slice(0, 1) == "#")
				continue;
			if (line.len() >= 2 && line.slice(0, 2) == "//")
				continue;

			local eqpos = line.find("=");
			if (eqpos == null)
				continue;

			keys.append(strip(line.slice(0, eqpos)));
		}
		return keys;
	}

	function SettingsFileMatches(contents)
	{
		if (contents == null)
			return false;

		local keys = ::at_stamp.ParseSettingKeys(contents);
		if (keys.len() != ::at_stamp.SettingDefs.len())
			return false;

		for (local i = 0; i < ::at_stamp.SettingDefs.len(); i++)
		{
			if (keys[i] != ::at_stamp.SettingDefs[i].key)
				return false;
		}
		return true;
	}

	function HasSettingKey(key)
	{
		foreach (def in ::at_stamp.SettingDefs)
		{
			if (def.key == key)
				return true;
		}
		return false;
	}

	function FormatSettingValue(def, value)
	{
		if (def.decimal == 0)
			return value.tointeger().tostring();
		if (def.decimal == 1)
			return format("%.1f", value.tofloat());
		return value.tostring();
	}

	function BuildSettingsText()
	{
		local text = "";
		foreach (def in ::at_stamp.SettingDefs)
		{
			if (text != "")
				text += "\n";
			text += def.key + " = " + ::at_stamp.FormatSettingValue(def, ::at_stamp.Settings[def.key]);
		}
		return text;
	}

	function NormalizeSettingsText(contents)
	{
		if (contents == null)
			return "";

		local parsed = ::at_stamp.ParseSettingsText(contents);
		local text = "";
		foreach (def in ::at_stamp.SettingDefs)
		{
			if (!(def.key in parsed))
				continue;
			if (text != "")
				text += "\n";
			text += def.key + " = " + parsed[def.key];
		}
		return text;
	}

	function LoadSettings()
	{
		::at_stamp.ResetSettingsToDefault();
		local contents = FileToString(::at_stamp.ConfigPath);

		if (contents != null && ::at_stamp.SettingsFileMatches(contents))
		{
			local parsed = ::at_stamp.ParseSettingsText(contents);
			foreach (key, value in parsed)
			{
				if (::at_stamp.HasSettingKey(key))
					::at_stamp.Settings[key] = value.tofloat();
			}
		}

		if (::at_stamp.Settings.spawn_weight < 0)
			::at_stamp.Settings.spawn_weight = 0;
		if (::at_stamp.Settings.spawn_weight > 100)
			::at_stamp.Settings.spawn_weight = 100;
		if (::at_stamp.Settings.tank_health_value < 1)
			::at_stamp.Settings.tank_health_value = 1;
		if (::at_stamp.Settings.tank_damage_multiply < 0.0)
			::at_stamp.Settings.tank_damage_multiply = 0.0;
		if (::at_stamp.Settings.tank_damage_multiply_expert < 0.0)
			::at_stamp.Settings.tank_damage_multiply_expert = 0.0;

		local newContents = ::at_stamp.BuildSettingsText();
		if (contents == null || !::at_stamp.SettingsFileMatches(contents) || strip(::at_stamp.NormalizeSettingsText(contents)) != strip(newContents))
			::at_stamp.WriteSettingsFile();
	}

	function WriteSettingsFile()
	{
		StringToFile(::at_stamp.ConfigPath, ::at_stamp.BuildSettingsText());
	}

}

if ("ability_tank_core" in getroottable())
{
	::ability_tank_core.RegisterAbility("Stamp", ::at_stamp);
}
else
{
	printl("[Ability Tank] Stamp was loaded without ability_tank_core.");
}
