// Squirrel
// Kirin Crash Turret - isolated Sw1ft turret variant
// Kirin Menu master gate: OFF by default. Kurochama Turret and this runtime
// are mutually exclusive.
KirinCrashTurretEnabled <- false;
KirinCrashTurretWeaponType <- "m60";

class KCTurret
{
	constructor(ammo, tracer_entity, machine_gun, angles, owner, identifier, damagetype, bipod, mg_mode, mg_ammo)
	{
		m_iAmmo = ammo;
		m_hOwner = owner;
		m_hTracerEntity = tracer_entity;
		m_eDefaultAngles = angles;
		m_hMachineGun = machine_gun;
		m_sIdentifier = identifier;
		m_iDamageType = damagetype;
		m_bMachineGunMode = mg_mode;
		m_aMachineGunAmmo = mg_ammo;
		m_aBipod = bipod;
	}
	function SetAmmo(iAmount)
	{
		m_iAmmo = iAmount;
	}
	function SetShootTime(fTime)
	{
		m_flNextShootTime = fTime;
	}
	function SetAnglesChangeTime(fTime)
	{
		m_flNextAnglesChangeTime = fTime;
	}
	function SetDamageType(iType)
	{
		m_iDamageType = iType;
	}
	function KCT_SetMachineGunAmmo(aAmmo)
	{
		m_aMachineGunAmmo = aAmmo;
	}
	m_iAmmo = 0;
	m_aBipod = null;
	m_hOwner = null;
	m_hMachineGun = null;
	m_hTracerEntity = null;
	m_eDefaultAngles = null;
	m_flNextShootTime = 0.0;
	m_flNextAnglesChangeTime = 0.0;
	m_iDamageType = DMG_BULLET;
	m_bMachineGunMode = false;
	m_aMachineGunAmmo = 0;
	m_sIdentifier = null;
}

enum eKCTurret
{
	Damage = 500.0
	MaxAmmo = 999
	MaxAngle = 180.0
	MaxRange = 1000.0
	MaxRadiusUse = 90.0
	MaxAngleUse = 25.0
	MaxClipSize = 150
	MaxDistanceToGround = 150.0
	MaxForwardDistance = 50.0
	MinForwardDistance = 30.0
	ToleranceAngle = 5.0
	IdleTime = 3.0
	ShootTime = 0.2
	ShootSound = "weapons/50cal/50cal_shoot.wav"
	Shell = "weapon_shell_casing_50cal"
	MuzzleFlash = "weapon_muzzle_flash_assaultrifle"
	ImpactDefault = "blood_gib_1"
	ImpactIncendiary = "impact_incendiary_generic"
	ImpactExplosive = "impact_explosive_ammo_small"
	ImpactExplosiveExtra = "impact_explosive_ammo_large"
	Weapon = "weapon_rifle_m60"
}

g_bKCTDebugMode <- false;
g_flKCTFindPotentialTargetsTime <- 0.0;

g_aKCTPotentialTargets <- [];
g_aKCTurretList <- [];
g_aKCTReplacedSpawns <- [];
g_aKCTReplacementEntities <- [];

g_tKCTWeaponReplacement <-
{
	[1] = {classname = "weapon_pain_pills_spawn", origin = Vector(0, 0, -1), angles = Vector(), count = 1, spawnflags = 2},
	[2] = {classname = "weapon_adrenaline_spawn", angles = Vector(90, 0, 0), count = 1, spawnflags = 2},
	[3] = {classname = "weapon_first_aid_kit_spawn", origin = Vector(0, 0, 1), angles = Vector(90, 0, 0), count = 1, spawnflags = 2},
	[4] = {classname = "weapon_defibrillator_spawn", origin = Vector(0, 0, -1), angles = Vector(), count = 1, spawnflags = 2},
	[5] = {classname = "weapon_rifle_m60", origin = Vector(0, 0, 2), angles = Vector(0, 0, 90), spawnflags = 1}
}

g_ConVar_KCTDamage <- CreateConVar("sv_kirin_crash_turret_damage", eKCTurret.Damage, "float", 500, 5000);
g_ConVar_KCTAmmo <- CreateConVar("sv_kirin_crash_turret_max_ammo", eKCTurret.MaxAmmo, "integer", 999, 9999);
g_ConVar_KCTRange <- CreateConVar("sv_kirin_crash_turret_max_range", eKCTurret.MaxRange, "float", 500, 9999);
g_ConVar_KCTAngle <- CreateConVar("sv_kirin_crash_turret_view_angle", eKCTurret.MaxAngle, "float", 180, 360);


function KCT_GetWeaponModel()
{
    local selected = KirinCrashTurretWeaponType;
    if (selected == "random")
    {
        local choices = ["m60", "m16", "ak47", "scar", "sg552", "smg", "smg_silenced", "mp5", "hunting", "military"];
        selected = choices[RandomInt(0, choices.len() - 1)];
    }

    switch (selected)
    {
        case "m16":          return "models/w_models/weapons/w_rifle_m16a2.mdl";
        case "ak47":         return "models/w_models/weapons/w_rifle_ak47.mdl";
        case "scar":         return "models/w_models/weapons/w_desert_rifle.mdl";
        case "sg552":        return "models/w_models/weapons/w_rifle_sg552.mdl";
        case "smg":          return "models/w_models/weapons/w_smg_uzi.mdl";
        case "smg_silenced": return "models/w_models/weapons/w_smg_a.mdl";
        case "mp5":          return "models/w_models/weapons/w_smg_mp5.mdl";
        case "hunting":      return "models/w_models/weapons/w_sniper_mini14.mdl";
        case "military":     return "models/w_models/weapons/w_sniper_military.mdl";
    }
    return "models/w_models/weapons/w_m60.mdl";
}

