//-----------------------------------------------------
// Finale Soldiers - defend
//-----------------------------------------------------
// The "all defend" order: instead of everyone walking onto one point the way
// "all go" does, each soldier is given its OWN firing position, chosen so that
// between them they actually cover the area around the point you aimed at.
//
// This is the only place in the addon that looks for a position rather than
// being handed one, so the whole search lives here and nothing else has to
// know about it. Once a spot has been chosen it is handed to
// SendSoldierToPoint - the same order "<name> go" issues - so the walking,
// the fighting on the way, the stall recovery and the holding afterwards are
// all existing, already-proven behaviour. Nothing new drives a soldier.
//
// Attaches to the cf_soldier_spawner root-table object; calls resolve at call
// time, so include order does not matter (see docs/REFACTOR_MODULE_PLAN.md).

// Tri-state, session-scoped: null = the nav mesh has not been asked yet,
// true = it answered, false = this build has no usable NavMesh binding and the
// traced ring search is used from here on.
//
// It is a cache, not a guard against a missing API being fatal: every nav call
// below is inside the same try/catch regardless. What it buys is not repeating
// a query that has already thrown once per soldier, per order.
cf_soldier_spawner.defend_nav_available <- null;

//-----------------------------------------------------
// Candidate positions
//-----------------------------------------------------

// Every nav area centre within `radius` of the anchor, or null when this build
// does not expose the nav mesh to VScript.
//
// The nav mesh is by far the best source of candidates available: it is the
// map author's own record of every place a bot can stand, it covers rooftops,
// balconies, catwalks and gantries that no ring of traces around a point on
// the ground would ever find, and it exists on every official and custom map
// without this addon knowing anything about the map at all. That is what makes
// "defend" work anywhere rather than only on flat open ground.
//
// It is wrapped because the exact NavMesh binding set is version-sensitive and
// this addon has never used it before. A missing binding must degrade to the
// ring search below, not take the order - or the module - down with it. The
// failure is logged rather than swallowed silently, since "every defend order
// quietly used the fallback" is exactly the kind of thing that must be visible
// in a debug log.
cf_soldier_spawner.CollectDefendNavPoints <- function( anchor, radius )
{
	if ( cf_soldier_spawner.defend_nav_available == false )
		return null;

	local points = [];

	try
	{
		// Documented form: an empty script table is passed in and filled by the
		// engine. foreach over it works whether it comes back keyed by index or
		// as an array.
		local areas = {};
		NavMesh.GetNavAreasInRadius( anchor, radius, areas );

		foreach ( key, area in areas )
		{
			if ( area == null )
				continue;

			local center = area.GetCenter();
			if ( center == null )
				continue;

			points.append( center );
		}
	}
	catch ( error )
	{
		// Deliberately not concatenating the thrown value into the message: a
		// native exception is not guaranteed to be a string, and a failed
		// concatenation inside the handler would throw a second time.
		cf_soldier_spawner.defend_nav_available = false;
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFEND] the nav mesh is not queryable on this build"
			+ " - defend will use the traced ring search instead for the rest of the session." );
		return null;
	}

	cf_soldier_spawner.defend_nav_available = true;
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFEND] nav mesh returned " + points.len()
		+ " areas within " + radius + " units of " + anchor );
	return points;
}

// Fallback candidates: concentric rings of ground-traced points around the
// anchor. Strictly worse than the nav mesh - it only finds standable ground
// that happens to be under a ring point, so a rooftop is reachable only if a
// ring point lands on it - but it needs no engine support beyond TraceLine,
// which this addon already relies on everywhere.
cf_soldier_spawner.CollectDefendRingPoints <- function( anchor, radius )
{
	local points = [ anchor ];
	local fractions = [ 0.35, 0.65, 0.95 ];

	foreach ( fraction in fractions )
	{
		local ringRadius = radius * fraction;
		for ( local slot = 0; slot < cf_soldier_spawner.defend_ring_slots; slot++ )
		{
			// 2*pi written out, matching the codebase's own degrees-to-radians
			// literal in FindHazardEscapePoint - no math constant is assumed.
			local angle = ( slot * 6.2831853 ) / cf_soldier_spawner.defend_ring_slots;
			points.append( Vector( anchor.x + cos( angle ) * ringRadius,
				anchor.y + sin( angle ) * ringRadius,
				anchor.z ) );
		}
	}

	return points;
}

