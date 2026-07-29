//================================================================
// Guard Cat
// Author : 27182818283
// Version: 1.0.0
// Date   : 2026-07-20
//================================================================

GC_SCANRANGE    <- 600.0
GC_THINK        <- 0.1
GC_DMG_FACTOR   <- 0.5
GC_HOVER_HEIGHT <- 20.0
GC_HOVER_RIGHT  <- 20.0
GC_HOVER_FWD    <- 0.0
GC_SNAP_DIST    <- 500.0
GC_FOLLOW_DIST  <- 100.0

if (!("GC_WEAPON" in getroottable())) GC_WEAPON <- "random"

GC_WEAPONS <- {
  pistol   = { clip=100, interval=0.20, spread=1.7, dmg=2000.0, pellets=1, loadtime=1.5 },
  smg      = { clip=100, interval=0.10, spread=1.6, dmg=2500.0, pellets=1, loadtime=1.5 },
  mp5      = { clip=100, interval=0.10, spread=1.6, dmg=2500.0, pellets=1, loadtime=1.5 },
  silenced = { clip=100, interval=0.10, spread=1.6, dmg=2500.0, pellets=1, loadtime=1.5 },
}

GC_SPECIALS <- {
  heli = {
    mdl = "models/c2m5_helicopter_extraction/c2m5_helicopter.mdl"
    anim = "idle"
    seq = -1
    scale = 0.04
    yaw = -90
    loop_lo = 0.0
    loop_hi = 0.95
    rate = 1.0
  }
}


GC_SND_EMPTY   <- "Default.ClipEmpty_Rifle"
GC_SND_RELOAD  <- "Shotgun.WorldReloadShell"
GC_FIRE_SCRIPT <- "SMG_Silenced.Fire"

if (!("GC_STATE" in getroottable())) GC_STATE <- { bot = null }

function GC_VecLen(v)  { return sqrt(v.x*v.x + v.y*v.y + v.z*v.z) }
function GC_VecNorm(v) {
    local l = GC_VecLen(v)
    if (l < 0.0001) return Vector(0,0,0)
    return Vector(v.x/l, v.y/l, v.z/l)
}
GC_TRACE_MASK <- 1174421507
GC_DMG_TYPE   <- 2

GC_HURT <- { ent = null }
function GC_HurtFallback(target, owner, dmg) {
    if (GC_HURT.ent == null || !GC_HURT.ent.IsValid()) {
        GC_HURT.ent = SpawnEntityFromTable("point_hurt",
            { targetname = "gc_hurt_util", Damage = "10", DamageType = "2" })
        if (GC_HURT.ent == null) return
    }
    local tname = "gc_tgt_" + target.entindex()
    target.__KeyValueFromString("targetname", tname)
    GC_HURT.ent.__KeyValueFromString("DamageTarget", tname)
    GC_HURT.ent.__KeyValueFromString("Damage", dmg.tostring())
    DoEntFire("gc_hurt_util", "Hurt", "", 0.0, owner, null)
}

function GC_ApplyDamage(target, owner, dmg) {
    if (target.GetClassname() == "player"
        && NetProps.GetPropInt(target, "m_iTeamNum") == 2) return
    try {
        target.TakeDamage(dmg, GC_DMG_TYPE, owner)
    } catch (e) {
        GC_HurtFallback(target, owner, dmg)
    }
}

function GC_CanSee(from, to, ignoreEnt, target) {
    local tr = { start = from, end = to, ignore = ignoreEnt, mask = GC_TRACE_MASK }
    TraceLine(tr)
    if (!tr.hit) return true
    return tr.enthit == target
}
function GC_Alive(p) {
    return p != null && p.IsValid() && !p.IsDead() && !p.IsDying()
}

function GC_AnchorOf(owner) {
    local eyeP = owner.EyePosition()
    local yawR = 0.0
    try { yawR = owner.EyeAngles().y * 0.017453293 } catch (e) {}
    local fwd = Vector(cos(yawR), sin(yawR), 0)
    local right = Vector(sin(yawR), -cos(yawR), 0)
    return Vector(
        eyeP.x + fwd.x * GC_HOVER_FWD + right.x * GC_HOVER_RIGHT,
        eyeP.y + fwd.y * GC_HOVER_FWD + right.y * GC_HOVER_RIGHT,
        eyeP.z + GC_HOVER_HEIGHT)
}

