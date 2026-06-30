// Survivor bots
printl("Competitive-Bots+ : Survivor Edition is modifying survivor AI...");
Convars.SetValue("allow_all_bot_survivor_team", 1)
Convars.SetValue("sb_all_bot_game", 1)
Convars.SetValue("sb_allow_shoot_through_survivors", 0)
Convars.SetValue("sb_battlestation_give_up_range_from_human", 100)
Convars.SetValue("sb_battlestation_human_hold_time", 0.25)
Convars.SetValue("sb_close_checkpoint_door_interval", 0.18)
Convars.SetValue("sb_close_threat_range", 75)
Convars.SetValue("sb_combat_saccade_speed", 2250)
Convars.SetValue("sb_debug_apoproach_wait_time", 0)
Convars.SetValue("sb_enforce_proximity_lookat_timeout", 0.0)
Convars.SetValue("sb_enforce_proximity_range", 10000)
Convars.SetValue("sb_escort", 0)
Convars.SetValue("sb_far_hearing_range", 0xffffff)
Convars.SetValue("sb_follow_stress_factor", 0.0)
Convars.SetValue("sb_friend_immobilized_reaction_time_expert", 0)
Convars.SetValue("sb_friend_immobilized_reaction_time_hard", 0)
Convars.SetValue("sb_friend_immobilized_reaction_time_normal", 0)
Convars.SetValue("sb_friend_immobilized_reaction_time_vs", 0)
Convars.SetValue("sb_friend_immobilized_reaction_time_vs", 0)
Convars.SetValue("sb_locomotion_wait_threshold", 0)
Convars.SetValue("sb_max_battlestation_range_from_human", 290)
Convars.SetValue("sb_max_scavenge_separation", 2000)
Convars.SetValue("sb_max_team_melee_weapons", 1)
Convars.SetValue("sb_melee_approach_victim", 0)
Convars.SetValue("sb_min_attention_notice_time", 0)
Convars.SetValue("sb_min_orphan_time_to_cover", 0)
Convars.SetValue("sb_near_hearing_range", 10000)
Convars.SetValue("sb_neighbor_range", 100)
Convars.SetValue("sb_normal_saccade_speed", 1500)
Convars.SetValue("sb_path_lookahead_range", 975)
Convars.SetValue("sb_pushscale", 4)
Convars.SetValue("sb_reachability_cache_lifetime", 0)
Convars.SetValue("sb_reachable_cache_paranoia", 0)
Convars.SetValue("sb_rescue_vehicle_loading_range", 50)
Convars.SetValue("sb_separation_danger_max_range", 300)
Convars.SetValue("sb_separation_danger_min_range", 84)
Convars.SetValue("sb_separation_range", 300)
Convars.SetValue("sb_sidestep_for_horde", 1)
Convars.SetValue("sb_threat_close_range", 50)
Convars.SetValue("sb_threat_exposure_stop", 0xffffff)
Convars.SetValue("sb_threat_exposure_walk", 0xffffff)
Convars.SetValue("sb_threat_far_range", 8000)
Convars.SetValue("sb_threat_medium_range", 3000)
Convars.SetValue("sb_threat_very_close_range", 50)
Convars.SetValue("sb_threat_very_far_range", 0xffffff)
Convars.SetValue("sb_use_button_range", 1000)
Convars.SetValue("sb_vomit_blind_time", 0.0)
SendToConsole("sb_force_max_intensity Bill")
SendToConsole("sb_force_max_intensity Coach")
SendToConsole("sb_force_max_intensity Ellis")
SendToConsole("sb_force_max_intensity Francis")
SendToConsole("sb_force_max_intensity Louis")
SendToConsole("sb_force_max_intensity Nick")
SendToConsole("sb_force_max_intensity Rochelle")
SendToConsole("sb_force_max_intensity Zoey")

printl("Competitive-Bots+ : Survivor Edition initialized!");

if ( Director.GetGameModeBase() == "holdout" || Director.GetGameModeBase() == "scavenge" || Director.GetGameModeBase() == "survival" || Director.GetGameModeBase() == "versus" )
{
	Convars.SetValue("sb_combat_saccade_speed", 6750)
	Convars.SetValue("sb_locomotion_wait_threshold", 0.1)
	Convars.SetValue("sb_max_battlestation_range_from_human", 100)
	Convars.SetValue("sb_normal_saccade_speed", 5250)
	Convars.SetValue("sb_path_lookahead_range", 1350)
	Convars.SetValue("sb_pushscale", 6.5)
	Convars.SetValue("sb_separation_danger_max_range", 150)
	Convars.SetValue("sb_separation_danger_min_range", 75)
	Convars.SetValue("sb_separation_range", 150)
	Convars.SetValue("sb_threat_close_range", 5000)
	Convars.SetValue("sb_threat_far_range", 0xffffff)
	Convars.SetValue("sb_threat_medium_range", 6000)
	Convars.SetValue("sb_threat_very_close_range", 2000)

	printl("Competitive-Bots+ : Survivor Edition is tweaked to be more defensive.");
}

if ( Director.GetGameModeBase() == "mutation2" || Director.GetGameModeBase() == "realism" )
{
	Convars.SetValue("sb_enforce_proximity_range", 12450)
	Convars.SetValue("sb_max_team_melee_weapons", 2)
	Convars.SetValue("sb_path_lookahead_range", 1575)
	Convars.SetValue("sb_pushscale", 7.75)

	printl("Competitive-Bots+ : Survivor Edition is tweaked for headshots.");
}

if ( Director.GetGameModeBase() == "mutation3" || Director.GetGameModeBase() == "mutation4" || Director.GetGameModeBase() == "mutation11" || Director.GetGameModeBase() == "mutation12" || Director.GetGameModeBase() == "mutation14" || Director.GetGameModeBase() == "mutation16" || Director.GetGameModeBase() == "mutation18" || Director.GetGameModeBase() == "community1" || Director.GetGameModeBase() == "community4" || Director.GetGameModeBase() == "mutation5" || Director.GetGameModeBase() == "mutation6" )
{
	Convars.SetValue("sb_battlestation_give_up_range_from_human", 87)
	Convars.SetValue("sb_battlestation_human_hold_time", 0.1)
	Convars.SetValue("sb_combat_saccade_speed", 7875)
	Convars.SetValue("sb_enforce_proximity_range", 12450)
	Convars.SetValue("sb_neighbor_range", 90)
	Convars.SetValue("sb_normal_saccade_speed", 5250)
	Convars.SetValue("sb_path_lookahead_range", 1575)
	Convars.SetValue("sb_pushscale", 7.75)

	printl("Competitive-Bots+ : Survivor Edition is tweaked for other mutations, to stick closer together and be more alert.");
}

if ( Director.GetGameModeBase() == "mutation5" || Director.GetGameModeBase() == "mutation6" || Director.GetGameModeBase() == "mutation7" || Director.GetGameModeBase() == "mutation8" || Director.GetGameModeBase() == "mutation9" )
{
	Convars.SetValue("sb_combat_saccade_speed", 7875)
	Convars.SetValue("sb_enforce_proximity_range", 12450)
	Convars.SetValue("sb_normal_saccade_speed", 5250)
	Convars.SetValue("sb_path_lookahead_range", 1575)
	Convars.SetValue("sb_pushscale", 7.75)

	printl("Competitive-Bots+ : Survivor Edition is tweaked for other mutations to be more alert..");
}