// Turns a raw candidate into a point a soldier can actually stand on, or null.
//
// A nav area centre is already on the floor, so the downward trace only has to
// correct for the small difference between the area plane and the collision
// surface - hence the short search. A ring point carries the ANCHOR's height
// and may be over a lower floor or a drop, so it gets the long one. Both are
// then rejected if there is no standing headroom: a soldier posted inside a
// vent or under a car is exactly the useless position this order exists to
// avoid.
cf_soldier_spawner.GroundDefendCandidate <- function( point, searchDown )
{
	local grounded = cf_soldier_spawner.GroundSpawnPoint( point, searchDown, 32 );
	if ( grounded == null )
		return null;

	if ( cf_soldier_spawner.NeedsCrouchAt( grounded ) )
		return null;

	return grounded;
}

//-----------------------------------------------------
// Scoring
//-----------------------------------------------------

// The points a defending soldier is being asked to watch: the anchor itself
// plus two rings around it, ground-traced so each one sits on real floor an
// infected could actually walk on, and raised to chest height so a line to it
// is a line to a body rather than to the ground in front of one.
//
// A sample that grounds far below or above the anchor is dropped. "Cover this
// area" means the area you aimed at, not the sewer under it or the roof over
// it, and a candidate that could see down a stairwell would otherwise score
// for covering ground nobody asked about.
cf_soldier_spawner.BuildDefendSamples <- function( anchor, radius )
{
	local samples = [ anchor + Vector( 0, 0, cf_soldier_spawner.defend_sample_height ) ];
	local fractions = [ 0.5, 0.92 ];

	foreach ( fraction in fractions )
	{
		local ringRadius = radius * fraction;
		for ( local slot = 0; slot < cf_soldier_spawner.defend_sample_slots; slot++ )
		{
			local angle = ( slot * 6.2831853 ) / cf_soldier_spawner.defend_sample_slots;
			local point = Vector( anchor.x + cos( angle ) * ringRadius,
				anchor.y + sin( angle ) * ringRadius,
				anchor.z );

			local grounded = cf_soldier_spawner.GroundSpawnPoint( point, 512, 96 );
			if ( grounded == null )
				continue;
			if ( fabs( grounded.z - anchor.z ) > cf_soldier_spawner.defend_sample_z_span )
				continue;

			samples.append( grounded + Vector( 0, 0, cf_soldier_spawner.defend_sample_height ) );
		}
	}

	return samples;
}

// What fraction of `samples` this spot can actually shoot at.
//
// TRACE_MASK_SHOT is the mask the combat code already uses to answer "can this
// soldier hit that", so a spot scores for the lanes it could really fire down
// rather than for lines that merely exist geometrically. This is the whole
// point of the order: a position behind a wall, inside a doorway looking at a
// door, or on the wrong side of a container is not a defensive position, and
// coverage is what tells the two apart on a map this addon knows nothing about.
cf_soldier_spawner.MeasureDefendCoverage <- function( spot, samples )
{
	if ( samples.len() == 0 )
		return 0.0;

	local eye = spot + Vector( 0, 0, cf_soldier_spawner.defend_eye_height );
	local visible = 0;

	foreach ( sample in samples )
	{
		local trace =
		{
			start = eye,
			end = sample,
			mask = 1174421507 // TRACE_MASK_SHOT
		};
		TraceLine( trace );

		if ( !cf_soldier_spawner.TraceStoppedOnSomething( trace ) )
			visible++;
	}

	return visible.tofloat() / samples.len();
}