function GC_FindOwner() {
    local host = null
    try { host = GetListenServerHost() } catch (e) { host = null }
    if (GC_Alive(host)) return host
    local p = null
    while (p = Entities.FindByClassname(p, "player")) {
        if (GC_Alive(p) && NetProps.GetPropInt(p, "m_iTeamNum") == 2) return p
    }
    return null
}

function GC_FindTarget(botPos, bot) {
    local best = null
    local bestDist = GC_SCANRANGE
    local p = null
    while (p = Entities.FindByClassname(p, "player")) {
        if (!GC_Alive(p)) continue
        if (NetProps.GetPropInt(p, "m_iTeamNum") != 3) continue
        local tpos = p.EyePosition()
        local d = GC_VecLen(tpos - botPos)
        if (d < bestDist && GC_CanSee(botPos, tpos, bot, p)) { best = p; bestDist = d }
    }
    foreach (cls in ["infected", "witch"]) {
        local e = null
        while (e = Entities.FindByClassnameWithin(e, cls, botPos, GC_SCANRANGE)) {
            if (!e.IsValid()) continue
            if (e.GetHealth() <= 0) continue
            local o = e.GetOrigin()
            local tpos = Vector(o.x, o.y, o.z + 40.0)
            local d = GC_VecLen(tpos - botPos)
            if (d < bestDist && GC_CanSee(botPos, tpos, bot, e)) { best = e; bestDist = d }
        }
    }
    return best
}

function GC_AimPointOf(target) {
    local o = target.GetOrigin()
    if (target.GetClassname() == "player") {
        local e = target.EyePosition()
        return Vector(o.x*0.4+e.x*0.6, o.y*0.4+e.y*0.6, o.z*0.4+e.z*0.6)
    }
    return Vector(o.x, o.y, o.z + 40.0)
}

if (!("GC_TRACER_MODE" in getroottable())) GC_TRACER_MODE <- "a"
GC_TRACER_LIFE      <- 0.15
GC_TRACER_POOL_SIZE <- 8
GC_FX_A <- "storm_lightning_01_thin"
GC_FX_B <- "weapon_tracers"
GC_ParticlePools <- {}

function GC_PooledParticleTracer(fx, fromPos, toPos) {
    if (!(fx in GC_ParticlePools)) GC_ParticlePools[fx] <- []
    local pool = GC_ParticlePools[fx]
    foreach (slot in pool) {
        if (Time() <= slot.until) continue
        if (!slot.particle.IsValid() || !slot.target.IsValid()) continue
        slot.target.SetOrigin(toPos)
        slot.particle.SetOrigin(fromPos)
        DoEntFire("!self", "Stop", "", 0.0, slot.particle, slot.particle)
        DoEntFire("!self", "Start", "", 0.01, slot.particle, slot.particle)
        DoEntFire("!self", "Stop", "", GC_TRACER_LIFE, slot.particle, slot.particle)
        slot.until = Time() + GC_TRACER_LIFE
        return
    }
    if (pool.len() >= GC_TRACER_POOL_SIZE) return
    local target = SpawnEntityFromTable("info_particle_target", { origin = toPos })
    local particle = SpawnEntityFromTable("info_particle_system", {
        effect_name = fx, origin = fromPos,
        cpoint1 = "#" + target.GetEntityIndex(),
    })
    if (target == null || particle == null) return
    DoEntFire("!self", "Start", "", 0.0, particle, particle)
    DoEntFire("!self", "Stop", "", GC_TRACER_LIFE, particle, particle)
    pool.append({ particle = particle, target = target, until = Time() + GC_TRACER_LIFE })
}

