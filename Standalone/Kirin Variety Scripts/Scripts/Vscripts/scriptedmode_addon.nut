///////////////////////////////////////////////////////////////////////////////
// Scriptedmode.nut 
//  this holds the "control logic" for all scriptmodes, and loads up the Mode 
//  and Map specific subscripts thus it has various initialization, 
//  default/override table merging, and a "root" manager class
///////////////////////////////////////////////////////////////////////////////
CnCInit <- ScriptMode_Init;
//=========================================================
// called from C++ when you try and kick off a mode to 
// decide whether scriptmode wants to handle it
//=========================================================
function ScriptMode_Init( modename, mapname )
{
	local bScriptedModeValid = CnCInit( modename, mapname );
	IncludeScript("CnCWeapons");
	if ( !bScriptedModeValid )
	{
		printl( "Enabled ScriptMode for " + modename + " and now Initializing" );
		IncludeScript( mapname + "_" + modename, g_MapScript );
		MergeSessionSpawnTables();
		MergeSessionStateTables();
		SessionState.MapName <- mapname;
		SessionState.ModeName <- modename;
		if ( !( "StartActive" in SessionState ) )
		{
			SessionState.StartActive <- true;
		}
		if ( SessionState.StartActive )
		{
			MergeSessionOptionTables();
		}
		if ( "SanitizeTable" in this )
		{
			SanitizeMap( SanitizeTable );
		}
		if ( "SessionSpawns" in getroottable() )
		{
			EntSpawn_DoIncludes( ::SessionSpawns );
		}
		IncludeScript( "sm_stages", g_MapScript );
		AddToScriptHelp( getroottable() );
		AddToScriptHelp( g_MapScript );
		AddToScriptHelp( g_ModeScript );
		ScriptedPrecache();
		ScriptMode_SystemCall("Precache");
	}
	return true;
}

Eve_SuperTanks_Init <- ScriptMode_Init;
//=========================================================
// called from C++ when you try and kick off a mode to 
// decide whether scriptmode wants to handle it
//=========================================================
function ScriptMode_Init( modename, mapname )
{
	local bScriptedModeValid = Eve_SuperTanks_Init( modename, mapname );
	if ( !bScriptedModeValid )
	{
		printl( "Enabled ScriptMode for " + modename + " and now Initializing" );
		IncludeScript( mapname + "_" + modename, g_MapScript );
		
		MergeSessionSpawnTables();
		MergeSessionStateTables();
		SessionState.MapName <- mapname;
		SessionState.ModeName <- modename;
		if ( !( "StartActive" in SessionState ) )
		{
			SessionState.StartActive <- true;
		}
		if ( SessionState.StartActive )
		{
			MergeSessionOptionTables();
		}
		if ( "SanitizeTable" in this )
		{
			SanitizeMap( SanitizeTable );
		}
		if ( "SessionSpawns" in getroottable() )
		{
			EntSpawn_DoIncludes( ::SessionSpawns );
		}
		IncludeScript( "sm_stages", g_MapScript );
		AddToScriptHelp( getroottable() );
		AddToScriptHelp( g_MapScript );
		AddToScriptHelp( g_ModeScript );
		ScriptedPrecache();
		ScriptMode_SystemCall("Precache");
	}
	return true;
}