// How much hard cover this spot has immediately around it, as a score from 0
// to 1 - peaking at a corner and falling away in both directions.
//
// Eight short horizontal traces at chest height. Nothing blocked is an open
// field: every lane is a firing lane, in both directions. Everything blocked
// is a cupboard: nothing can reach the soldier and the soldier can reach
// nothing. A corner - two or three blocked sides with the rest open - is the
// position a person would actually pick, and it is what makes a soldier sent
// to a roof end up at the parapet corner rather than standing in the middle of
// the roof or on the open edge.
cf_soldier_spawner.MeasureDefendCover <- function( spot )
{
	local eye = spot + Vector( 0, 0, cf_soldier_spawner.defend_cover_height );
	local blocked = 0;

	for ( local slot = 0; slot < 8; slot++ )
	{
		local angle = ( slot * 6.2831853 ) / 8;
		local trace =
		{
			start = eye,
			end = Vector( eye.x + cos( angle ) * cf_soldier_spawner.defend_cover_probe,
				eye.y + sin( angle ) * cf_soldier_spawner.defend_cover_probe,
				eye.z ),
			mask = 16387
		};
		TraceLine( trace );

		if ( cf_soldier_spawner.TraceStoppedOnSomething( trace ) )
			blocked++;
	}

	local ratio = blocked.tofloat() / 8;
	local distance = fabs( ratio - cf_soldier_spawner.defend_cover_ideal );
	local span = 1.0 - cf_soldier_spawner.defend_cover_ideal;
	if ( cf_soldier_spawner.defend_cover_ideal > span )
		span = cf_soldier_spawner.defend_cover_ideal;

	local score = 1.0 - ( distance / span );
	return ( score < 0.0 ) ? 0.0 : score;
}

// Height above the anchor, as a score from 0 to 1. Deliberately a small weight
// and deliberately not a requirement: high ground is worth something on its
// own - longer sightlines, out of the reach of a mob - but a rooftop that can
// only see the roof is still a bad defensive position, and coverage is what
// says so. Height breaks ties between spots that see the same amount.
cf_soldier_spawner.MeasureDefendHeight <- function( spot, anchor )
{
	local rise = spot.z - anchor.z;
	if ( rise <= 0 )
		return 0.0;

	local score = rise / cf_soldier_spawner.defend_height_reference;
	return ( score > 1.0 ) ? 1.0 : score;
}

// The full score for one candidate: mostly what it can see, then whether it
// has something to stand behind, then how high it is, plus a deliberate dash
// of randomness.
//
// The randomness is there because the same order given twice on the same map
// should not produce the same tableau of soldiers every time, and because two
// soldiers assigned from one ranked list would otherwise take the two spots
// that differ by a rounding error. It is small enough that it can only reorder
// candidates that were already close.
cf_soldier_spawner.ScoreDefendSpot <- function( spot, anchor, samples )
{
	local coverage = cf_soldier_spawner.MeasureDefendCoverage( spot, samples );
	if ( coverage < cf_soldier_spawner.defend_min_coverage )
		return null;

	local score = coverage * cf_soldier_spawner.defend_weight_coverage
		+ cf_soldier_spawner.MeasureDefendCover( spot ) * cf_soldier_spawner.defend_weight_cover
		+ cf_soldier_spawner.MeasureDefendHeight( spot, anchor ) * cf_soldier_spawner.defend_weight_height
		+ RandomFloat( 0.0, 1.0 ) * cf_soldier_spawner.defend_weight_random;

	return { spot = spot, score = score, coverage = coverage };
}

//-----------------------------------------------------
// Choosing the positions
//-----------------------------------------------------

// Thins a candidate list down to the search budget by taking every Nth entry
// from a random starting offset, rather than the first N.
//
// A defend order runs its traces in one frame, so the candidate count has to
// be bounded: the nav mesh can return several hundred areas within 1000 units
// on a dense map. Taking the first N would take whatever order the engine
// happened to return them in - which on a nav mesh means a contiguous patch of
// the map - so the stride is what keeps the survivors spread over the whole
// radius, and the random offset is what stops the same subset being examined
// every time.
cf_soldier_spawner.ThinDefendCandidates <- function( points, budget )
{
	if ( points.len() <= budget )
		return points;

	local stride = points.len() / budget;
	if ( stride < 1 )
		stride = 1;

	local thinned = [];
	local offset = RandomInt( 0, stride - 1 );
	for ( local i = offset; i < points.len() && thinned.len() < budget; i += stride )
		thinned.append( points[i] );

	return thinned;
}