function KirinCrashTurret_SetWeaponType(value)
{
    local valid = ["m60", "m16", "ak47", "scar", "sg552", "smg", "smg_silenced", "mp5", "hunting", "military", "random"];
    if (valid.find(value) == null) return false;
    KirinCrashTurretWeaponType = value;
    return true;
}

function KirinCrashTurret_GetWeaponType()
{
    return KirinCrashTurretWeaponType;
}

function KCT_ReplaceWeaponSpawn(sWeaponClassname, sWeaponReplacement, sWeaponModel = null, vecAngles = null)
{
	if (sWeaponClassname == sWeaponReplacement) return printl("[KCT_ReplaceWeaponSpawn] Cannot replace the same entities");
	local iWeapons = 0;
	local function ReplaceWeapon(hWeapon)
	{
		local iCount, vecAng, iSpawnFlags;
		local vecOrigin = Vector();
		for (local i = 1; i <= g_tKCTWeaponReplacement.len(); i++)
		{
			if (sWeaponReplacement == g_tKCTWeaponReplacement[i].classname)
			{
				foreach (key, val in g_tKCTWeaponReplacement[i])
				{
					switch (key)
					{
						case "origin":
						{
							vecOrigin = val;
							break;
						}
						case "angles":
						{
							vecAng = val;
							break;
						}
						case "spawnflags":
						{
							iSpawnFlags = val;
							break;
						}
						case "count":
						{
							iCount = val;
							break;
						}
					}
				}
				break;
			}
		}
		if (vecAngles == null) vecAngles = Vector(0, RandomFloat(0.0, 360.0), 0);
		local hSpawnTable =
		{
			origin = hWeapon.GetOrigin() + vecOrigin
			angles = (vecAng == null ? Vector(hWeapon.GetAngles().x, hWeapon.GetAngles().y, hWeapon.GetAngles().z) : vecAng) + vecAngles
			spawnflags = (iSpawnFlags == null ? NetProps.GetPropInt(hWeapon, "m_spawnflags") : iSpawnFlags)
			count = (iCount == null ? NetProps.GetPropInt(hWeapon, "m_itemCount") : iCount)
		}
		local originalInfo = {
			classname = hWeapon.GetClassname(),
			origin = hWeapon.GetOrigin(),
			angles = hWeapon.GetAngles(),
			spawnflags = NetProps.GetPropInt(hWeapon, "m_spawnflags"),
			count = NetProps.GetPropInt(hWeapon, "m_itemCount")
		};
		local hReplacement = SpawnEntityFromTable(sWeaponReplacement, hSpawnTable);
		g_aKCTReplacedSpawns.append(originalInfo);
		g_aKCTReplacementEntities.append(hReplacement);
		hWeapon.Kill();
		iWeapons++;
	}
	for (local i = 1; i <= MAXENTS; i++)
	{
		local hWeapon = EntIndexToHScript(i);
		if (hWeapon != null)
		{
			if (sWeaponClassname == "weapon_spawn" && hWeapon.GetClassname() == "weapon_spawn")
			{
				if (sWeaponModel == null) ReplaceWeapon(hWeapon);
				else if (NetProps.GetPropString(hWeapon, "m_ModelName") == sWeaponModel) ReplaceWeapon(hWeapon);
			}
			else if (hWeapon.GetClassname() == sWeaponClassname) ReplaceWeapon(hWeapon);
		}
	}
	if (iWeapons > 0) printf("[KCT_ReplaceWeaponSpawn] Replaced weapons with classname '%s': %d", sWeaponClassname, iWeapons);
}

function KCT_PrintTurretList()
{
	printl("~~~~~~~~~~~~~~~~~~~~~ g_aKCTurretList Array ~~~~~~~~~~~~~~~~~~~~~~");
	foreach (idx, turret in g_aKCTurretList)
	{
		printf("Turret #%d", idx + 1);
		printf("{");
		printf("\tIdentifier: %s", turret.m_sIdentifier);
		printf("\tOwner: %s", turret.m_hOwner.IsValid() ? turret.m_hOwner.GetPlayerName() : "invalid client");
		printf("\tAmmo: %d", turret.m_iAmmo);
		printf("\tAmmo Type: %s", turret.m_iDamageType == DMG_BURN ? "Incendiary" : turret.m_iDamageType == DMG_STUMBLE ? "Explosive" : "Default");
		printf("\tTracer Entity: " + (turret.m_hTracerEntity.IsValid() ? turret.m_hTracerEntity : "invalid entity"));
		printf("\tMachine Gun Entity: " + (turret.m_hMachineGun.IsValid() ? turret.m_hMachineGun : "invalid entity"));
		printf("\tNext Shoot Time: %.03f", turret.m_flNextShootTime);
		printf("\tNext Angle Change Time: %.03f", turret.m_flNextAnglesChangeTime);
		printf("\tDefault Yaw Angle: %.03f", turret.m_eDefaultAngles.y);
		printf("\tMachine Gun Mode: %s", turret.m_bMachineGunMode.tostring());
		printf("\tMachine Gun Ammo Array");
		printf("\t{");
		foreach (_idx, ammo in turret.m_aMachineGunAmmo)
		{
			if (_idx == 0) printf("\t\tClip: %d", ammo);
			else printf("\t\tAmmo: %d", ammo);
		}
		printf("\t}");
		printf("\tBipod Array");
		printf("\t{");
		foreach (_idx, bipod in turret.m_aBipod)
		{
			_idx++;
			printf("\t\tBipod #" + _idx + ": " + (bipod.IsValid() ? bipod : "invalid entity"));
		}
		printf("\t}");
		printf("}\n");
	}
	printl("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~");
}

