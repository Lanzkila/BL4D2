//-----------------------------------------------------
// Finale Soldiers - minimal VSLib compatibility shim
//-----------------------------------------------------
// hud.nut and timer.nut in this folder are verbatim copies of the real
// VSLib framework's HUD.nut/Timer.nut (from the classic L4D2 Admin Menu
// addon - see CREDITS.txt), trimmed to only the pieces this addon's menu
// actually uses: VSLib.HUD.Item (the base HUD panel class - dynamic text,
// positioning, show/hide) and VSLib.Timers (Item.Hide()/Show() call into
// it unconditionally). VSLib.HUD.Menu and its button-driven click
// handling are deliberately NOT used - this addon's menu is selected by
// typing a number in chat instead, so there is no mouse-click/button-
// polling code left to be buggy.
//
// This file supplies the one thing Item/ParseString itself calls outside
// its own class: Utils.StringReplace. Guarded the same way the real
// VSLib files guard themselves, so this coexists safely if the real
// Admin Menu addon (with the real, fuller Utils) is also installed on the
// same server.

if ( !( "VSLib" in getroottable() ) )
{
	::VSLib <-
	{
		GlobalCache = {}
		GlobalCacheSession = {}
	}
}

if ( !( "Utils" in ::VSLib ) )
	::VSLib.Utils <- {};

// Verbatim from the real VSLib.Utils.StringReplace - the only Utils
// function HUD.Item's text templating (ParseString/GetString) calls.
if ( !( "StringReplace" in ::VSLib.Utils ) )
{
	function VSLib::Utils::StringReplace( string, original, replacement )
	{
		local expression = regexp( original );
		local result = "";
		local position = 0;

		local captures = expression.capture( string );

		while ( captures != null )
		{
			foreach ( i, capture in captures )
			{
				result += string.slice( position, capture.begin );
				result += replacement;
				position = capture.end;
			}

			captures = expression.capture( string, position );
		}

		result += string.slice( position );

		return result;
	}
}

if ( !( "Utils" in getroottable() ) )
	::Utils <- ::VSLib.Utils.weakref();
