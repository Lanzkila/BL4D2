// Fuel Depot Chain Reaction
// Susunan mengikuti Plane Crash / Gas Station Explosion asal; logik efek dimiliki fail ini.

class CPluginFuelDepotChainReaction extends VSLU.IScriptPlugin
{
	function Load()
	{
		VSLU.RegisterOnTickFunction("g_FuelDepotChainReaction.FuelDepotChainReaction_Think");
		VSLU.HookEvent("finale_escape_start", g_FuelDepotChainReaction.OnFinaleEscapeStarted, g_FuelDepotChainReaction);
		g_FuelDepotChainReaction.ParseConfigFile();
		VSLU.RegisterChatCommand("!depot_mode", g_FuelDepotChainReaction.SwitchMode);
		VSLU.RegisterChatCommand("!depot_clear", g_FuelDepotChainReaction.Clear);
		VSLU.RegisterChatCommand("!depot", g_FuelDepotChainReaction.Forward);
		VSLU.RegisterChatCommand("!bdepot", g_FuelDepotChainReaction.Behind);
		VSLU.RegisterChatCommand("!ldepot", g_FuelDepotChainReaction.Left);
		VSLU.RegisterChatCommand("!rdepot", g_FuelDepotChainReaction.Right);
		VSLU.RegisterChatCommand("depot_mode", g_FuelDepotChainReaction.SwitchMode);
		VSLU.RegisterChatCommand("depot_clear", g_FuelDepotChainReaction.Clear);
		VSLU.RegisterChatCommand("depot", g_FuelDepotChainReaction.Forward);
		VSLU.RegisterChatCommand("bdepot", g_FuelDepotChainReaction.Behind);
		VSLU.RegisterChatCommand("ldepot", g_FuelDepotChainReaction.Left);
		VSLU.RegisterChatCommand("rdepot", g_FuelDepotChainReaction.Right);
		g_FuelDepotChainReaction.RuntimeLoaded = true;
	}

	function Unload()
	{
		g_FuelDepotChainReaction.Reset();
		g_FuelDepotChainReaction.RuntimeLoaded = false;
		VSLU.RemoveOnTickFunction("g_FuelDepotChainReaction.FuelDepotChainReaction_Think");
		VSLU.UnhookEvent("finale_escape_start", g_FuelDepotChainReaction.OnFinaleEscapeStarted, g_FuelDepotChainReaction);
		VSLU.RemoveChatCommand("!depot_mode");
		VSLU.RemoveChatCommand("!depot_clear");
		VSLU.RemoveChatCommand("!depot");
		VSLU.RemoveChatCommand("!bdepot");
		VSLU.RemoveChatCommand("!ldepot");
		VSLU.RemoveChatCommand("!rdepot");
		VSLU.RemoveChatCommand("depot_mode");
		VSLU.RemoveChatCommand("depot_clear");
		VSLU.RemoveChatCommand("depot");
		VSLU.RemoveChatCommand("bdepot");
		VSLU.RemoveChatCommand("ldepot");
		VSLU.RemoveChatCommand("rdepot");
	}

	function OnRoundStartPost()
	{
		g_FuelDepotChainReaction.Reset();
		g_FuelDepotChainReaction.ParseConfigFile();
		g_FuelDepotChainReaction.RoundActive = true;
		g_FuelDepotChainReaction.ParseMapPoints();
		if (("KirinCrashControl" in getroottable()) && !KirinCrashControl.CanRunAutoMapEvents())
			return;

		local chance = g_FuelDepotChainReaction.Settings.Chance;
		if (g_FuelDepotChainReaction.Settings.Allow && chance > 0)
		{
			foreach (map, tbl in g_FuelDepotChainReaction.FuelDepotChainReactionParams)
			{
				if (VSLU.sMapName == map && RandomInt(1, 100) <= chance)
					g_FuelDepotChainReaction.SpawnTrigger(tbl);
			}
			foreach (tbl in g_FuelDepotChainReaction.aMapPoints)
				if (RandomInt(1, 100) <= chance) g_FuelDepotChainReaction.SpawnTrigger(tbl, true);
		}
	}

	function OnRoundEnd() { g_FuelDepotChainReaction.Reset(); }
	function GetClassName() { return m_sClassName; }
	function GetScriptPluginName() { return m_sScriptPluginName; }
	function GetInterfaceVersion() { return m_InterfaceVersion; }
	static m_InterfaceVersion = 1;
	static m_sClassName = "CPluginFuelDepotChainReaction";
	static m_sScriptPluginName = "Fuel Depot Chain Reaction";
}