function KCT_PlaceTurret(hPlayer, hWeapon)
{
	if (hPlayer.IsAlive() && !hPlayer.IsIncapacitated())
	{
		local vecPos = DoTraceLine(hPlayer.EyePosition(), QAngle(0, hPlayer.EyeAngles().y, 0).Forward(), eTrace.Type_Pos, eKCTurret.MaxForwardDistance, eTrace.Mask_Shot, hPlayer);
		local vecPosGround = DoTraceLine(vecPos, Vector(0, 0, -1), eTrace.Type_Pos, eKCTurret.MaxDistanceToGround, eTrace.Mask_Shot, hPlayer);
		if ((hPlayer.EyePosition() - vecPos).LengthSqr() <= eKCTurret.MinForwardDistance * eKCTurret.MinForwardDistance) return;
		if ((vecPos - vecPosGround).LengthSqr() + 0.01 > eKCTurret.MaxDistanceToGround * eKCTurret.MaxDistanceToGround) return;
		if (g_bKCTDebugMode)
		{
			Mark(vecPos, 3.0);
			Mark(vecPosGround, 3.0);
		}
		vecPos = vecPosGround;
		local aBipod = [];
		local iAmmo, iDamageType, sIdentifier, bMachineGunMode, aMachineGunAmmo;
		local eAngles = QAngle(0, hPlayer.EyeAngles().y, 0);
		local hTracerEntity = SpawnEntityFromTable("info_target", {
			origin = vecPos + Vector(0, 0, 55)
			angles = Vector(0, eAngles.y, 0)
		});
		local hMachineGun = SpawnEntityFromTable("prop_dynamic_override", {
			model = KCT_GetWeaponModel()
			origin = vecPos + Vector(0, 0, 42)
			angles = Vector(0, eAngles.y, 0)
			solid = 6
			disableshadows = 1
		});
		local hTable = {
			origin = vecPos + Vector(0, 0, 41)
			angles = Vector(0.239000, -91.575996, 165.845993)
			model = "models/props_urban/wood_railing_post001.mdl"
			disableshadows = 1
			solid = 6
		}
		aBipod.push(SpawnEntityFromTable("prop_dynamic", hTable));
		hTable["angles"] = Vector(0.585000, -180.240997, 164.990005);
		aBipod.push(SpawnEntityFromTable("prop_dynamic", hTable));
		hTable["angles"] = Vector(-1.885000, 0.390000, 166.078995);
		aBipod.push(SpawnEntityFromTable("prop_dynamic", hTable));
		hTable["angles"] = Vector(0.142, 89.488, -193.972);
		aBipod.push(SpawnEntityFromTable("prop_dynamic", hTable));
		if (CEntity(hWeapon).KeyInScriptScope("kirin_crash_turret_scope"))
		{
			foreach (key, val in CEntity(hWeapon).GetScriptScopeVar("kirin_crash_turret_scope"))
			{
				if (key == "ammo") iAmmo = val;
				else if (key == "damagetype") iDamageType = val;
				else if (key == "identifier") sIdentifier = val;
				else if (key == "mg_mode") bMachineGunMode = val;
				else if (key == "mg_ammo") aMachineGunAmmo = val;
			}
		}
		if (!iAmmo)
			iAmmo = GetConVarInt(g_ConVar_KCTAmmo);
		if (!iDamageType)
			iDamageType = DMG_BULLET;
		if (!sIdentifier)
			sIdentifier = "__" + UniqueString() + "__";
		if (!bMachineGunMode)
			bMachineGunMode = false;
		if (!aMachineGunAmmo)
		{
			local iAmmo = 0;
			local iClip = eKCTurret.MaxClipSize;
			if (GetConVarInt(g_ConVar_KCTAmmo) < eKCTurret.MaxClipSize) iClip = GetConVarInt(g_ConVar_KCTAmmo);
			else iAmmo = GetConVarInt(g_ConVar_KCTAmmo) - eKCTurret.MaxClipSize;
			aMachineGunAmmo = [iClip, iAmmo];
		}
		g_aKCTurretList.push(KCTurret(iAmmo, hTracerEntity, hMachineGun, eAngles, hPlayer, sIdentifier, iDamageType, aBipod, bMachineGunMode, aMachineGunAmmo));
		if (hWeapon.GetClassname() == eKCTurret.Weapon) hWeapon.Kill();
		if (g_bKCTDebugMode) KCT_PrintTurretList();
	}
}

function KCT_ToggleTurretMode(hPlayer)
{
	
	if (!KirinCrashTurretEnabled) return;
local hWeapon = hPlayer.GetActiveWeapon();
	if (hWeapon)
	{
		if (hWeapon.GetClassname() == eKCTurret.Weapon)
		{
			if (CEntity(hWeapon).KeyInScriptScope("kirin_crash_turret_scope"))
			{
				local tParams = CEntity(hWeapon).GetScriptScopeVar("kirin_crash_turret_scope");
				if (tParams["mg_mode"])
				{
					tParams["mg_ammo"][0] = NetProps.GetPropInt(hWeapon, "m_iClip1");
					tParams["mg_ammo"][1] = NetProps.GetPropIntArray(hPlayer, "m_iAmmo", NetProps.GetPropInt(hWeapon, "m_iPrimaryAmmoType"));
					CEntity(hWeapon).GetScriptScopeVar("kirin_crash_turret_scope")["ammo"] = tParams["mg_ammo"][0] + tParams["mg_ammo"][1];
					EmitSoundOnClient("Buttons.snd11", hPlayer);
				}
				else
				{
					KCT_SetMachineGunAmmo(hPlayer, hWeapon, tParams["mg_ammo"][1], tParams["mg_ammo"][0]);
					NetProps.SetPropFloat(hWeapon, "m_flNextPrimaryAttack", 0.0);
					EmitSoundOnClient("EDIT_TOGGLE_PLACE_MODE", hPlayer);
				}
				tParams["mg_mode"] = !tParams["mg_mode"];
			}
			else
			{
				local iAmmo = 0;
				local iClip = eKCTurret.MaxClipSize;
				if (GetConVarInt(g_ConVar_KCTAmmo) < eKCTurret.MaxClipSize) iClip = GetConVarInt(g_ConVar_KCTAmmo);
				else iAmmo = GetConVarInt(g_ConVar_KCTAmmo) - eKCTurret.MaxClipSize;
				CEntity(hWeapon).SetScriptScopeVar("kirin_crash_turret_scope", {
					ammo = GetConVarInt(g_ConVar_KCTAmmo)
					mg_ammo = [iClip, iAmmo]
					mg_mode = false
				});
				KCT_ToggleTurretMode(hPlayer);
			}
		}
	}
}

