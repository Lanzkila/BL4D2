VSLU_ScriptMode_Init <- ScriptMode_Init;

//=========================================================
// called from C++ when you try and kick off a mode to 
// decide whether scriptmode wants to handle it
//=========================================================
function ScriptMode_Init( modename, mapname )
{
	local bScriptedModeValid = true;

	try
	{
		bScriptedModeValid = VSLU_ScriptMode_Init( modename, mapname );
	}
	catch (e)
	{
	}
	
	if ( !bScriptedModeValid )
	{
		printl( "Enabled ScriptMode for " + modename + " and now Initializing" );
		
		IncludeScript( mapname + "_" + modename, g_MapScript );

		// Add to the spawn array
		MergeSessionSpawnTables();
		MergeSessionStateTables();

		SessionState.MapName <- mapname;
		SessionState.ModeName <- modename;

		// If not specified, start active by default
		if ( !( "StartActive" in SessionState ) )
		{
			SessionState.StartActive <- true;
		}

		if ( SessionState.StartActive )
		{
			MergeSessionOptionTables();
		}
		
		// Sanitize the map
		if ( "SanitizeTable" in this )
		{
			SanitizeMap( SanitizeTable );
		}
		
		if ( "SessionSpawns" in getroottable() )
		{
			EntSpawn_DoIncludes( ::SessionSpawns );
		}

		// include all helper stuff before building the help
		IncludeScript( "sm_stages", g_MapScript );

		// check for any scripthelp_<funcname> strings and create help entries for them
		AddToScriptHelp( getroottable() );
		AddToScriptHelp( g_MapScript );
		AddToScriptHelp( g_ModeScript );
		
		// go ahead and call all the precache elements - the MapSpawn table ones then any explicit OnPrecache's
		ScriptedPrecache();
		ScriptMode_SystemCall("Precache");
	}
	
	IncludeScript( "vslu/lib", getroottable() );
	// Susunan include berasingan seperti tiga event asal.
	if ("VSLU" in getroottable())
	{
		if (!("g_TankerRupture" in getroottable()))
		    IncludeScript("tanker_rupture",getroottable());
		if (!("g_VehiclePileup" in getroottable()))
		    IncludeScript("vehicle_pileup",getroottable());
		if (!("g_FallingCargo" in getroottable()))
		    IncludeScript("falling_cargo",getroottable());
		if (!("g_BuildingCollapse" in getroottable()))
		    IncludeScript("building_collapse",getroottable());
		if (!("g_GeneratorOverload" in getroottable()))
		    IncludeScript("generator_overload",getroottable());
		if (!("g_SteamMainBurst" in getroottable()))
		    IncludeScript("steam_main_burst",getroottable());
		if (!("g_GasPipelineRupture" in getroottable()))
		    IncludeScript("gas_pipeline_rupture",getroottable());
		if (!("g_FuelDepotChainReaction" in getroottable()))
		    IncludeScript("fuel_depot_chain_reaction",getroottable());
		if (!("g_Earthquake" in getroottable()))
		    IncludeScript("earthquake",getroottable());
		if (!("g_LightningStorm" in getroottable()))
		    IncludeScript("lightning_storm",getroottable());
		if (!("g_JetAirstrike" in getroottable()))
		    IncludeScript("jet_airstrike",getroottable());
		if (!("g_ToxicSpill" in getroottable()))
		    IncludeScript("toxic_spill",getroottable());
		if (!("KirinCrashBridge" in getroottable()))
		    IncludeScript("kirin_crash_bridge",getroottable());
	}
	
	return true;
}