// Ring positions around the anchor, used when the search cannot fill every
// soldier's place - no nav mesh AND no ring point that meets the coverage bar,
// or simply more soldiers than good spots. Identical in form and reasoning to
// SendAllFollowingToPoint's spread: bots stack and shove when several are sent
// to one position.
cf_soldier_spawner.DefendFallbackSpot <- function( anchor, index )
{
	if ( index <= 0 )
		return anchor;

	local angle = ( index * 6.2831853 ) / cf_soldier_spawner.go_order_ring_slots;
	local offset = Vector( anchor.x + cos( angle ) * cf_soldier_spawner.go_order_ring_spacing,
		anchor.y + sin( angle ) * cf_soldier_spawner.go_order_ring_spacing,
		anchor.z );

	local grounded = cf_soldier_spawner.GroundSpawnPoint( offset, 128 );
	return ( grounded != null ) ? grounded : anchor;
}

// Picks `count` positions covering the area within `radius` of `anchor`.
//
// Always returns exactly `count` entries, so the caller never has to deal with
// a short list: any place the search could not fill is padded with the ring
// spread around the anchor, which is what "all go" would have done anyway.
//
// The search runs in two passes on purpose. Coverage is measured with a full
// ring of samples, which is a dozen-plus traces per candidate, and a hundred
// candidates times that is more work than one frame should carry. So every
// candidate is first scored against a cheap subset of the samples, and only
// the best handful are measured properly. A spot that cannot see any of five
// spread-out sample points is not going to win on the full set.
cf_soldier_spawner.PickDefendSpots <- function( anchor, radius, count )
{
	local chosen = [];
	if ( count <= 0 )
		return chosen;

	local raw = cf_soldier_spawner.CollectDefendNavPoints( anchor, radius );
	local fromNav = ( raw != null && raw.len() > 0 );
	if ( !fromNav )
		raw = cf_soldier_spawner.CollectDefendRingPoints( anchor, radius );

	// A nav centre is already on the floor and only needs correcting; a ring
	// point carries the anchor's height and may be over a lower floor entirely.
	local searchDown = fromNav ? 128 : 512;

	local candidates = [];
	foreach ( point in cf_soldier_spawner.ThinDefendCandidates( raw, cf_soldier_spawner.defend_candidate_cap ) )
	{
		if ( point.z - anchor.z > cf_soldier_spawner.defend_candidate_rise )
			continue;
		if ( anchor.z - point.z > cf_soldier_spawner.defend_candidate_drop )
			continue;

		local grounded = cf_soldier_spawner.GroundDefendCandidate( point, searchDown );
		if ( grounded != null )
			candidates.append( grounded );
	}

	local samples = cf_soldier_spawner.BuildDefendSamples( anchor, radius );

	// Cheap pass: every fourth sample, so the subset stays spread across both
	// rings instead of clustering on one side of the anchor.
	local coarse = [];
	for ( local i = 0; i < samples.len(); i += 4 )
		coarse.append( samples[i] );

	local shortlist = [];
	foreach ( candidate in candidates )
		shortlist.append( { spot = candidate, score = cf_soldier_spawner.MeasureDefendCoverage( candidate, coarse ) } );

	shortlist.sort( function ( a, b ) { return ( a.score < b.score ) ? 1 : ( ( a.score > b.score ) ? -1 : 0 ); } );

	local scored = [];
	foreach ( index, entry in shortlist )
	{
		if ( index >= cf_soldier_spawner.defend_finalists )
			break;

		local result = cf_soldier_spawner.ScoreDefendSpot( entry.spot, anchor, samples );
		if ( result != null )
			scored.append( result );
	}

	scored.sort( function ( a, b ) { return ( a.score < b.score ) ? 1 : ( ( a.score > b.score ) ? -1 : 0 ); } );

	// Hand out the best spots, keeping the squad apart. A soldier is only
	// pushed down the list by another soldier already standing too close - not
	// by a low score - so a two-man squad still gets the two best positions
	// unless they are the same position twice.
	local spacingSqr = cf_soldier_spawner.defend_spread_min * cf_soldier_spawner.defend_spread_min;
	local taken = [];
	foreach ( entry in scored )
	{
		if ( taken.len() >= count )
			break;

		local clear = true;
		foreach ( already in taken )
		{
			local delta = entry.spot - already;
			if ( delta.LengthSqr() < spacingSqr )
			{
				clear = false;
				break;
			}
		}

		if ( clear )
			taken.append( entry.spot );
	}

	// Still short: a small map, a tight radius, or a squad bigger than the
	// number of distinct good positions. Relax the spacing before falling back
	// to the ring - a second-best real position beats a spot on the anchor.
	if ( taken.len() < count )
	{
		foreach ( entry in scored )
		{
			if ( taken.len() >= count )
				break;

			// Compared by distance, not by ==: two Vectors holding the same
			// numbers are still two objects, and identity is not what is being
			// asked here anyway.
			local duplicate = false;
			foreach ( already in taken )
			{
				if ( ( entry.spot - already ).LengthSqr() < 1.0 )
				{
					duplicate = true;
					break;
				}
			}

			if ( !duplicate )
				taken.append( entry.spot );
		}
	}

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFEND] search: source=" + ( fromNav ? "nav" : "ring" )
		+ " raw=" + raw.len() + " standable=" + candidates.len() + " samples=" + samples.len()
		+ " scored=" + scored.len() + " chosen=" + taken.len() + " wanted=" + count );

	for ( local i = 0; i < count; i++ )
		chosen.append( ( i < taken.len() ) ? taken[i] : cf_soldier_spawner.DefendFallbackSpot( anchor, i - taken.len() ) );

	return chosen;
}