GC_TRACER_COLOR <- "0 255 90"
GC_LASER_NAME   <- "gc_laser_beam"
GC_LASER_TGT    <- "gc_laser_tgt"
GC_LASER_WIDTH  <- 0.6
GC_LaserEnt     <- null
GC_LaserTgtEnt  <- null
function GC_EnsureLaser() {
    if (GC_LaserEnt != null && GC_LaserEnt.IsValid()
        && GC_LaserTgtEnt != null && GC_LaserTgtEnt.IsValid()) return
    GC_LaserTgtEnt = SpawnEntityFromTable("info_target",
        { targetname = GC_LASER_TGT, origin = Vector(0,0,0) })
    GC_LaserEnt = SpawnEntityFromTable("env_laser", {
        targetname = GC_LASER_NAME, origin = Vector(0,0,0),
        rendercolor = GC_TRACER_COLOR, renderamt = "0",
        texture = "sprites/laserbeam.spr", TextureScroll = 0,
        ClipStyle = 2, damage = 0, dissolvetype = 0,
        width = GC_LASER_WIDTH, LaserTarget = GC_LASER_TGT, spawnflags = 0,
    })
}
function GC_LaserTracer(fromPos, toPos) {
    GC_EnsureLaser()
    if (GC_LaserEnt == null || GC_LaserTgtEnt == null) return
    GC_LaserEnt.SetOrigin(fromPos)
    GC_LaserTgtEnt.SetOrigin(toPos)
    EntFire(GC_LASER_NAME, "TurnOn", "", 0.0)
    EntFire(GC_LASER_NAME, "TurnOff", "", GC_TRACER_LIFE)
}

function GC_Tracer(fromPos, toPos) {
    if (GC_TRACER_MODE == "e") { GC_LaserTracer(fromPos, toPos); return }
    GC_PooledParticleTracer((GC_TRACER_MODE == "b") ? GC_FX_B : GC_FX_A, fromPos, toPos)
}

function GC_Think() {
    local sc = self.GetScriptScope()
    local st = sc.gc_state
    local w = st.weapon
    local now = Time()

    local owner = st.owner
    if (!GC_Alive(owner)) {
        GC_STATE.bot = null
        self.Kill()
        return GC_THINK
    }

    local botPos = self.GetOrigin()

    if (GC_SPECIALS.heli.seq >= 0) {
        try {
            if (NetProps.GetPropInt(self, "m_nSequence") != GC_SPECIALS.heli.seq)
                NetProps.SetPropInt(self, "m_nSequence", GC_SPECIALS.heli.seq)
            NetProps.SetPropFloat(self, "m_flPlaybackRate", GC_SPECIALS.heli.rate.tofloat())
            local cyc = NetProps.GetPropFloat(self, "m_flCycle")
            if (cyc > GC_SPECIALS.heli.loop_hi || cyc < GC_SPECIALS.heli.loop_lo)
                NetProps.SetPropFloat(self, "m_flCycle", GC_SPECIALS.heli.loop_lo.tofloat())
        } catch (e) {}
    }

    local anchor = GC_AnchorOf(owner)
    local dist = GC_VecLen(botPos - anchor)
    if (dist > GC_SNAP_DIST) {
        self.SetOrigin(anchor)
        self.SetVelocity(Vector(0, 0, 0))
        botPos = anchor
    } else {
        local gain = 4.0
        local maxspeed = 900.0
        local v = Vector((anchor.x - botPos.x) * gain,
                         (anchor.y - botPos.y) * gain,
                         (anchor.z - botPos.z) * gain)
        local sp = GC_VecLen(v)
        if (sp > maxspeed) {
            local k = maxspeed / sp
            v = Vector(v.x * k, v.y * k, v.z * k)
        }
        self.SetVelocity(v)
    }

    if (st.reloading) {
        if (now - st.reloadStart >= w.loadtime) {
            st.reloading = false
            st.clip = w.clip
            EmitSoundOn(GC_SND_RELOAD, st.owner)
        }
        return GC_THINK
    }

    if (now - st.lastScan > 0.5 || st.target == null || !st.target.IsValid()
        || (st.target.GetClassname() != "player" && st.target.GetHealth() <= 0)
        || (st.target.GetClassname() == "player" && !GC_Alive(st.target))) {
        st.lastScan = now
        st.target = GC_FindTarget(botPos, self)
    }

    if (st.target != null && now - st.lastShot >= w.interval) {
        if (st.clip <= 0) {
            EmitSoundOn(GC_SND_EMPTY, st.owner)
            st.reloading = true
            st.reloadStart = now
            return GC_THINK
        }
        st.clip--
        st.lastShot = now

        local aimP = GC_AimPointOf(st.target)
        local aimDirV = GC_VecNorm(Vector(aimP.x - botPos.x, aimP.y - botPos.y, 0))
        if (GC_SPECIALS.heli.yaw != 0) {
            local rad = GC_SPECIALS.heli.yaw.tofloat() * 0.017453293
            aimDirV = Vector(
                aimDirV.x * cos(rad) - aimDirV.y * sin(rad),
                aimDirV.x * sin(rad) + aimDirV.y * cos(rad),
                0)
        }
        self.SetForwardVector(aimDirV)

        local lastHitPos = null
        for (local i = 0; i < w.pellets; i++) {
            local dir = GC_VecNorm(Vector(
                aimP.x - botPos.x + RandomFloat(-w.spread, w.spread) * 6.0,
                aimP.y - botPos.y + RandomFloat(-w.spread, w.spread) * 6.0,
                aimP.z - botPos.z + RandomFloat(-w.spread, w.spread) * 6.0))
            local endP = botPos + dir * 4096
            local tr = { start = botPos, end = endP, ignore = self, mask = GC_TRACE_MASK }
            TraceLine(tr)
            local hitPos = tr.hit ? tr.pos : endP
            lastHitPos = hitPos
            if (tr.hit && tr.enthit != null && tr.enthit.IsValid()
                && tr.enthit.GetClassname() != "worldspawn") {
                GC_ApplyDamage(tr.enthit, owner, w.dmg * GC_DMG_FACTOR)
            }
        }
        if (lastHitPos != null) GC_Tracer(botPos, lastHitPos)
        EmitSoundOn(GC_FIRE_SCRIPT, owner)
    }

    return GC_THINK
}