function KCT_ToggleDebugMode(hPlayer)
{
	
	if (!KirinCrashTurretEnabled) return;
if (hPlayer.IsHost())
	{
		if (g_bKCTDebugMode) EmitSoundOnClient("Buttons.snd11", hPlayer);
		else EmitSoundOnClient("EDIT_TOGGLE_PLACE_MODE", hPlayer);
		g_bKCTDebugMode = !g_bKCTDebugMode;
	}
}

function KCT_RemoveTurret(hPlayer, sValue)
{
	
	if (!KirinCrashTurretEnabled) return;
if (!hPlayer.IsAlive() || hPlayer.IsIncapacitated() || !g_bKCTDebugMode) return;
	if (sValue == CC_EMPTY_ARGUMENT)
	{
		foreach (idx, turret in g_aKCTurretList)
		{
			if (turret.m_hOwner == hPlayer)
			{
				foreach (ent in turret.m_aBipod) if (ent.IsValid()) ent.Kill();
				if (turret.m_hMachineGun.IsValid()) turret.m_hMachineGun.Kill();
				if (turret.m_hTracerEntity.IsValid()) turret.m_hTracerEntity.Kill();
				g_aKCTurretList.remove(idx);
				sayf("* %s removed a turret (Ammo: %d)", hPlayer.GetPlayerName(), turret.m_iAmmo);
				return;
			}
		}
		sayf("* You haven't a turret");
	}
	else if (split(sValue, " ")[0] == "all")
	{
		local turret;
		local bFound = false;
		for (local i = 0; i < g_aKCTurretList.len(); i++)
		{
			if (g_aKCTurretList[i].m_hOwner == hPlayer)
			{
				turret = g_aKCTurretList[i];
				foreach (ent in turret.m_aBipod) if (ent.IsValid()) ent.Kill();
				if (turret.m_hMachineGun.IsValid()) turret.m_hMachineGun.Kill();
				if (turret.m_hTracerEntity.IsValid()) turret.m_hTracerEntity.Kill();
				if (!bFound) bFound = true;
				g_aKCTurretList.remove(i);
				i--;
			}
		}
		if (!bFound) sayf("* You haven't a turret");
		else sayf("* %s removed all turrets", hPlayer.GetPlayerName());
	}
}

function KCT_ChangeTurretAmmo(hPlayer, sValue)
{
	
	if (!KirinCrashTurretEnabled) return;
local bFound = false;
	if (sValue == CC_EMPTY_ARGUMENT)
	{
		local iCount = 0;
		foreach (idx, turret in g_aKCTurretList)
		{
			if (turret.m_hOwner == hPlayer)
			{
				bFound = true;
				break;
			}
		}
		if (bFound)
		{
			foreach (idx, turret in g_aKCTurretList)
			{
				if (turret.m_hOwner == hPlayer)
				{
					if (iCount == 0) sayf("* %s's Turret List:", hPlayer.GetPlayerName());
					sayf("Turret #%d - Ammo: %d %s", iCount, turret.m_iAmmo, turret.m_iDamageType == DMG_BURN ? "(Incendiary)" : turret.m_iDamageType == DMG_STUMBLE ? "(Explosive)" : "");
					iCount++;
				}
			}
		}
		else sayf("* You haven't a turret");
	}
	else
	{
		if (!hPlayer.IsAlive() || hPlayer.IsIncapacitated()) return;
		foreach (turret in g_aKCTurretList)
		{
			if (turret.m_hOwner == hPlayer)
			{
				bFound = true;
				break;
			}
		}
		if (bFound)
		{
			sValue = split(sValue, " ")[0];
			local bOnce = true;
			local bUpgrade = false;
			foreach (turret in g_aKCTurretList)
			{
				if (turret.m_hOwner == hPlayer)
				{
					if (sValue == "default")
					{
						if (turret.m_iDamageType != DMG_BULLET)
						{
							turret.SetDamageType(DMG_BULLET);
							if (bOnce)
							{
								bOnce = false;
								sayf("* You've installed default ammo on all turrets");
							}
						}
					}
					else if (sValue == "explosive")
					{
						if (turret.m_iDamageType != DMG_STUMBLE)
						{
							turret.SetDamageType(DMG_STUMBLE);
							if (bOnce)
							{
								bOnce = false;
								sayf("* You've installed explosive ammo on all turrets");
							}
						}
					}
					else if (sValue == "fire")
					{
						if (turret.m_iDamageType != DMG_BURN)
						{
							turret.SetDamageType(DMG_BURN);
							if (bOnce)
							{
								bOnce = false;
								sayf("* You've installed incendiary ammo on all turrets");
							}
						}
					}
				}
			}
		}
		else sayf("* You haven't a turret");
	}
}