class CFuelDepotChainReaction
{
	constructor(vecOrigin, eAngles, bDamage)
	{
		m_vecOrigin = Vector(vecOrigin.x, vecOrigin.y, vecOrigin.z);
		m_eAngles = QAngle(0, eAngles.y, 0);
		m_vecDirection = m_eAngles.Forward();
		m_vecRight = Vector(m_vecDirection.y, -m_vecDirection.x, 0);
		m_bDamage = bDamage;
		m_Settings = clone g_FuelDepotChainReaction.Settings;
		m_sUniqueName = "fuel_depot_chain_reaction_" + UniqueString();
		m_aEntities = []; m_aTimers = []; m_aZones = [];
		m_hAnchor = Spawn("info_target", {origin=m_vecOrigin}, 0.0);
	}

	function StartFuelDepotChainReaction()
	{
		if (!IsAllEntitiesValid() || !Valid(m_hAnchor)) return false;
		m_bStarted = true;
		if (m_Settings.WarningTime<=0.0)
		{
			try { StartSequence(); }
			catch (exception) { m_bFailed=true; printl("[Fuel Depot Chain Reaction] "+exception); return false; }
			return true;
		}
		m_aTimers.push(VSLU.CreateTimer(m_Settings.WarningTime, function(instance) {
			if (!instance.CanContinue()) return;
			try { instance.StartSequence(); }
			catch (exception) { instance.m_bFailed = true; printl("[Fuel Depot Chain Reaction] " + exception); }
		}, this));
		return true;
	}

	function StartSequence()
	{
		if (!CanContinue()) return;
		m_bSequenceStarted = true;
		local cfg=m_Settings, p=m_vecOrigin, f=m_vecDirection, r=m_vecRight, ang=m_eAngles;
		m_flSequenceEnd = Time() + cfg.Duration;
		for (local i=0;i<6;++i) {
			local a=i*6.283185307/6.0;
			local q=this.Point(cos(a)*200.0,sin(a)*200.0);
			if (q==null) continue;
			this.Prop(g_FuelDepotChainReaction.sFuelDepotChainReactionModel[0],q,ang);
			AddImpactTimer(1.5+i*0.7,q,0.65);
		}
		if (cfg.HordeDelay > 0)
		{
			if (Time()+cfg.HordeDelay+2.0 > m_flSequenceEnd) m_flSequenceEnd=Time()+cfg.HordeDelay+2.0;
			m_aTimers.push(VSLU.CreateTimer(cfg.HordeDelay, function(instance) {
				if (!instance.CanContinue()) return;
				local director = Entities.FindByClassname(null, "info_director");
				if (director) VSLU.AcceptEntityInput(director, "ForcePanicEvent", "1");
			}, this));
		}
	}

	function AddImpactTimer(flDelay, vecPoint, flScale=1.0)
	{
		if (Time()+flDelay+2.0 > m_flSequenceEnd) m_flSequenceEnd=Time()+flDelay+2.0;
		m_aTimers.push(VSLU.CreateTimer(flDelay, function(instance, point, scale) {
			if (!instance.CanContinue()) return;
			try { instance.OnFuelDepotChainReactionImpact(point, scale); }
			catch (exception) { instance.m_bFailed = true; printl("[Fuel Depot Chain Reaction] " + exception); }
		}, this, vecPoint, flScale));
	}

	function OnFuelDepotChainReactionImpact(vecPoint, flScale)
	{
		local p=vecPoint, cfg=m_Settings, seconds=m_flSequenceEnd-Time();
		if (seconds < 0.5) seconds=0.5;
		this.Blast(p,flScale,0.8);
		this.Zone(p,cfg.Radius*0.65,seconds,0.25,DMG_BURN,"fire_large_01");
	}

	function CanContinue()
	{
		if (m_bCleared || m_bFailed) return false;
		if (!g_FuelDepotChainReaction.RoundActive || g_FuelDepotChainReaction.Finale || !g_FuelDepotChainReaction.Settings.Allow || !Valid(m_hAnchor))
		{ m_bFailed=true; return false; }
		if (m_bAutomatic && !m_bSequenceStarted && ("KirinCrashControl" in getroottable()) && !KirinCrashControl.CanRunAutoMapEvents())
		{ m_bFailed=true; return false; }
		return true;
	}

