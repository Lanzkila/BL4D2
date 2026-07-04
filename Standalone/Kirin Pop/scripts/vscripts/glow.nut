local timer = SpawnEntityFromTable("logic_timer",{RefireTime = 0.01})
timer.ValidateScriptScope()
timer.GetScriptScope()["scope"] <- this
timer.GetScriptScope()["func"] <- function(){
	scope.Glow_OnTick()
}
timer.ConnectOutput("OnTimer", "func")
EntFire("!self","Enable",null,0,timer)

local glowColor = Vector(240, 230, 140)
local hasLeftSaferoom = false

local function ConvertVectorToInt(vector){
	local color = vector.x
	color += 256 * vector.y
	color += 65536 * vector.z
	return color
}

local models = ["models/infected/jockey.mdl"
                "models/infected/hunter.mdl",
                "models/infected/smoker.mdl",
                "models/infected/hulk.mdl",
                "models/infected/boomer.mdl",
                "models/infected/boomette.mdl",
                "models/infected/charger.mdl",
                "models/infected/spitter.mdl",
				"models/infected/witch.mdl",
				"models/infected/witch_bride.mdl"]

function Glow_OnTick(){
    local player = null
    while(player = Entities.FindByClassname(player, "player")){
        foreach(model in models) {
            if (NetProps.GetPropInt(player, "m_lifeState") == 1) {
                NetProps.SetPropInt(player, "m_Glow.m_iGlowType", 0);
                continue;
            }
            if (player.GetModelName() == model) {
                NetProps.SetPropInt(player, "m_Glow.m_iGlowType", 3);
                NetProps.SetPropInt(player, "m_Glow.m_nGlowRange", 99999999);
                NetProps.SetPropInt(player, "m_Glow.m_glowColorOverride", ConvertVectorToInt(glowColor));
            }
        }
    }
    
    local witch = null
    while(witch = Entities.FindByClassname(witch, "witch")){
        if (NetProps.GetPropInt(witch, "m_lifeState") == 1) {
            NetProps.SetPropInt(witch, "m_Glow.m_iGlowType", 0);
            continue;
        }
        NetProps.SetPropInt(witch, "m_Glow.m_iGlowType", 3);
        NetProps.SetPropInt(witch, "m_Glow.m_nGlowRange", 99999999);
        NetProps.SetPropInt(witch, "m_Glow.m_glowColorOverride", ConvertVectorToInt(glowColor));
    }
}