function KCT_SetMachineGunAmmo(hPlayer, hMachineGun, iAmmo, iClip)
{
	NetProps.SetPropInt(hMachineGun, "m_iClip1", iClip);
	NetProps.SetPropIntArray(hPlayer, "m_iAmmo", iAmmo, NetProps.GetPropInt(hMachineGun, "m_iPrimaryAmmoType"));
}

function KCT_TurretShoot(hMachineGun)
{
	local hShell = SpawnEntityFromTable("info_particle_system", {
		effect_name = eKCTurret.Shell
		start_active = 1
	});
	local hShootFire = SpawnEntityFromTable("info_particle_system", {
		effect_name = eKCTurret.MuzzleFlash
		angles = Vector(hMachineGun.GetAngles().x, hMachineGun.GetAngles().y, hMachineGun.GetAngles().z)
		start_active = 1
	});
	local vecPos = hMachineGun.GetOrigin() + hMachineGun.GetAngles().Up() * 4 + hMachineGun.GetAngles().Forward() * 38;
	CEntity(hMachineGun).AttachEntity(hShell, "Shell");
	hShootFire.SetOrigin(vecPos);
	AcceptEntityInput(hShell, "Kill", "", 0.05);
	AcceptEntityInput(hShootFire, "Kill", "", 0.05);
	if (g_bKCTDebugMode) Mark(vecPos, 3.0);
}

function KCT_TurretShootFakeImpact(turret, hEntity, vecPos)
{
	local sEffect;
	if (turret.m_iDamageType == DMG_BULLET) sEffect = eKCTurret.ImpactDefault;
	else if (turret.m_iDamageType == DMG_BURN) sEffect = eKCTurret.ImpactIncendiary;
	else if (turret.m_iDamageType == DMG_STUMBLE) sEffect = (hEntity.IsPlayer() ? eKCTurret.ImpactExplosiveExtra : eKCTurret.ImpactExplosive);
	local hParticle = SpawnEntityFromTable("info_particle_system", {
		effect_name = sEffect
		origin = vecPos
		start_active = 1
	});
	AcceptEntityInput(hParticle, "Kill", "", 0.05);
	if (g_bKCTDebugMode)
	{
		local hMachineGun = turret.m_hMachineGun;
		Mark(vecPos, 3.0);
		Line(hMachineGun.GetOrigin() + hMachineGun.GetAngles().Up() * 4 + hMachineGun.GetAngles().Forward() * 38, vecPos, 3.0);
	}
}

function KCT_IsCanSeeEntity(hTracerEntity, hTarget, hIgnoreEntity, vecPos)
{
	local hEntity = DoTraceLine(hTracerEntity.GetOrigin(), (vecPos - hTracerEntity.GetOrigin()).Normalize(), eTrace.Type_Hit, GetConVarFloat(g_ConVar_KCTRange), eTrace.Mask_Shot, hIgnoreEntity);
	if (hEntity)
	{
		if (hEntity == hTarget || hEntity.GetRootMoveParent() == hTarget) return true;
		if (hEntity.IsPlayer()) if (hEntity.IsSurvivor()) if (hEntity.IsAttackedBySI()) if (hEntity.GetSIAttacker() == hTarget) return true;
	}
	return false;
}

function KCT_GetEntityPosition(hEntity, sClass)
{
	local vecPos;
	if (sClass == "player")
	{
		local iType = hEntity.GetZombieType();
		if (iType != ZOMBIE_TANK)
		{
			if (iType == ZOMBIE_SMOKER) vecPos = hEntity.GetBodyPosition(0.95);
			else if (iType == ZOMBIE_BOOMER) vecPos = hEntity.GetBodyPosition(0.8);
			else if (iType == ZOMBIE_HUNTER) vecPos = hEntity.GetBodyPosition(0.7);
			else if (iType == ZOMBIE_SPITTER) vecPos = hEntity.GetBodyPosition(0.9);
			else if (iType == ZOMBIE_CHARGER)
			{
				if (NetProps.GetPropInt(NetProps.GetPropEntity(hEntity, "m_customAbility"), "m_isCharging")) vecPos = hEntity.GetBodyPosition(0.75);
				else vecPos = hEntity.GetBodyPosition(0.85);
			}
			else if (iType == ZOMBIE_JOCKEY)
			{
				if (NetProps.GetPropEntity(hEntity, "m_jockeyVictim")) vecPos = hEntity.GetBodyPosition(1.3);
				else vecPos = hEntity.GetBodyPosition(0.5);
			}
		}
		else
		{
			vecPos = hEntity.GetBodyPosition(0.8);
		}
	}
	else if (sClass == "infected" || sClass == "witch")
	{
		if (CEntity(hEntity).KeyInScriptScope("trace_hull"))
		{
			vecPos = VectorLerp(hEntity.GetOrigin(), CEntity(hEntity).GetScriptScopeVar("trace_hull").GetOrigin(), 0.8);
		}
	}
	return vecPos;
}