//-----------------------------------------------------
// The order itself
//-----------------------------------------------------

// Every soldier currently following `owner`. Same filter FindFollowTarget and
// StopAllFollowingForOwner apply, kept in one place now that a third caller
// needs it.
cf_soldier_spawner.CollectFollowersForOwner <- function( owner )
{
	local followers = [];
	if ( owner == null || !owner.IsValid() )
		return followers;

	local ownerUserId = owner.GetPlayerUserId();
	foreach ( soldier in cf_soldier_spawner.spawned )
	{
		if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
			continue;
		local scope = soldier.GetScriptScope();
		if ( !( "cf_soldier_following" in scope ) || !scope.cf_soldier_following )
			continue;
		if ( !( "cf_soldier_follow_owner" in scope ) || scope.cf_soldier_follow_owner != ownerUserId )
			continue;
		// A help! reinforcement follows the caller too, but it is not part of
		// the squad: "all go", "all defend" and !cffollowstop must leave it
		// alone, because it is leaving on its own timer regardless.
		if ( ( "cf_soldier_help_temp" in scope ) && scope.cf_soldier_help_temp )
			continue;

		followers.append( soldier );
	}

	return followers;
}

// Turns a soldier to face the area it is defending. Yaw only - a soldier
// stands upright, and pitch off a downhill anchor would tip it.
//
// This is cosmetic on arrival (the guard think and native aiming take over the
// moment anything shows up) but it is the angle a defibrillator revival
// restores the soldier to, so a soldier revived at its post comes back looking
// the right way instead of back down the corridor it walked in from.
cf_soldier_spawner.FaceDefendAnchor <- function( soldier, scope, spot, anchor )
{
	local dx = anchor.x - spot.x;
	local dy = anchor.y - spot.y;
	if ( fabs( dx ) < 0.001 && fabs( dy ) < 0.001 )
		return;

	scope["cf_soldier_hold_angles"] <- QAngle( 0, atan2( dy, dx ) * 57.2957795, 0 );
}

// Sends a squad to defend the area around `anchor`: one chosen position each,
// then the ordinary "<name> go" order to walk there and hold.
//
// Only the first soldier answers out loud, for the same reason "all go" does
// it that way - follow/hold are exempt from the squad-wide voice lock, so six
// soldiers would otherwise acknowledge at once.
cf_soldier_spawner.SendSquadToDefend <- function( owner, soldiers, anchor, radius )
{
	if ( owner == null || !owner.IsValid() || anchor == null || soldiers.len() == 0 )
		return 0;

	local spots = cf_soldier_spawner.PickDefendSpots( anchor, radius, soldiers.len() );
	local sent = 0;

	foreach ( index, soldier in soldiers )
	{
		local spot = spots[index];
		if ( !cf_soldier_spawner.SendSoldierToPoint( soldier, owner, spot, sent == 0 ) )
			continue;

		cf_soldier_spawner.FaceDefendAnchor( soldier, soldier.GetScriptScope(), spot, anchor );
		sent++;
	}

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFEND] order: anchor=" + anchor + " radius=" + radius
		+ " squad=" + soldiers.len() + " sent=" + sent );
	return sent;
}
