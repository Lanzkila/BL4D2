::DLighting <- {
  attached = {}
  settings = null

  function readConfig(path) {
    if (FileToString(path)==null) generateConfig(path)
    local out = {};
    foreach(line in split(FileToString(path), "\n")) {
      line = strip(line);
      if (line.len() == 0) continue;
      local colonPos = line.find(":");
      if (colonPos < 0) continue;
      local name = strip(line.slice(0, colonPos));
      local rest = strip(line.slice(colonPos + 1));
      local tbl = {};
      foreach(field in split(rest, ",")) {
        local f = strip(field);
        if (f.len() == 0) continue;
        local eq = f.find("=");
        if (eq < 0) continue;
        local k = strip(f.slice(0, eq));
        local v = strip(f.slice(eq + 1));
        if (v.find("\"")!=null)
          tbl[k] <- v.slice(1, v.len() - 1)
        else if (v.find(".") >= 0) tbl[k] <- v.tofloat()
        else tbl[k] <- v.tointeger()
      }
      out[name] <- tbl;
    }
    return out;
  }

  function generateConfig(path) {
    local cfg = ""
    cfg+="molotov_projectile   : color0=\"255 100 0\", style=6, distance0=500, brightness0=1\n"
    cfg+="spitter_projectile   : color0=\"0 192 0\",   style=0, distance0=500, brightness0=1\n"
    cfg+="inferno              : color0=\"255 100 0\", style=6, distance0=500, brightness0=5, distance=\"inferno\", strength=1000\n"
    cfg+="pipe_bomb_projectile : color0=\"255 0 0\",   style=0, distance0=500, brightness0=5, distance=\"pbblink\", strength=300\n"
    cfg+="fire_cracker_blast   : color0=\"0 255 255\", style=6, distance0=500, brightness0=5, distance=\"inferno\", strength=1000, color=\"rainbow\"\n"
    cfg+="insect_swarm         : color0=\"0 192 0\",   style=0, distance0=500, brightness0=1, distance=\"spit\",    strength=500, color=\"greenred\"\n"
    StringToFile(path, cfg)
  }

  function pbblink(params) {
    local min = Convars.GetFloat("pipe_bomb_beep_min_interval")
    local init = Convars.GetFloat("pipe_bomb_initial_beep_interval")
    local delta = Convars.GetFloat("pipe_bomb_beep_interval_delta")
    function func(time, strength=params.strength, interval_init=init, interval_delta=delta, interval_min=min) {
      local count = 0
      local time0 = 0
      local max = @(a,b) (a>b)?a:b
      while (true) {
        local time1 = time0+max(interval_init-interval_delta*(count++), interval_min)
        if (time < time1) break
        time0 = time1
      }
      return strength-(time-time0)*strength*2
    }
    return func
  }

  function pseudoperlin(seed, time) return (sin(seed*time)+sin(time)+2)/4 // use with range 0.3-0.8

  function inferno(params) {
    local duration = Convars.GetFloat("inferno_flame_lifetime")
    function func(time, strength=params.strength, duration=duration, seed=RandomFloat(0.3,0.8)) {
      local rate = time/duration
      return 6.7 * pow((rate-1),2) * (1+(rate-1)) * (strength + DLighting.pseudoperlin(seed, time*20)*500)
    }
    return func
  }

  function spit(params) {
    function func(time, strength=params.strength, seed=RandomFloat(0.3,0.8)) {
      local rate = time/7 // spit avarage duration is 7 second
      if (rate >= 1) return 0
      return (sqrt(sin(PI*rate))+sin(3*PI*rate)/15)*1.068 * (strength + DLighting.pseudoperlin(seed, time*20)*300)
    }
    return func
  }

  function greenred(params) {
    function func(time, seed=RandomFloat(0.3,0.8)) {
      local rate = DLighting.pseudoperlin(seed, time*10)
      local r = null
      local g = null
      if (rate < 0.5) {
        r = rate*2
        g = 1
      }
      else {
        r = 1
        g = 1-(rate-0.5)*2
      }
      return (r*150).tointeger()+" "+(g*190).tointeger()+" 0"
    }
    return func
  }

  function rainbow(params) {
    function func(time, strength=params.strength, seedr=RandomFloat(0.3,0.8), seedg=RandomFloat(0.3,0.8), seedb=RandomFloat(0.3,0.8)) {
      time *= 15
      local channel = @(seed) (DLighting.pseudoperlin(seed, time)*255).tointeger()
      return channel(seedr)+" "+channel(seedg)+" "+channel(seedb)
    }
    return func
  }

  function illuminate(ent, params) {
    local entid = ent.GetEntityIndex()
    if (entid in attached && attached[entid].IsValid()) return
    local hLight = SpawnEntityFromTable("light_dynamic", {targetname="tl",
      _light = params.color0, distance = params.distance0, style = params.style, brightness = params.brightness0})
    attached[entid] <- hLight
    if(!hLight.ValidateScriptScope()) return
    local graphs = {}
    foreach (input in ["distance","color","brightness"]) if (input in params) graphs[input] <- DLighting[params[input]](params)
    hLight.GetScriptScope()["handle"] <- ent
    hLight.GetScriptScope()["handleid"] <- entid
    hLight.GetScriptScope()["start"] <- Time()
    hLight.GetScriptScope()["params"] <- graphs
    hLight.GetScriptScope()["update"] <- function() {
      if (!handle.IsValid()) {
        delete DLighting.attached[handleid]
        self.Kill()
        return
      }
      local pos = handle.GetOrigin()
      if (self.GetOrigin() != pos) self.SetOrigin(pos)

      local time = Time()
      foreach (input in ["distance","color","brightness"]) if (input in params)
        EntFire("!self", input, graphs[input](time-start).tostring())
      return 0.03
    }
    //DoEntFire("!self", "SetParent", "!activator", 0, ent, hLight)
    AddThinkToEnt(hLight, "update")
  }

  function update() {
    if (settings==null) settings = readConfig("kirin crash/light/projectile.txt")
    foreach (classname, params in settings) {
      local ent = null
      while (ent = Entities.FindByClassname(ent, classname)) illuminate(ent, params)
    }
    return 0.1
  }

  function OnGameEvent_player_spawn(params) {
    if (Entities.FindByName(null, "thinkLight")) return
    local thinkLight = SpawnEntityFromTable("info_target", {targetname="thinkLight"})
    thinkLight.ValidateScriptScope()
    thinkLight.GetScriptScope()["update"] <- @() ::DLighting.update()
    AddThinkToEnt(thinkLight, "update")
  }

  function OnGameEvent_player_say(params) {
    if (params.text.find("!light reload")!=0) return
    settings = null
  }
}

__CollectEventCallbacks(::DLighting, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener)