function KCT_GetNearestEntity(hTracerEntity, hMachineGun)
{
	local idx = 0;
	local length = g_aKCTPotentialTargets.len();
	local flDistanceSqr = GetConVarFloat(g_ConVar_KCTRange) * GetConVarFloat(g_ConVar_KCTRange);
	local hEntity, vecPos, hTarget, vecPosTemp, flDistanceSqrTemp;
	while (idx < length)
	{
		if (hEntity = g_aKCTPotentialTargets[idx])
		{
			try {
				if (hEntity.IsPlayer())
				{
					if (hEntity.IsIncapacitated() || hEntity.GetHealth() < 1)
					{
						g_aKCTPotentialTargets.remove(idx);
						length--;
						continue;
					}
				}
				else if (hEntity.GetHealth() < 1)
				{
					g_aKCTPotentialTargets.remove(idx);
					length--;
					continue;
				}
			}
			catch (error) {
				g_aKCTPotentialTargets.remove(idx);
				length--;
				continue;
			}
			flDistanceSqrTemp = (hEntity.GetOrigin() - hTracerEntity.GetOrigin()).LengthSqr();
			if (flDistanceSqrTemp < flDistanceSqr)
			{
				vecPosTemp = KCT_GetEntityPosition(hEntity, hEntity.GetClassname());
				if (hEntity && vecPosTemp)
				{
					if (GetAngleBetweenEntities(hTracerEntity, hEntity) <= GetConVarFloat(g_ConVar_KCTAngle))
					{
						if (KCT_IsCanSeeEntity(hTracerEntity, hEntity, hMachineGun, vecPosTemp))
						{
							flDistanceSqr = flDistanceSqrTemp;
							hTarget = hEntity;
							vecPos = vecPosTemp;
						}
					}
				}
			}
		}
		idx++;
	}
	return {
		target = hTarget
		position = vecPos
	};
}

function KCT_OnAttackPress(hPlayer)
{
	
	if (!KirinCrashTurretEnabled) return;
if (hPlayer.IsAlive() && !IsPlayerABot(hPlayer) && !hPlayer.IsIncapacitated())
	{
		local hWeapon = hPlayer.GetActiveWeapon();
		if (hWeapon)
		{
			if (hWeapon.GetClassname() == eKCTurret.Weapon)
			{
				if (CEntity(hWeapon).KeyInScriptScope("kirin_crash_turret_scope")) if (CEntity(hWeapon).GetScriptScopeVar("kirin_crash_turret_scope")["mg_mode"]) return;
				KCT_PlaceTurret(hPlayer, hWeapon);
			}
		}
	}
}

function KCT_OnUsePress(hPlayer)
{
	
	if (!KirinCrashTurretEnabled) return;
local flMaxRadiusUseSqr = eKCTurret.MaxRadiusUse * eKCTurret.MaxRadiusUse;
	if (hPlayer.IsAlive() && !IsPlayerABot(hPlayer) && !hPlayer.IsIncapacitated())
	{
		foreach (turret in g_aKCTurretList)
		{
			if (CEntity(hPlayer).GetDistance(turret.m_hMachineGun, true) <= flMaxRadiusUseSqr && turret.m_iAmmo > 0)
			{
				if (GetAngleBetweenEntities(hPlayer, turret.m_hMachineGun, Vector(0, 0, -10)) <= eKCTurret.MaxAngleUse)
				{
					local hWeapon = hPlayer.GetActiveWeapon();
					local tScope = {
						ammo = turret.m_iAmmo
						damagetype = turret.m_iDamageType
						identifier = turret.m_sIdentifier
						mg_mode = turret.m_bMachineGunMode
						mg_ammo = turret.m_aMachineGunAmmo
					}
					foreach (idx, _turret in g_aKCTurretList)
					{
						if (_turret.m_sIdentifier == turret.m_sIdentifier)
						{
							foreach (ent in turret.m_aBipod) if (ent.IsValid()) ent.Kill();
							if (turret.m_hMachineGun.IsValid()) turret.m_hMachineGun.Kill();
							if (turret.m_hTracerEntity.IsValid()) turret.m_hTracerEntity.Kill();
							g_aKCTurretList.remove(idx);
							break;
						}
					}
					if (hWeapon)
					{
						if (hWeapon.GetClassname() == eKCTurret.Weapon)
						{
							hPlayer.GiveItem("rifle");
							hWeapon = hPlayer.GetActiveWeapon();
							hWeapon.Kill();
						}
					}
					hPlayer.GiveItem(eKCTurret.Weapon);
					hWeapon = hPlayer.GetActiveWeapon();
					CEntity(hWeapon).SetScriptScopeVar("kirin_crash_turret_scope", tScope);
				}
			}
		}
	}
}

