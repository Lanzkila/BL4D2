//-----------------------------------------------------
// Cold Front Soldier Spawner autoload
//-----------------------------------------------------
// This file makes chat commands work without manually running script_execute.
// On Cold Front maps, keep the original campaign director script active too.

switch ( Director.GetMapName() )
{
case "cf_m1_town":
case "cf_m2_mall":
case "cf_m3_evac":
case "cf_m4_outskirts":
case "cf_m5_highway":
	IncludeScript( "cfa_director_base" );
	break;
}

IncludeScript( "cf_soldier_spawner" );
IncludeScript( "cf_autospawn" );
IncludeScript( "cf_showmarks" );
// IncludeScript( "cf_textmenu" );