function GC_Toggle(requester = null) {
    if (GC_STATE.bot != null && GC_STATE.bot.IsValid()) {
        GC_STATE.bot.Kill()
        GC_STATE.bot = null
        ClientPrint(null, 3, "\x04[GuardCat]\x01 OFF.")
        return
    }
    GC_STATE.bot = null

    local owner = null
    if (requester != null && GC_Alive(requester)
        && NetProps.GetPropInt(requester, "m_iTeamNum") == 2) owner = requester
    if (owner == null) owner = GC_FindOwner()
    if (owner == null) {
        ClientPrint(null, 3, "\x04[GuardCat]\x01 Invalid survivor.")
        return
    }

    local wkey = GC_WEAPON
    if (!(wkey in GC_WEAPONS)) {
        local keys = []
        foreach (k, v in GC_WEAPONS) keys.append(k)
        wkey = keys[RandomInt(0, keys.len() - 1)]
    }
    local w = GC_WEAPONS[wkey]

    local s = GC_SPECIALS.heli
    local mdl = s.mdl
    local mscale = s.scale.tofloat()

    local spawnP = GC_AnchorOf(owner)
    PrecacheEntityFromTable({ classname = "prop_dynamic_override", model = mdl })
    local bot = SpawnEntityFromTable("prop_dynamic_override", {
        origin = spawnP, model = mdl, solid = "0", disableshadows = "1",
        DefaultAnim = s.anim, RandomAnimation = "0"
    })
    if (bot == null) {
        ClientPrint(null, 3, "\x04[GuardCat]\x01 Deployment failed, model unavailable (" + mdl + ").")
        return
    }
    NetProps.SetPropInt(bot, "movetype", 8)
    if (mscale != 1.0) {
        try { NetProps.SetPropFloat(bot, "m_flModelScale", mscale) } catch (e) {}
    }

    foreach (sname in [GC_FIRE_SCRIPT, GC_SND_EMPTY, GC_SND_RELOAD]) {
        try { bot.PrecacheScriptSound(sname) } catch (e) {}
    }

    bot.ValidateScriptScope()
    local sc = bot.GetScriptScope()
    sc.gc_state <- {
        owner = owner, weapon = w, clip = w.clip,
        lastShot = 0.0, lastScan = 0.0, target = null,
        reloading = false, reloadStart = 0.0,
    }
    sc.GC_Think <- GC_Think
    AddThinkToEnt(bot, "GC_Think")

    GC_STATE.bot = bot
    ClientPrint(null, 3, "\x04[GuardCat]\x01 ON. Armed with " + wkey + ". Repeat command to OFF.")
}

