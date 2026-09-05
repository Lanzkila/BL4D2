::LightMuzzle <- {
  lastFire = -1
  settings = null
  duration = 0.08
  thinkEnt = null
  light = null
  cycleTimes = {
    "autoshotgun":       0.15,
    "hunting_rifle":     0.25,
    "pistol":            0.175,
    "pistol_magnum":     0.3,
    "pumpshotgun":       0.5,
    "rifle":             0.0875,
    "rifle_ak47":        0.13,
    "rifle_desert":      0.07,
    "rifle_m60":         0.11,
    "rifle_sg552":       0.0825,
    "shotgun_chrome":    0.5,
    "shotgun_spas":      0.15,
    "smg":               0.0625,
    "smg_mp5":           0.075,
    "smg_silenced":      0.0625,
    "sniper_awp":        1.05,
    "sniper_military":   0.25,
    "sniper_scout":      0.9,
  }
  
  function update() {
    if (LightMuzzle.lastFire<0 || Time()-LightMuzzle.lastFire<LightMuzzle.duration) return 0.03
    LightMuzzle.lastFire = -1
    if (LightMuzzle.light) EntFire("lightMuzzle", "TurnOff", "")
    return 0.03
  }

  function generateConfig2(path) {
    local cfg = ""
    cfg+="distance = 500\n"
    cfg+="brightness = 2\n"
    StringToFile(path, cfg)
  }

  function readConfig2(path) {
    if (FileToString(path)==null) generateConfig2(path)
    local results = {}
    foreach (l in split(FileToString(path), "\n")) {
      if (!l) continue
      l = split(l, "=")
      results[strip(l[0])] <- l[1].tointeger()
    }
    return results
  }

  function OnGameEvent_player_spawn(params) {
    if (!thinkEnt) thinkEnt = Entities.FindByName(null, "thinkLightMuzzle")
    if (thinkEnt) return
    thinkEnt = SpawnEntityFromTable("info_target", {targetname="thinkLightMuzzle"})
    thinkEnt.ValidateScriptScope()
    thinkEnt.GetScriptScope()["update"] <- @() ::LightMuzzle.update()
    AddThinkToEnt(thinkEnt, "update")
  }

  function OnGameEvent_round_start_post_nav(params) {
    if (settings==null) settings = readConfig2("kirin crash/light/muzzle.txt")
    light = Entities.FindByName(null, "lightMuzzle")
    if (!light) light = SpawnEntityFromTable("light_dynamic",{
        targetname = "lightMuzzle", _light = "250 150 30",
        distance=settings.distance, style=4, brightness=settings.brightness
      })
    EntFire("lightMuzzle", "TurnOff", "")
  }

  function OnGameEvent_weapon_fire(params) {
    if (!("userid" in params)) return
    if (!("weapon" in params)) return
    if (!(params.weapon in cycleTimes)) return
    if (!light) return
    if (!(params.userid in Shared.survivorsBot)) return
    local player = GetPlayerFromUserID(params.userid)
    light.SetOrigin(player.GetCenter()+(player.EyeAngles().Forward()*50))
    lastFire = Time()
    EntFire("lightMuzzle", "TurnOn", "")
  }
}

__CollectEventCallbacks(::LightMuzzle, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener)
