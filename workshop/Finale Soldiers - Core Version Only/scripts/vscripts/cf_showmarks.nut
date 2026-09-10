//-----------------------------------------------------
// Finale Soldiers ShowMarks
//-----------------------------------------------------
// Debug/placement aid: places a visible color-coded marker prop over every
// saved AutoSpawn/FinaleSpawn mark for the CURRENT map, plus every currently
// alive manually-spawned soldier (!cfrifle/!cfsniper/!cfmg, not a saved
// mark), so marks can be checked/placed without spawning a single soldier.
//
// Commands:
//   !cfshowmarks         - toggle on/off
//   !cfshowmarks on       - force on
//   !cfshowmarks off      - force off
//   !cfdelete             - deletes whatever marker you're aiming at: a saved
//                           AutoSpawn/FinaleSpawn mark (+ its spawned soldier
//                           if any, same as !cfmarkremove) or a live
//                           manually-spawned soldier directly. Meant to pair
//                           with !cfshowmarks - turn markers on, aim, delete -
//                           so a FinaleSpawn point can be pulled before the
//                           real finale ever triggers it, without needing to
//                           walk up close first (!cfmarkremove is proximity-
//                           based, this is aim-based).
//
// Aim-based selection projects each logical candidate's center onto the aim ray
// (eyeOrigin + forward * t) and keeps whichever candidate has the smallest
// perpendicular distance, as a fraction of a tolerance radius that widens
// slightly with distance (a forgiving "cone", not a fixed-radius sphere).
// Candidates behind the player (t < 0) or beyond AIM_MAX_DISTANCE are
// skipped outright. Dot product is computed manually via x/y/z components
// rather than a Vector.Dot() call, since that method's existence on this
// engine build has never been confirmed anywhere in this project (unlike
// the +/- and scalar-* operators and .x/.y/.z fields, all already used
// elsewhere in this codebase).
//
// Rendering follows the server topology. Single-player and listen-server hosts
// retain the original tall local wire boxes and labels. A dedicated server has
// no local client on which those debug overlays can render, so only there the
// module falls back to ordinary networked prop_dynamic entities. The shipped
// striped-barricade model is precached, spawned non-solid, color-modulated, and
// given a matching glow. Green is AutoSpawn, orange FinaleSpawn, blue manual
// soldiers, yellow vehicle anchor.
//
// Synchronizes on a short repeating tick (~0.3s) while active, reusing marker
// entities instead of recreating them. Reads marks with
// forceReload so a hand-edit or a fresh !cfmark/!cfmarkremove shows up on
// the very next tick, no toggle-off/on needed.

if ( !( "cf_showmarks" in getroottable() ) )
	::cf_showmarks <- null;

// A script reload must not strand props whose old handles are about to be
// replaced with a fresh table.
EntFire( "cf_showmarks_networked_marker", "Kill", "", 0 );