function GC_Trim(s) {
    while (s.len() > 0) {
        local c = s.slice(0, 1)
        if (c == " " || c == "\t" || c == "\n" || c == "\r") s = s.slice(1)
        else break
    }
    while (s.len() > 0) {
        local c = s.slice(s.len() - 1)
        if (c == " " || c == "\t" || c == "\n" || c == "\r") s = s.slice(0, s.len() - 1)
        else break
    }
    return s
}

function GC_HandleCommand(text, speaker) {
    local tokens = split(text, " \t")
    if (tokens.len() == 0) return
    if (tokens[0] != "!gc") return
    local arg = (tokens.len() >= 2) ? tokens[1] : ""

    if (arg == "") {
        GC_Toggle(speaker)
    } else if (arg == "a" || arg == "b" || arg == "e") {
        GC_TRACER_MODE = arg
        ClientPrint(null, 3, "\x04[GuardCat]\x01 Projectile mode: " + arg + ".")
    } else if (arg in GC_WEAPONS || arg == "random") {
        GC_WEAPON = arg
        if (GC_STATE.bot != null && GC_STATE.bot.IsValid()) {
            GC_STATE.bot.Kill()
            GC_STATE.bot = null
        }
        GC_Toggle(speaker)
    } else {
        ClientPrint(null, 3, "\x04[GuardCat]\x01 Invalid command. Options: pistol / smg / mp5 / silenced / random, Projectile: a / b / e.")
    }
}

function GC_OnIntercept(msg, speaker) {
    local text = msg
    if (speaker != null && speaker.IsValid()) {
        try {
            local name = speaker.GetPlayerName()
            local at = msg.find(name)
            if (at != null) {
                local colon = msg.find(":", at + name.len())
                if (colon != null) text = msg.slice(colon + 1)
            }
        } catch (e) {}
    }
    text = GC_Trim(text).tolower()
    GC_HandleCommand(text, speaker)
}

GC_HOOK <- { fn = null }
GC_L4LReported <- false
function GC_EnsureChatHook() {
    local root = getroottable()

    if ("HooksHub" in root) {
        if (!GC_L4LReported) {
            GC_L4LReported = true
            printl("[GuardCat] L4L detected.")
        }
        if (GC_HOOK.fn != null) {
            local k = ::HooksHub.GetInterceptChatByFunc(GC_HOOK.fn)
            if (k != null && k != "FS") ::HooksHub.RemoveInterceptChat(k)
            GC_HOOK.fn = null
        }
        if (!::HooksHub.HasInterceptChat("FS")) {
            ::HooksHub.SetInterceptChat("FS", GC_OnIntercept)
        }
        return
    }

    if (!("g_ModeScript" in root)) return
    if (!GC_L4LReported) {
        GC_L4LReported = true
        printl("[GuardCat] L4L not found, using standalone mode.")
    }
    local cur = ("InterceptChat" in g_ModeScript) ? g_ModeScript.InterceptChat : null
    if (cur != null && GC_HOOK.fn != null && cur == GC_HOOK.fn) return

    local prev = cur
    local chained = function(msg, speaker) {
        if (prev != null) { try { prev(msg, speaker) } catch (e) {} }
        GC_OnIntercept(msg, speaker)
    }
    g_ModeScript.InterceptChat <- chained
    GC_HOOK.fn = chained
}

GC_HB <- { gen = 0 }
function GC_HeartbeatTick(gen) {
    if (gen != GC_HB.gen) return
    EntFire("worldspawn", "RunScriptCode", "GC_HeartbeatTick(" + gen + ")", 3.0)
    try { GC_EnsureChatHook() } catch (e) {}
}
function GC_StartHeartbeat() {
    GC_HB.gen++
    GC_HeartbeatTick(GC_HB.gen)
}
GC_StartHeartbeat()

GC_ReArmEvents <- {
    OnGameEvent_round_start = function(params) { GC_StartHeartbeat() }
    OnGameEvent_round_end = function(params) { GC_StartHeartbeat() }
    OnGameEvent_finale_win = function(params) { GC_StartHeartbeat() }
    OnGameEvent_mission_lost = function(params) { GC_StartHeartbeat() }
    OnGameEvent_map_transition = function(params) { GC_StartHeartbeat() }
}
__CollectGameEventCallbacks(GC_ReArmEvents)
