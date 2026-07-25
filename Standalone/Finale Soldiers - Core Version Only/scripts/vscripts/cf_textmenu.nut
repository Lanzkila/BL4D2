//-----------------------------------------------------
// Finale Soldiers - Text Menu (Feature 3)
//-----------------------------------------------------
// A self-contained on-screen menu, no shared client-content files
// involved (unlike the native show_menu/clientmenu.txt approach tried
// earlier, which collided head-on with Admin Menu 2.0's own
// clientmenu.txt - only one addon's copy of that single global file can
// ever be mounted at a time). This version is rendered entirely from
// server-side VScript via VSLib.HUD.Item (bundled under cf_vslib/, see
// that folder's shim.nut for what is and isn't included and why) using
// the same native scripted-HUD-panel primitives (HUDSetLayout/HUDPlace)
// every approach so far has used - there is nothing here for another
// addon's own content to collide with.
//
// Selection is driven by pressing the physical number key for an option
// (1-9, 0), not by mouse click. Number keys are not part of the button
// bitmask VScript can read at all (GetButtonMask() only exposes
// movement/attack/etc - weapon-slot keys are invisible to the server as
// raw presses), so while the menu is open, this addon temporarily
// rebinds 1-9/0 on the player's own client to "say_team <N>" (pushed via
// a point_clientcommand entity) - pressing a number silently sends it to
// team chat instantly, no chat box needed, and this addon's own
// player_say handling (already proven solid by every other !cf...
// command) picks it up exactly like a typed chat command would. Keys are
// restored to normal weapon-slot selection the moment the menu closes.
//
// Known, accepted tradeoff: say_team is a real chat command, so pressing
// a number does visibly post it in team chat (to the player themselves
// and any human teammates) - there is no way to suppress that broadcast
// from script, since the engine sends it before this addon's player_say
// listener ever sees it. A GetButtonMask()-based redesign (W/S/E/R,
// silent, no chat at all) was tried and worked, but the user specifically
// wants literal number-key selection over a chat-print-free alternative.
// Genuinely no better option exists for real number-key input without
// SourceMod: GetButtonMask() cannot see digit keys at all, and
// Convars.GetClientConvarValue() only reads pre-existing engine convars
// flagged FCVAR_USERINFO, not a custom server-defined signal, without
// shipping client-side content.
//
// !cfmenu (or console cf_menu) opens it. It's a single shared on-screen
// panel (a real limitation of this native HUD system, not a design
// choice - confirmed by VSLib's own doc comment on its Menu class:
// "Panel displays for all users... but is navigated by a single
// person"), so only one player drives it at a time; a second !cfmenu
// while one is open politely declines and names who has it.

IncludeScript( "cf_vslib/shim" );
IncludeScript( "cf_vslib/timer" );
IncludeScript( "cf_vslib/hud" );

if ( !( "cf_textmenu" in getroottable() ) )
	::cf_textmenu <- null;

