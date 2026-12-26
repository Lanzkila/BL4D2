// Kirin L4B2 extension - persistent defaults.
// Values are merged before Left4Bots.Initialize(), therefore they use the
// normal ems/left4bots2/cfg/settings.txt loader and saver.

::KirinL4B2Defaults <-
{
	kirin_enable = 1
	kirin_think_interval = 0.25
	kirin_chat_feedback = 1
	kirin_debug = 0
	kirin_max_managed_bots = 16
	kirin_command_driven = 1
	kirin_solo_takeover = 1
	kirin_campaign_takeover = 1 // Lead the bot squad to each end checkpoint after all humans die.
	kirin_campaign_stuck_timeout = 45 // Release forced campaign movement to vanilla AI after this many stalled seconds.
	kirin_spectator_commands = 1

	// 1-15: coordination core
	kirin_rescue_coordinator = 1
	kirin_victim_priority = 1
	kirin_role_system = 1
	kirin_formation_system = 1
	kirin_target_distribution = 1
	kirin_tank_kiting = 1
	kirin_auto_share_critical = 1
	kirin_friendly_fire_safety = 1
	kirin_explosive_safety = 1
	kirin_fetch_delivery = 1
	kirin_carry_retention = 1 // Keep slot-5 items unless a Tank/Witch forces a temporary drop.
	kirin_squad_coordinator = 1
	kirin_objective_helper = 1
	kirin_adaptive_aggression = 1
	kirin_status_debug = 1

	// 16-33: rescue and combat extensions
	kirin_class_rescue = 1
	kirin_auto_cover = 1
	kirin_separation_escort = 1
	kirin_rock_defender = 1
	kirin_tank_aggro = 1
	kirin_corner_escape = 1
	kirin_witch_stealth = 1
	kirin_weapon_range = 1
	kirin_tactical_reload = 1
	kirin_melee_stepback = 1
	kirin_pounce_prediction = 1
	kirin_charger_split_dodge = 1
	kirin_smoker_reposition = 1
	kirin_bodyguard = 1
	kirin_human_fire_support = 1
	kirin_throwable_coordinator = 1
	kirin_safe_molotov = 1

	// 34-50: inventory, objective and navigation extensions
	kirin_ammo_reservation = 1
	kirin_rare_weapon_lock = 1
	kirin_personal_weapon_lock = 1
	kirin_t3_conservation = 1
	kirin_defib_chain = 1
	kirin_auto_item_share = 1
	kirin_human_item_reservation = 1
	kirin_safe_deploy = 1
	kirin_carrier_cover = 1
	kirin_scavenge_emergency = 1
	kirin_door_guard = 1
	kirin_smart_door_reopen = 1
	kirin_interaction_queue = 1
	kirin_cliff_safety = 1
	kirin_unstuck_stages = 1
	kirin_safe_warp = 1
	kirin_route_recorder = 1

	// 51-75: advanced tactics, rescue, hazards and map flow
	kirin_hold_position = 1
	kirin_guard_point = 1
	kirin_follow_human = 1
	kirin_fallback_position = 1
	kirin_emergency_regroup = 1
	kirin_ai_pause_control = 1
	kirin_multi_rescue = 1
	kirin_rescue_timeout = 1
	kirin_action_cover = 1
	kirin_min_team_utility = 1
	kirin_role_weapon_preference = 1
	kirin_boomer_spacing = 1
	kirin_acid_memory = 1
	kirin_charger_lane_prediction = 1
	kirin_rock_trajectory_dodge = 1
	kirin_line_of_fire_safety = 1
	kirin_prop_hazard_safety = 1
	kirin_tank_spacing_ring = 1
	kirin_finale_mode = "auto"
	kirin_elevator_team_wait = 1
	kirin_saferoom_coordinator = 1
	kirin_scavenge_roles = 1
	kirin_interaction_fallback = 1
	kirin_route_automation = 1
	kirin_adaptive_scheduler = 1

	// 76-100: field commands, cohesion, inventory and recovery
	kirin_ping_system = 1
	kirin_order_inspector = 1
	kirin_order_priority = 1
	kirin_order_skip = 1
	kirin_command_cooldown = 1
	kirin_human_leader = 1
	kirin_leash_system = 1
	kirin_nogo_system = 1
	kirin_ladder_queue = 1
	kirin_singlefile = 1
	kirin_elevator_exit_spacing = 1
	kirin_transition_regroup = 1
	kirin_route_fork_cohesion = 1
	kirin_los_cohesion = 1
	kirin_downed_perimeter = 1
	kirin_last_survivor_mode = 1
	kirin_pickup_arbitration = 1
	kirin_duplicate_item_limit = 1
	kirin_enemy_weapon_switch = 1
	kirin_low_ammo_secondary = 1
	kirin_si_callouts = 1
	kirin_map_profiles = 1
	kirin_watchdog = 1
	kirin_presets = 1

	// Tunable values and active modes
	kirin_rescue_range = 1600
	kirin_rescue_use_range = 105
	kirin_cover_range = 700
	kirin_separation_range = 900
	kirin_bodyguard_range = 360
	kirin_tank_safe_range = 650
	kirin_tank_danger_range = 330
	kirin_throw_safe_radius = 320
	kirin_cliff_probe_depth = 180
	kirin_unstuck_stage_time = 2.5
	kirin_share_health = 35
	kirin_formation_mode = "normal"
	kirin_aggression_mode = "auto"
	kirin_tank_mode = "auto"
	kirin_witch_mode = "auto"
	kirin_combat_mode = "auto"
	kirin_throw_mode = "auto"
	kirin_t3_mode = "conserve"
	kirin_interact_mode = "queue"

	// 51-100 tuning values and modes
	kirin_hold_radius = 180
	kirin_guard_radius = 260
	kirin_rescue_max_bots = 3
	kirin_rescue_timeout_seconds = 7.0
	kirin_team_min_medkits = 1
	kirin_team_min_defibs = 1
	kirin_boomer_safe_radius = 275
	kirin_acid_memory_seconds = 2.5
	kirin_acid_safe_radius = 220
	kirin_charger_lane_width = 190
	kirin_rock_dodge_radius = 230
	kirin_line_of_fire_width = 58
	kirin_prop_hazard_radius = 320
	kirin_tank_ring_min = 430
	kirin_tank_ring_max = 820
	kirin_elevator_wait_radius = 600
	kirin_saferoom_wait_radius = 850
	kirin_route_mode = "once"
	kirin_command_cooldown_seconds = 0.25
	kirin_leash_distance = 900
	kirin_nogo_radius = 240
	kirin_nogo_max_zones = 32
	kirin_ladder_spacing = 180
	kirin_singlefile_spacing = 115
	kirin_elevator_exit_spacing_units = 135
	kirin_transition_regroup_distance = 1350
	kirin_route_fork_distance = 850
	kirin_los_timeout_seconds = 5.0
	kirin_downed_perimeter_radius = 310
	kirin_last_survivor_health = 45
	kirin_pickup_claim_seconds = 6.0
	kirin_duplicate_item_max = 2
	kirin_low_ammo_percent = 12.0
	kirin_si_callout_cooldown = 4.0
	kirin_scheduler_busy_bots = 8
	kirin_scheduler_busy_multiplier = 1.5
	kirin_watchdog_fail_limit = 3
	kirin_watchdog_backoff_seconds = 15.0
};

foreach (kirinKey, kirinValue in ::KirinL4B2Defaults)
{
	if (!(kirinKey in ::Left4Bots.Settings))
		::Left4Bots.Settings[kirinKey] <- kirinValue;
}
