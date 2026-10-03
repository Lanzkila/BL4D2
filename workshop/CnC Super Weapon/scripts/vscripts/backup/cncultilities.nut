::CnCEffectTemp <-
{
	targetname = ""
	origin = "9999 9999 9999",
	angles = "0 0 0",
	effect_name = "",
	start_active = "1",
	cpoint1 = ""
}
::CnCHurtTemp <-
{
	targetname = "",
	origin = "9999 9999 9999",
	angles = "9999 9999 9999",
	damage = 0,
	DamageType = 0,
	DamageRadius = 0
}
::CnCDynamicProp <-
{
	targetname = ""
	solid = 61
	rendermode = 3
	model = "models/props_debris/concrete_chunk01a.mdl"
	origin = "9999 9999 9999"
	angles = "0 0 0"
	disablereceiveshadows = 0,
	disableshadows = 0,
	renderamt = 0
	disableflashlight = 1
}
::CnCFuncRot <-
{
	fanfriction = 100,
	maxspeed = 100,
	solid = 61,
	targetname = ""
	origin = "0 0 0",
	angles = "0 0 0",
	rendermode = 0,
	spawnflags = 1,
}
::CnCGlowSprite <-
{
	targetname = ""
	disablereceiveshadows = 0,
	fademindist = -1,
	spawnflags = 1,
	scale = 1.5,
	framerate = 10,
	rendermode = 3,
	GlowProxySize = 3.5,
	HDRColorScale = 0.9,
	rendercolor = "255 128 0",
	renderamt = 190,
	model = "sprites/light_glow03_nofog.vmt"
}
function MoveEntityByStep(entity, endpos, speed)
{
    local ent,e_scope,vec_dir,idx;
	local move_deley = 0.01;
	ent = SpawnEntityFromTable("logic_relay", {});
    ent.ValidateScriptScope();
    e_scope = ent.GetScriptScope();
    vec_dir = endpos - entity.GetOrigin();
    idx = (speed / move_deley).tointeger();
    e_scope.step_a <- idx;
    e_scope.i <- 0;	
    e_scope.end_pos <- endpos;
    e_scope.entity <- entity;
    e_scope.step_b <- Vector(vec_dir.x/idx, vec_dir.y/idx, vec_dir.z/idx);
    e_scope.move <- function() 
	{
        if(i++ < step_a) 
		{
            entity.SetOrigin(entity.GetOrigin() + step_b);
        }
        else 
		{
            entity.SetOrigin(end_pos);
			g_ModeScript.ExecuteExtraEntity(entity);
            self.Kill();
            return 1;
        }
        return move_deley;
    }
    AddThinkToEnt(ent, "move");
}
function ExecuteExtraEntity(entity)
{
	if(!entity.IsValid())
		return;
	
	if(entity.GetClassname() == "env_sprite")
	{
		if(entity.GetName().find("Ion_sprite") != null)
			entity.Kill();
		return;
	}
	if(entity.GetClassname() == "beam")
	{
		if(entity.GetName().find("Ion_Child_beam") != null)
			entity.Kill();

		return;
	}
	if(entity.GetClassname() == "info_target")
	{
		if(entity.GetName().find("Ion_Child_Target") != null)
			entity.Kill();
		return;
	}
	if(entity.GetClassname() == "prop_dynamic")
	{
		if(entity.GetName().find("vac_missile") != null)
		{
			local Radius = g_ModeScript.ModSettingTable.Vacuum_imploder_radius;
			local vac_dmg = g_ModeScript.ModSettingTable.Vacuum_imploder_damage;
			if(Radius < 600)
				Radius = 600;
			if(vac_dmg < 10)
				vac_dmg = 10;
			
			entity.GetScriptScope().VACSwitch = true;
			local pos = entity.GetOrigin();
			DoEntFire("!self", "Kill", "", 0.1, null, entity);
			local hurt = clone CnCHurtTemp;
			hurt.DamageRadius = Radius;
			hurt.DamageType = 64;
			hurt.damage = vac_dmg;
			local explode = clone CnCEffectTemp;
			explode.effect_name = "explosion_huge";
			local phurt = SpawnEntityFromTable("point_hurt", hurt);
			local exp = SpawnEntityFromTable("info_particle_system", explode);
			exp.SetOrigin(pos);
			EmitSoundOn("explode_1", exp);
			phurt.SetOrigin(exp.GetOrigin());
			DoEntFire("!self", "Hurt", "", 0, null, phurt);
			DoEntFire("!self", "Kill", "", 3.5, null, exp);
			DoEntFire("!self", "Kill", "", 0.2, null, phurt);
			return;
		}
		if(entity.GetName().find("scd_missile") != null)
		{
			local scd_mis_dmg_radius = g_ModeScript.ModSettingTable.Scud_storm_missile_radius;
			local scd_mis_dmg = g_ModeScript.ModSettingTable.Scud_storm_damage;
			local scd_t_dmg = g_ModeScript.ModSettingTable.Scud_storm_toxin_damage;
			local scd_t_dmg_inte = g_ModeScript.ModSettingTable.Scud_storm_toxin_damage_interval;
			local scd_t_lifetime = g_ModeScript.ModSettingTable.Scud_storm_toxin_lifetime;
			local scd_t_radius = g_ModeScript.ModSettingTable.Scud_storm_toxin_radius;
			if(scd_mis_dmg_radius < 150)
				scd_mis_dmg_radius = 150;
			if(scd_mis_dmg_radius > 400)
				scd_mis_dmg_radius = 400;
			if(scd_mis_dmg < 1)
				scd_mis_dmg = 1;
			if(scd_t_dmg < 1)
				scd_t_dmg = 1;
			if(scd_t_dmg_inte < 0)
				scd_t_dmg_inte = 0.1;
			if(scd_t_dmg_inte > 5)
				scd_t_dmg_inte = 5;
			if(scd_t_lifetime < 1)
				scd_t_lifetime = 1;
			if(scd_t_lifetime > 25)
				scd_t_lifetime = 25;
			if(scd_t_radius < 100)
				scd_t_radius = 100;
			if(scd_t_radius > 300)
				scd_t_radius = 300;
			
			local scdmisexp = clone CnCEffectTemp;
			local scdmishurt = clone CnCHurtTemp;
			scdmisexp.targetname = "scd_mis_explosion" + UniqueString();
			scdmisexp.effect_name = "missile_hit1";
			delete scdmisexp.cpoint1;
			scdmishurt.targetname = "scd_cloud_hurt" + UniqueString();
			scdmishurt.damage = scd_mis_dmg;
			scdmishurt.DamageRadius = scd_mis_dmg_radius;
			scdmishurt.DamageType = 64;
			local scd_explosion = SpawnEntityFromTable("info_particle_system", scdmisexp);
			scd_explosion.SetOrigin(entity.GetOrigin());
			EmitSoundOn("GrenadeLauncher.Explode", scd_explosion);
			local SCD_MIS_HURT = SpawnEntityFromTable("point_hurt", scdmishurt);
			SCD_MIS_HURT.SetOrigin(entity.GetOrigin());
			DoEntFire("!self", "Hurt", "", 0.1, null, SCD_MIS_HURT);
			DoEntFire("!self", "Kill", "", 0.2, null, SCD_MIS_HURT);
			DoEntFire("!self", "Kill", "", 0.5, null, scd_explosion);
			
			for(local i = 0; i < 3; ++i)
			{
				local ScudMark = SpawnEntityFromTable("light_dynamic",
				{	
					_light = "0 255 88",
					spotlight_radius = scd_t_radius,
					distance = scd_t_radius,
					brightness = 1, 
					style = 6
				});
				local scdcloud = clone CnCEffectTemp;
				scdcloud.targetname = "scd_toxic_cloud" + UniqueString();
				scdcloud.effect_name = "vomit_jar_c";
				delete scdcloud.cpoint1;
				local SCD_TOXIC_GAS = SpawnEntityFromTable("info_particle_system", scdcloud);
				SCD_TOXIC_GAS.SetOrigin(entity.GetOrigin() + Vector(RandomInt(-200, 200),RandomInt(-200, 200),7));
				ScudMark.SetOrigin(SCD_TOXIC_GAS.GetOrigin());
				local cloudhurt = clone CnCHurtTemp;
				cloudhurt.targetname = "scd_toxic_hurt" + UniqueString();
				cloudhurt.damage = scd_t_dmg;
				cloudhurt.DamageRadius = scd_t_radius;
				cloudhurt.DamageType = 4;
				cloudhurt.DamageDelay <- scd_t_dmg_inte;
				local CloudHurt = SpawnEntityFromTable("point_hurt", cloudhurt);
				CloudHurt.SetOrigin(SCD_TOXIC_GAS.GetOrigin());
				DoEntFire("!self", "TurnOn", "", 0.1, null, CloudHurt);
				DoEntFire("!self", "Kill", "", scd_t_lifetime - 1, null, CloudHurt);
				DoEntFire("!self", "Kill", "", scd_t_lifetime, null, SCD_TOXIC_GAS);
				DoEntFire("!self", "Kill", "", scd_t_lifetime, null, ScudMark);
			}
			entity.Kill();
			return;
		}
		return;
	}
	if(entity.GetClassname() == "info_particle_system")
	{
		if(entity.GetName().find("vac_fire_ring") != null)
			entity.GetScriptScope().ReachOuter = true;
		return;
	}
}
function GetDistToGround(location, entity)
{
	local end_pos = location + Vector(0, 0, -99999);
	local m_trace = { start = location, end = end_pos, ignore = entity, mask = 1174421507 };
	TraceLine(m_trace);
	if (m_trace.enthit == entity || !m_trace.hit)
		return 0.0;
	
	local vec_a = location;
	local vec_b = m_trace.pos;
	local dist = null;
	if (!vec_a || !vec_b)
		dist = -1.0;
	
	dist = (vec_a - vec_b).Length();
	return dist;
}
function GetGroundPosition(location, entity)
{
	local function DoTraceLine(start_pos = Vector(), vecDir = Vector(), tr_type = 1, tr_dist = 100000, tr_mask = -1, tr_ignore = null)
	{
		local ent;
		local end_pos = start_pos + vecDir.Scale(tr_dist);
		local m_trace =	{ start = start_pos, end = end_pos, ignore = tr_ignore, mask = tr_mask }
		TraceLine(m_trace);
		if(tr_type == 1)
		{
			if (m_trace.hit)
			{
				if ((ent = m_trace.enthit).GetEntityIndex() != 0)
					return ent;
			}
		}
		if (tr_type == 2) 
			return m_trace.pos;
	
		return null;
	}
	return DoTraceLine(location, Vector(0, 0, -1), 2, 100000, 1174421507, entity);
}
function GetLocFromQAng(angles, radius = 1.0)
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
function GetLookingLoc(entity)
{
	if (!entity.IsValid())
		return;
	
	if (!("EyeAngles" in entity))
		return;
	
	local startPt = entity.EyePosition();
	local endPt = startPt + entity.EyeAngles().Forward().Scale(999999);
	
	local m_trace = { start = startPt, end = endPt, ignore = entity, mask = 1174421507};
	TraceLine(m_trace);
	
	if (!m_trace.hit || m_trace.enthit == entity)
		return null;
	
	return m_trace.pos;
}
function TankDyingState(entity)
{
	if(entity.GetZombieType() != 8)
		return null;
	
	local Anim = NetProps.GetPropInt(entity, "m_nSequence");
	if (Anim == 73 || Anim == 74)
	{
		return true;
	}
	return false;
}
function ColorRGB(red, green, blue)
{
	if(typeof(red) != "integer" || typeof(green) != "integer" || typeof(blue) != "integer")
		return;

	return (blue * 65536) + (green * 256) + red;
}
function GetEntGlowColor(entity)
{
	local glow = NetProps.GetPropInt(entity, "m_Glow.m_glowColorOverride");
	return abs(glow);
}
function GetEntityColor(entity)
{
	local color = NetProps.GetPropInt(entity, "m_clrRender");
	return abs(color);
}
::CnCPrecahceEffect <-
{
	Particles =
	[
		"electrical_arc_01_system"
		"electrical_arc_01_parent"
		"explosion_huge"
		"storm_cloud_parent"
		"storm_cloud_lightning"
		"steam_manhole"
		"steam_manhole_b"
		"explosion_huge_d"
		"fire_large_01"
		"gas_explosion_ground_wave"
		"tank_ground_pound"
		"missile_hit1"
		"aircraft_destroy_fb_smoke1"
		"storm_lightning_01"
		"storm_lightning_02"
		"vomit_jar_c"
	]
	sprite =
	[
		"sprites/glow_test02.vmt"
		"sprites/glow09.vmt"
		"sprites/glow_test02.vmt"
		"models/props_debris/concrete_chunk01a.mdl"
		"particle/particle_smokegrenade1.vmt"
		"models/missiles/f18_agm65maverick.mdl"
		"models/props_unique/airport/atlas_break_ball.mdl"
	]
}
function CnCPrecahceFunc()
{
	foreach(eff_name in CnCPrecahceEffect.Particles)
	{
		local par_temp = SpawnEntityFromTable("info_particle_system", {origin = Vector(9999,9999,9999),effect_name = eff_name, start_active = 1 });
		par_temp.Kill();
	}
	foreach(spr in CnCPrecahceEffect.sprite)
	{
		PrecacheModel(spr);
	}
}