	function Update()
	{
		if (m_bFinished || m_bCleared) return;
		if (!CanContinue() || !m_bSequenceStarted) return;
		if (Time()>=m_flSequenceEnd)
		{ m_flEventTime=Time(); m_bFinished=true; }
	}

	function ClearFuelDepotChainReaction()
	{
		if (m_bCleared) return;
		m_bCleared=true;
		foreach (ent in m_aEntities)
		{
			if (Valid(ent))
			{
				if (ent.GetClassname()=="ambient_generic") VSLU.AcceptEntityInput(ent,"StopSound");
				ent.Kill();
			}
		}
		// Timer milik instance dibatalkan dahulu. Dispatcher VSLU asal menyimpan panjang
		// array sebelum Think, jadi jangan pendekkan array timer ketika Think berjalan.
		foreach (timer in m_aTimers)
		{
			timer.m_Function=function() {};
			timer.m_aArgs=[timer];
			timer.m_flCallTime=Time();
		}
		m_aEntities.clear(); m_aTimers.clear(); m_aZones.clear();
	}

	function IsAllEntitiesValid()
	{
		foreach (ent in m_aEntities) if (!Valid(ent)) return false;
		return true;
	}

	function Valid(ent)
	{
		return ent != null && ent.IsValid(); 
	}

	function Spawn(classname, kv, lifetime)
	{
		if (!g_FuelDepotChainReaction.RoundActive) return null;
		kv.targetname <- "kirin_crash_event_" + m_sUniqueName + "_" + UniqueString();
		local ent = SpawnEntityFromTable(classname, kv);
		if (!this.Valid(ent)) return null;
		m_aEntities.append(ent);
		if (lifetime>0) DoEntFire("!self", "Kill", "", lifetime, null, ent);
		return ent;
	}

	function Particle(name, pos, lifetime=2.0)
	{
		return this.Spawn( "info_particle_system", {origin=pos, effect_name=name, start_active=1}, lifetime);
	}

	function Sound(name, pos)
	{
		local ent = this.Spawn( "ambient_generic", {origin=pos, message=name, volume=7,
			spawnflags=49, radius=2500, pitch=100, pitchstart=100}, 8.0);
		if (this.Valid(ent)) VSLU.AcceptEntityInput(ent, "PlaySound");
	}

	function Shake(pos, amplitude=5.0, duration=1.0)
	{
		local ent = this.Spawn( "env_shake", {origin=pos, spawnflags=1,
			radius=1400, amplitude=amplitude, duration=duration, frequency=90}, duration+0.2);
		if (this.Valid(ent)) VSLU.AcceptEntityInput(ent, "StartShake");
	}

	function Prop(model, pos, angles, scale=1.0)
	{
		local ent = this.Spawn( "prop_dynamic_override", {origin=pos, angles=angles,
			model=model, solid=0, disableshadows=1}, 0.0);
		if (this.Valid(ent)) {
			NetProps.SetPropFloat(ent, "m_flModelScale", scale);
			NetProps.SetPropInt(ent, "m_CollisionGroup", 10);
		}
		return ent;
	}

	function HurtArea(pos, radius, scale, kind)
	{
		local live=g_FuelDepotChainReaction.Settings;
		if (!live.AllowDamage || live.DamageAmount<=0) return;
		local amount=live.DamageAmount*scale;
		// Damage dihantar kepada entiti enjin seperti tiga asal, tanpa scan dunia dalam Squirrel.
		if (kind==DMG_BLAST)
		{
			local hurt=Spawn("env_explosion",{origin=pos,iRadiusOverride=radius,
				iMagnitude=amount.tointeger(),ignoredClass=0,spawnflags=4|64|256|512|8192,
				fireballsprite="sprites/zerogxplode.spr"},0.1);
			if (Valid(hurt)) VSLU.AcceptEntityInput(hurt,"Explode");
		}
		else
		{
			local hurt=Spawn("point_hurt",{origin=pos,DamageRadius=radius,Damage=amount,
				DamageType=kind,DamageDelay=0.1,spawnflags=0},0.1);
			if (Valid(hurt)) VSLU.AcceptEntityInput(hurt,"Hurt");
		}
	}