::cf_textmenu =
{
	item = null,
	hud_loaded = false,
	active_userid = null,
	state = {},   // userid -> { menu = "main", page = 0, pages = {} }
	pcc_name = "cf_textmenu_pcc",
	// Fixed Source-style navigation slots: seven ordinary actions per page,
	// then 8=Back, 9=Next, and 0=Exit. Keeping these out of MENUS prevents
	// action counts from shifting the navigation keys between submenus.
	PAGE_SIZE = 7,
	// True only while THIS menu turned ShowMarks on for convenience while
	// placing AutoSpawn/FinaleSpawn marks (see Select's menu-navigation
	// branch) - never set when the player had already turned it on
	// themselves (via Settings or !cfshowmarks) before entering those
	// submenus, so closing the menu never fights an independent choice the
	// player made on their own. Single flag, not per-userid, matching every
	// other piece of this menu's state (active_userid/item) - only one
	// player ever drives the shared panel at a time.
	showmarks_auto_enabled = false,

	// Labels/titles are kept deliberately short - the native scripted-HUD
	// text field this renders into has a hard character-length limit
	// (confirmed live: past roughly ~150-160 total characters, the tail of
	// the string is silently truncated - not a bug in this addon's own
	// code, an engine constraint on this specific field). A truncated
	// "Close" entry is worse than just short labels: the player can't see
	// how to close the menu at all, so keep every menu's rendered text
	// well under that limit with real margin.
	MENUS =
	{
		main =
		{
			title = "Finale Soldiers",
			items =
			[
				{ label = "Spawn", action = "menu:spawn" },
				{ label = "AutoSpawn", action = "menu:auto_marks" },
				{ label = "FinaleSpawn", action = "menu:finale_marks" },
				{ label = "Remove", action = "menu:remove" },
				{ label = "Vehicle", action = "menu:vehicle_spot" },
				{ label = "Run/Toggle", action = "menu:run_spawns" },
				{ label = "Settings", action = "menu:settings" },
				{ label = "Info", action = "menu:info" }
			]
		},
		// v1.2.8: each entry now opens a per-class weapon-choice submenu
		// (spawn_rifle/spawn_marksman/spawn_shotgun/spawn_special) instead of
		// spawning directly - see those submenus below and SUBMENU_PARENT.
		spawn =
		{
			title = "Spawn Soldier",
			items =
			[
				{ label = "Rifle Class", action = "menu:spawn_rifle" },
				{ label = "Marksman Class", action = "menu:spawn_marksman" },
				{ label = "Shotgun Class", action = "menu:spawn_shotgun" },
				{ label = "Special Class", action = "menu:spawn_special" }
			]
		},
		spawn_rifle =
		{
			title = "Rifle Class Weapon",
			items =
			[
				{ label = "M16", action = "cmd:spawnweapon:rifle|weapon_rifle" },
				{ label = "AK47", action = "cmd:spawnweapon:rifle|weapon_rifle_ak47" },
				{ label = "Desert Rifle", action = "cmd:spawnweapon:rifle|weapon_rifle_desert" },
				{ label = "SG552", action = "cmd:spawnweapon:rifle|weapon_rifle_sg552" },
				{ label = "Random", action = "cmd:spawnweapon:rifle|random" }
			]
		},
		spawn_marksman =
		{
			title = "Marksman Class Weapon",
			items =
			[
				{ label = "Hunting Rifle", action = "cmd:spawnweapon:sniper|weapon_hunting_rifle" },
				{ label = "Military Sniper", action = "cmd:spawnweapon:sniper|weapon_sniper_military" },
				{ label = "Scout", action = "cmd:spawnweapon:sniper|weapon_sniper_scout" },
				{ label = "AWP", action = "cmd:spawnweapon:sniper|weapon_sniper_awp" },
				{ label = "Random", action = "cmd:spawnweapon:sniper|random" }
			]
		},
		spawn_shotgun =
		{
			title = "Shotgun Class Weapon",
			items =
			[
				{ label = "Pump Shotgun", action = "cmd:spawnweapon:shotgun|weapon_pumpshotgun" },
				{ label = "Chrome Shotgun", action = "cmd:spawnweapon:shotgun|weapon_shotgun_chrome" },
				{ label = "Auto Shotgun", action = "cmd:spawnweapon:shotgun|weapon_autoshotgun" },
				{ label = "SPAS-12", action = "cmd:spawnweapon:shotgun|weapon_shotgun_spas" },
				{ label = "Random", action = "cmd:spawnweapon:shotgun|random" }
			]
		},
		spawn_special =
		{
			title = "Special Class Weapon",
			items =
			[
				{ label = "M60", action = "cmd:spawnweapon:mg|weapon_rifle_m60" },
				{ label = "Grenade Launcher", action = "cmd:spawnweapon:mg|weapon_grenade_launcher" },
				{ label = "Random", action = "cmd:spawnweapon:mg|random" }
			]
		},
		// v1.2.8: each entry now opens a per-class weapon-choice submenu
		// (mirroring the Spawn menu above), instead of saving the mark
		// immediately with a random weapon.
		auto_marks =
		{
			title = "AutoSpawn Marks",
			items =
			[
				{ label = "Mark Rifle Class", action = "menu:mark_rifle" },
				{ label = "Mark Marksman Class", action = "menu:mark_marksman" },
				{ label = "Mark Shotgun Class", action = "menu:mark_shotgun" },
				{ label = "Mark Special Class", action = "menu:mark_special" }
			]
		},
		mark_rifle =
		{
			title = "Mark Rifle Class Weapon",
			items =
			[
				{ label = "M16", action = "cmd:markweapon:rifle|weapon_rifle" },
				{ label = "AK47", action = "cmd:markweapon:rifle|weapon_rifle_ak47" },
				{ label = "Desert Rifle", action = "cmd:markweapon:rifle|weapon_rifle_desert" },
				{ label = "SG552", action = "cmd:markweapon:rifle|weapon_rifle_sg552" },
				{ label = "Random", action = "cmd:markweapon:rifle|random" }
			]
		},
		mark_marksman =
		{
			title = "Mark Marksman Class Weapon",
			items =
			[
				{ label = "Hunting Rifle", action = "cmd:markweapon:sniper|weapon_hunting_rifle" },
				{ label = "Military Sniper", action = "cmd:markweapon:sniper|weapon_sniper_military" },
				{ label = "Scout", action = "cmd:markweapon:sniper|weapon_sniper_scout" },
				{ label = "AWP", action = "cmd:markweapon:sniper|weapon_sniper_awp" },
				{ label = "Random", action = "cmd:markweapon:sniper|random" }
			]
		},
		mark_shotgun =
		{
			title = "Mark Shotgun Class Weapon",
			items =
			[
				{ label = "Pump Shotgun", action = "cmd:markweapon:shotgun|weapon_pumpshotgun" },
				{ label = "Chrome Shotgun", action = "cmd:markweapon:shotgun|weapon_shotgun_chrome" },
				{ label = "Auto Shotgun", action = "cmd:markweapon:shotgun|weapon_autoshotgun" },
				{ label = "SPAS-12", action = "cmd:markweapon:shotgun|weapon_shotgun_spas" },
				{ label = "Random", action = "cmd:markweapon:shotgun|random" }
			]
		},
		mark_special =
		{
			title = "Mark Special Class Weapon",
			items =
			[
				{ label = "M60", action = "cmd:markweapon:mg|weapon_rifle_m60" },
				{ label = "Grenade Launcher", action = "cmd:markweapon:mg|weapon_grenade_launcher" },
				{ label = "Random", action = "cmd:markweapon:mg|random" }
			]
		},
		finale_marks =
		{
			title = "FinaleSpawn Marks",
			items =
			[
				{ label = "Mark Rifle Class", action = "menu:markfinale_rifle" },
				{ label = "Mark Marksman Class", action = "menu:markfinale_marksman" },
				{ label = "Mark Shotgun Class", action = "menu:markfinale_shotgun" },
				{ label = "Mark Special Class", action = "menu:markfinale_special" }
			]
		},
		markfinale_rifle =
		{
			title = "Mark Rifle Class Weapon",
			items =
			[
				{ label = "M16", action = "cmd:markweaponfinale:rifle|weapon_rifle" },
				{ label = "AK47", action = "cmd:markweaponfinale:rifle|weapon_rifle_ak47" },
				{ label = "Desert Rifle", action = "cmd:markweaponfinale:rifle|weapon_rifle_desert" },
				{ label = "SG552", action = "cmd:markweaponfinale:rifle|weapon_rifle_sg552" },
				{ label = "Random", action = "cmd:markweaponfinale:rifle|random" }
			]
		},
		markfinale_marksman =
		{
			title = "Mark Marksman Class Weapon",
			items =
			[
				{ label = "Hunting Rifle", action = "cmd:markweaponfinale:sniper|weapon_hunting_rifle" },
				{ label = "Military Sniper", action = "cmd:markweaponfinale:sniper|weapon_sniper_military" },
				{ label = "Scout", action = "cmd:markweaponfinale:sniper|weapon_sniper_scout" },
				{ label = "AWP", action = "cmd:markweaponfinale:sniper|weapon_sniper_awp" },
				{ label = "Random", action = "cmd:markweaponfinale:sniper|random" }
			]
		},
		markfinale_shotgun =
		{
			title = "Mark Shotgun Class Weapon",
			items =
			[
				{ label = "Pump Shotgun", action = "cmd:markweaponfinale:shotgun|weapon_pumpshotgun" },
				{ label = "Chrome Shotgun", action = "cmd:markweaponfinale:shotgun|weapon_shotgun_chrome" },
				{ label = "Auto Shotgun", action = "cmd:markweaponfinale:shotgun|weapon_autoshotgun" },
				{ label = "SPAS-12", action = "cmd:markweaponfinale:shotgun|weapon_shotgun_spas" },
				{ label = "Random", action = "cmd:markweaponfinale:shotgun|random" }
			]
		},
		markfinale_special =
		{
			title = "Mark Special Class Weapon",
			items =
			[
				{ label = "M60", action = "cmd:markweaponfinale:mg|weapon_rifle_m60" },
				{ label = "Grenade Launcher", action = "cmd:markweaponfinale:mg|weapon_grenade_launcher" },
				{ label = "Random", action = "cmd:markweaponfinale:mg|random" }
			]
		},
		remove =
		{
			title = "Remove",
			items =
			[
				{ label = "AutoSpawns", action = "cmd:removesource:auto", confirm = "Remove AutoSpawns?" },
				{ label = "FinaleSpawns", action = "cmd:removesource:finale", confirm = "Remove FinaleSpawns?" },
				{ label = "Delete Aimed", action = "cmd:showmarksdelete" },
				{ label = "Manual Spawns", action = "cmd:removeall", confirm = "Remove Manual Spawns?" },
				{ label = "All", action = "cmd:removeeverything", confirm = "Remove All Soldiers?" }
			]
		},
		vehicle_spot =
		{
			title = "Vehicle Spot",
			items =
			[
				{ label = "Mark Vehicle Spot", action = "cmd:markvehicle" },
				{ label = "Clear Vehicle Spot", action = "cmd:markvehicleclear" }
			]
		},
		run_spawns =
		{
			title = "Run/Toggle Spawns",
			items =
			[
				{ label = "Run AutoSpawn", action = "cmd:autospawn" },
				{ label = "Run FinaleSpawn", action = "cmd:finalespawn" },
				{ label = "AutoSpawn Toggle", action = "cmd:autospawnmute" },
				{ label = "FinaleSpawn Toggle", action = "cmd:finalespawnmute" }
			]
		},
		settings =
		{
			title = "Settings",
			items =
			[
				{ label = "Toggle Ammo", action = "cmd:toggleammo" },
				{ label = "Toggle Mortal", action = "cmd:togglemortal" },
				{ label = "Toggle ShowMarks", action = "cmd:showmarkstoggle" }
			]
		},
		info =
		{
			title = "Info / Help",
			items =
			[
				{ label = "Show Map Info", action = "cmd:info" },
				{ label = "Reprint Welcome", action = "cmd:welcome" },
				{ label = "Full Help", action = "cmd:help" }
			]
		}
	},

	function PrivatePrint( player, message )
	{
		if ( player == null || IsPlayerABot( player ) )
			return;
		ClientPrint( player, 3, "\x04[CF Menu]\x01 " + message );
	},

	function RunCommand( owner, cmd, arg )
	{
		switch ( cmd )
		{
		case "spawn":
			cf_soldier_spawner.SpawnFromOwner( owner, arg );
			break;
		// v1.2.8: per-class weapon-choice submenus encode BOTH the soldier
		// type and the chosen weapon into one arg segment (colon is already
		// used as the primary action-string delimiter by Select's
		// split(action,":"), which only forwards a single arg segment - so
		// "|" is used as a second-level separator here instead). "random"
		// means roll from the pool same as the plain "spawn" command above.
		case "spawnweapon":
		{
			local sub = split( arg, "|" );
			local soldierType = sub[0];
			local weaponChoice = ( sub.len() > 1 ) ? sub[1] : "random";
			cf_soldier_spawner.SpawnFromOwner( owner, soldierType, ( weaponChoice == "random" ) ? null : weaponChoice );
			break;
		}
		case "removeall":
			cf_soldier_spawner.RemoveAll();
			break;
		case "removesource":
		{
			local removed = cf_soldier_spawner.RemoveAllBySource( arg );
			local sourceLabel = ( arg == "auto" ) ? "AutoSpawn" : ( arg == "finale" ? "FinaleSpawn" : arg );
			cf_soldier_spawner.Print( "Removed " + removed + " " + sourceLabel + " soldier(s)." );
			break;
		}
		case "removeeverything":
		{
			local removedManual = cf_soldier_spawner.RemoveAllBySource( "manual" );
			local removedAuto = cf_soldier_spawner.RemoveAllBySource( "auto" );
			local removedFinale = cf_soldier_spawner.RemoveAllBySource( "finale" );
			cf_soldier_spawner.Print( "Removed " + ( removedManual + removedAuto + removedFinale ) + " soldier(s) total (all sources)." );
			break;
		}
		case "toggleammo":
			cf_soldier_spawner.ToggleAmmoMode();
			break;
		case "mark":
			cf_autospawn.Mark( owner, arg );
			break;
		case "markfinale":
			cf_autospawn.Mark( owner, arg, true );
			break;
		// v1.2.8: same "type|weapon" encoding as "spawnweapon" above - see
		// its comment for why "|" is used instead of a 3rd ":" segment.
		case "markweapon":
		{
			local sub = split( arg, "|" );
			local soldierType = sub[0];
			local weaponChoice = ( sub.len() > 1 ) ? sub[1] : "random";
			cf_autospawn.Mark( owner, soldierType, false, ( weaponChoice == "random" ) ? null : weaponChoice );
			break;
		}
		case "markweaponfinale":
		{
			local sub = split( arg, "|" );
			local soldierType = sub[0];
			local weaponChoice = ( sub.len() > 1 ) ? sub[1] : "random";
			cf_autospawn.Mark( owner, soldierType, true, ( weaponChoice == "random" ) ? null : weaponChoice );
			break;
		}
		case "marklist":
			cf_autospawn.ListMarks();
			break;
		case "markremove":
			cf_autospawn.RemoveNearestMark( owner );
			break;
		case "markclear":
			cf_autospawn.ClearMarks();
			break;
		case "markvehicle":
			cf_autospawn.MarkVehicleAnchor( owner );
			break;
		case "markvehicleclear":
			cf_autospawn.ClearVehicleAnchor();
			break;
		case "autospawn":
			cf_autospawn.SpawnSaved();
			break;
		case "finalespawn":
			cf_autospawn.finale_spawned = false;
			cf_autospawn.SpawnFinaleSaved();
			break;
		case "autospawnmute":
		{
			local mapName = cf_autospawn.MapName();
			local enabled = cf_autospawn.IsFeatureEnabledForMap( "autospawn", mapName );
			cf_autospawn.SetFeatureEnabledForMap( "autospawn", mapName, !enabled );
			cf_soldier_spawner.Print( "AutoSpawn " + ( !enabled ? "enabled" : "disabled" ) + " for " + mapName + "." );
			break;
		}
		case "finalespawnmute":
		{
			local mapName = cf_autospawn.MapName();
			local enabled = cf_autospawn.IsFeatureEnabledForMap( "finalespawn", mapName );
			cf_autospawn.SetFeatureEnabledForMap( "finalespawn", mapName, !enabled );
			cf_soldier_spawner.Print( "FinaleSpawn " + ( !enabled ? "enabled" : "disabled" ) + " for " + mapName + "." );
			break;
		}
		case "togglemortal":
			cf_soldier_spawner.ToggleMortalMode();
			break;
		case "showmarkstoggle":
			cf_showmarks.Toggle( owner );
			break;
		case "showmarksdelete":
			cf_showmarks.DeleteAimed( owner );
			break;
		case "info":
			cf_autospawn.ShowInfo();
			break;
		case "welcome":
			cf_soldier_spawner.ShowWelcomeMessage();
			break;
		case "help":
			cf_soldier_spawner.Print( cf_autospawn.HELP_TEXT );
			break;
		}
	},

	// Every top-level submenu's "Back" returns straight to "main" (the menu
	// tree was flat - main -> one submenu deep - until v1.2.8). The new
	// per-class weapon-choice submenus nest one level deeper (main -> spawn
	// -> spawn_rifle etc.), so their "Back" should return to "spawn"
	// instead of skipping past it to main - this table is the one place
	// that exception is declared, rather than building a general breadcrumb
	// stack for what is still, everywhere else, a 2-level menu.
	SUBMENU_PARENT =
	{
		spawn_rifle = "spawn",
		spawn_marksman = "spawn",
		spawn_shotgun = "spawn",
		spawn_special = "spawn",
		mark_rifle = "auto_marks",
		mark_marksman = "auto_marks",
		mark_shotgun = "auto_marks",
		mark_special = "auto_marks",
		markfinale_rifle = "finale_marks",
		markfinale_marksman = "finale_marks",
		markfinale_shotgun = "finale_marks",
		markfinale_special = "finale_marks"
	},

	// Only ordinary actions are returned here. Navigation is rendered and
	// selected through fixed keys instead: 8=Back, 9=Next, 0=Exit.
	// "confirm" is synthetic (not a MENUS entry); Yes/No remain keys 1/2,
	// while fixed Back and Exit still work on that screen.
	function BuildDisplayItems( menuName )
	{
		if ( menuName == "confirm" )
			return [
				{ label = "Yes", action = "confirm_yes" },
				{ label = "No", action = "confirm_no" }
			];

		return clone cf_textmenu.MENUS[ menuName ].items;
	},

	// g_ModeScript's readiness at mapspawn.nut's IncludeScript time is
	// unconfirmed for this project, so the Item's creation (which touches
	// g_ModeScript immediately, via AttachTo) is deferred to first
	// !cfmenu use rather than assumed at script load.
	function EnsureItem()
	{
		if ( cf_textmenu.item != null )
			return cf_textmenu.item;

		if ( !( "g_ModeScript" in getroottable() ) )
			return null;

		local item = ::VSLib.HUD.Item( "{body}" );
		item.SetValue( "body", function()
		{
			return cf_textmenu.RenderBody();
		} );
		item.AttachTo( g_ModeScript.HUD_MID_BOX );
		item.ChangeHUDNative( 50, 40, 150, 300, 640, 480 );
		item.SetTextPosition( TextAlign.Left );
		item.Hide();

		cf_textmenu.item = item;
		return item;
	},

	// Grows/shrinks the panel to fit the current menu's line count and
	// re-centers it vertically - same math VSLib's own Menu.
	// ResizeHeightByLines() uses, applied directly against the base Item.
	function ResizeToContent( item )
	{
		local lines = split( item.GetString(), "\n" ).len() + 1;
		local baseh = 480.0;
		item.SetHeight( ( ( 22.0 * lines ) / ( 480.0 / baseh ) ) / baseh );
		item.CenterVertical();
	},

	// Live label for a toggle-style item - shows the item's CURRENT STATE,
	// not the action a press would take: "Mortal On" while mortal mode is
	// currently on, "Mortal Off" while it's off (a press flips it). Falls
	// back to the item's plain static label for every non-toggle action. No
	// extra plumbing needed to keep this current - RenderBody() is a live
	// VSLib callback (item.SetValue takes a function, not a static string)
	// that VSLib itself re-invokes on every HUD redraw, so this just reads
	// fresh state on each call and the label updates the instant the toggle
	// is flipped.
	function GetDynamicLabel( item )
	{
		switch ( item.action )
		{
		case "cmd:autospawnmute":
		{
			local on = cf_autospawn.IsFeatureEnabledForMap( "autospawn", cf_autospawn.MapName() );
			return on ? "AutoSpawn On" : "AutoSpawn Off";
		}
		case "cmd:finalespawnmute":
		{
			local on = cf_autospawn.IsFeatureEnabledForMap( "finalespawn", cf_autospawn.MapName() );
			return on ? "FinaleSpawn On" : "FinaleSpawn Off";
		}
		case "cmd:toggleammo":
			return ( cf_soldier_spawner.ammo_mode == "unlimited" ) ? "Unlimited Ammo On" : "Unlimited Ammo Off";
		case "cmd:togglemortal":
			return cf_soldier_spawner.mortal_mode ? "Mortal On" : "Mortal Off";
		case "cmd:showmarkstoggle":
			return cf_showmarks.active ? "ShowMarks On" : "ShowMarks Off";
		}

		return item.label;
	},

	function RenderBody()
	{
		if ( cf_textmenu.active_userid == null || !( cf_textmenu.active_userid in cf_textmenu.state ) )
			return "";

		local owner = GetPlayerFromUserID( cf_textmenu.active_userid.tointeger() );
		if ( owner == null )
			return "";

		local stateEntry = cf_textmenu.state[ cf_textmenu.active_userid ];
		local menuName = stateEntry.menu;
		local page = ( "page" in stateEntry ) ? stateEntry.page : 0;
		local items = cf_textmenu.BuildDisplayItems( menuName );
		local firstItem = page * cf_textmenu.PAGE_SIZE;
		if ( page < 0 || ( firstItem >= items.len() && page > 0 ) )
		{
			page = 0;
			firstItem = 0;
			stateEntry.page <- 0;
		}
		local endItem = firstItem + cf_textmenu.PAGE_SIZE;
		if ( endItem > items.len() )
			endItem = items.len();

		// "confirm" is synthetic (no MENUS entry) - its title is the pending
		// action's own confirmation question, stashed on the player's state
		// when the destructive item was picked (see Select).
		local title;
		if ( menuName == "confirm" )
			title = ( "confirm_title" in stateEntry ) ? stateEntry.confirm_title : "Are you sure?";
		else
			title = cf_textmenu.MENUS[ menuName ].title;

		// Kept short (no decorative dashes, no player-name subtitle, no
		// trailing hint line) - the hint is only in the chat print on
		// open instead, see the length-limit comment on MENUS above.
		local text = title + "\n\n";
		for ( local i = firstItem; i < endItem; i++ )
			text += ( i - firstItem + 1 ) + ". " + cf_textmenu.GetDynamicLabel( items[ i ] ) + "\n";

		// Navigation never consumes ordinary action slots. Back is available
		// on confirmation screens, later pages, and every submenu; Next only
		// appears when another page exists; Exit is always key 0.
		if ( menuName == "confirm" || page > 0 || menuName != "main" )
			text += "8. Back\n";
		if ( endItem < items.len() )
			text += "9. Next\n";
		text += "0. Exit\n";
		return text;
	},

	// point_clientcommand is the standard, native Source engine way for
	// server VScript to push a console command to one specific client.
	// Spawned once and reused rather than spawned-and-immediately-killed
	// per call: a 0-delay input is queued for the entity's next think, so
	// killing it on the same line risks destroying it before that queued
	// input actually fires.
	function EnsurePCC()
	{
		local existing = Entities.FindByName( null, cf_textmenu.pcc_name );
		if ( existing != null && existing.IsValid() )
			return existing;

		return SpawnEntityFromTable( "point_clientcommand", { targetname = cf_textmenu.pcc_name } );
	},

	function PushClientCommand( owner, cmd )
	{
		local pcc = cf_textmenu.EnsurePCC();
		if ( pcc == null )
		{
			cf_soldier_spawner.DebugLog( "[CF Menu][DEBUG] Could not create point_clientcommand." );
			return;
		}

		// EntFireByHandle does not exist in this VScript build (confirmed
		// live). EntFire()'s documented signature takes an optional
		// activator entity as a 5th argument, targeting the persistent
		// point_clientcommand entity by name - falls back to pcc.Input()
		// (the method VSLib's own, admittedly-buggy ClientCommand used)
		// if that also turns out unsupported.
		try
		{
			EntFire( cf_textmenu.pcc_name, "Command", cmd, 0, owner );
		}
		catch ( error )
		{
			cf_soldier_spawner.DebugLog( "[CF Menu][DEBUG] EntFire with activator failed (" + error + ") - falling back to pcc.Input()." );
			pcc.Input( "Command", cmd, 0, owner );
		}
	},

	// Rebinds 1-9/0 to silently say_team their own number while the menu
	// is open, so pressing a number key selects instantly with no chat
	// box needed - restored to normal weapon-slot selection on close.
	function BindMenuKeys( owner )
	{
		local cmd = "";
		for ( local i = 1; i <= 9; i++ )
			cmd += "bind " + i + " \"say_team " + i + "\";";
		cmd += "bind 0 \"say_team 0\"";
		cf_textmenu.PushClientCommand( owner, cmd );
	},

	function RestoreMenuKeys( owner )
	{
		local cmd = "";
		for ( local i = 1; i <= 9; i++ )
			cmd += "bind " + i + " \"slot" + i + "\";";
		cmd += "bind 0 \"slot10\"";
		cf_textmenu.PushClientCommand( owner, cmd );
	},

	function Show( owner, userid, menuName )
	{
		local item = cf_textmenu.EnsureItem();
		if ( item == null )
		{
			cf_textmenu.PrivatePrint( owner, "Menu HUD isn't ready yet - try again in a moment." );
			return;
		}

		local wasClosed = ( cf_textmenu.active_userid != userid );
		cf_textmenu.active_userid = userid;
		cf_textmenu.state[ userid ] <- { menu = menuName, page = 0, pages = {} };
		cf_textmenu.ResizeToContent( item );
		item.Show();

		if ( wasClosed )
			cf_textmenu.BindMenuKeys( owner );
	},

	function CloseActive( userid )
	{
		if ( cf_textmenu.active_userid != userid )
			return;

		local owner = GetPlayerFromUserID( userid.tointeger() );
		cf_textmenu.active_userid = null;
		delete cf_textmenu.state[ userid ];
		if ( cf_textmenu.item != null )
			cf_textmenu.item.Hide();

		// Undo the convenience auto-enable from entering AutoSpawn/
		// FinaleSpawn Marks (see Select) - only if THIS menu was the one
		// that turned it on; never touches ShowMarks if the player already
		// had it on independently.
		if ( cf_textmenu.showmarks_auto_enabled )
		{
			cf_showmarks.SetActive( owner, false );
			cf_textmenu.showmarks_auto_enabled = false;
		}

		if ( owner != null )
			cf_textmenu.RestoreMenuKeys( owner );
	},

	function Open( owner, userid )
	{
		if ( cf_textmenu.active_userid != null && cf_textmenu.active_userid != userid )
		{
			local other = GetPlayerFromUserID( cf_textmenu.active_userid.tointeger() );
			cf_textmenu.PrivatePrint( owner, "Menu is in use by " + ( other != null ? other.GetPlayerName() : "another player" ) + " - wait for them to close it." );
			return;
		}

		cf_textmenu.PrivatePrint( owner, "Menu opened - keys 1-7 select, 8 goes Back, 9 goes Next, and 0 exits." );
		cf_textmenu.Show( owner, userid, "main" );
	},

	// Runs a selected option's action, then - for a plain command (not a
	// submenu jump or close) - redraws the same menu, so a player can
	// pick several options in a row (e.g. marking all three soldier
	// types) without retyping !cfmenu each time.
	function Select( owner, userid, index )
	{
		local stateEntry = cf_textmenu.state[ userid ];
		local menuName = stateEntry.menu;
		local page = ( "page" in stateEntry ) ? stateEntry.page : 0;
		local items = cf_textmenu.BuildDisplayItems( menuName );

		// Fixed navigation keys are handled before ordinary item lookup, so
		// menu length can never move Back/Next/Exit to a different number.
		if ( index == 0 )
		{
			cf_textmenu.CloseActive( userid );
			cf_textmenu.PrivatePrint( owner, "Menu closed." );
			return;
		}

		if ( index == 8 )
		{
			if ( menuName == "confirm" )
			{
				stateEntry.menu = ( "return_menu" in stateEntry ) ? stateEntry.return_menu : "main";
				stateEntry.page <- ( "return_page" in stateEntry ) ? stateEntry.return_page : 0;
			}
			else if ( page > 0 )
			{
				stateEntry.page <- page - 1;
			}
			else if ( menuName != "main" )
			{
				local backTarget = ( menuName in cf_textmenu.SUBMENU_PARENT ) ? cf_textmenu.SUBMENU_PARENT[ menuName ] : "main";
				local backPage = 0;
				if ( ( "pages" in stateEntry ) && ( backTarget in stateEntry.pages ) )
					backPage = stateEntry.pages[ backTarget ];
				stateEntry.menu = backTarget;
				stateEntry.page <- backPage;
			}
			else
			{
				cf_textmenu.PrivatePrint( owner, "Already at the first menu page." );
			}

			if ( cf_textmenu.item != null )
				cf_textmenu.ResizeToContent( cf_textmenu.item );
			return;
		}

		if ( index == 9 )
		{
			if ( ( page + 1 ) * cf_textmenu.PAGE_SIZE < items.len() )
				stateEntry.page <- page + 1;
			else
				cf_textmenu.PrivatePrint( owner, "No next page on this menu." );

			if ( cf_textmenu.item != null )
				cf_textmenu.ResizeToContent( cf_textmenu.item );
			return;
		}

		if ( index < 1 || index > cf_textmenu.PAGE_SIZE )
		{
			cf_textmenu.PrivatePrint( owner, "No option " + index + " on this menu." );
			return;
		}

		local itemIndex = page * cf_textmenu.PAGE_SIZE + index - 1;
		if ( itemIndex < 0 || itemIndex >= items.len() )
		{
			cf_textmenu.PrivatePrint( owner, "No option " + index + " on this menu page." );
			return;
		}

		local selected = items[ itemIndex ];
		local action = selected.action;

		// Confirmation gate: an item carrying a "confirm" field (the
		// destructive Remove options) does NOT run on first select - it
		// stashes its real action + question and switches to the synthetic
		// yes/no "confirm" menu, so nothing is deleted without a second,
		// deliberate keypress. Back returns to this exact menu page.
		if ( "confirm" in selected )
		{
			stateEntry.pending_action <- action;
			stateEntry.confirm_title <- selected.confirm;
			stateEntry.return_menu <- menuName;
			stateEntry.return_page <- page;
			stateEntry.menu = "confirm";
			stateEntry.page <- 0;
			if ( cf_textmenu.item != null )
				cf_textmenu.ResizeToContent( cf_textmenu.item );
			return;
		}

		if ( action == "confirm_yes" )
		{
			local pending = ( "pending_action" in stateEntry ) ? stateEntry.pending_action : null;
			stateEntry.menu = ( "return_menu" in stateEntry ) ? stateEntry.return_menu : "main";
			stateEntry.page <- ( "return_page" in stateEntry ) ? stateEntry.return_page : 0;
			if ( pending != null )
			{
				local pparts = split( pending, ":" );
				cf_textmenu.RunCommand( owner, pparts[1], pparts.len() > 2 ? pparts[2] : null );
			}
			if ( cf_textmenu.item != null )
				cf_textmenu.ResizeToContent( cf_textmenu.item );
			return;
		}

		if ( action == "confirm_no" )
		{
			stateEntry.menu = ( "return_menu" in stateEntry ) ? stateEntry.return_menu : "main";
			stateEntry.page <- ( "return_page" in stateEntry ) ? stateEntry.return_page : 0;
			if ( cf_textmenu.item != null )
				cf_textmenu.ResizeToContent( cf_textmenu.item );
			return;
		}

		local parts = split( action, ":" );
		if ( parts[0] == "menu" )
		{
			if ( !( "pages" in stateEntry ) )
				stateEntry.pages <- {};
			stateEntry.pages.rawset( menuName, page );
			stateEntry.menu = parts[1];
			stateEntry.page <- ( parts[1] in stateEntry.pages ) ? stateEntry.pages[ parts[1] ] : 0;

			// Convenience: entering AutoSpawn/FinaleSpawn Marks turns
			// ShowMarks on automatically, so existing marks are visible
			// while placing new ones - no need to separately dig into
			// Settings first. Only flips it on if it wasn't already on
			// (never overwrites an independent choice the player already
			// made), and only remembers doing so via showmarks_auto_enabled
			// when it genuinely was this menu's own doing - see CloseActive,
			// which turns it back off once the whole menu closes.
			if ( ( parts[1] == "auto_marks" || parts[1] == "finale_marks" ) && !cf_showmarks.active )
			{
				cf_showmarks.SetActive( owner, true );
				cf_textmenu.showmarks_auto_enabled = true;
			}

			if ( cf_textmenu.item != null )
				cf_textmenu.ResizeToContent( cf_textmenu.item );
			return;
		}

		cf_textmenu.RunCommand( owner, parts[1], parts.len() > 2 ? parts[2] : null );
		// Stays on the same menu/page - RenderBody() picks up any state
		// changes (e.g. ammo mode) the next time the HUD redraws.
	},

	function IsAllDigits( text )
	{
		if ( text.len() == 0 )
			return false;

		for ( local i = 0; i < text.len(); i++ )
		{
			local c = text[i];
			if ( c < '0' || c > '9' )
				return false;
		}

		return true;
	},

	function HandleChat( owner, userid, text )
	{
		if ( text == "!cfmenu" || text == "/cfmenu" )
		{
			cf_textmenu.Open( owner, userid );
			return;
		}

		if ( cf_textmenu.active_userid != userid || !( userid in cf_textmenu.state ) )
			return;

		if ( text == "close" || text == "exit" )
		{
			cf_textmenu.CloseActive( userid );
			cf_textmenu.PrivatePrint( owner, "Menu closed." );
			return;
		}

		if ( text == "back" )
		{
			cf_textmenu.Select( owner, userid, 8 );
			return;
		}

		if ( text == "next" )
		{
			cf_textmenu.Select( owner, userid, 9 );
			return;
		}

		if ( cf_textmenu.IsAllDigits( text ) )
			cf_textmenu.Select( owner, userid, text.tointeger() );
	},

	events =
	{
		function OnGameEvent_player_say( params )
		{
			if ( !( "userid" in params ) || !( "text" in params ) )
				return;

			local owner = GetPlayerFromUserID( params["userid"] );
			if ( owner == null || !owner.IsSurvivor() )
				return;

			cf_textmenu.HandleChat( owner, params["userid"].tostring(), params["text"].tolower() );
		},

		// A player disconnecting mid-menu shouldn't leave the shared panel
		// stuck open and un-navigable for everyone else.
		function OnGameEvent_player_disconnect( params )
		{
			if ( !( "userid" in params ) )
				return;

			if ( cf_textmenu.active_userid == params["userid"].tostring() )
				cf_textmenu.CloseActive( cf_textmenu.active_userid );
		},

		function OnGameEvent_round_start_post_nav( params )
		{
			if ( cf_textmenu.active_userid != null )
				cf_textmenu.CloseActive( cf_textmenu.active_userid );
		}
	}
}

if ( !( "CFOpenMenu" in getroottable() ) )
	::CFOpenMenu <- null;
::CFOpenMenu = function()
{
	local owner = cf_soldier_spawner.GetSpawnOwner();
	if ( owner == null )
		return;

	cf_textmenu.Open( owner, owner.GetPlayerUserId().tostring() );
}

__CollectEventCallbacks( ::cf_textmenu.events, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener );

cf_soldier_spawner.LogBanner( "textmenu", "Type !cfmenu for the on-screen command menu - 1-7 select, 8 Back, 9 Next, 0 Exit." );
