// Kirin All compatibility loader.
// Hosted here so only one director_base_addon.nut exists across both VPKs.
IncludeScript("shared", getroottable());
IncludeScript("light_muzzle", getroottable());
IncludeScript("light", getroottable());

if ( !("VSLU" in getroottable()) )
{
    if ( Entities.FindByName(null, "__missing_vslu_think_ent") == null )
    {
        local hThinkEntity = SpawnEntityFromTable("info_target", { targetname = "__missing_vslu_think_ent" });

        if ( hThinkEntity && hThinkEntity.ValidateScriptScope() )
        {
            hThinkEntity.GetScriptScope()["last_think"] <- 0.0;
            hThinkEntity.GetScriptScope()["think_interval"] <- RandomFloat(5.0, 25.0);

            hThinkEntity.GetScriptScope()["Think"] <- function()
            {
                if ( self.GetScriptScope()["last_think"] <= Time() )
                {
                    ClientPrint(null, 3, "\x04" + "[Bridge Destruction] " + "\x03" + "Library of Utils" + "\x04" + " is required for the add-on to work, get it here:");
                    ClientPrint(null, 3, "\x03" + "https://steamcommunity.com/sharedfiles/filedetails/?id=2821408044");

                    self.GetScriptScope()["last_think"] = Time() + self.GetScriptScope()["think_interval"];
                }
            }

            AddThinkToEnt( hThinkEntity, "Think" );
        }
    }

    return;
}

VSLU.ScriptedModeHooks.Enable = true;

IncludeScript( "kirin_crash_control", getroottable() );
IncludeScript( "bridge_destruction", getroottable() );
IncludeScript( "plane_crash", getroottable() );
IncludeScript( "gas_station_explosion", getroottable() );
IncludeScript( "self_propelled_props", getroottable() );

// Kirin Crash bundle: preserve Selfie Camera script path for Kirin Menu detection/integration.
IncludeScript( "selfie_camera", getroottable() );

if ( "__vslu_init_scmp_hooks" in getroottable() )
    ::__vslu_init_scmp_hooks();