function KCT_TurretThink()
{
	
	if (!KirinCrashTurretEnabled) return;
local hPlayer, hWeapon, iAmmo;
	while (hPlayer = Entities.FindByClassname(hPlayer, "player"))
	{
		if (hPlayer.IsAlive() && !IsPlayerABot(hPlayer) && !hPlayer.IsIncapacitated())
		{
			hWeapon = hPlayer.GetActiveWeapon();
			if (hWeapon)
			{
				if (hWeapon.GetClassname() == eKCTurret.Weapon)
				{
					if (CEntity(hWeapon).KeyInScriptScope("kirin_crash_turret_scope"))
					{
						if (CEntity(hWeapon).GetScriptScopeVar("kirin_crash_turret_scope")["mg_mode"])
						{
							if (NetProps.GetPropInt(hWeapon, "m_iClip1") == 1)
							{
								if (NetProps.GetPropIntArray(hPlayer, "m_iAmmo", NetProps.GetPropInt(hWeapon, "m_iPrimaryAmmoType")) > 0)
								{
									NetProps.SetPropInt(hWeapon, "m_iClip1", 0);
								}
							}
							continue;
						}
						iAmmo = CEntity(hWeapon).GetScriptScopeVar("kirin_crash_turret_scope")["ammo"];
						if (NetProps.GetPropInt(hWeapon, "m_iClip1") != 1 || NetProps.GetPropIntArray(hPlayer, "m_iAmmo", NetProps.GetPropInt(hWeapon, "m_iPrimaryAmmoType")) != iAmmo)
							KCT_SetMachineGunAmmo(hPlayer, hWeapon, iAmmo, 1);
					}
					else if (NetProps.GetPropInt(hWeapon, "m_iClip1") != 1 || NetProps.GetPropIntArray(hPlayer, "m_iAmmo", NetProps.GetPropInt(hWeapon, "m_iPrimaryAmmoType")) != GetConVarInt(g_ConVar_KCTAmmo))
						KCT_SetMachineGunAmmo(hPlayer, hWeapon, GetConVarInt(g_ConVar_KCTAmmo), 1);
					if (NetProps.GetPropFloat(hWeapon, "m_flNextPrimaryAttack") < Time() + 5.0) NetProps.SetPropFloat(hWeapon, "m_flNextPrimaryAttack", Time() + (1 << 10));
				}
			}
		}
	}
	if (g_aKCTurretList.len() > 0)
	{
		local hEntity, hMachineGun, sClass, bInvalidTurret, turret, trace_hull_ent, tbl;
		for (local i = 0; i < g_aKCTurretList.len(); i++)
		{
			bInvalidTurret = false;
			turret = g_aKCTurretList[i];
			foreach (ent in turret.m_aBipod)
			{
				if (!ent.IsValid()) 
				{
					bInvalidTurret = true;
					break;
				}
			}
			if (!turret.m_hMachineGun.IsValid())
			{
				bInvalidTurret = true;
				break;
			}
			if (!turret.m_hTracerEntity.IsValid())
			{
				bInvalidTurret = true;
				break;
			}
			if (bInvalidTurret)
			{
				foreach (ent in turret.m_aBipod) if (ent.IsValid()) ent.Kill();
				if (turret.m_hMachineGun.IsValid()) turret.m_hMachineGun.Kill();
				if (turret.m_hTracerEntity.IsValid()) turret.m_hTracerEntity.Kill();
				g_aKCTurretList.remove(i);
				i--;
			}
			else if (turret.m_iAmmo > 0)
			{
				if (g_flKCTFindPotentialTargetsTime < Time())
				{
					g_aKCTPotentialTargets.clear();
					g_flKCTFindPotentialTargetsTime = Time() + 0.1;
					while (hEntity = Entities.FindByClassname(hEntity, "player"))
					{
						if (!hEntity.IsSurvivor() && !hEntity.IsIncapacitated() && NetProps.GetPropInt(hEntity, "m_iObserverMode") == 0 && !NetProps.GetPropInt(hEntity, "m_isGhost"))
						{
							g_aKCTPotentialTargets.push(hEntity);
						}
					}
					while (hEntity = Entities.FindByClassname(hEntity, "infected"))
					{
						if (hEntity.IsValid() && hEntity.GetHealth() > 0 && NetProps.GetPropInt(hEntity, "movetype") != MOVETYPE_NONE)
						{
							if (CEntity(hEntity).KeyInScriptScope("trace_hull"))
							{
								g_aKCTPotentialTargets.push(hEntity);
							}
							else
							{
								trace_hull_ent = SpawnEntityFromTable("info_target", {});
								CEntity(hEntity).AttachEntity(trace_hull_ent, "head");
								CEntity(hEntity).SetScriptScopeVar("trace_hull", trace_hull_ent);
							}
						}
					}
					while (hEntity = Entities.FindByClassname(hEntity, "witch"))
					{
						if (hEntity.GetHealth() > 0 && NetProps.GetPropFloat(hEntity, "m_rage") >= 1.0)
						{
							if (CEntity(hEntity).KeyInScriptScope("trace_hull"))
							{
								g_aKCTPotentialTargets.push(hEntity);
							}
							else
							{
								trace_hull_ent = SpawnEntityFromTable("info_target", {});
								CEntity(hEntity).AttachEntity(trace_hull_ent, "leye");
								CEntity(hEntity).SetScriptScopeVar("trace_hull", trace_hull_ent);
							}
						}
					}
				}
				if (turret.m_flNextShootTime < Time())
				{
					tbl = KCT_GetNearestEntity(turret.m_hTracerEntity, turret.m_hMachineGun);
					if (tbl["target"])
					{
						hMachineGun = turret.m_hMachineGun;

						hMachineGun.SetAngles(VectorToQAngle(tbl["position"] - turret.m_hMachineGun.GetOrigin()));

						tbl["target"].TakeDamage(GetConVarFloat(g_ConVar_KCTDamage), turret.m_iDamageType, turret.m_hOwner);

						KCT_TurretShoot(hMachineGun);
						KCT_TurretShootFakeImpact(turret, tbl["target"], tbl["position"]);

						EmitSound(turret.m_hTracerEntity.GetOrigin(), eKCTurret.ShootSound);

						turret.SetShootTime(Time() + eKCTurret.ShootTime);
						turret.SetAmmo(turret.m_iAmmo - 1);

						if (turret.m_aMachineGunAmmo[0] > 0) turret.KCT_SetMachineGunAmmo([turret.m_aMachineGunAmmo[0] - 1, turret.m_aMachineGunAmmo[1]]);
						else if (turret.m_aMachineGunAmmo[1] > 0) turret.KCT_SetMachineGunAmmo([0, turret.m_aMachineGunAmmo[1] - 1]);

						if (g_bAllowChangeCameraAngles[hMachineGun.GetEntityIndex()]) g_bAllowChangeCameraAngles[hMachineGun.GetEntityIndex()] = false;
					}
				}
			}
			if (turret.m_flNextAnglesChangeTime < Time())
			{
				if (turret.m_flNextShootTime + eKCTurret.IdleTime < Time())
				{
					if (GetAngleBetweenVectors(turret.m_hMachineGun.GetAngles().Forward(), turret.m_eDefaultAngles.Forward()) > eKCTurret.ToleranceAngle)
					{
						turret.SetAnglesChangeTime(Time() + eKCTurret.IdleTime);
						g_bAllowChangeCameraAngles[turret.m_hMachineGun.GetEntityIndex()] = true;
						CEntity(turret.m_hMachineGun).SetAnglesBySteps(turret.m_eDefaultAngles, 50, 0.01, false);
					}
				}
			}
		}
	}
}