::cf_showmarks =
{
	active = false,
	use_networked_fallback = false,
	text_supported = true,
	text_warned = false,
	networked_marker_warned = false,
	networked_sync_logged = false,
	networked_markers = [],

	TICK_INTERVAL = 0.3,
	DRAW_DURATION = 0.4,

	BOX_HALF_WIDTH = 16,
	BOX_HEIGHT = 72,
	LABEL_HEIGHT_OFFSET = 88,

	COLOR_AUTOSPAWN = [ 0, 255, 0 ],
	COLOR_FINALESPAWN = [ 255, 120, 0 ],
	COLOR_MANUALSPAWN = [ 60, 160, 255 ],
	// Walk-from-Vehicle Spawn line only (cf_autospawn.GetVehicleAnchor
	// doesn't exist on the plain Stationary Spawn baseline) - the spot
	// FinaleSpawn soldiers actually spawn at before walking to their post,
	// either !cfmarkvehicle's saved override or the auto-detected boarding
	// trigger floor. Distinct color so it's never confused with a real
	// soldier spawn point.
	COLOR_VEHICLE = [ 255, 255, 0 ],
	MARKER_NAME = "cf_showmarks_networked_marker",
	MARKER_CLASS = "prop_dynamic",
	MARKER_MODEL = "models/props_placeable/striped_barricade.mdl",

	// !cfdelete aim tuning. AIM_BASE_TOLERANCE is the perpendicular-distance
	// radius (units) counted as "aimed at" right next to the player;
	// AIM_CONE_SLOPE widens that radius per unit of distance along the aim
	// ray, so a box further away still isn't unreasonably hard to select.
	AIM_MAX_DISTANCE = 3000,
	AIM_BASE_TOLERANCE = 40,
	AIM_CONE_SLOPE = 0.06,

	function UseNetworkedFallback()
	{
		return !Director.IsSinglePlayerGame() && GetListenServerHost() == null;
	},

	function DrawWireBox( origin, color )
	{
		local hw = cf_showmarks.BOX_HALF_WIDTH;
		local mins = origin + Vector( -hw, -hw, 0 );
		local maxs = origin + Vector( hw, hw, cf_showmarks.BOX_HEIGHT );
		local r = color[0];
		local g = color[1];
		local b = color[2];
		local dur = cf_showmarks.DRAW_DURATION;

		local corners = [
			Vector( mins.x, mins.y, mins.z ), Vector( maxs.x, mins.y, mins.z ),
			Vector( maxs.x, maxs.y, mins.z ), Vector( mins.x, maxs.y, mins.z ),
			Vector( mins.x, mins.y, maxs.z ), Vector( maxs.x, mins.y, maxs.z ),
			Vector( maxs.x, maxs.y, maxs.z ), Vector( mins.x, maxs.y, maxs.z )
		];

		local edges = [
			[0,1],[1,2],[2,3],[3,0],
			[4,5],[5,6],[6,7],[7,4],
			[0,4],[1,5],[2,6],[3,7]
		];

		foreach ( edge in edges )
			DebugDrawLine( corners[ edge[0] ], corners[ edge[1] ], r, g, b, true, dur );
	},

	function DrawLabel( origin, label )
	{
		if ( !cf_showmarks.text_supported )
			return;

		try
		{
			DebugDrawText( origin + Vector( 0, 0, cf_showmarks.LABEL_HEIGHT_OFFSET ), label, false, cf_showmarks.DRAW_DURATION );
		}
		catch ( error )
		{
			cf_showmarks.text_supported = false;
			if ( !cf_showmarks.text_warned )
			{
				cf_showmarks.text_warned = true;
				cf_soldier_spawner.DebugLog( "[CF ShowMarks][DEBUG] DebugDrawText not available on this engine build (" + error + ") - showing boxes only, no floating labels." );
			}
		}
	},

	function DrawLocalMark( wanted )
	{
		cf_showmarks.DrawWireBox( wanted.origin, wanted.color );
		cf_showmarks.DrawLabel( wanted.origin, wanted.label );
	},

	function ColorString( color )
	{
		return color[0] + " " + color[1] + " " + color[2];
	},

	function KillNetworkedMarker( marker )
	{
		if ( marker != null && marker.IsValid() )
			DoEntFire( "!self", "Kill", "", 0, null, marker );
	},

	function CleanupNetworkedMarkers()
	{
		foreach ( entry in cf_showmarks.networked_markers )
			cf_showmarks.KillNetworkedMarker( entry.entity );
		cf_showmarks.networked_markers = [];
	},

	function SpawnNetworkedMarker( origin, color )
	{
		local colorText = cf_showmarks.ColorString( color );
		local marker = SpawnEntityFromTable( cf_showmarks.MARKER_CLASS, {
			targetname = cf_showmarks.MARKER_NAME,
			origin = origin.ToKVString(),
			angles = "0 0 0",
			model = cf_showmarks.MARKER_MODEL,
			solid = 0,
			spawnflags = 256,
			disableshadows = 1,
			disablereceiveshadows = 1,
			fademindist = -1,
			fademaxdist = 0,
			fadescale = 0,
			renderamt = 255,
			rendercolor = colorText,
			rendermode = 1,
			glowstate = 3,
			glowrange = 0,
			glowcolor = colorText
		} );

		if ( marker != null && marker.IsValid() )
		{
			DoEntFire( "!self", "DisableCollision", "", 0, null, marker );
			return marker;
		}

		if ( !cf_showmarks.networked_marker_warned )
		{
			cf_showmarks.networked_marker_warned = true;
			cf_soldier_spawner.DebugLog( "[CF ShowMarks][DEBUG] Could not create networked prop marker." );
		}
		return null;
	},

	function SyncNetworkedMarkers( desired )
	{
		for ( local i = 0; i < desired.len(); i++ )
		{
			local wanted = desired[i];
			local colorKey = cf_showmarks.ColorString( wanted.color );
			local entry = ( i < cf_showmarks.networked_markers.len() ) ? cf_showmarks.networked_markers[i] : null;
			local marker = ( entry != null ) ? entry.entity : null;

			if ( marker == null || !marker.IsValid() || entry.color != colorKey )
			{
				cf_showmarks.KillNetworkedMarker( marker );
				marker = cf_showmarks.SpawnNetworkedMarker( wanted.origin, wanted.color );
				local replacement = { entity = marker, color = colorKey };
				if ( i < cf_showmarks.networked_markers.len() )
					cf_showmarks.networked_markers[i] = replacement;
				else
					cf_showmarks.networked_markers.append( replacement );
			}
			else
			{
				marker.SetOrigin( wanted.origin );
			}
		}

		for ( local i = cf_showmarks.networked_markers.len() - 1; i >= desired.len(); i-- )
		{
			cf_showmarks.KillNetworkedMarker( cf_showmarks.networked_markers[i].entity );
			cf_showmarks.networked_markers.remove( i );
		}

		if ( !cf_showmarks.networked_sync_logged && cf_soldier_spawner.debug_enabled )
		{
			local live = 0;
			foreach ( entry in cf_showmarks.networked_markers )
			{
				if ( entry.entity != null && entry.entity.IsValid() )
					live++;
			}
			cf_showmarks.networked_sync_logged = true;
			cf_soldier_spawner.DebugLog( "[CF ShowMarks][DEBUG] networked props desired=" + desired.len()
				+ " live=" + live + " model=" + cf_showmarks.MARKER_MODEL + "." );
		}
	},

	function Tick()
	{
		if ( !cf_showmarks.active )
			return;

		try
		{
			local desired = [];
			local map = cf_autospawn.MapName();
			local points = cf_autospawn.LoadMarks( map, true );

			foreach ( point in points )
			{
				local isFinale = ( "finale" in point ) && point.finale;
				local color = isFinale ? cf_showmarks.COLOR_FINALESPAWN : cf_showmarks.COLOR_AUTOSPAWN;
				local label = ( isFinale ? "FinaleSpawn" : "AutoSpawn" ) + " (" + point.type + ")";
				desired.append( { origin = point.origin, color = color, label = label } );
			}

			foreach ( soldier in cf_soldier_spawner.spawned )
			{
				if ( soldier == null || !soldier.IsValid() || soldier.IsDead() )
					continue;

				if ( cf_soldier_spawner.GetSoldierSource( soldier ) != "manual" )
					continue;

				local soldierType = "rifle";
				if ( soldier.ValidateScriptScope() )
				{
					local scope = soldier.GetScriptScope();
					if ( "cf_soldier_type" in scope )
						soldierType = scope["cf_soldier_type"];
				}

				desired.append( {
					origin = soldier.GetOrigin(),
					color = cf_showmarks.COLOR_MANUALSPAWN,
					label = "ManualSpawn (" + soldierType + ")"
				} );
			}

			// Walk-from-Vehicle Spawn line only - GetVehicleAnchor doesn't
			// exist on the plain Stationary Spawn baseline, so this checks
			// for it first and skips cleanly (not an error) if absent,
			// keeping this file portable across both.
			if ( "GetVehicleAnchor" in cf_autospawn )
			{
				local vehicleAnchor = cf_autospawn.GetVehicleAnchor();
				if ( vehicleAnchor != null )
				{
					local key = cf_autospawn.CurrentVehicleAnchorKey();
					local overrides = cf_autospawn.LoadVehicleAnchorOverrides();
					local isMarked = ( key != null ) && ( key in overrides );
					local label = "VehicleAnchor" + ( vehicleAnchor.needsCrouch ? " (crouch)" : "" )
						+ ( isMarked ? " (marked)" : " (auto-detected)" );
					desired.append( { origin = vehicleAnchor.origin, color = cf_showmarks.COLOR_VEHICLE, label = label } );
				}
			}

			if ( cf_showmarks.use_networked_fallback )
				cf_showmarks.SyncNetworkedMarkers( desired );
			else
			{
				foreach ( wanted in desired )
					cf_showmarks.DrawLocalMark( wanted );
			}
		}
		catch ( error )
		{
			cf_soldier_spawner.DebugLog( "[CF ShowMarks][DEBUG] Tick ERROR: " + error );
		}

		EntFire( "worldspawn", "RunScriptCode", "cf_showmarks.Tick()", cf_showmarks.TICK_INTERVAL );
	},

	function SetActive( owner, enabled )
	{
		if ( enabled == cf_showmarks.active )
		{
			cf_soldier_spawner.Print( "ShowMarks already " + ( enabled ? "on" : "off" ) + "." );
			return;
		}

		cf_showmarks.active = enabled;

		if ( enabled )
		{
			cf_showmarks.use_networked_fallback = cf_showmarks.UseNetworkedFallback();
			cf_showmarks.text_supported = true;
			cf_showmarks.text_warned = false;
			cf_showmarks.networked_marker_warned = false;
			cf_showmarks.networked_sync_logged = false;
			cf_showmarks.CleanupNetworkedMarkers();
			if ( cf_showmarks.use_networked_fallback )
				cf_soldier_spawner.Print( "ShowMarks ON - dedicated-server fallback uses networked markers: green AutoSpawn, orange FinaleSpawn, blue manual soldiers, yellow vehicle anchor." );
			else
				cf_soldier_spawner.Print( "ShowMarks ON - local host uses tall wire boxes/labels: green AutoSpawn, orange FinaleSpawn, blue manual soldiers, yellow vehicle anchor." );
			cf_showmarks.Tick();
		}
		else
		{
			cf_showmarks.CleanupNetworkedMarkers();
			cf_soldier_spawner.Print( "ShowMarks OFF." );
		}
	},

	function Toggle( owner )
	{
		cf_showmarks.SetActive( owner, !cf_showmarks.active );
	},

	function BoxCenter( origin )
	{
		return origin + Vector( 0, 0, cf_showmarks.BOX_HEIGHT / 2 );
	},

	// Returns a score (0 = dead-center, 1 = right at the tolerance edge) for
	// how well `center` matches the aim ray from eyeOrigin along forward, or
	// null if it's behind the player, past AIM_MAX_DISTANCE, or outside the
	// tolerance cone. Lower score wins when comparing multiple candidates.
	function ScoreAimCandidate( eyeOrigin, forward, center )
	{
		local toCenter = center - eyeOrigin;

		// Manual dot product (x*x + y*y + z*z form) - see file header for why
		// Vector.Dot() isn't used here.
		local t = toCenter.x * forward.x + toCenter.y * forward.y + toCenter.z * forward.z;
		if ( t < 0 || t > cf_showmarks.AIM_MAX_DISTANCE )
			return null;

		local along = forward * t;
		local perp = toCenter - along;
		local perpDist = perp.Length();
		local tolerance = cf_showmarks.AIM_BASE_TOLERANCE + t * cf_showmarks.AIM_CONE_SLOPE;

		if ( perpDist > tolerance )
			return null;

		return perpDist / tolerance;
	},

	// Finds whichever saved mark or live manual soldier the owner is aiming
	// at, picking the single best-scoring candidate across both groups.
	// Returns null if nothing in view is within the aim cone.
	function FindAimedTarget( owner )
	{
		local eyeOrigin = owner.EyePosition();
		local forward = owner.EyeAngles().Forward();

		local best = null;
		local bestScore = null;

		local map = cf_autospawn.MapName();
		local points = cf_autospawn.LoadMarks( map, true );

		for ( local i = 0; i < points.len(); i++ )
		{
			local score = cf_showmarks.ScoreAimCandidate( eyeOrigin, forward, cf_showmarks.BoxCenter( points[i].origin ) );
			if ( score != null && ( bestScore == null || score < bestScore ) )
			{
				bestScore = score;
				best = { kind = "mark", index = i, point = points[i] };
			}
		}

		foreach ( soldier in cf_soldier_spawner.spawned )
		{
			if ( soldier == null || !soldier.IsValid() || soldier.IsDead() )
				continue;

			if ( cf_soldier_spawner.GetSoldierSource( soldier ) != "manual" )
				continue;

			local score = cf_showmarks.ScoreAimCandidate( eyeOrigin, forward, cf_showmarks.BoxCenter( soldier.GetOrigin() ) );
			if ( score != null && ( bestScore == null || score < bestScore ) )
			{
				bestScore = score;
				best = { kind = "manual", soldier = soldier };
			}
		}

		// Walk-from-Vehicle Spawn line only - see the same guard in Tick().
		if ( "GetVehicleAnchor" in cf_autospawn )
		{
			local vehicleAnchor = cf_autospawn.GetVehicleAnchor();
			if ( vehicleAnchor != null )
			{
				local score = cf_showmarks.ScoreAimCandidate( eyeOrigin, forward, cf_showmarks.BoxCenter( vehicleAnchor.origin ) );
				if ( score != null && ( bestScore == null || score < bestScore ) )
				{
					bestScore = score;
					best = { kind = "vehicle" };
				}
			}
		}

		return best;
	},

	// owner is always the player who typed !cfdelete - there is no
	// pick-someone-for-me caller here, unlike the spawn path's Spawn().
	//
	// A dead owner is allowed, for the same reason SpawnFromOwner allows one:
	// FindAimedTarget below traces EyePosition() along EyeAngles().Forward(),
	// and a dead player's eye transform still follows the spectator view. The
	// old guard refused, and reported it as "No living survivor found to aim
	// from." - a message about the team, from a check that only ever looked at
	// one person.
	function DeleteAimed( owner )
	{
		if ( owner == null )
			return;

		if ( !owner.IsSurvivor() )
		{
			cf_soldier_spawner.PrivatePrint( owner, "Only a survivor can use !cfdelete." );
			return;
		}

		local target = cf_showmarks.FindAimedTarget( owner );
		if ( target == null )
		{
			cf_soldier_spawner.Print( "Nothing in view close enough to delete - aim more directly at a box (turn on !cfshowmarks first if it's off)." );
			return;
		}

		if ( target.kind == "vehicle" )
		{
			// ClearVehicleAnchor already prints its own correct message
			// either way (removes a marked override, or reports there was
			// none / already auto-detected) - no extra messaging needed
			// here.
			cf_autospawn.ClearVehicleAnchor();
			return;
		}

		if ( target.kind == "manual" )
		{
			local soldierType = "rifle";
			if ( target.soldier.ValidateScriptScope() )
			{
				local scope = target.soldier.GetScriptScope();
				if ( "cf_soldier_type" in scope )
					soldierType = scope["cf_soldier_type"];
			}

			cf_soldier_spawner.CleanupSoldier( target.soldier );

			for ( local i = 0; i < cf_soldier_spawner.spawned.len(); i++ )
			{
				if ( cf_soldier_spawner.spawned[i] == target.soldier )
				{
					cf_soldier_spawner.spawned.remove( i );
					break;
				}
			}

			cf_soldier_spawner.Print( "Deleted the manually-spawned " + soldierType + " soldier you were aiming at." );
			return;
		}

		// target.kind == "mark"
		local map = cf_autospawn.MapName();
		local points = cf_autospawn.LoadMarks( map, true );
		local point = target.point;
		local isFinale = ( "finale" in point ) && point.finale;

		points.remove( target.index );
		cf_autospawn.SaveMarks( map, points );

		local removedSource = isFinale ? "finale" : "auto";
		local soldierRemoved = cf_soldier_spawner.RemoveNearestSoldierAt( point.origin, 40000, removedSource );

		local label = isFinale ? "FinaleSpawn" : "AutoSpawn";
		local message = "Deleted " + label + " " + point.type + " mark #" + target.index + " you were aiming at";
		message += soldierRemoved ? " and its spawned soldier." : " (no spawned soldier was standing there).";
		message += " " + points.len() + " point(s) left.";
		cf_soldier_spawner.Print( message );
	},

	events =
	{
		function OnGameEvent_player_say( params )
		{
			if ( !( "userid" in params ) || !( "text" in params ) )
				return;

			local owner = GetPlayerFromUserID( params["userid"] );
			local text = params["text"].tolower();
			local parts = split( text, " " );
			local cmd = parts[0];
			local isCommand = cmd == "!cfshowmarks" || cmd == "/cfshowmarks"
				|| cmd == "!cfdelete" || cmd == "/cfdelete";
			if ( !isCommand )
				return;
			if ( !cf_soldier_spawner.HasCommandAccess( owner ) )
				return;

			switch ( cmd )
			{
			case "!cfshowmarks":
			case "/cfshowmarks":
				if ( parts.len() > 1 && ( parts[1] == "off" || parts[1] == "disable" ) )
					cf_showmarks.SetActive( owner, false );
				else if ( parts.len() > 1 && ( parts[1] == "on" || parts[1] == "enable" ) )
					cf_showmarks.SetActive( owner, true );
				else
					cf_showmarks.Toggle( owner );
				break;
			case "!cfdelete":
			case "/cfdelete":
				cf_showmarks.DeleteAimed( owner );
				break;
			}
		}
	}
}

if ( !IsModelPrecached( cf_showmarks.MARKER_MODEL ) )
	PrecacheModel( cf_showmarks.MARKER_MODEL );

__CollectEventCallbacks( ::cf_showmarks.events, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener );

cf_soldier_spawner.LogBanner( "showmarks", "ShowMarks loaded. Commands: !cfshowmarks, !cfshowmarks off/on, !cfdelete." );
