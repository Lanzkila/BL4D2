// SI bots & CI
printl("Competitive-Bots+ : Apocalypse Edition is modifying special and common infected AI...");
Convars.SetValue("boomer_exposed_time_tolerance", 0)
// Convars.SetValue("boomer_vomit_delay", 0.0)
Convars.SetValue("hunter_pounce_loft_rate", 0.0375)
Convars.SetValue("hunter_pounce_max_loft_angle", 90)
// Convars.SetValue("hunter_pounce_ready_range", 2000)
Convars.SetValue("jockey_pounce_loft_rate", 0.0375)
Convars.SetValue("jockey_pounce_max_loft_angle", 90)
Convars.SetValue("nb_goal_look_ahead_range", 0xffffff)
Convars.SetValue("nb_path_draw_inc", 0xffffff)
Convars.SetValue("nb_path_segment_influence_radius", 0xffffff)
Convars.SetValue("nb_saccade_speed", 4150)
Convars.SetValue("nb_saccade_time", 0)
Convars.SetValue("nb_speed_look_ahead_range", 338)
Convars.SetValue("smoker_escape_range", 750)
// Convars.SetValue("smoker_tongue_delay", 0)
Convars.SetValue("tank_run_spawn_delay", 3)
Convars.SetValue("tank_stasis_time_suicide", 90)
Convars.SetValue("tank_stuck_time_choose_new_target", 0.5)
Convars.SetValue("tank_stuck_visibility_tolerance_choose_new_target", 1.5)
Convars.SetValue("tank_stuck_visibility_tolerance_suicide", 60)
Convars.SetValue("tank_throw_aim_error", 25)
Convars.SetValue("tank_throw_allow_range", 675)
Convars.SetValue("tank_throw_lead_time_factor", 0.13)
Convars.SetValue("tank_throw_loft_rate", 0.016)
Convars.SetValue("tank_throw_max_loft_angle", 90)
Convars.SetValue("tank_visibility_tolerance_suicide", 150)
Convars.SetValue("tongue_dropping_to_ground_time", 0.7)
// Convars.SetValue("z_charge_warmup", 0.5)
// Convars.SetValue("z_female_boomer_spawn_chance", 50)
Convars.SetValue("z_hunter_lunge_pitch", 95)
Convars.SetValue("z_jockey_leap_range", 675)
Convars.SetValue("z_jockey_leap_time", 0.0)
Convars.SetValue("z_jockey_lookahead", 1600)
// Convars.SetValue("z_jockey_min_ledge_distance", 0)
// Convars.SetValue("z_jockey_ride_hazard_scan_distance", 1900)
Convars.SetValue("z_jockey_ride_scan_distance", 3000)
// Convars.SetValue("z_jockey_ride_scan_interval", 1.50)
// Convars.SetValue("z_lunge_interval", 0)
// Convars.SetValue("z_tank_attack_interval", 0.175)

printl("Competitive-Bots+ : Apocalypse Edition initialized!");

if ( Director.GetGameModeBase() == "realism" )
{
	Convars.SetValue("nb_speed_look_ahead_range", 676)
	Convars.SetValue("smoker_escape_range", 645)
	Convars.SetValue("tank_stuck_visibility_tolerance_choose_new_target", 1.25)
	Convars.SetValue("tank_throw_aim_error", 38)
	// Convars.SetValue("z_charge_warmup", 0.35)

	printl("Competitive-Bots+ : Apocalypse Edition is tweaked for realism.");
}

if ( Director.GetGameModeBase() == "versus" || Director.GetGameModeBase() == "scavenge" )
{
	Convars.SetValue("jockey_pounce_loft_rate", 0.039)
	Convars.SetValue("tank_stuck_time_choose_new_target", 0.1)
	Convars.SetValue("tank_stuck_visibility_tolerance_choose_new_target", 1)
	Convars.SetValue("tank_throw_aim_error", 38)
	// Convars.SetValue("z_charge_warmup", 0.25)

	printl("Competitive-Bots+ : Apocalypse Edition is to be more offensive.");
}

if ( Director.GetGameModeBase() == "mutation1" )
{
	// Convars.SetValue("smoker_tongue_delay", 0.65)
	Convars.SetValue("tongue_dropping_to_ground_time", 0.65)

	printl("Competitive-Bots+ : Apocalypse Edition is tweaked for Headshots!");
}

if ( Director.GetGameModeBase() == "mutation2" || Director.GetGameModeBase() == "mutation3" || Director.GetGameModeBase() == "mutation4" || Director.GetGameModeBase() == "mutation5" || Director.GetGameModeBase() == "mutation7" || Director.GetGameModeBase() == "mutation8" || Director.GetGameModeBase() == "mutation9" || Director.GetGameModeBase() == "mutation10" || Director.GetGameModeBase() == "mutation14" || Director.GetGameModeBase() == "mutation20" || Director.GetGameModeBase() == "community1" || Director.GetGameModeBase() == "community4" || Director.GetGameModeBase() == "community5" )
{
	Convars.SetValue("nb_saccade_speed", 4625)
	Convars.SetValue("nb_speed_look_ahead_range", 1183)
	Convars.SetValue("tank_stuck_visibility_tolerance_choose_new_target", 1)
	Convars.SetValue("tank_throw_lead_time_factor", 0.1132)
	Convars.SetValue("tongue_dropping_to_ground_time", 0.5)
	// Convars.SetValue("z_charge_warmup", 0.15)
	// Convars.SetValue("z_jockey_leap_range", 1145)
	// Convars.SetValue("z_tank_attack_interval", 0.06)

	printl("Competitive-Bots+ : Apocalypse Edition is tweaked for misc mutations.");
}
