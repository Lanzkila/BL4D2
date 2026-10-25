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
    if (entity==null || !entity.IsValid()) return;
    if (speed<0.01) speed=0.01;
    local owner=::KirinCnCOwnerOf(entity);
    local ent,e_scope,vec_dir,idx;
	local move_deley = 0.01;
	ent = ::KirinCnCSpawn("logic_relay", {},owner);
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
        if (!::KirinCnCExt.RoundActive || !entity.IsValid()) { self.Kill(); return 1; }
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
    if (entity==null || !entity.IsValid() || !::KirinCnCExt.RoundActive) return;
    entity.ValidateScriptScope();
    if ("CnCOnArrival" in entity.GetScriptScope())
    {
        entity.GetScriptScope().CnCOnArrival();
        return;
    }
    local owner=::KirinCnCOwnerOf(entity);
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
			::KirinCnCEntityFire("!self", "Kill", "", 0.1, null, entity);
			local hurt = clone CnCHurtTemp;
			hurt.DamageRadius = Radius;
			hurt.DamageType = 64;
			hurt.damage = vac_dmg;
			local explode = clone CnCEffectTemp;
			explode.effect_name = "explosion_huge";
			local phurt = ::KirinCnCSpawn("point_hurt", hurt,owner);
			local exp = ::KirinCnCSpawn("info_particle_system", explode,owner);
			exp.SetOrigin(pos);
			EmitSoundOn("explode_1", exp);
			phurt.SetOrigin(exp.GetOrigin());
			::KirinCnCEntityFire("!self", "Hurt", "", 0, null, phurt);
			::KirinCnCEntityFire("!self", "Kill", "", 3.5, null, exp);
			::KirinCnCEntityFire("!self", "Kill", "", 0.2, null, phurt);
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
			local scd_explosion = ::KirinCnCSpawn("info_particle_system", scdmisexp,owner);
			scd_explosion.SetOrigin(entity.GetOrigin());
			EmitSoundOn("GrenadeLauncher.Explode", scd_explosion);
			local SCD_MIS_HURT = ::KirinCnCSpawn("point_hurt", scdmishurt,owner);
			SCD_MIS_HURT.SetOrigin(entity.GetOrigin());
			::KirinCnCEntityFire("!self", "Hurt", "", 0.1, null, SCD_MIS_HURT);
			::KirinCnCEntityFire("!self", "Kill", "", 0.2, null, SCD_MIS_HURT);
			::KirinCnCEntityFire("!self", "Kill", "", 0.5, null, scd_explosion);
			
			for(local i = 0; i < 3; ++i)
			{
				local ScudMark = ::KirinCnCSpawn("light_dynamic",
				{	
					_light = "0 255 88",
					spotlight_radius = scd_t_radius,
					distance = scd_t_radius,
					brightness = 1, 
					style = 6
				},owner);
				local scdcloud = clone CnCEffectTemp;
				scdcloud.targetname = "scd_toxic_cloud" + UniqueString();
				scdcloud.effect_name = "vomit_jar_c";
				delete scdcloud.cpoint1;
				local SCD_TOXIC_GAS = ::KirinCnCSpawn("info_particle_system", scdcloud,owner);
				SCD_TOXIC_GAS.SetOrigin(entity.GetOrigin() + Vector(RandomInt(-200, 200),RandomInt(-200, 200),7));
				ScudMark.SetOrigin(SCD_TOXIC_GAS.GetOrigin());
				local cloudhurt = clone CnCHurtTemp;
				cloudhurt.targetname = "scd_toxic_hurt" + UniqueString();
				cloudhurt.damage = scd_t_dmg;
				cloudhurt.DamageRadius = scd_t_radius;
				cloudhurt.DamageType = 4;
				cloudhurt.DamageDelay <- scd_t_dmg_inte;
				local CloudHurt = ::KirinCnCSpawn("point_hurt", cloudhurt,owner);
				CloudHurt.SetOrigin(SCD_TOXIC_GAS.GetOrigin());
				::KirinCnCEntityFire("!self", "TurnOn", "", 0.1, null, CloudHurt);
				::KirinCnCEntityFire("!self", "Kill", "", scd_t_lifetime - 1, null, CloudHurt);
				::KirinCnCEntityFire("!self", "Kill", "", scd_t_lifetime, null, SCD_TOXIC_GAS);
				::KirinCnCEntityFire("!self", "Kill", "", scd_t_lifetime, null, ScudMark);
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

// -----------------------------------------------------------------------------
// Helper tambahan memakai template/helper Everice di atas.
// Tiada senarai job atau loop damage kawasan di sini.
// -----------------------------------------------------------------------------
function CnCExtraValue(key,low,high) { return ::KirinCnCExt.Value(key,low,high); }
function CnCExtraGround(pos)
{
    local tr={start=pos+Vector(0,0,64),end=pos-Vector(0,0,256),mask=16395};
    TraceLine(tr);
    return tr.hit ? tr.pos+Vector(0,0,5) : null;
}
function CnCExtraTrace(a,b)
{
    local tr={start=a,end=b,mask=16395}; TraceLine(tr); return tr;
}
function CnCExtraDirection(owner)
{
    local dir=owner!=null && owner.IsValid() ? owner.EyeAngles().Forward() : Vector(1,0,0);
    dir.z=0;
    return dir.Length()<0.001 ? Vector(1,0,0) : dir.Scale(1.0/dir.Length());
}
function CnCExtraLauncher(pos,owner,name)
{
    local ent=::KirinCnCSpawn("logic_script",{origin=pos,targetname=name+UniqueString()},owner);
    ent.GetScriptScope().CnCDamageSource <- true;
    return ent;
}
function CnCExtraHurt(pos,damage,radius,kind,interval,owner,lifetime,periodic=false,group=null)
{
    local hurt=clone CnCHurtTemp;
    hurt.targetname="cnc_native_hurt_"+UniqueString();
    hurt.origin=pos; hurt.damage=damage; hurt.DamageType=kind;
    hurt.DamageRadius=radius; hurt.DamageDelay <- interval;
    local ent=::KirinCnCSpawn("point_hurt",hurt,owner);
    if(group!=null) ent.GetScriptScope().CnCHitGroup <- group;
    DoEntFire("!self",periodic?"TurnOn":"Hurt","",0,owner,ent);
    if(lifetime>0) DoEntFire("!self","Kill","",lifetime,null,ent);
    return ent;
}
function CnCExtraParticle(pos,effect,lifetime,owner=null,parent=null)
{
    local kv=clone CnCEffectTemp;
    delete kv.cpoint1;
    kv.targetname="cnc_fx_"+UniqueString(); kv.origin=pos; kv.effect_name=effect;
    local ent=::KirinCnCSpawn("info_particle_system",kv,owner);
    if(parent!=null) DoEntFire("!self","SetParent","!activator",0,parent,ent);
    if(lifetime>0) DoEntFire("!self","Kill","",lifetime,null,ent);
    return ent;
}
function CnCExtraGlow(pos,color,scale,lifetime,owner=null,parent=null)
{
    local kv=clone CnCGlowSprite;
    kv.targetname="cnc_glow_"+UniqueString(); kv.origin <- pos;
    kv.rendercolor=color; kv.scale=scale;
    local ent=::KirinCnCSpawn("env_sprite",kv,owner);
    if(parent!=null) DoEntFire("!self","SetParent","!activator",0,parent,ent);
    if(lifetime>0) DoEntFire("!self","Kill","",lifetime,null,ent);
    return ent;
}
function CnCExtraBeam(a,b,color,width,lifetime,owner=null)
{
    local ent=::KirinCnCSpawn("beam",{origin=a,rendercolor=color,NoiseAmplitude=0},owner);
    ent.SetModel("sprites/laserbeam.spr");
    NetProps.SetPropVector(ent,"m_vecEndPos",b);
    NetProps.SetPropFloat(ent,"m_fWidth",width);
    NetProps.SetPropFloat(ent,"m_fEndWidth",width);
    NetProps.SetPropFloat(ent,"m_fAmplitude",0);
    NetProps.SetPropInt(ent,"m_nBeamFlags",640);
    if(lifetime>0) DoEntFire("!self","Kill","",lifetime,null,ent);
    return ent;
}
function CnCExtraIsTarget(ent)
{
    if(ent==null || !ent.IsValid() || ent.GetHealth()<=0) return false;
    local cls=ent.GetClassname();
    if(cls=="infected" || cls=="witch") return ::KirinCnCExt.DamageScale(ent)>0;
    return cls=="player" && !ent.IsDead() &&
        (NetProps.GetPropInt(ent,"m_iTeamNum")==2 || NetProps.GetPropInt(ent,"m_iTeamNum")==3) &&
        ::KirinCnCExt.DamageScale(ent)>0;
}
function CnCExtraFindTarget(pos,radius,visited=null)
{
    // Carian setempat hanya semasa Tesla melompat/Nanite mencari perumah.
    local target=null, distance=1.0e30, ent=null;
    while((ent=Entities.FindInSphere(ent,pos,radius))!=null)
    {
        if(!CnCExtraIsTarget(ent)) continue;
        local idx=ent.GetEntityIndex();
        if(visited!=null && idx in visited && visited[idx]==ent) continue;
        local tr=CnCExtraTrace(pos+Vector(0,0,36),ent.GetOrigin()+Vector(0,0,36));
        if(tr.hit && (tr.pos-ent.GetOrigin()-Vector(0,0,36)).LengthSqr()>16) continue;
        local d=(pos-ent.GetOrigin()).LengthSqr();
        if(ent.GetClassname()=="player" && NetProps.GetPropInt(ent,"m_iTeamNum")==2) d+=1.0e20;
        if(d<distance) { distance=d; target=ent; }
    }
    return target;
}
function CnCExtraDirectDamage(target,launcher,damage,kind,owner)
{
    if(!::KirinCnCExt.RoundActive || !CnCExtraIsTarget(target) || !launcher.IsValid()) return;
    target.TakeDamageEx(launcher,owner!=null && owner.IsValid()?owner:launcher,null,
        Vector(),target.GetOrigin(),damage,kind);
}