	function Blast(pos, scale=1.0, radiusScale=1.0)
	{
		this.Particle("gas_explosion_pump",pos,4.0);
		this.Sound("explode_3",pos);
		this.Shake(pos,6.0,1.5);
		this.HurtArea(pos,m_Settings.Radius*radiusScale,scale,DMG_BLAST);
	}

	function Zone(pos, radius, seconds, scale, kind, particle)
	{
		Particle(particle,pos,seconds);
		local hurt=Spawn("trigger_hurt",{origin=pos,spawnflags=3,StartDisabled=1,
			damage=0,damagecap=0,damagetype=kind,damagemodel=0},seconds);
		if (!Valid(hurt)) return;
		hurt.__KeyValueFromInt("solid",2);
		hurt.__KeyValueFromVector("mins",Vector(-radius,-radius,-24));
		hurt.__KeyValueFromVector("maxs",Vector(radius,radius,160));
		m_aZones.push({entity=hurt,scale=scale});
		SyncDamageSettings();
	}

	function Motion(model, from, to, seconds, angles, scale=1.0, falling=false, spin=0.0)
	{
		local tr={};
		VSLU.TraceLine(tr,to+Vector(0,0,24),from+Vector(0,0,24),TRACE_MASK_SHOT);
		if (tr.startsolid) return null;
		if (tr.hit && tr.fraction<0.98) from=tr.pos-Vector(0,0,24);
		local ent=Prop(model,from,angles,scale);
		if (!Valid(ent)) return null;
		// Gerakan linear dikira enjin; tiada loop teleport atau simulasi prop_physics.
		NetProps.SetPropInt(ent,"movetype",MOVETYPE_NOCLIP);
		ent.ApplyAbsVelocityImpulse((to-from).Scale(1.0/seconds));
		local finalAngles=QAngle(angles.x,angles.y,angles.z+spin);
		m_aTimers.push(VSLU.CreateTimer(seconds,function(instance,prop,destination,lastAngles) {
			if (instance.m_bCleared || !instance.Valid(prop)) return;
			NetProps.SetPropInt(prop,"movetype",MOVETYPE_NONE);
			prop.SetOrigin(destination);
			prop.SetAngles(lastAngles);
		},this,ent,to,finalAngles));
		return ent;
	}

	function Point(forward, right=0.0)
	{
		local wanted = m_vecOrigin + m_vecDirection.Scale(forward) + m_vecRight.Scale(right);
		local ground = g_FuelDepotChainReaction.Ground(wanted);
		// Serpihan/kesan tidak menembusi dinding dari pusat event.
		if (ground == null || !g_FuelDepotChainReaction.ClearLine(m_vecOrigin+Vector(0,0,36),ground+Vector(0,0,36))) return null;
		return ground;
	}

	function SyncDamageSettings()
	{
		local live=g_FuelDepotChainReaction.Settings;
		foreach (zone in m_aZones)
		{
			if (!Valid(zone.entity)) continue;
			local amount=live.AllowDamage ? live.DamageAmount*zone.scale : 0.0;
			VSLU.AcceptEntityInput(zone.entity,"SetDamage",amount.tostring());
			VSLU.AcceptEntityInput(zone.entity,amount>0 ? "Enable" : "Disable");
		}
	}

	m_vecOrigin=null; m_eAngles=null; m_vecDirection=null; m_vecRight=null;
	m_Settings=null; m_sUniqueName=null; m_hAnchor=null;
	m_aEntities=null; m_aTimers=null; m_aZones=null;
	m_bDamage=true; m_bStarted=false; m_bSequenceStarted=false;
	m_bAutomatic=false; m_bFailed=false; m_bCleared=false; m_bFinished=false;
	m_flSequenceEnd=0.0; m_flEventTime=null;
}

g_PluginFuelDepotChainReaction <- CPluginFuelDepotChainReaction();
__depot_fun_shit_mode__ <- false;

