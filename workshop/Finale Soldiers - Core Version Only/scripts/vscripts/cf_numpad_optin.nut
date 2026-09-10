//-----------------------------------------------------
// Finale Soldiers - Explicit CFMenu Numpad Opt-In
//-----------------------------------------------------
// L4D2 does not resolve cfg files packed inside an addon VPK through the
// client `exec` command. This module therefore exposes the optional numpad
// mapping through an explicit, confirmed chat command instead.
//
// Nothing here runs when !cfmenu opens. A permitted player must first type
// !cfnumpad, read the warning, then type !cfnumpad confirm within 30 seconds.
// The addon never guesses or writes a restore mapping.

if ( !( "cf_numpad_optin" in getroottable() ) )
	::cf_numpad_optin <- null;

::cf_numpad_optin =
{
	pcc_name = "cf_numpad_optin_clientcommand",
	pending = {},
	CONFIRM_SECONDS = 30.0,
	BINDINGS =
	[
		[ "KP_INS", "say_team 0" ],
		[ "KP_END", "say_team 1" ],
		[ "KP_DOWNARROW", "say_team 2" ],
		[ "KP_PGDN", "say_team 3" ],
		[ "KP_LEFTARROW", "say_team 4" ],
		[ "KP_5", "say_team 5" ],
		[ "KP_RIGHTARROW", "say_team 6" ],
		[ "KP_HOME", "say_team 7" ],
		[ "KP_UPARROW", "say_team 8" ],
		[ "KP_PGUP", "say_team 9" ],
		[ "KP_DEL", "say_team !cfmenu" ]
	],

	function EnsurePCC()
	{
		local existing = Entities.FindByName( null, cf_numpad_optin.pcc_name );
		if ( existing != null && existing.IsValid() )
			return existing;

		return SpawnEntityFromTable( "point_clientcommand", { targetname = cf_numpad_optin.pcc_name } );
	},

	function PushClientCommand( owner, command )
	{
		local pcc = cf_numpad_optin.EnsurePCC();
		if ( pcc == null )
		{
			cf_soldier_spawner.DebugLog( "[CF Numpad][DEBUG] Could not create point_clientcommand." );
			return false;
		}

		try
		{
			EntFire( cf_numpad_optin.pcc_name, "Command", command, 0, owner );
		}
		catch ( error )
		{
			cf_soldier_spawner.DebugLog( "[CF Numpad][DEBUG] EntFire with activator failed (" + error + ") - falling back to pcc.Input()." );
			pcc.Input( "Command", command, 0, owner );
		}

		return true;
	},

	function Apply( owner )
	{
		local command = "";
		foreach ( binding in cf_numpad_optin.BINDINGS )
		{
			if ( command.len() > 0 )
				command += ";";
			command += "bind \"" + binding[0] + "\" \"" + binding[1] + "\"";
		}

		if ( !cf_numpad_optin.PushClientCommand( owner, command ) )
		{
			cf_textmenu.PrivatePrint( owner, "Could not enable the numpad bindings." );
			return;
		}

		cf_textmenu.PrivatePrint( owner, "Numpad controls enabled: decimal opens !cfmenu and 0-9 select. These binds may persist in config.cfg; execute your own binding cfg to restore them." );
	},

	function ClearPending( userid )
	{
		if ( userid in cf_numpad_optin.pending )
			cf_numpad_optin.pending.rawdelete( userid );
	},

	function HandleChat( owner, text )
	{
		local isRequest = ( text == "!cfnumpad" || text == "/cfnumpad" );
		local isConfirm = ( text == "!cfnumpad confirm" || text == "/cfnumpad confirm" );
		if ( !isRequest && !isConfirm )
			return false;

		if ( !cf_soldier_spawner.HasCommandAccess( owner ) )
			return true;

		local userid = owner.GetPlayerUserId().tostring();
		if ( isRequest )
		{
			cf_numpad_optin.pending.rawset( userid, Time() + cf_numpad_optin.CONFIRM_SECONDS );
			cf_textmenu.PrivatePrint( owner, "WARNING: this intentionally overwrites numpad 0-9 and decimal and may persist in config.cfg. Back up your bindings first. Type !cfnumpad confirm within 30 seconds to continue." );
			return true;
		}

		if ( !( userid in cf_numpad_optin.pending ) || cf_numpad_optin.pending[ userid ] < Time() )
		{
			cf_numpad_optin.ClearPending( userid );
			cf_textmenu.PrivatePrint( owner, "Confirmation expired. Type !cfnumpad first to read the warning." );
			return true;
		}

		cf_numpad_optin.ClearPending( userid );
		cf_numpad_optin.Apply( owner );
		return true;
	}
}