function KCT_OnGameplayStart_PostSpawn()
{
	
	if (!KirinCrashTurretEnabled) return;
KCT_ReplaceWeaponSpawn("weapon_upgradepack_incendiary_spawn", "weapon_rifle_m60");
	KCT_ReplaceWeaponSpawn("weapon_upgradepack_explosive_spawn", "weapon_rifle_m60");
}


function KirinCrashTurret_RemoveForPlayer(hPlayer, removeAll = false)
{
    if (hPlayer == null || !hPlayer.IsValid()) return 0;
    local removed = 0;

    for (local i = g_aKCTurretList.len() - 1; i >= 0; i--)
    {
        local turret = g_aKCTurretList[i];
        if (turret == null || turret.m_hOwner != hPlayer) continue;

        if (turret.m_aBipod != null)
            foreach (ent in turret.m_aBipod) if (ent != null && ent.IsValid()) ent.Kill();
        if (turret.m_hMachineGun != null && turret.m_hMachineGun.IsValid()) turret.m_hMachineGun.Kill();
        if (turret.m_hTracerEntity != null && turret.m_hTracerEntity.IsValid()) turret.m_hTracerEntity.Kill();

        g_aKCTurretList.remove(i);
        removed++;
        if (!removeAll) break;
    }
    return removed;
}

function KirinCrashTurret_Cleanup()
{
    for (local i = g_aKCTurretList.len() - 1; i >= 0; i--)
    {
        local turret = g_aKCTurretList[i];
        if (turret != null)
        {
            if (turret.m_aBipod != null)
                foreach (ent in turret.m_aBipod) if (ent != null && ent.IsValid()) ent.Kill();
            if (turret.m_hMachineGun != null && turret.m_hMachineGun.IsValid()) turret.m_hMachineGun.Kill();
            if (turret.m_hTracerEntity != null && turret.m_hTracerEntity.IsValid()) turret.m_hTracerEntity.Kill();
        }
        g_aKCTurretList.remove(i);
    }

    for (local i = g_aKCTReplacementEntities.len() - 1; i >= 0; i--)
    {
        local ent = g_aKCTReplacementEntities[i];
        if (ent != null && ent.IsValid()) ent.Kill();
    }
    g_aKCTReplacementEntities.clear();

    foreach (info in g_aKCTReplacedSpawns)
    {
        SpawnEntityFromTable(info.classname, {
            origin = info.origin,
            angles = info.angles,
            spawnflags = info.spawnflags,
            count = info.count
        });
    }
    g_aKCTReplacedSpawns.clear();
}

function KirinCrashTurret_SetEnabled(enabled)
{
    KirinCrashTurretEnabled = enabled ? true : false;

    if (KirinCrashTurretEnabled)
    {
        if ("KirinKuroTurret_SetEnabled" in getroottable())
            ::KirinKuroTurret_SetEnabled(false);
        KCT_OnGameplayStart_PostSpawn();
    }
    else
    {
        KirinCrashTurret_Cleanup();
    }

    return KirinCrashTurretEnabled;
}

function KirinCrashTurret_GetEnabled()
{
    return KirinCrashTurretEnabled;
}

function KCT_AdditionalClassMethodsInjected()
{
	RegisterChatCommand("!kctdebug", KCT_ToggleDebugMode, true);
	RegisterChatCommand("!kctremove", KCT_RemoveTurret, true, true);
	RegisterChatCommand("!kctammo", KCT_ChangeTurretAmmo, true, true);
	RegisterChatCommand("!kctmode", KCT_ToggleTurretMode, true);
}

RegisterOnTickFunction("KCT_TurretThink");

RegisterButtonListener(IN_ATTACK, "KCT_OnAttackPress", eButtonType.Pressed, eTeam.Survivor);
RegisterButtonListener(IN_USE, "KCT_OnUsePress", eButtonType.Pressed, eTeam.Survivor);

PrecacheEntityFromTable({classname = "prop_dynamic", model = "models/props_urban/wood_railing_post001.mdl"});
PrecacheEntityFromTable({classname = "prop_dynamic", model = "models/w_models/weapons/w_m60.mdl"});
PrecacheEntityFromTable({classname = "prop_dynamic", model = "models/w_models/weapons/w_rifle_m16a2.mdl"});
PrecacheEntityFromTable({classname = "prop_dynamic", model = "models/w_models/weapons/w_rifle_ak47.mdl"});
PrecacheEntityFromTable({classname = "prop_dynamic", model = "models/w_models/weapons/w_desert_rifle.mdl"});
PrecacheEntityFromTable({classname = "prop_dynamic", model = "models/w_models/weapons/w_rifle_sg552.mdl"});
PrecacheEntityFromTable({classname = "prop_dynamic", model = "models/w_models/weapons/w_smg_uzi.mdl"});
PrecacheEntityFromTable({classname = "prop_dynamic", model = "models/w_models/weapons/w_smg_a.mdl"});
PrecacheEntityFromTable({classname = "prop_dynamic", model = "models/w_models/weapons/w_smg_mp5.mdl"});
PrecacheEntityFromTable({classname = "prop_dynamic", model = "models/w_models/weapons/w_sniper_mini14.mdl"});
PrecacheEntityFromTable({classname = "prop_dynamic", model = "models/w_models/weapons/w_sniper_military.mdl"});
PrecacheEntityFromTable({classname = "ambient_generic", message = "weapons/50cal/50cal_shoot.wav"});

::KIRIN_CRASH_TURRET_ISOLATED <- true;