g_FuelDepotChainReaction <-
{
	aFuelDepotChainReaction = []
	aTriggers = []
	aMapPoints = []
	RoundActive = false
	RuntimeLoaded = false
	Finale = false
	NextThink = 0.0
	tDestDir = { Forward=0, Behind=1, Left=2, Right=3 }
	sFuelDepotChainReactionModel = ["models/props_industrial/barrel_fuel.mdl"]
	sFuelDepotChainReactionParticles = ["fire_large_01","gas_explosion_pump"]
	FuelDepotChainReactionParams =
	{
		c9m1_alleys =
		{
			trigger_origin = Vector(-4577.353, -10280.589, 5.106)
			trigger_maxs = Vector(27.726, 2081.276, 933.604)
			trigger_mins = Vector()
			origin = Vector(-3199.007, -11608.114, 64.031)
			angles = QAngle(0, -179.499, 0)
		
		}
	}
	Settings =
	{
		Allow=true
		Chance=90
		ClearTime=0.0
		AllowDamage=true
		DamageAmount=24.0
		Radius=220.0
		Limit=10
		HordeDelay=8.0
		WarningTime=0.0
		Duration=12.0
	}

	ParseConfigFile = function()
	{
		this = ::g_FuelDepotChainReaction;
		local defaults={Allow=true,Chance=90,ClearTime=0.0,AllowDamage=true,DamageAmount=24.0,
			Radius=220.0,Limit=10,HordeDelay=8.0,WarningTime=0.0,Duration=12.0};
		local function SerializeSettings()
		{
			local sData="// Fuel Depot Chain Reaction: damage impak; damage zon ialah sesaat.\n";
			sData+="// ClearTime mengikuti asal: 0 menyimpan serpihan sehingga clear/round tamat.\n{";
			foreach (key,val in Settings)
			{
				switch (typeof val)
				{
				case "float": sData=format("%s\n\t%s = %f",sData,key,val); break;
				case "integer":
				case "bool": sData+="\n\t"+key+" = "+val; break;
				}
			}
			StringToFile("kirin crash/depot_settings.nut",sData+"\n}\n");
		}
		local tData=FileToString("kirin crash/depot_settings.nut");
		local next=clone defaults;
		if (tData)
		{
			try
			{
				tData=compilestring("return ("+tData+"\n)")();
				if (typeof tData!="table") throw "Config mesti table";
				// Pindahkan default paksa v2.2/v2.3 kepada corak asal; config lain dikekalkan.
				if (tData.rawin("Cooldown"))
				{
					if (tData.rawin("Limit") && tData.Limit==2) tData.Limit=10;
					if (tData.rawin("WarningTime") && tData.WarningTime==4.0) tData.WarningTime=0.0;
					if (tData.rawin("ClearTime") && tData.ClearTime==15.0) tData.ClearTime=0.0;
				}
				foreach (key,val in defaults)
				{
					if (!tData.rawin(key)) continue;
					if (typeof val=="bool") { if (typeof tData[key]=="bool") next[key]=tData[key]; }
					else if ((typeof tData[key]=="integer" || typeof tData[key]=="float") && tData[key]==tData[key]) next[key]=tData[key];
				}
			}
			catch (exception) { printl("[Fuel Depot Chain Reaction] Config dikembalikan ke nilai asal: "+exception); }
		}
		next.Chance=Clamp(next.Chance,0,100).tointeger();
		next.ClearTime=Clamp(next.ClearTime,0.0,120.0).tofloat();
		next.DamageAmount=Clamp(next.DamageAmount,0.0,500.0).tofloat();
		next.Radius=Clamp(next.Radius,64.0,1000.0).tofloat();
		next.Limit=next.Limit<1 ? 1 : next.Limit.tointeger();
		next.HordeDelay=Clamp(next.HordeDelay,0.0,60.0).tofloat();
		next.WarningTime=Clamp(next.WarningTime,0.0,15.0).tofloat();
		next.Duration=Clamp(next.Duration,4.0,45.0).tofloat();
		Settings=next;
		foreach (event in aFuelDepotChainReaction) { event.m_bDamage=Settings.AllowDamage; event.SyncDamageSettings(); }
		SerializeSettings();
	}

	Precache = function()
	{
		foreach (model in g_FuelDepotChainReaction.sFuelDepotChainReactionModel)
			PrecacheEntityFromTable({classname="prop_dynamic",model=model});
		PrecacheEntityFromTable({classname="env_explosion",fireballsprite="sprites/zerogxplode.spr"});
		foreach (particle in g_FuelDepotChainReaction.sFuelDepotChainReactionParticles)
		{
			local ent=SpawnEntityFromTable("info_particle_system",{origin=Vector(0,0,-10000),effect_name=particle,start_active=0});
			if (ent && ent.IsValid()) ent.Kill();
		}
		foreach (sound in ["explode_3","SmashCave.WoodRockCollapse","bridge.jetflyby03"])
			PrecacheEntityFromTable({classname="ambient_generic",message=sound});
	}

	OnFinaleEscapeStarted = function(tParams)
	{
		g_FuelDepotChainReaction.Finale=true;
		g_FuelDepotChainReaction.ClearAll();
		g_FuelDepotChainReaction.ClearTriggers();
	}

	SpawnTrigger = function(tbl, custom=false)
	{
		this = ::g_FuelDepotChainReaction;
		if (!RoundActive || Finale) return null;
		local hEntity=SpawnEntityFromTable("trigger_multiple",{
			targetname="fuel_depot_chain_reaction_"+VSLU.sMapName+"_"+UniqueString()
			origin=tbl.trigger_origin
			spawnflags=TR_CLIENTS
		});
		if (!hEntity || !hEntity.IsValid()) return null;
		hEntity.__KeyValueFromInt("solid",2);
		hEntity.__KeyValueFromVector("maxs",tbl.trigger_maxs);
		hEntity.__KeyValueFromVector("mins",tbl.trigger_mins);
		hEntity.__KeyValueFromString("OnStartTouch","!caller,RunScriptCode,g_FuelDepotChainReaction.OnTriggerTouch()");
		hEntity.ValidateScriptScope();
		aTriggers.push({entity=hEntity,params=tbl,custom=custom});
		return hEntity;
	}

	OnTriggerTouch = function()
	{
		if (!activator || !activator.IsSurvivor() || !VSLU.IsEntityAlive(activator)) return;
		if (("KirinCrashControl" in getroottable()) && !KirinCrashControl.CanRunAutoMapEvents()) return;
		local t=::g_FuelDepotChainReaction;
		for (local i=0; i<t.aTriggers.len(); ++i)
		{
			local point=t.aTriggers[i];
			if (point.entity!=caller) continue;
			local result=t.Start(point.params.origin,point.params.angles,true);
			if (point.entity.IsValid()) point.entity.Kill();
			t.aTriggers.remove(i);
			return;
		}
	}

	FuelDepotChainReaction_Think = function()
	{
		this = ::g_FuelDepotChainReaction;
		if (!RoundActive || aFuelDepotChainReaction.len()==0 || Time()<NextThink) return;
		NextThink=Time()+0.1;
		for (local i=aFuelDepotChainReaction.len()-1; i>=0; --i)
		{
			local event=aFuelDepotChainReaction[i];
			try { event.Update(); }
			catch (exception) { event.m_bFailed=true; printl("[Fuel Depot Chain Reaction] "+exception); }
			if (!Settings.Allow || event.m_bFailed || event.m_bCleared ||
				(event.m_flEventTime!=null && Settings.ClearTime>0 && event.m_flEventTime+Settings.ClearTime<Time()))
			{
				event.ClearFuelDepotChainReaction();
				aFuelDepotChainReaction.remove(i);
			}
		}
	}

	Start = function(vecOrigin,eAngles,automatic=false)
	{
		this = ::g_FuelDepotChainReaction;
		if (!RoundActive || Finale) return "round";
		if (!Settings.Allow) return "disabled";
		if (automatic && ("KirinCrashControl" in getroottable()) && !KirinCrashControl.CanRunAutoMapEvents()) return "auto_off";
		local ground=Ground(vecOrigin);
		if (ground==null || !IsLocationValid(ground)) return "site";
		// Sama seperti Start asal: clear instance paling lama apabila Limit dicapai.
		while (aFuelDepotChainReaction.len()+1>Settings.Limit)
		{
			aFuelDepotChainReaction[0].ClearFuelDepotChainReaction();
			aFuelDepotChainReaction.remove(0);
		}
		local event=CFuelDepotChainReaction(ground,eAngles,Settings.AllowDamage);
		event.m_bAutomatic=automatic;
		if (!event.StartFuelDepotChainReaction()) { event.ClearFuelDepotChainReaction(); return "error"; }
		aFuelDepotChainReaction.push(event);
		return "ok";
	}

	Initialize = function(hPlayer,iEventType,trusted=false)
	{
		this = ::g_FuelDepotChainReaction;
		if (!hPlayer || !hPlayer.IsValid() || (!trusted && !VSLU.Player.IsHost(hPlayer))) return "host";
		if (("KirinCrashControl" in getroottable()) && !KirinCrashControl.CanUseManualCommands(hPlayer)) return "commands_off";
		local vecOrigin, eAngles=hPlayer.EyeAngles();
		if (__depot_fun_shit_mode__)
			vecOrigin=VSLU.GetPositionToGround(hPlayer);
		else
		{
			local trace={}; VSLU.Player.TraceLine(hPlayer,trace,2500.0);
			if (!trace.hit || trace.startsolid) return "site";
			vecOrigin=trace.pos;
		}
		if (iEventType==tDestDir.Behind) eAngles=QAngle(0,eAngles.y+180,0);
		else if (iEventType==tDestDir.Left) eAngles=QAngle(0,eAngles.y+90,0);
		else if (iEventType==tDestDir.Right) eAngles=QAngle(0,eAngles.y-90,0);
		return Start(vecOrigin,eAngles);
	}

	Clear = function(hPlayer,sArgs)
	{
		if (VSLU.Player.IsHost(hPlayer)) g_FuelDepotChainReaction.ClearAll();
	}

	SwitchMode = function(hPlayer,sArgs)
	{
		if (!VSLU.Player.IsHost(hPlayer)) return;
		if (("KirinCrashControl" in getroottable()) && !KirinCrashControl.CanUseManualCommands(hPlayer)) return;
		::__depot_fun_shit_mode__ = !::__depot_fun_shit_mode__;
		VSLU.SendMessage(hPlayer,"[Fuel Depot Chain Reaction] Mode: "+(__depot_fun_shit_mode__?"near player":"camera direction"));
	}

	Forward = function(hPlayer,sArgs) { return g_FuelDepotChainReaction.Initialize(hPlayer,g_FuelDepotChainReaction.tDestDir.Forward); }
	Behind = function(hPlayer,sArgs) { return g_FuelDepotChainReaction.Initialize(hPlayer,g_FuelDepotChainReaction.tDestDir.Behind); }
	Left = function(hPlayer,sArgs) { return g_FuelDepotChainReaction.Initialize(hPlayer,g_FuelDepotChainReaction.tDestDir.Left); }
	Right = function(hPlayer,sArgs) { return g_FuelDepotChainReaction.Initialize(hPlayer,g_FuelDepotChainReaction.tDestDir.Right); }

	ClearAll = function()
	{
		this = ::g_FuelDepotChainReaction;
		local count=aFuelDepotChainReaction.len();
		foreach (event in aFuelDepotChainReaction) event.ClearFuelDepotChainReaction();
		aFuelDepotChainReaction.clear();
		return count;
	}

	GetActiveCount = function()
	{
		local count=0;
		foreach (event in g_FuelDepotChainReaction.aFuelDepotChainReaction) if (!event.m_bFinished && !event.m_bCleared) ++count;
		return count;
	}

	ClearTriggers = function(customOnly=false)
	{
		this = ::g_FuelDepotChainReaction;
		for (local i=aTriggers.len()-1;i>=0;--i)
		{
			if (customOnly && !aTriggers[i].custom) continue;
			if (aTriggers[i].entity && aTriggers[i].entity.IsValid()) aTriggers[i].entity.Kill();
			aTriggers.remove(i);
		}
	}

	Reset = function()
	{
		this = ::g_FuelDepotChainReaction;
		ClearAll(); ClearTriggers(); aMapPoints.clear();
		RoundActive=false; Finale=false; NextThink=0.0;
	}

	Clamp = function(value,low,high) { return value<low?low:(value>high?high:value); }
	Ground = function(pos,ignore=null)
	{
		local tr={}; VSLU.TraceLine(tr,pos+Vector(0,0,48),pos-Vector(0,0,2048),TRACE_MASK_SHOT,ignore);
		return tr.hit && !tr.startsolid ? tr.pos+Vector(0,0,3) : null;
	}
	ClearLine = function(a,b,ignore=null)
	{
		local tr={}; VSLU.TraceLine(tr,a,b,TRACE_MASK_SHOT,ignore);
		return !tr.startsolid && (!tr.hit || tr.fraction>=0.98);
	}
	IsLocationValid = function(pos) { return g_FuelDepotChainReaction.ClearLine(pos+Vector(0,0,8),pos+Vector(0,0,140)); }

	MapPath = function() { return "kirin crash/depot_"+VSLU.sMapName+"_points.nut"; }
	SaveMapPoints = function()
	{
		this = ::g_FuelDepotChainReaction;
		local data="// Fuel Depot Chain Reaction: trigger dan lokasi efek map ini.\n[";
		foreach (p in aMapPoints)
		{
			data+="\n{trigger_origin=Vector("+p.trigger_origin.x+","+p.trigger_origin.y+","+p.trigger_origin.z+")";
			data+=",trigger_mins=Vector(-140,-140,-96),trigger_maxs=Vector(140,140,180)";
			data+=",origin=Vector("+p.origin.x+","+p.origin.y+","+p.origin.z+"),angles=QAngle(0,"+p.angles.y+",0)},";
		}
		StringToFile(MapPath(),data+"\n]\n");
	}
	ParseMapPoints = function()
	{
		this = ::g_FuelDepotChainReaction;
		aMapPoints.clear();
		local data=FileToString(MapPath());
		if (data)
		{
			try
			{
				local points=compilestring("return ("+data+"\n)")();
				if (typeof points!="array") throw "Titik auto mesti array";
				foreach (p in points)
				{
					if (aMapPoints.len()>=16) break;
					try
					{
						if ((p.origin-p.trigger_origin).LengthSqr()>3000.0*3000.0) continue;
						local yaw=p.angles.y;
						if (yaw!=yaw) continue;
						aMapPoints.push({trigger_origin=p.trigger_origin,trigger_mins=Vector(-140,-140,-96),
							trigger_maxs=Vector(140,140,180),origin=p.origin,angles=QAngle(0,yaw,0)});
					}
					catch (invalidPoint) { printl("[Fuel Depot Chain Reaction] Titik tidak sah diabaikan"); }
				}
			}
			catch (exception) { printl("[Fuel Depot Chain Reaction] "+exception); }
		}
		else
		{
			// Pindahkan marker v2.2.0 tanpa mengubah fail lama.
			local legacy=FileToString("kirin crash/world_events_"+VSLU.sMapName+".nut");
			if (legacy)
			{
				try
				{
					foreach (p in compilestring("return ("+legacy+"\n)")())
					{
						if (aMapPoints.len()>=16) break;
						if (p.id!="depot") continue;
						if ((p.pos-p.trigger).LengthSqr()>3000.0*3000.0) continue;
						aMapPoints.push({trigger_origin=p.trigger,trigger_mins=Vector(-140,-140,-96),
							trigger_maxs=Vector(140,140,180),origin=p.pos,angles=QAngle(0,p.yaw,0)});
					}
					SaveMapPoints();
				}
				catch (exception) { printl("[Fuel Depot Chain Reaction] Marker lama: "+exception); }
			}
		}
	}
	MarkForPlayer = function(hPlayer,trusted=false)
	{
		this = ::g_FuelDepotChainReaction;
		if (!hPlayer || !hPlayer.IsValid() || (!trusted && !VSLU.Player.IsHost(hPlayer))) return "host";
		if (aMapPoints.len()>=16) return "limit";
		local tr={}; VSLU.Player.TraceLine(hPlayer,tr,2500.0);
		if (!tr.hit || tr.startsolid) return "site";
		local pos=Ground(tr.pos,hPlayer);
		if (pos==null || !IsLocationValid(pos) || (pos-hPlayer.GetOrigin()).LengthSqr()>2500.0*2500.0) return "site";
		local point={trigger_origin=hPlayer.GetOrigin(),trigger_mins=Vector(-140,-140,-96),
			trigger_maxs=Vector(140,140,180),origin=pos,angles=QAngle(0,hPlayer.EyeAngles().y,0)};
		aMapPoints.push(point); SaveMapPoints();
		if (Settings.Allow && Settings.Chance>0 && RandomInt(1,100)<=Settings.Chance &&
			(!("KirinCrashControl" in getroottable()) || KirinCrashControl.CanRunAutoMapEvents())) SpawnTrigger(point,true);
		return "ok";
	}
	ClearMapPoints = function()
	{
		this = ::g_FuelDepotChainReaction;
		aMapPoints.clear(); SaveMapPoints(); ClearTriggers(true);
	}
};

// Ikut precache awal dan pendaftaran plugin yang digunakan tiga fail asal.
if (!("__kirin_depot_early_precache_done" in getroottable()))
{
	::__kirin_depot_early_precache_done <- true;
	g_FuelDepotChainReaction.Precache();
}
VSLU.ScriptPluginsHelper.AddScriptPlugin(g_PluginFuelDepotChainReaction);
