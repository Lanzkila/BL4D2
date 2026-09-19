# L4D2node — Left 4 Dead 2 ConVars & Commands

Source: https://convars.l4d2node.org/
Exported: 2026-09-19T17:09:06.582Z
Entries: 4193

| CVar / Command | Nilai | Flags / Tags | Penjelasan |
|---|---|---|---|
| _fov | 0 | cl, FCVAR_NONE | Automates fov command to server. |
| _resetgamestats | Command | srv, FCVAR_NONE | Erases current game stats and writes out a blank stats file |
| _restart | Command | eng, FCVAR_NONE | Shutdown and restart the engine. |
| +alt1 | Command | cl, FCVAR_NONE | none |
| +alt2 | Command | cl, FCVAR_NONE | none |
| +attack | Command | cl, FCVAR_NONE | none |
| +attack2 | Command | cl, FCVAR_NONE | none |
| -alt1 | Command | cl, FCVAR_NONE | none |
| -alt2 | Command | cl, FCVAR_NONE | none |
| -attack | Command | cl, FCVAR_NONE | none |
| -attack2 | Command | cl, FCVAR_NONE | none |
| ability_throw | CThrow | cl, FCVAR_PROTECTED, FCVAR_SPONLY, FCVAR_USERINFO, FCVAR_PRINTABLEONLY | none |
| ability_vomit | CVomit | cl, FCVAR_PROTECTED, FCVAR_SPONLY, FCVAR_USERINFO, FCVAR_PRINTABLEONLY | none |
| achievement_debug | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Turn on achievement debug msgs. |
| achievement_disable | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Turn off achievements. |
| achievement_evaluate | Command | cl, FCVAR_DEVELOPMENTONLY | <internal name> Causes failable achievement to be evaluated |
| achievement_mark_dirty | Command | cl, FCVAR_DEVELOPMENTONLY | Mark achievement data as dirty |
| achievement_notification_test | Command | cl, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Test the hud notification UI |
| achievement_reset | Command | cl, FCVAR_DEVELOPMENTONLY | <internal name> Clears specified achievement |
| achievement_reset_all | Command | cl, FCVAR_DEVELOPMENTONLY | Clears all achievements |
| achievement_status | Command | cl, FCVAR_DEVELOPMENTONLY | Shows status of all achievement |
| achievement_test_clan_count | Command | cl, FCVAR_DEVELOPMENTONLY | Determines if specified # of teammates belong to same clan w/local player |
| achievement_test_friend_count | Command | cl, FCVAR_DEVELOPMENTONLY | Counts the # of teammates on local player's friends list |
| achievement_unlock | Command | cl, FCVAR_DEVELOPMENTONLY | <internal name> Unlocks achievement |
| achievement_unlock_all | Command | cl, FCVAR_DEVELOPMENTONLY | Unlocks all achievements |
| action_progress_reset_interval | 1.0 | srv, FCVAR_CHEAT | the interval between occurrences for progress reset. generated |
| addip | Command | eng, FCVAR_NONE | Add an IP address to the ban list. |
| adrenaline_backpack_speedup | 0.5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Percent of normal backpack item use duration to use when affected by Adrenaline |
| adrenaline_duration | 15.0f | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Adrenaline - how long it lasts. generated |
| adrenaline_health_buffer | 25 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Adrenaline - controls health buffer. generated |
| adrenaline_revive_speedup | 0.5 | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Percent of normal revive duration to use when affected by Adrenaline |
| adrenaline_run_speed | 260 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Adrenaline - movement speed for run. generated |
| ai_debug_los | 0 | srv, FCVAR_CHEAT | NPC Line-Of-Sight debug mode. If 1, solid entities that block NPC LOC will be highlighted with white bounding boxes. If 2, it'll show non-solid entities that would do it if they were solid. |
| ai_debug_ragdoll_magnets | 0 | srv, FCVAR_NONE | toggles ai ragdoll magnets (1 = on, 0 = off). generated |
| ai_debug_shoot_positions | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | toggles ai shoot positions (1 = on, 0 = off). generated |
| ai_debug_speech | 0 | srv, FCVAR_NONE | toggles ai speech (1 = on, 0 = off). generated |
| ai_expression_frametime | 0.05 | srv, FCVAR_NONE | Maximum frametime to still play background expressions. |
| ai_expression_optimization | 0 | srv, FCVAR_NONE | Disable npc background expressions when you can't see them. |
| ai_force_serverside_ragdoll | 0 | srv, FCVAR_NONE | toggles ai serverside ragdoll (1 = on, 0 = off). generated |
| ai_LOS_mode | 0 | srv, FCVAR_REPLICATED | none |
| ai_post_frame_navigation | 0 | srv, FCVAR_NONE | none |
| ai_sequence_debug | 0 | srv, FCVAR_NONE | toggles ai sequence (1 = on, 0 = off). generated |
| ai_setupbones_debug | 0 | srv, FCVAR_NONE | Shows that bones that are setup every think |
| ai_shot_bias_max | 1.0 | srv, cl, FCVAR_REPLICATED | the maximum value for shot bias. generated |
| ai_shot_bias_min | -1.0 | srv, cl, FCVAR_REPLICATED | the minimum value for shot bias. generated |
| ai_show_hull_attacks | 0 | srv, FCVAR_NONE | toggles ai hull attacks (1 = on, 0 = off). generated |
| ai_talk_idle_enabled | 1 | srv, FCVAR_CHEAT | Set to 0 to disable TLK_IDLEs on survivors |
| ai_use_visibility_cache | 1 | srv, FCVAR_NONE | toggles ai visibility cache (1 = on, 0 = off). generated |
| air_density | Command | srv, FCVAR_CHEAT | Changes the density of air for drag computations. |
| alias | Command | eng, FCVAR_NONE | Alias a command. |
| allow_all_bot_survivor_team | 0 | srv, FCVAR_NONE | Allow a survivor team of nothing but bots. Human players are still required for the game to be active. |
| allow_weapon_fire_to_use | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | toggles to (1 = on, 0 = off). generated |
| ammo_adrenaline_max | 1 | srv, cl, FCVAR_REPLICATED | Ammo - the maximum value for adrenaline. generated |
| ammo_ammo_pack_max | 1 | srv, cl, FCVAR_REPLICATED | Ammo - the maximum value for ammo pack. generated |
| ammo_assaultrifle_max | 360 | srv, cl, FCVAR_REPLICATED | Ammo - the maximum value for assault rifle. generated |
| ammo_autoshotgun_max | 90 | srv, cl, FCVAR_REPLICATED | Ammo - the maximum value for auto shotgun. generated |
| ammo_chainsaw_max | 20 | srv, cl, FCVAR_REPLICATED | Ammo - the maximum value for chainsaw. generated |
| ammo_firstaid_max | -1 | srv, cl, FCVAR_REPLICATED | Ammo - the maximum value for first aid kit. generated |
| ammo_grenadelauncher_max | 30 | srv, cl, FCVAR_REPLICATED | Ammo - the maximum value for grenade launcher. generated |
| ammo_huntingrifle_max | 150 | srv, cl, FCVAR_REPLICATED | Ammo - the maximum value for hunting rifle. generated |
| ammo_m60_max | 0 | srv, cl, FCVAR_REPLICATED | Ammo - the maximum value for m60. generated |
| ammo_minigun_max | 800 | srv, cl, FCVAR_REPLICATED | Ammo - the maximum value for minigun. generated |
| ammo_molotov_max | 1 | srv, cl, FCVAR_REPLICATED | Ammo - the maximum value for molotov. generated |
| ammo_pack_use_duration | 3 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Ammo - how long it lasts for pack use. generated |
| ammo_painpills_max | 1 | srv, cl, FCVAR_REPLICATED | Ammo - the maximum value for pain pills. generated |
| ammo_pipebomb_max | 1 | srv, cl, FCVAR_REPLICATED | Ammo - the maximum value for pipebomb. generated |
| ammo_pistol_max | -2 | srv, cl, FCVAR_REPLICATED | Ammo - the maximum value for pistol. generated |
| ammo_shotgun_max | 72 | srv, cl, FCVAR_REPLICATED | Ammo - the maximum value for shotgun. generated |
| ammo_smg_max | 650 | srv, cl, FCVAR_REPLICATED | Ammo - the maximum value for SMG. generated |
| ammo_sniperrifle_max | 180 | srv, cl, FCVAR_REPLICATED | Ammo - the maximum value for sniper rifle. generated |
| ammo_turret_infected_damage | 15 | srv, cl, FCVAR_REPLICATED | Turret damage per shot against the horde (turret fires at 10Hz) |
| ammo_turret_max | 300 | srv, cl, FCVAR_REPLICATED | Ammo - the maximum value for turret. generated |
| ammo_turret_pz_damage | 8 | srv, cl, FCVAR_REPLICATED | Turret damage per shot against player zombies (turret fires at 10Hz) |
| ammo_turret_survivor_damage | 1 | srv, cl, FCVAR_REPLICATED | Turret damage per shot against survivors (turret fires at 10Hz) |
| ammo_turret_tank_damage | 40 | srv, cl, FCVAR_REPLICATED | Turret damage per shot against tanks (turret fires at 10Hz) |
| ammo_turret_witch_damage | 16 | srv, cl, FCVAR_REPLICATED | Turret damage per shot against witches (turret fires at 10Hz) |
| ammo_vomitjar_max | 1 | srv, cl, FCVAR_REPLICATED | Ammo - the maximum value for vomitjar. generated |
| anim_3wayblend | 1 | srv, cl, FCVAR_REPLICATED | Toggle the 3-way animation blending code. |
| anim_dumpstate | Command | cl, FCVAR_DEVELOPMENTONLY, FCVAR_CLIENTDLL, FCVAR_CHEAT | Dump the animation state for all the player classes. |
| anim_showmainactivity | 0 | cl, FCVAR_CHEAT | Show the idle, walk, run, and/or sprint activities. |
| anim_showstate | -1 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED, FCVAR_CHEAT | Show the (client) animation state for the specified entity (-1 for none). |
| anim_showstatelog | 0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED, FCVAR_CHEAT | 1 to output anim_showstate to Msg(). 2 to store in AnimState.log. 3 for both. |
| async_serialize | 0 | eng, FCVAR_NONE | Force async reads to serialize for profiling |
| autoaim_max_deflect | 0.99 | srv, FCVAR_NONE | none |
| autoaim_max_dist | 2160 | srv, FCVAR_NONE | none |
| autoaim_viewing_client | 1 | srv, FCVAR_DEVELOPMENTONLY | none |
| +back | Command | cl, FCVAR_NONE | none |
| +break | Command | cl, FCVAR_NONE | none |
| -back | Command | cl, FCVAR_NONE | none |
| -break | Command | cl, FCVAR_NONE | none |
| banid | Command | eng, FCVAR_NONE | Add a user ID to the ban list. |
| banip | Command | eng, FCVAR_NONE | Add an IP address to the ban list. |
| bench_end | Command | eng, FCVAR_CHEAT | Ends gathering of info. |
| bench_start | Command | eng, FCVAR_CHEAT | Starts gathering of info. Arguments: filename to write results into |
| bind | Command | eng, FCVAR_NONE | Bind a key. |
| BindToggle | Command | eng, FCVAR_NONE | Performs a bind <key> "increment var <cvar> 0 1 1" |
| blackbox | 0 | eng, FCVAR_DEVELOPMENTONLY | none |
| blackbox_dump | Command | eng, FCVAR_DONTRECORD | Dump the contents of the blackbox |
| blackbox_record | Command | eng, FCVAR_DONTRECORD | Record an entry into the blackbox |
| BlendBonesMode | 2 | srv, cl, FCVAR_REPLICATED | none |
| blink_duration | 0.2 | cl, FCVAR_NONE | How many seconds an eye blink will last. |
| boomer_exposed_time_tolerance | 1.0 | srv, FCVAR_CHEAT | How long an out-of-range Boomer will tolerate being visible before fleeing |
| boomer_leaker_chance | 0 | srv, FCVAR_CHEAT | Boomer - the probability (0-1) for leaker. generated |
| boomer_pz_claw_dmg | 4 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Amount of damage done by a PZ boomer's regular melee attack |
| boomer_vomit_delay | 1 | srv, FCVAR_CHEAT | How long the Boomer waits before he vomits on his target on Normal difficulty |
| bot_crouch | 0 | srv, FCVAR_CHEAT | none |
| bot_freeze | 0 | srv, FCVAR_CHEAT | none |
| bot_mimic | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | none |
| bot_mimic_spec_buttons | 1 | cl, FCVAR_CHEAT | +attack, +jump etc are used for spectator control instead of being passed on to spectated bot |
| bot_mimic_yaw_offset | 180 | srv, FCVAR_CHEAT | the offset for mimic yaw. generated |
| breakable_disable_gib_limit | 0 | srv, FCVAR_NONE | the limit for disable gib. generated |
| breakable_multiplayer | 1 | srv, FCVAR_NONE | none |
| buddha | 0 | srv, FCVAR_NOTIFY, FCVAR_CHEAT | Survivors take damage but won't die |
| budget_toggle_group | Command | eng, FCVAR_NONE | Turn a budget group on/off |
| bug_swap | Command | srv, FCVAR_CHEAT | Automatically swaps the current weapon for the bug bait and back again. |
| building_cubemaps | 0 | cl, FCVAR_NONE | none |
| bullet_ff_through_walls | 0 | srv, cl, FCVAR_REPLICATED | none |
| +camdistance | Command | cl, FCVAR_NONE | none |
| +camin | Command | cl, FCVAR_NONE | none |
| +cammousemove | Command | cl, FCVAR_NONE | none |
| +camout | Command | cl, FCVAR_NONE | none |
| +campitchdown | Command | cl, FCVAR_NONE | none |
| +campitchup | Command | cl, FCVAR_NONE | none |
| +camyawleft | Command | cl, FCVAR_NONE | none |
| +camyawright | Command | cl, FCVAR_NONE | none |
| +commandermousemove | Command | cl, FCVAR_NONE | none |
| -camdistance | Command | cl, FCVAR_NONE | none |
| -camin | Command | cl, FCVAR_NONE | none |
| -cammousemove | Command | cl, FCVAR_NONE | none |
| -camout | Command | cl, FCVAR_NONE | none |
| -campitchdown | Command | cl, FCVAR_NONE | none |
| -campitchup | Command | cl, FCVAR_NONE | none |
| -camyawleft | Command | cl, FCVAR_NONE | none |
| -camyawright | Command | cl, FCVAR_NONE | none |
| -commandermousemove | Command | cl, FCVAR_NONE | none |
| c_maxdistance | 200 | cl, FCVAR_ARCHIVE | none |
| c_maxpitch | 90 | cl, FCVAR_ARCHIVE | none |
| c_maxyaw | 135 | cl, FCVAR_ARCHIVE | none |
| c_mindistance | 30 | cl, FCVAR_ARCHIVE | none |
| c_minpitch | 0 | cl, FCVAR_ARCHIVE | none |
| c_minyaw | -135 | cl, FCVAR_ARCHIVE | none |
| c_orthoheight | 100 | cl, FCVAR_ARCHIVE | none |
| c_orthowidth | 100 | cl, FCVAR_ARCHIVE | none |
| c_thirdpersonshoulder | false | cl, FCVAR_ARCHIVE | none |
| c_thirdpersonshoulderaimdist | 120.0 | cl, FCVAR_ARCHIVE | none |
| c_thirdpersonshoulderdist | 40.0 | cl, FCVAR_ARCHIVE | none |
| c_thirdpersonshoulderheight | 5.0 | cl, FCVAR_ARCHIVE | none |
| c_thirdpersonshoulderoffset | 20.0 | cl, FCVAR_ARCHIVE | none |
| cache_print | Command | eng, FCVAR_NONE | cache_print [section] Print out contents of cache memory. |
| cache_print_lru | Command | eng, FCVAR_NONE | cache_print_lru [section] Print out contents of cache memory. |
| cache_print_summary | Command | eng, FCVAR_NONE | cache_print_summary [section] Print out a summary contents of cache memory. |
| callvote | Command | srv, FCVAR_NONE | Start a vote on an issue. |
| cam_collision | 1 | cl, FCVAR_ARCHIVE | When in thirdperson and cam_collision is set to 1, an attempt is made to keep the camera from passing though walls. |
| cam_command | Command | cl, FCVAR_CHEAT | Tells camera to change modes |
| cam_idealdelta | 4.0 | cl, FCVAR_ARCHIVE | Controls the speed when matching offset to ideal angles in thirdperson view |
| cam_idealdist | 150 | cl, FCVAR_ARCHIVE | Camera - controls idealdist. generated |
| cam_ideallag | 4.0 | cl, FCVAR_ARCHIVE | Amount of lag used when matching offset to ideal angles in thirdperson view |
| cam_idealpitch | 0 | cl, FCVAR_ARCHIVE | Camera - controls idealpitch. generated |
| cam_idealyaw | 0 | cl, FCVAR_ARCHIVE | Camera - controls idealyaw. generated |
| cam_showangles | 0 | cl, FCVAR_CHEAT | When in thirdperson, print viewangles/idealangles/cameraoffsets to the console. |
| cam_snapto | 0 | cl, FCVAR_ARCHIVE | Camera - controls snapto. generated |
| camortho | Command | cl, FCVAR_CHEAT | Switch to orthographic camera. |
| cancelselect | Command | cl, FCVAR_SERVER_CAN_EXECUTE | Cancels the current weapon-selection menu by calling the cancel method on CHudWeaponSelection. generated |
| car_alarm_chirp_distance | 350 | srv, FCVAR_NONE | the distance for alarm chirp. generated |
| car_alarm_chirp_duration | 1 | srv, FCVAR_NONE | how long it lasts for alarm chirp. generated |
| car_alarm_chirp_interval | 3 | srv, FCVAR_NONE | the interval between occurrences for alarm chirp. generated |
| car_alarm_distance | 750 | srv, FCVAR_NONE | the distance for alarm. generated |
| car_alarm_duration | 15 | srv, FCVAR_NONE | how long it lasts for alarm. generated |
| cast_hull | Command | srv, FCVAR_CHEAT | Tests hull collision detection |
| cast_ray | Command | srv, FCVAR_CHEAT | Tests collision detection |
| cc_captiontrace | 1 | cl, FCVAR_NONE | Show missing closecaptions (0 = no, 1 = devconsole, 2 = show in hud) |
| cc_emit | Command | cl, FCVAR_NONE | Emits a closed caption |
| cc_findsound | Command | cl, FCVAR_NONE | Searches for soundname which emits specified text. |
| cc_flush | Command | cl, FCVAR_NONE | Flushes async'd captions. |
| cc_lang | 12196122 | cl, FCVAR_ARCHIVE | Current close caption language (emtpy = use game UI language) |
| cc_linger_time | 1.0 | cl, FCVAR_ARCHIVE | Close caption linger time. |
| cc_minvisibleitems | 1 | cl, FCVAR_NONE | Minimum number of caption items to show. |
| cc_norepeat | 5 | srv, FCVAR_NONE | In multiplayer games, don't repeat captions more often than this many seconds. |
| cc_predisplay_time | 0.25 | cl, FCVAR_ARCHIVE | Close caption delay before showing caption. |
| cc_random | Command | cl, FCVAR_NONE | Emits a random caption |
| cc_sentencecaptionnorepeat | 4 | cl, FCVAR_NONE | How often a sentence can repeat. |
| cc_showblocks | Command | cl, FCVAR_NONE | Toggles showing which blocks are pending/loaded async. |
| cc_showmissing | 0 | srv, cl, FCVAR_REPLICATED | Show missing closecaption entries. |
| cc_subtitles | 0 | cl, FCVAR_ARCHIVE | If set, don't show sound effect captions, just voice overs (i.e., won't help hearing impaired players). |
| ccs_write_convars | Command | eng, FCVAR_CHEAT | Write all convars to file. |
| centerview | Command | cl, FCVAR_NONE | Centers the local player's view by invoking the view reset method on the engine's view angles interface. generated |
| ch_createairboat | Command | srv, FCVAR_CHEAT | Spawn airboat in front of the player. |
| ch_createjeep | Command | srv, FCVAR_CHEAT | Spawn jeep in front of the player. |
| chainsaw_attack_cone | 30.0 | srv, FCVAR_CHEAT | none |
| chainsaw_attack_distance | 50.0 | srv, FCVAR_CHEAT | the distance for attack. generated |
| chainsaw_attack_force | 400.0 | srv, FCVAR_CHEAT | the applied force for attack. generated |
| chainsaw_attract_distance | 500.0 | srv, FCVAR_CHEAT | the distance for attract. generated |
| chainsaw_damage | 100.0 | srv, FCVAR_CHEAT | Chainsaw - damage dealt. generated |
| chainsaw_debug | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | toggles chainsaw (1 = on, 0 = off). generated |
| chainsaw_hit_interval | 0.1 | srv, FCVAR_CHEAT | the interval between occurrences for hit. generated |
| chainsaw_startup_fadeout_time | 0.1 | srv, FCVAR_CHEAT | the time for startup fadeout. generated |
| changelevel | Command | eng, FCVAR_DONTRECORD | Change server to the specified map |
| changelevel2 | Command | eng, FCVAR_DONTRECORD | Transition to the specified map in single player |
| changelevel_inhibit | 0 | srv, FCVAR_CHEAT | none |
| changelevel_pause_interval | 8 | srv, FCVAR_CHEAT | the interval between occurrences for pause. generated |
| charger_pz_claw_dmg | 10 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Amount of damage done by a PZ charger's regular melee attack |
| chet_debug_idle | 0 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_ARCHIVE, FCVAR_CHEAT | If set one, many debug prints to help track down the TLK_IDLE issue. Set two for super verbose info |
| chooseteam | Command | cl, FCVAR_NONE | Choose a new team |
| cl__ragdoll_max_remove_per_frame | 1 | cl, FCVAR_NONE | Client - controls ragdoll max remove per frame. generated |
| cl_addon_debug | 0 | cl, FCVAR_NONE | Client - toggles addon (1 = on, 0 = off). generated |
| cl_addon_fade_max | 1000 | cl, FCVAR_NONE | Client - the maximum value for addon fade. generated |
| cl_addon_fade_min | 800 | cl, FCVAR_NONE | Client - the minimum value for addon fade. generated |
| cl_aggregate_particles | 1 | cl, FCVAR_NONE | Client - controls aggregate particles. generated |
| cl_anglespeedkey | 0.67 | cl, FCVAR_NONE | Client - controls anglespeedkey. generated |
| cl_animationinfo | Command | cl, FCVAR_NONE | Hud element to examine. |
| cl_autoaim | 1 | cl, FCVAR_ARCHIVE, FCVAR_USERINFO, FCVAR_SS | Set to 1 to use autoaim on joysticks, 0 to disable |
| cl_autohelp | 1 | cl, FCVAR_ARCHIVE, FCVAR_USERINFO | Auto-help |
| cl_benchmark_particle_system | Command | cl, FCVAR_NONE | Measure simulation time for a named particle system |
| cl_blurClearAlpha | 0 | cl, FCVAR_NONE | 0-255, but 0 has errors at the moment |
| cl_blurDebug | 0 | cl, FCVAR_NONE | Client - controls blurdebug. generated |
| cl_blurPasses | 1 | cl, FCVAR_NONE | Client - controls blurpasses. generated |
| cl_blurTapSize | 0.5 | cl, FCVAR_NONE | Client - controls blurtapsize. generated |
| cl_bob | 0.002 | cl, FCVAR_CHEAT | Client - controls bob. generated |
| cl_bobcycle | 0.8 | cl, FCVAR_CHEAT | Client - controls bobcycle. generated |
| cl_bobup | 0.5 | cl, FCVAR_CHEAT | Client - controls bobup. generated |
| cl_burninggibs | 0 | cl, FCVAR_NONE | A burning player that gibs has burning gibs. |
| cl_buy_favorite | Command | cl, FCVAR_CLIENTCMD_CAN_EXECUTE | Purchase a favorite weapon/equipment loadout |
| cl_buy_favorite_nowarn | 0 | cl, FCVAR_ARCHIVE, FCVAR_CLIENTCMD_CAN_EXECUTE | Skips the error prompt when saving an invalid buy favorite |
| cl_buy_favorite_quiet | 0 | cl, FCVAR_ARCHIVE, FCVAR_CLIENTCMD_CAN_EXECUTE | Skips the prompt when saving a buy favorite in the buy menu |
| cl_buy_favorite_reset | Command | cl, FCVAR_CLIENTCMD_CAN_EXECUTE | Reset favorite loadouts to the default |
| cl_buy_favorite_set | Command | cl, FCVAR_CLIENTCMD_CAN_EXECUTE | Saves the current loadout as a favorite |
| cl_c4dynamiclight | 0 | cl, FCVAR_NONE | Draw dynamic light when planted c4 flashes |
| cl_camera_follow_bone_index | -2 | cl, FCVAR_CHEAT | Index of the bone to follow. -2 == disabled. -1 == root bone. 0+ is bone index. |
| cl_chat_active | 0 | cl, FCVAR_NONE | Client - controls chat active. generated |
| cl_chat_wipehistory | 0 | cl, FCVAR_CLIENTDLL, FCVAR_ARCHIVE | Wipes chat history after all chat text faded out |
| cl_chatfilters | 31 | cl, FCVAR_CLIENTDLL, FCVAR_ARCHIVE | Stores the chat filter settings |
| cl_cinematiclight_b | 0.05 | cl, FCVAR_CHEAT | Client - controls cinematiclight b. generated |
| cl_cinematiclight_g | 0.3 | cl, FCVAR_CHEAT | Client - controls cinematiclight g. generated |
| cl_cinematiclight_r | 3.0 | cl, FCVAR_CHEAT | Client - controls cinematiclight r. generated |
| cl_cinematiclight_scale | 7.0 | cl, FCVAR_CHEAT | Client - a scaling multiplier for cinematiclight. generated |
| cl_cinematiclight_tonemap | 0.4 | cl, FCVAR_CHEAT | Client - controls cinematiclight tonemap. generated |
| cl_clearhinthistory | Command | cl, FCVAR_NONE | Clear memory of client side hints displayed to the player. |
| cl_clientmenudistancecap | 10 | cl, FCVAR_CLIENTDLL | Furthest the client menu will think the mouse has gone. |
| cl_clientmenuscalefactor | 0.05 | cl, FCVAR_CLIENTDLL | Multiplier to the mouse's units to get the client menu's units. |
| cl_clock_correction | 1 | eng, FCVAR_CHEAT | Enable/disable clock correction on the client. |
| cl_clock_correction_adjustment_max_amount | 200 | eng, FCVAR_CHEAT | Sets the maximum number of milliseconds per second it is allowed to correct the client clock. It will only correct this amount if the difference between the client and server clock is equal to or larger than cl_clock_correction_adjustment_max_offset. |
| cl_clock_correction_adjustment_max_offset | 90 | eng, FCVAR_CHEAT | As the clock offset goes from cl_clock_correction_adjustment_min_offset to this value (in milliseconds), it moves towards applying cl_clock_correction_adjustment_max_amount of adjustment. That way, the response is small when the offset is small. |
| cl_clock_correction_adjustment_min_offset | 10 | eng, FCVAR_CHEAT | If the clock offset is less than this amount (in milliseconds), then no clock correction is applied. |
| cl_clock_correction_force_server_tick | 999 | eng, FCVAR_CHEAT | Force clock correction to match the server tick + this offset (-999 disables it). |
| cl_clock_showdebuginfo | 0 | eng, FCVAR_CHEAT | Show debugging info about the clock drift. |
| cl_clockdrift_max_ms | 150 | eng, FCVAR_CHEAT | Maximum number of milliseconds the clock is allowed to drift before the client snaps its clock to the server's. |
| cl_clockdrift_max_ms_threadmode | 0 | eng, FCVAR_CHEAT | Maximum number of milliseconds the clock is allowed to drift before the client snaps its clock to the server's. |
| cl_color_survivor | 138 182 220 | cl, FCVAR_NONE | Client - controls color survivor. generated |
| cl_color_zombie | 209 199 151 | cl, FCVAR_NONE | Client - controls color zombie. generated |
| cl_colorblind | 0 | cl, FCVAR_ARCHIVE | Set to 1 for high contrast crosshairs. Set to 2 for specific color changes intended to help common types of color blindness. |
| cl_colorfastpath | 0 | cl, FCVAR_NONE | Client - controls colorfastpath. generated |
| cl_crash | Command | cl, FCVAR_CHEAT | Causes a client crash for testing |
| cl_create_server | Command | cl, FCVAR_NONE | Creates or reuses a local server object and activates it through the engine's server management interface. generated |
| cl_crosshair_alpha | 255 | cl, FCVAR_ARCHIVE | Crosshair alpha |
| cl_crosshair_blue | 220 | cl, FCVAR_ARCHIVE | Crosshair blue component |
| cl_crosshair_circle_alpha | 0 | cl, FCVAR_NONE | Crosshair circle alpha |
| cl_crosshair_circle_mode | 0 | cl, FCVAR_NONE | Crosshair circle mode (0=actual aim error + pellet scatter, 1=green is aim error, red is pellet scatter, 2=inside of crosshair lines |
| cl_crosshair_dynamic | 1 | cl, FCVAR_ARCHIVE | Crosshair scales based on accuracy |
| cl_crosshair_green | 182 | cl, FCVAR_ARCHIVE | Crosshair green component |
| cl_crosshair_red | 138 | cl, FCVAR_ARCHIVE | Crosshair red component |
| cl_crosshair_thickness | 2 | cl, FCVAR_ARCHIVE | Crosshair thickness in pixels |
| cl_customsounds | 0 | cl, FCVAR_NONE | Enable customized player sound playback |
| cl_cycle_latch_tolerance | 0.125 | cl, FCVAR_CLIENTDLL | How close an incoming Cycle reminder can be for us to ignore the input and trust the value we have. |
| cl_debug_entity | 12196122 | cl, FCVAR_NONE | Client - controls debug entity. generated |
| cl_debug_player_use | 0 | cl, FCVAR_NONE | Visualizes +use logic for the given range. Green cross=trace success, Red cross=trace too far, Green box=radius success |
| cl_debugrumble | 0 | cl, FCVAR_RELEASE | Turn on rumble debugging spew |
| cl_demoviewoverride | 0 | cl, FCVAR_NONE | Override view during demo playback |
| cl_destroy_ragdolls | Command | cl, FCVAR_NONE | Destroys all client-side ragdolls |
| cl_detail_avoid_force | 0 | cl, FCVAR_ARCHIVE | force with which to avoid players ( in units, percentage of the width of the detail sprite ) |
| cl_detail_avoid_radius | 0 | cl, FCVAR_ARCHIVE | radius around detail sprite to avoid players |
| cl_detail_avoid_recover_speed | 0 | cl, FCVAR_ARCHIVE | how fast to recover position after avoiding players |
| cl_detail_max_sway | 0 | cl, FCVAR_ARCHIVE | Amplitude of the detail prop sway |
| cl_detail_multiplier | 1 | cl, FCVAR_CHEAT | extra details to create |
| cl_detaildist | 1200 | cl, FCVAR_NONE | Distance at which detail props are no longer visible |
| cl_detailfade | 400 | cl, FCVAR_NONE | Distance across which detail props fade in |
| cl_disable_ragdolls | 0 | cl, FCVAR_CHEAT | Client - toggles whether ragdolls is disabled (1 = disabled, 0 = active). generated |
| cl_drawescaperoute | 0 | cl, FCVAR_NONE | Client - controls drawescaperoute. generated |
| cl_drawhud | 1 | cl, FCVAR_CHEAT | Enable the rendering of the hud |
| cl_drawleaf | -1 | cl, FCVAR_CHEAT | Client - controls drawleaf. generated |
| cl_drawmaterial | 12196122 | cl, FCVAR_CHEAT | Draw a particular material over the frame |
| cl_drawmonitors | 1 | cl, FCVAR_NONE | Client - controls drawmonitors. generated |
| cl_drawprogressbar | 1 | cl, FCVAR_NONE | Draw progress bar when healing |
| cl_drawshadowtexture | 0 | cl, FCVAR_CHEAT | Client - controls drawshadowtexture. generated |
| cl_dump_particle_stats | Command | cl, FCVAR_NONE | dump particle profiling info to particle_profile.csv |
| cl_dumpplayer | Command | cl, FCVAR_CHEAT | Dumps info about a player |
| cl_dumpsplithacks | Command | cl, FCVAR_NONE | Dump split screen workarounds. |
| cl_ejectbrass | 1 | cl, FCVAR_NONE | Client - controls ejectbrass. generated |
| cl_elevator_physics | 1 | cl, FCVAR_NONE | Client - controls elevator physics. generated |
| cl_engine_reload_rosetta | Command | cl, FCVAR_NONE | Reloads the client radial menu by destroying the existing ClientMenu panel and rebuilding it from scripts/RadialMenu.txt. generated |
| cl_ent_absbox | Command | cl, FCVAR_CHEAT | Displays the client's absbox for the entity under the crosshair. |
| cl_ent_bbox | Command | cl, FCVAR_CHEAT | Displays the client's bounding box for the entity under the crosshair. |
| cl_ent_rbox | Command | cl, FCVAR_CHEAT | Displays the client's render box for the entity under the crosshair. |
| cl_extrapolate | 1 | cl, FCVAR_CHEAT | Enable/disable extrapolation if interpolation history runs out. |
| cl_extrapolate_amount | 0.25 | cl, FCVAR_CHEAT | Set how many seconds the client will extrapolate entities for. |
| cl_failremoteconnections | 0 | eng, FCVAR_DEVELOPMENTONLY | Force connection attempts to time out |
| cl_fastdetailsprites | 1 | cl, FCVAR_CHEAT | whether to use new detail sprite system |
| cl_fastradial | 1 | cl, FCVAR_DEVELOPMENTONLY | If 1, releasing the button on a radial menu executes the highlighted button |
| cl_fasttempentcollision | 5 | cl, FCVAR_NONE | Client - controls fasttempentcollision. generated |
| cl_find_ent | Command | cl, FCVAR_CHEAT | Find and list all client entities with classnames that contain the specified substring. Format: cl_find_ent <substring> |
| cl_find_ent_index | Command | cl, FCVAR_CHEAT | Display data for clientside entity matching specified index. Format: cl_find_ent_index <index> |
| cl_flesh_sound_frequency | 0.120 | cl, FCVAR_NONE | Client - controls flesh sound frequency. generated |
| cl_footstep_fx | 0 | cl, FCVAR_DEVELOPMENTONLY | Client - controls footstep fx. generated |
| cl_force_3rd_strike | 0 | cl, FCVAR_CHEAT | Client - toggles 3rd strike (1 = on, 0 = off). generated |
| cl_foundry_ShowEntityHighlights | 1 | cl, FCVAR_NONE | Client - controls foundry showentityhighlights. generated |
| cl_fov | 90 | cl, FCVAR_DEVELOPMENTONLY | Client-side fov control that is global for all splitscreen players on this machine. This gets overriden via splitscreen_config.txt for splitscreen. |
| cl_glow_ability_b | 0.0 | cl, FCVAR_RELEASE | Color of ability glow |
| cl_glow_ability_colorblind_b | 1.0 | cl, FCVAR_RELEASE | Color of ability glow |
| cl_glow_ability_colorblind_g | 1.0 | cl, FCVAR_RELEASE | Color of ability glow |
| cl_glow_ability_colorblind_r | 0.3 | cl, FCVAR_RELEASE | Color of ability glow |
| cl_glow_ability_g | 0.0 | cl, FCVAR_RELEASE | Color of ability glow |
| cl_glow_ability_r | 1.0 | cl, FCVAR_RELEASE | Color of ability glow |
| cl_glow_blur_scale | 3 | cl, FCVAR_CHEAT | Controls the size of the halo shown around players and usable items |
| cl_glow_brightness | 1 | cl, FCVAR_CHEAT | Brightness of player halos |
| cl_glow_debug | 0 | cl, FCVAR_NONE | Client - toggles glow (1 = on, 0 = off). generated |
| cl_glow_force | 255 | cl, FCVAR_CHEAT | Forces glows on |
| cl_glow_ghost_infected_b | 1.0 | cl, FCVAR_RELEASE | Color of infected ghost glow |
| cl_glow_ghost_infected_g | 0.4 | cl, FCVAR_RELEASE | Color of infected ghost glow |
| cl_glow_ghost_infected_r | 0.3 | cl, FCVAR_RELEASE | Color of infected ghost glow |
| cl_glow_infected_b | 1.0 | cl, FCVAR_RELEASE | Color of infected glow |
| cl_glow_infected_g | 0.4 | cl, FCVAR_RELEASE | Color of infected glow |
| cl_glow_infected_r | 0.3 | cl, FCVAR_RELEASE | Color of infected glow |
| cl_glow_infected_vomit_b | 0.72 | cl, FCVAR_RELEASE | Color the PZs see the IT victim glow |
| cl_glow_infected_vomit_g | 0.07 | cl, FCVAR_RELEASE | Color the PZs see the IT victim glow |
| cl_glow_infected_vomit_r | 0.79 | cl, FCVAR_RELEASE | Color the PZs see the IT victim glow |
| cl_glow_it_timer_ratio_reduction | 0.08 | cl, FCVAR_CHEAT | Shortens the IT time remaining ratio that's applied to glow visibility by this amount. |
| cl_glow_item_b | 1.0 | cl, FCVAR_RELEASE | Client - controls glow item b. generated |
| cl_glow_item_far_b | 1.0 | cl, FCVAR_RELEASE | Client - controls glow item far b. generated |
| cl_glow_item_far_g | 0.4 | cl, FCVAR_RELEASE | Client - controls glow item far g. generated |
| cl_glow_item_far_r | 0.3 | cl, FCVAR_RELEASE | Client - controls glow item far r. generated |
| cl_glow_item_g | 0.7 | cl, FCVAR_RELEASE | Client - controls glow item g. generated |
| cl_glow_item_r | 0.7 | cl, FCVAR_RELEASE | Client - controls glow item r. generated |
| cl_glow_los_delay | 0.0 | cl, FCVAR_REPLICATED, FCVAR_CHEAT | Time out of sight before a survivor friend shows up through a wall to a survivor. |
| cl_glow_los_fade_in_time | 0.5 | cl, FCVAR_REPLICATED, FCVAR_CHEAT | Time after cl_glow_los_delay before a survivor friend shows up fully through wall. |
| cl_glow_los_fade_out_time | 0.5 | cl, FCVAR_REPLICATED, FCVAR_CHEAT | Time after cl_glow_los_delay before a survivor friend goes away |
| cl_glow_physics_props | 0 | cl, FCVAR_NONE | Client - controls glow physics props. generated |
| cl_glow_range_end | 1500 | cl, FCVAR_NONE | Client - controls glow range end. generated |
| cl_glow_range_exp | 1.0 | cl, FCVAR_NONE | Client - controls glow range exp. generated |
| cl_glow_range_start | 100 | cl, FCVAR_NONE | Client - controls glow range start. generated |
| cl_glow_survivor_b | 1.0 | cl, FCVAR_RELEASE | Color of survivor team mate glow |
| cl_glow_survivor_g | 0.4 | cl, FCVAR_RELEASE | Color of survivor team mate glow |
| cl_glow_survivor_health_bleed_pulse | 1 | cl, FCVAR_RELEASE | Controls the survivors glow pulse when they are bleeding out a health buffer |
| cl_glow_survivor_health_bleed_pulse_amount | 0.3 | cl, FCVAR_RELEASE | Controls the survivors glow pulse when they are bleeding out a health buffer |
| cl_glow_survivor_health_bleed_pulse_speed | 10 | cl, FCVAR_RELEASE | Controls the survivors glow pulse when they are bleeding out a health buffer |
| cl_glow_survivor_health_crit_b | 0.098 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is critical |
| cl_glow_survivor_health_crit_colorblind_b | 0.807 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is critical |
| cl_glow_survivor_health_crit_colorblind_g | 0.807 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is critical |
| cl_glow_survivor_health_crit_colorblind_r | 0.047 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is critical |
| cl_glow_survivor_health_crit_g | 0.098 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is critical |
| cl_glow_survivor_health_crit_r | 0.63 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is critical |
| cl_glow_survivor_health_high_b | 0.196 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is high |
| cl_glow_survivor_health_high_colorblind_b | 0.392 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is high |
| cl_glow_survivor_health_high_colorblind_g | 0.694 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is high |
| cl_glow_survivor_health_high_colorblind_r | 0.047 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is high |
| cl_glow_survivor_health_high_g | 0.69 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is high |
| cl_glow_survivor_health_high_r | 0.039 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is high |
| cl_glow_survivor_health_include_buffer | 1 | cl, FCVAR_RELEASE | Include temp health buffer when displaying survivor health |
| cl_glow_survivor_health_low_b | 0.0 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is low |
| cl_glow_survivor_health_low_colorblind_b | 0.807 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is low |
| cl_glow_survivor_health_low_colorblind_g | 0.807 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is low |
| cl_glow_survivor_health_low_colorblind_r | 0.047 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is low |
| cl_glow_survivor_health_low_g | 0.25 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is low |
| cl_glow_survivor_health_low_r | 0.70 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is low |
| cl_glow_survivor_health_med_b | 0.032 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is medium |
| cl_glow_survivor_health_med_colorblind_b | 0.098 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is medium |
| cl_glow_survivor_health_med_colorblind_g | 0.573 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is medium |
| cl_glow_survivor_health_med_colorblind_r | 0.694 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is medium |
| cl_glow_survivor_health_med_g | 0.48 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is medium |
| cl_glow_survivor_health_med_r | 0.59 | cl, FCVAR_RELEASE | Color the Infected see Survivors when their health is medium |
| cl_glow_survivor_hurt_b | 0.0 | cl, FCVAR_RELEASE | Color of survivor team mate glow when incapacitated |
| cl_glow_survivor_hurt_g | 0.4 | cl, FCVAR_RELEASE | Color of survivor team mate glow when incapacitated |
| cl_glow_survivor_hurt_r | 1.0 | cl, FCVAR_RELEASE | Color of survivor team mate glow when incapacitated |
| cl_glow_survivor_r | 0.3 | cl, FCVAR_RELEASE | Color of survivor team mate glow |
| cl_glow_survivor_vomit_b | 0.0 | cl, FCVAR_RELEASE | Color the Survivors see the IT victim glow |
| cl_glow_survivor_vomit_g | 0.4 | cl, FCVAR_RELEASE | Color the Survivors see the IT victim glow |
| cl_glow_survivor_vomit_r | 1.0 | cl, FCVAR_RELEASE | Color the Survivors see the IT victim glow |
| cl_glow_thirdstrike_item_b | 0.0 | cl, FCVAR_RELEASE | Client - controls glow thirdstrike item b. generated |
| cl_glow_thirdstrike_item_colorblind_b | 1.0 | cl, FCVAR_RELEASE | Client - controls glow thirdstrike item colorblind b. generated |
| cl_glow_thirdstrike_item_colorblind_g | 1.0 | cl, FCVAR_RELEASE | Client - controls glow thirdstrike item colorblind g. generated |
| cl_glow_thirdstrike_item_colorblind_r | 0.3 | cl, FCVAR_RELEASE | Client - controls glow thirdstrike item colorblind r. generated |
| cl_glow_thirdstrike_item_g | 0.0 | cl, FCVAR_RELEASE | Client - controls glow thirdstrike item g. generated |
| cl_glow_thirdstrike_item_r | 1.0 | cl, FCVAR_RELEASE | Client - controls glow thirdstrike item r. generated |
| cl_ideal_spec_mode | 5 | cl, FCVAR_USERINFO, FCVAR_SERVER_CAN_EXECUTE | desired spectator mode (4 = in-eye, 5 = chase, 6 = roaming) |
| cl_idealpitchscale | 0.8 | cl, FCVAR_ARCHIVE | Client - controls idealpitchscale. generated |
| cl_impacteffects | 1 | cl, FCVAR_NONE | Client - controls impacteffects. generated |
| cl_impacteffects_limit_exit | 3 | cl, FCVAR_NONE | Limits the number of exit impact effects per frame |
| cl_impacteffects_limit_general | 10 | cl, FCVAR_NONE | Limits the number of impact effects per frame |
| cl_impacteffects_limit_water | 2 | cl, FCVAR_NONE | Limits the number of water impact effects per frame |
| cl_infected_animinsim | 0 | cl, FCVAR_NONE | Client - controls infected animinsim. generated |
| cl_inputmode | 0 | cl, FCVAR_HIDDEN, FCVAR_USERINFO, FCVAR_SS | Client - controls inputmode. generated |
| cl_interp | 0.1 | cl, FCVAR_USERINFO | Sets the interpolation amount (bounded on low side by server interp ratio settings). |
| cl_interp_all | 0 | cl, FCVAR_NONE | Disable interpolation list optimizations. |
| cl_interp_npcs | 0.0 | cl, FCVAR_NONE | Interpolate NPC positions starting this many seconds in past (or cl_interp, if greater) |
| cl_interp_ratio | 2.0 | cl, FCVAR_USERINFO | Sets the interpolation amount (final amount is cl_interp_ratio / cl_updaterate). |
| cl_interp_threadmodeticks | 0 | cl, FCVAR_NONE | Additional interpolation ticks to use when interpolating with threaded engine mode set. |
| cl_interpolate | 1.0 | eng, cl, FCVAR_DEVELOPMENTONLY, FCVAR_USERINFO | Interpolate entities on the client. |
| cl_jiggle_bone_debug | 0 | cl, FCVAR_CHEAT | Display physics-based 'jiggle bone' debugging information |
| cl_jiggle_bone_debug_pitch_constraints | 0 | cl, FCVAR_CHEAT | Display physics-based 'jiggle bone' debugging information |
| cl_jiggle_bone_debug_yaw_constraints | 0 | cl, FCVAR_CHEAT | Display physics-based 'jiggle bone' debugging information |
| cl_jiggle_bone_invert | 0 | cl, FCVAR_CHEAT | Client - controls jiggle bone invert. generated |
| cl_jiggle_bone_sanity | 1 | cl, FCVAR_NONE | Prevent jiggle bones from pointing directly away from their target in case of numerical instability. |
| cl_lagcomp_errorcheck | 0 | cl, FCVAR_NONE | Player index of other player to check for position errors. |
| cl_lagcompensation | 1 | cl, FCVAR_USERINFO | Perform server side lag compensation of weapon firing events. |
| cl_leafsystemvis | 0 | cl, FCVAR_CHEAT | Client - controls leafsystemvis. generated |
| cl_left_hand_ik | 0 | cl, FCVAR_NONE | Attach player's left hand to rifle with IK. |
| cl_leveloverview | 0 | cl, FCVAR_CHEAT | Client - controls leveloverview. generated |
| cl_leveloverviewmarker | 0 | cl, FCVAR_CHEAT | Client - controls leveloverviewmarker. generated |
| cl_max_shadow_renderable_dist | 3000 | cl, FCVAR_CHEAT | Max distance from the camera at which things will be rendered for shadows |
| cl_menuduration | 10 | cl, FCVAR_ARCHIVE | Client menus will hide after this many seconds (-1 disables) |
| cl_modelfastpath | 1 | cl, FCVAR_NONE | Client - controls modelfastpath. generated |
| cl_mouseenable | 1 | cl, FCVAR_RELEASE | Client - controls mouseenable. generated |
| cl_mouselook | 1 | cl, FCVAR_ARCHIVE, FCVAR_USERINFO, FCVAR_SS, FCVAR_NOT_CONNECTED | Set to 1 to use mouse for look, 0 for keyboard look. Cannot be set while connected to a server. |
| cl_music_debug | 0 | cl, FCVAR_NONE | Client - toggles music (1 = on, 0 = off). generated |
| cl_names_debug | 0 | mm, FCVAR_DEVELOPMENTONLY | Client - toggles names (1 = on, 0 = off). generated |
| cl_new_impact_effects | 1 | cl, FCVAR_NONE | Client - controls new impact effects. generated |
| cl_observercrosshair | 1 | cl, FCVAR_ARCHIVE | Client - controls observercrosshair. generated |
| cl_overdraw_test | 0 | cl, FCVAR_NEVER_AS_STRING, FCVAR_CHEAT | Client - controls overdraw test. generated |
| cl_panelanimation | Command | cl, FCVAR_NONE | Shows panel animation variables: <panelname \| blank for all panels>. |
| cl_particle_batch_mode | 1 | cl, FCVAR_NONE | Client - controls particle batch mode. generated |
| cl_particle_fallback_base | 0 | cl, FCVAR_NONE | Base for falling back to cheaper effects under load. |
| cl_particle_fallback_multiplier | 1 | cl, FCVAR_NONE | Multiplier for falling back to cheaper effects under load. |
| cl_particle_max_count | 0 | cl, FCVAR_NONE | Client - the count for particle max. generated |
| cl_particle_retire_cost | 0 | cl, FCVAR_CHEAT | Client - controls particle retire cost. generated |
| cl_particle_sim_fallback_base_multiplier | 5 | cl, FCVAR_NONE | How aggressive the switch to fallbacks will be depending on how far over the cl_particle_sim_fallback_threshold_ms the sim time is. Higher numbers are more aggressive. |
| cl_particle_sim_fallback_threshold_ms | 6.0 | cl, FCVAR_NONE | Amount of simulation time that can elapse before new systems start falling back to cheaper versions |
| cl_particles_dump_effects | Command | cl, FCVAR_NONE | Dumps a list of all currently active particle effects to the console via the particle system manager. generated |
| cl_particles_dumplist | Command | cl, FCVAR_NONE | Dump all new particles, optional name substring. |
| cl_particles_show_bbox | 0 | cl, FCVAR_CHEAT | Client - toggles particles bbox (1 = on, 0 = off). generated |
| cl_pclass | 12196122 | cl, FCVAR_CHEAT | Dump entity by prediction classname. |
| cl_pdump | -1 | cl, FCVAR_CHEAT | Dump info about this entity to screen. |
| cl_perf_wizard_enable | 1 | cl, FCVAR_ARCHIVE | Enables a performance-tuning wizard |
| cl_phys2_stats | Command | cl, FCVAR_CHEAT | Dumps client physics stats |
| cl_phys_block_dist | 1.0 | cl, FCVAR_NONE | Client - controls phys block dist. generated |
| cl_phys_block_fraction | 0.1 | cl, FCVAR_NONE | Client - controls phys block fraction. generated |
| cl_phys_maxticks | 0 | cl, FCVAR_NONE | Sets the max number of physics ticks allowed for client-side physics (ragdolls) |
| cl_phys_timescale | 1.0 | cl, FCVAR_CHEAT | Sets the scale of time for client-side physics (ragdolls) |
| cl_pitchdown | 89 | cl, FCVAR_CHEAT | Client - controls pitchdown. generated |
| cl_pitchspeed | 225 | cl, FCVAR_NONE | Client - controls pitchspeed. generated |
| cl_pitchup | 89 | cl, FCVAR_CHEAT | Client - controls pitchup. generated |
| cl_player_max_decal_count | 2 | cl, FCVAR_DEVELOPMENTONLY | Client - the count for player max decal. generated |
| cl_player_max_separation_force | 500 | cl, FCVAR_DEVELOPMENTONLY | Client - the applied force for player max separation. generated |
| cl_player_shadow_dist | 1000 | cl, FCVAR_NONE | Client - controls player shadow dist. generated |
| cl_playerspraydisable | 1 | cl, FCVAR_CLIENTDLL, FCVAR_ARCHIVE | Disable player sprays. |
| cl_pred_checkstuck | 0 | cl, FCVAR_DEVELOPMENTONLY | Perform the additional 'stuck' traces on the client side during prediction. |
| cl_pred_doresetlatch | 1 | cl, FCVAR_NONE | Client - controls pred doresetlatch. generated |
| cl_pred_error_verbose | 0 | cl, FCVAR_NONE | Show more field info when spewing prediction errors. |
| cl_pred_optimize | 2 | cl, FCVAR_NONE | Optimize for not copying data if didn't receive a network update (1), and also for not repredicting if there were no errors (2). |
| cl_pred_track | Command | cl, FCVAR_NONE | <entindex> <fieldname>: Track changes to entity index entindex, for field fieldname. |
| cl_predict | 1.0 | cl, FCVAR_USERINFO, FCVAR_CHEAT | Perform client side prediction. |
| cl_predictioncopy_describe | Command | cl, FCVAR_NONE | Describe datamap_t for entindex |
| cl_predictionlist | 0 | cl, FCVAR_CHEAT | Show which entities are predicting |
| cl_predictweapons | 1 | cl, FCVAR_USERINFO | Perform client side prediction of weapon effects. |
| cl_querycache_stats | Command | cl, FCVAR_CHEAT | Display status of the query cache (client only) |
| cl_ragdoll_default_scale | 1.0 | cl, FCVAR_NONE | Client - a scaling multiplier for ragdoll default. generated |
| cl_ragdoll_force_multiplier | 8 | cl, FCVAR_CLIENTDLL | Multiplies the damage force applied to new ragdolls |
| cl_ragdoll_gravity | 386 | cl, FCVAR_CHEAT | Sets the gravity client-side ragdolls |
| cl_ragdoll_limit | 20 | cl, FCVAR_ARCHIVE | Maximum number of ragdolls to show (-1 disables limit) |
| cl_ragdoll_maxcount | 75 | cl, FCVAR_DEVELOPMENTONLY | Clients will only show this many ragdolls overall |
| cl_ragdoll_maxcount_boss | 3 | cl, FCVAR_DEVELOPMENTONLY | Clients will only show this many boss ragdolls |
| cl_ragdoll_maxcount_generic | 45 | cl, FCVAR_DEVELOPMENTONLY | Clients will only show this many generic infected ragdolls |
| cl_ragdoll_maxcount_gib | 30 | cl, FCVAR_DEVELOPMENTONLY | Clients will only show this many gib ragdolls |
| cl_ragdoll_maxcount_special | 9 | cl, FCVAR_DEVELOPMENTONLY | Clients will only show this many special ragdolls |
| cl_ragdoll_maxcount_survivor | 3 | cl, FCVAR_DEVELOPMENTONLY | Clients will only show this many survivor ragdolls |
| cl_ragdoll_physics_enable | 1 | cl, FCVAR_NONE | Enable/disable ragdoll physics. |
| cl_ragdoll_reload | 0 | cl, FCVAR_NONE | Client - controls ragdoll reload. generated |
| cl_ragdoll_version | 1 | cl, FCVAR_NONE | Client - controls ragdoll version. generated |
| cl_reloadpostprocessparams | Command | cl, FCVAR_CHEAT | Reloads post-processing parameters for the local player's split-screen slot; with an argument reloads from a specified parameter set index. generated |
| cl_rematch_vote_in_progress | 0 | cl, FCVAR_NONE | Client - controls rematch vote in progress. generated |
| cl_removedecals | Command | cl, FCVAR_CHEAT | Remove the decals from the entity under the crosshair. |
| cl_report_soundpatch | Command | cl, FCVAR_NONE | reports client-side sound patch count |
| cl_resend | 6 | eng, FCVAR_NONE | Delay in seconds before the client will resend the 'connect' attempt |
| cl_ricochet_percent | 3 | cl, FCVAR_NONE | Percent chance a bullet will create a ricochet tracer (0..10) |
| cl_ricochet_percent_shotgun | 0 | cl, FCVAR_NONE | Percent chance a shotgun pellet will create a ricochet tracer (0..10) |
| cl_rosetta_debug | 0 | cl, FCVAR_NONE | Client - toggles rosetta (1 = on, 0 = off). generated |
| cl_rosetta_line_inner_radius | 25 | cl, FCVAR_NONE | Client - the effect radius for rosetta line inner. generated |
| cl_rosetta_line_outer_radius | 45 | cl, FCVAR_NONE | Client - the effect radius for rosetta line outer. generated |
| cl_rumblescale | 1.0 | cl, FCVAR_ARCHIVE, FCVAR_SS, FCVAR_RELEASE | Scale sensitivity of rumble effects (0 to 1.0) |
| cl_sceneentity_debug | 0 | cl, FCVAR_NONE | Display all thinking scene entities and its data. |
| cl_session | none | mm, FCVAR_DEVELOPMENTONLY, FCVAR_HIDDEN, FCVAR_USERINFO, FCVAR_SERVER_CAN_EXECUTE | Client - controls session. generated |
| cl_SetupAllBones | 0 | cl, FCVAR_NONE | Client - controls setupallbones. generated |
| cl_shadowtextureoverlaysize | 256 | cl, FCVAR_CHEAT | Client - controls shadowtextureoverlaysize. generated |
| cl_show_bounds_errors | 0 | cl, FCVAR_NONE | Client - toggles bounds errors (1 = on, 0 = off). generated |
| cl_show_path | 1 | cl, FCVAR_ARCHIVE | Client - toggles path (1 = on, 0 = off). generated |
| cl_show_splashes | 1 | cl, FCVAR_NONE | Client - toggles splashes (1 = on, 0 = off). generated |
| cl_show_tickets | 0 | cl, FCVAR_NONE | Client - toggles tickets (1 = on, 0 = off). generated |
| cl_showanimstate | -1 | cl, FCVAR_CHEAT | Show the (client) animation state for the specified entity (-1 for none). |
| cl_showanimstate_activities | 1 | cl, FCVAR_CHEAT | Show activities in the (client) animation state display. |
| cl_showanimstate_log | 0 | cl, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | 1 to output cl_showanimstate to Msg(). 2 to store in AnimStateClient.log. 3 for both. |
| cl_ShowBoneSetupEnts | 0 | cl, FCVAR_NONE | Show which entities are having their bones setup each frame. |
| cl_showerror | 0 | cl, FCVAR_NONE | Show prediction errors, 2 for above plus detailed field deltas. |
| cl_showfps | 0 | cl, FCVAR_RELEASE | Draw fps meter at top of screen (1 = fps, 2 = smooth fps, 3 = server MS, 4 = Show FPS and Log to file ) |
| cl_showhelp | 1 | cl, FCVAR_ARCHIVE | Set to 0 to not show on-screen help |
| cl_showpausedimage | 1 | cl, FCVAR_NONE | Show the 'Paused' image when game is paused. |
| cl_showpos | 0 | cl, FCVAR_RELEASE | Draw current position at top of screen |
| cl_ShowSunVectors | 0 | cl, FCVAR_NONE | Client - controls showsunvectors. generated |
| cl_showtextmsg | 1 | cl, FCVAR_NONE | Enable/disable text messages printing on the screen. |
| cl_simdbones | 0 | srv, cl, FCVAR_REPLICATED | Use SIMD bone setup. |
| cl_skipfastpath | 0 | cl, FCVAR_CHEAT | Set to 1 to stop all models that go through the model fast path from rendering |
| cl_skipslowpath | 0 | eng, cl, FCVAR_CHEAT | Set to 1 to skip any models that don't go through the model fast path |
| cl_smoke_alpha | 0.4 | cl, FCVAR_NONE | Client - controls smoke alpha. generated |
| cl_smoke_color_percent | 0.5 | cl, FCVAR_CHEAT | Client - the percentage for smoke color. generated |
| cl_smoke_far | 150 | cl, FCVAR_NONE | Client - controls smoke far. generated |
| cl_smoke_fog_percent | 0 | cl, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Client - the percentage for smoke fog. generated |
| cl_smoke_near | 0 | cl, FCVAR_NONE | Client - controls smoke near. generated |
| cl_smooth | 1 | cl, FCVAR_NONE | Smooth view/eye origin after prediction errors |
| cl_smoothtime | 0.1 | cl, FCVAR_NONE | Smooth client's view after prediction error over this many seconds |
| cl_soundemitter_reload | Command | cl, FCVAR_NONE | Flushes the sounds.txt system |
| cl_soundscape_flush | Command | cl, FCVAR_CHEAT, FCVAR_SERVER_CAN_EXECUTE | Flushes the client side soundscapes |
| cl_soundscape_printdebuginfo | Command | cl, FCVAR_NONE | print soundscapes |
| cl_sporeclipdistance | 512 | cl, FCVAR_CLIENTDLL, FCVAR_CHEAT | Client - controls sporeclipdistance. generated |
| cl_ss_origin | Command | cl, FCVAR_NONE | print origin in script format |
| cl_sun_decay_rate | 0.05 | cl, FCVAR_CHEAT | Client - the rate for sun decay. generated |
| cl_survivor_light_brightness | 4 | cl, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Client - controls survivor light brightness. generated |
| cl_survivor_light_cone | 0 | cl, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Client - controls survivor light cone. generated |
| cl_survivor_light_debug | 0 | cl, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Client - toggles light (1 = on, 0 = off). generated |
| cl_survivor_light_enable | 1 | cl, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Client - toggles light (1 = on, 0 = off). generated |
| cl_survivor_light_offset_x | 5 | cl, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Client - controls survivor light offset x. generated |
| cl_survivor_light_offset_y | 2 | cl, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Client - controls survivor light offset y. generated |
| cl_survivor_light_offset_z | 5 | cl, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Client - controls survivor light offset z. generated |
| cl_survivor_light_radius | 12 | cl, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Client - the effect radius for survivor light. generated |
| cl_survivor_light_rot | 0 | cl, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Client - controls survivor light rot. generated |
| cl_temp_health_fade | 0 | cl, FCVAR_NONE | temp health fades top to bottom |
| cl_temp_health_pulse_incap | 0 | cl, FCVAR_NONE | incap health pulses in the same fashion as temp health |
| cl_temp_health_pulse_rate | 2.5 | cl, FCVAR_NONE | temp health pulses this many times per second |
| cl_threaded_bone_setup | 0 | cl, FCVAR_NONE | Enable parallel processing of C_BaseAnimating::SetupBones() |
| cl_threaded_init | 0 | cl, FCVAR_NONE | Client - controls threaded init. generated |
| cl_tlucfastpath | 1 | cl, FCVAR_NONE | Client - controls tlucfastpath. generated |
| cl_tracer_whiz_distance | 72 | cl, FCVAR_NONE | Client - the distance for tracer whiz. generated |
| cl_tracers | 1 | cl, FCVAR_NONE | Client - controls tracers. generated |
| cl_transition_blur_fade_time | 2.0 | cl, FCVAR_NONE | Client - the time for transition blur fade. generated |
| cl_updatevisibility | Command | cl, FCVAR_NONE | Updates visibility bits. |
| cl_upspeed | 320 | cl, FCVAR_CHEAT | Client - controls upspeed. generated |
| cl_use_simd_bones | 1 | srv, cl, FCVAR_REPLICATED | 1 use SIMD bones 0 use scalar bones. |
| cl_use_update_interval | .2 | cl, FCVAR_CHEAT | Time between use target updates |
| cl_viewbob | 1 | cl, FCVAR_NONE | enables view bob |
| cl_viewbob_cyclerate_duck | 0.6 | cl, FCVAR_NONE | Speed of view bob while ducked |
| cl_viewbob_cyclerate_run | 0.4 | cl, FCVAR_NONE | Speed of view bob while running |
| cl_viewbob_cyclerate_walk | 0.8 | cl, FCVAR_NONE | Speed of view bob while walking |
| cl_viewbob_scale | 0.01 | cl, FCVAR_NONE | Size of view bob |
| cl_viewbob_scale_duck | 0.02 | cl, FCVAR_NONE | Size of view bob while ducked |
| cl_viewbob_up | 0.5 | cl, FCVAR_NONE | Percent of view bob that is above the eye pos |
| cl_viewmodelfovboomer | 50 | cl, FCVAR_DEVELOPMENTONLY | Client - controls viewmodelfovboomer. generated |
| cl_viewmodelfovhunter | 50 | cl, FCVAR_DEVELOPMENTONLY | Client - controls viewmodelfovhunter. generated |
| cl_viewmodelfovsmoker | 50 | cl, FCVAR_DEVELOPMENTONLY | Client - controls viewmodelfovsmoker. generated |
| cl_viewmodelfovsurvivor | 51 | cl, FCVAR_ARCHIVE, FCVAR_RELEASE | Client - controls viewmodelfovsurvivor. generated |
| cl_viewmodelfovtank | 50 | cl, FCVAR_DEVELOPMENTONLY | Client - controls viewmodelfovtank. generated |
| cl_viewmodelsclonedasworld | 1 | cl, FCVAR_NONE | Client - controls viewmodelsclonedasworld. generated |
| cl_viewtarget_clamp | 1 | cl, FCVAR_NONE | Client - controls viewtarget clamp. generated |
| cl_viewtarget_debug | 0 | cl, FCVAR_CHEAT | Client - toggles viewtarget (1 = on, 0 = off). generated |
| cl_viewtarget_offset | 0 | cl, FCVAR_CHEAT | Client - the offset for viewtarget. generated |
| cl_viewtarget_player | 0 | cl, FCVAR_CHEAT | Lock 3rd person spec looking into target's eyes |
| cl_vote_active | 0 | cl, FCVAR_NONE | Client - controls vote active. generated |
| cl_winddir | 0 | cl, FCVAR_CHEAT | Weather effects wind direction angle |
| cl_windspeed | 0 | cl, FCVAR_CHEAT | Weather effects wind speed scalar |
| cl_witch_glow_angry_b | 0 | cl, FCVAR_RELEASE | Color of angry witch glow |
| cl_witch_glow_angry_g | 0 | cl, FCVAR_RELEASE | Color of angry witch glow |
| cl_witch_glow_angry_r | 1.0 | cl, FCVAR_RELEASE | Color of angry witch glow |
| cl_witch_glow_idle_b | 0.2 | cl, FCVAR_RELEASE | Color of idle witch glow |
| cl_witch_glow_idle_g | 0.4 | cl, FCVAR_RELEASE | Color of idle witch glow |
| cl_witch_glow_idle_r | 0.2 | cl, FCVAR_RELEASE | Color of idle witch glow |
| cl_witch_glow_range | 1500 | cl, FCVAR_RELEASE | Distance at which the witch stops glowing |
| cl_witch_light_brightness | 5 | cl, FCVAR_CHEAT | Client - controls witch light brightness. generated |
| cl_witch_light_color_b | 0 | cl, FCVAR_CHEAT | Client - controls witch light color b. generated |
| cl_witch_light_color_g | 0 | cl, FCVAR_CHEAT | Client - controls witch light color g. generated |
| cl_witch_light_color_r | 255 | cl, FCVAR_CHEAT | Client - controls witch light color r. generated |
| cl_witch_light_cone | 45 | cl, FCVAR_CHEAT | Client - controls witch light cone. generated |
| cl_witch_light_debug | 0 | cl, FCVAR_CHEAT | Client - toggles light (1 = on, 0 = off). generated |
| cl_witch_light_enable | 1 | cl, FCVAR_CHEAT | Client - toggles light (1 = on, 0 = off). generated |
| cl_witch_light_offset_x | 10 | cl, FCVAR_CHEAT | Client - controls witch light offset x. generated |
| cl_witch_light_offset_y | 0 | cl, FCVAR_CHEAT | Client - controls witch light offset y. generated |
| cl_witch_light_offset_z | 35 | cl, FCVAR_CHEAT | Client - controls witch light offset z. generated |
| cl_witch_light_offset_z_max | 30 | cl, FCVAR_CHEAT | Client - the maximum value for witch light offset z. generated |
| cl_witch_light_radius | 60 | cl, FCVAR_CHEAT | Client - the effect radius for witch light. generated |
| cl_wpn_sway_interp | 0.1 | cl, FCVAR_CLIENTDLL | Client - controls wpn sway interp. generated |
| cl_wpn_sway_scale | 1.0 | cl, FCVAR_CLIENTDLL, FCVAR_CHEAT | Client - a scaling multiplier for wpn sway. generated |
| cl_yawspeed | 210 | cl, FCVAR_NONE | Client - controls yawspeed. generated |
| claw_force | 240 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Force with witch the claw shoves other zombies away |
| claw_range | 52 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Range of the Claw weapon |
| claw_range_down | 70 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Range of the Claw weapon when looking straight down, so it can reach your feet from your eyes. |
| claw_swing_duration | 0.2 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | how long it lasts for swing. generated |
| claw_swing_interval | 1 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | the interval between occurrences for swing. generated |
| claw_swing_miss_interval | 0.5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | the interval between occurrences for swing miss. generated |
| clear_attribute | Command | srv, FCVAR_CHEAT | Remove given attribute from all areas in the selected set. |
| clear_debug_overlays | Command | srv, FCVAR_NONE | clears debug overlays |
| cleared_wanderer_respawn_chance | 0 | srv, FCVAR_CHEAT | Chance to replenish wanderers in cleared nav areas |
| client_ragdoll | C_ClientRagdoll | cl, FCVAR_CLIENTDLL, FCVAR_USERINFO, FCVAR_UNLOGGED | none |
| client_ragdoll2 | C_ClientRagdoll2 | cl, FCVAR_CLIENTDLL, FCVAR_USERINFO, FCVAR_UNLOGGED | none |
| clientport | 27005 | eng, FCVAR_NONE | Host game client port |
| closecaption | 0 | eng, cl, FCVAR_ARCHIVE, FCVAR_USERINFO | Enable close captioning. |
| cmd | Command | eng, FCVAR_NONE | Forward command to server. |
| cmd1 | Command | eng, FCVAR_NONE | sets userinfo string for split screen player in slot 1 |
| cmd2 | Command | eng, FCVAR_NONE | sets userinfo string for split screen player in slot 2 |
| cmd3 | Command | eng, FCVAR_NONE | sets userinfo string for split screen player in slot 3 |
| cmd4 | Command | eng, FCVAR_NONE | sets userinfo string for split screen player in slot 4 |
| cola_bottles_use_duration | 1.95 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | how long it lasts for bottles use. generated |
| cola_bottles_use_range | 75 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | the effective range for bottles use. generated |
| cola_bottles_use_tolerance | 0.1 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | none |
| collect_entity_model_name | Command | srv, FCVAR_CHEAT | Collect model names of the entities you're pointing at |
| collision_shake_amp | 0.2 | srv, FCVAR_NONE | none |
| collision_shake_freq | 0.5 | srv, FCVAR_NONE | none |
| collision_shake_time | 0.5 | srv, FCVAR_NONE | the time for shake. generated |
| collision_test | Command | srv, FCVAR_CHEAT | Tests collision system |
| commentary_available | 0 | srv, FCVAR_NONE | Automatically set by the game when a commentary file is available for the current map. |
| commentary_cvarsnotchanging | Command | srv, FCVAR_NONE | Signals to the commentary system that cvars are not being changed, clearing the pending-change flag in g_CommentarySystem. generated |
| commentary_finishnode | Command | srv, FCVAR_NONE | Forcibly finishes the currently active commentary node by calling FinishCommentary on the active CPointCommentaryNode. generated |
| commentary_showmodelviewer | Command | cl, FCVAR_NONE | Display the commentary model viewer. Usage: commentary_showmodelviewer <model name> <optional attached model name> |
| common_dps_spew | 0 | srv, FCVAR_DEVELOPMENTONLY | none |
| common_dps_window | 2.0f | srv, FCVAR_DEVELOPMENTONLY | none |
| con_logfile | 2914772 | eng, FCVAR_NONE | Console output gets written to this file |
| con_timestamp | 0 | eng, FCVAR_NONE | Prefix console.log entries with timestamps |
| coop | 0 | eng, FCVAR_NOTIFY | Cooperative play. |
| cpu_level | 3 | cl, FCVAR_NONE | CPU Level - Default: High |
| crash | Command | eng, FCVAR_CHEAT | Cause the engine to crash (Debug!!) |
| create_flashlight | Command | srv, FCVAR_CHEAT | Creates an env_projectedtexture entity at the command client's eye position and angles, optionally naming it. generated |
| CreateHairball | Command | cl, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | none |
| CreatePredictionError | Command | srv, FCVAR_CHEAT | Create a prediction error |
| crosshair | 1 | cl, FCVAR_ARCHIVE | none |
| cs_make_vip | Command | srv, FCVAR_NONE | Marks a player as the VIP |
| cs_ShowStateTransitions | -2 | srv, FCVAR_CHEAT | cs_ShowStateTransitions <ent index or -1 for all>. Show player state transitions. |
| current_flow_distance | Command | srv, FCVAR_CHEAT | Reports the flow distance for the local player |
| cvarlist | Command | eng, FCVAR_NONE | Show the list of convars/concommands. |
| cycler_weapon | C_WeaponCycler | cl, FCVAR_HIDDEN, FCVAR_PROTECTED, FCVAR_SPONLY, FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_UNLOGGED | none |
| +duck | Command | cl, FCVAR_NONE | none |
| -duck | Command | cl, FCVAR_NONE | none |
| dbghist_addline | Command | srv, FCVAR_NONE | Add a line to the debug history. Format: <category id> <line> |
| dbghist_dump | Command | srv, FCVAR_NONE | Dump the debug history to the console. Format: <category id> Categories: 0: Entity I/O 1: AI Decisions 2: Scene Print 3: Alyx Blind 4: Log of damage done to player |
| deathmatch | 0 | eng, FCVAR_NOTIFY | Running a deathmatch server. |
| debug_l4dverbose | 1 | srv, FCVAR_NONE | Add more l4d specific data to the bug report. |
| debug_materialmodifycontrol | 0 | srv, FCVAR_NONE | toggles materialmodifycontrol (1 = on, 0 = off). generated |
| debug_materialmodifycontrol_client | 0 | cl, FCVAR_NONE | toggles materialmodifycontrol client (1 = on, 0 = off). generated |
| debug_overlay_fullposition | 0 | srv, FCVAR_NONE | toggles overlay fullposition (1 = on, 0 = off). generated |
| debug_physimpact | 0 | srv, FCVAR_NONE | toggles physimpact (1 = on, 0 = off). generated |
| debug_touchlinks | 0 | srv, FCVAR_NONE | Spew touch link activity |
| debug_visibility_monitor | 0 | srv, FCVAR_CHEAT | toggles visibility monitor (1 = on, 0 = off). generated |
| debug_zombie_panel | 0 | cl, FCVAR_CHEAT | -1 = Too Far 1 = Tank 2 = Someone else tank |
| decalfrequency | 10 | srv, FCVAR_NOTIFY | none |
| default_fov | 90 | cl, FCVAR_CHEAT | none |
| defibrillator_return_to_life_time | 3.0 | srv, FCVAR_CHEAT | the time for return to life. generated |
| defibrillator_use_duration | 3 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | how long it lasts for use. generated |
| developer | 0 | srv, eng, cl, FCVAR_RELEASE | Set developer message level |
| devshots_nextmap | Command | eng, FCVAR_NONE | Used by the devshots system to go to the next map in the devshots maplist. |
| differences | Command | eng, FCVAR_NONE | Show all convars which are not at their default values. |
| director_adrenaline_density | 6.48 | srv, FCVAR_CHEAT | Items per 100 yards square |
| director_afk_timeout | 45 | srv, FCVAR_NOTIFY | Humans idle longer than this many seconds will be forced to spectator mode |
| director_ai_tanks | 0 | srv, FCVAR_CHEAT | AI Director - controls ai tanks. generated |
| director_allow_infected_bots | 1 | srv, FCVAR_NONE | Allow bots to fill empty slots on the infected team |
| director_always_allow_wanderers | 0 | srv, FCVAR_CHEAT | AI Director - toggles always wanderers (1 = on, 0 = off). generated |
| director_ammo_density | 6.48 | srv, FCVAR_CHEAT | Items per 100 yards square |
| director_begin_script | Command | srv, FCVAR_CHEAT | Begin a director script |
| director_build_up_min_interval | 15 | srv, FCVAR_CHEAT | AI Director - the interval between occurrences for build up min. generated |
| director_clear_count | 2.0 | srv, FCVAR_CHEAT | AI Director - the count for clear. generated |
| director_clear_timeout | 10.0 | srv, FCVAR_CHEAT | AI Director - controls clear timeout. generated |
| director_configurable_weapon_spawn_density | -1.0 | srv, FCVAR_CHEAT | Items per 100 yards square (-1 to spawn all) |
| director_convert_pills | 1 | srv, FCVAR_CHEAT | AI Director - controls convert pills. generated |
| director_convert_pills_critical_health | 50 | srv, FCVAR_CHEAT | AI Director - health for convert pills critical. generated |
| director_convert_pills_to_defib_health | 25 | srv, FCVAR_CHEAT | AI Director - health for convert pills to defib. generated |
| director_cs_weapon_spawn_chance | 0.25 | srv, FCVAR_CHEAT | AI Director - the probability (0-1) for cs weapon spawn. generated |
| director_custom_finale_tank_spacing | 10.0 | srv, FCVAR_CHEAT | AI Director - controls custom finale tank spacing. generated |
| director_debug | 0 | srv, FCVAR_CHEAT | AI Director - toggles this behavior (1 = on, 0 = off). generated |
| director_debug_revisit | 0 | srv, FCVAR_CHEAT | AI Director - toggles revisit (1 = on, 0 = off). generated |
| director_debug_scavenge_items | 0 | srv, FCVAR_CHEAT | AI Director - toggles items (1 = on, 0 = off). generated |
| director_debug_threat_placement | 0 | srv, FCVAR_CHEAT | AI Director - toggles threat placement (1 = on, 0 = off). generated |
| director_defibrillator_density | 6.48 | srv, FCVAR_CHEAT | Items per 100 yards square |
| director_end_script | Command | srv, FCVAR_CHEAT | End a director script |
| director_finale_item_cluster_count | 3 | srv, FCVAR_CHEAT | How many clusters of items will be populated in the finale |
| director_finale_panic_waves | 2 | srv, FCVAR_CHEAT | AI Director - controls finale panic waves. generated |
| director_finale_stage_delay | 5 | srv, FCVAR_CHEAT | AI Director - the delay before it happens for finale stage. generated |
| director_force_background | 0 | srv, FCVAR_CHEAT | Forces background map population logic for testing |
| director_force_panic_event | Command | srv, FCVAR_CHEAT | Forces a 'PanicEvent' to occur |
| director_force_scripted_panic_event | Command | srv, FCVAR_CHEAT | Force the specified scripted panic event to happen |
| director_force_tank | 0 | srv, FCVAR_CHEAT | AI Director - toggles this behavior (1 = on, 0 = off). generated |
| director_force_versus_start | Command | srv, FCVAR_CHEAT | Force start the versus game, so PZs can spawn even if survivors are still in the safe room |
| director_force_witch | 0 | srv, FCVAR_CHEAT | AI Director - toggles this behavior (1 = on, 0 = off). generated |
| director_gas_can_density | 6.48 | srv, FCVAR_CHEAT | Items per 100 yards square |
| director_gauntlet_movement_bonus | 5.0 | srv, FCVAR_CHEAT | If you don't cross the movement threshold in DirectorGauntletMovementTimer seconds, you will get this much bonus time added between mobs. |
| director_gauntlet_movement_bonus_max | 30.0 | srv, FCVAR_CHEAT | Maximum amount of bonus time you can accumulate from not moving. |
| director_gauntlet_movement_threshold | 500.0 | srv, FCVAR_CHEAT | If you move less than this in DirectorGauntletMovementTimer seconds, you will get an increasing break between mobs. |
| director_gauntlet_movement_timer_length | 10.0 | srv, FCVAR_CHEAT | If you don't cross the movement threshold in this amount of time, you get increasing break time added between mobs. |
| director_gauntlet_tank_kite_distance | 3000.0 | srv, FCVAR_CHEAT | How far you have to progress after a gauntlet tank spawn before the horde fires up again. |
| director_ingress_range | 3000 | srv, FCVAR_CHEAT | AI Director - the effective range for ingress. generated |
| director_intensity_relax_allow_wanderers_threshold | 0.3 | srv, FCVAR_CHEAT | All survivors must be below this intensity during RELAX for wandering zombies to be spawned |
| director_intensity_relax_allow_wanderers_threshold_expert | 0.8 | srv, FCVAR_CHEAT | All survivors must be below this intensity during RELAX for wandering zombies to be spawned |
| director_intensity_relax_allow_wanderers_threshold_hard | 0.5 | srv, FCVAR_CHEAT | All survivors must be below this intensity during RELAX for wandering zombies to be spawned |
| director_intensity_relax_threshold | 0.9 | srv, FCVAR_CHEAT | All survivors must be below this intensity before a Peak is allowed to switch to Relax (in addition to the normal peak timer) |
| director_intensity_threshold | 0.9 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | AI Director - the threshold for intensity. generated |
| director_item_cluster_range | 50 | srv, FCVAR_CHEAT | Scavenge items of the same kind that are this close to each other are considered a single 'cluster' for population purposes |
| director_item_placement_method | 1 | srv, FCVAR_CHEAT | Which scavenge item placement method to use (0 = old, 1 = new) |
| director_item_placement_spew | 0 | srv, FCVAR_CHEAT | Whether director item placement should spew a bunch of stats about what it did. |
| director_log_scavenge_items | Command | srv, FCVAR_DEVELOPMENTONLY | Writes out a log of the scavenge items on this map (for debugging) |
| director_magnum_spawn_density | -1.0 | srv, FCVAR_CHEAT | Items per 100 yards square (-1 to spawn all) |
| director_max_threat_areas | 4 | srv, FCVAR_CHEAT | AI Director - controls max threat areas. generated |
| director_melee_weapon_density | 6.48 | srv, FCVAR_CHEAT | Items per 100 yards square |
| director_min_start_players | 1 | srv, FCVAR_NONE | Freezes players until this # of players have joined, then starts mission |
| director_molotov_density | 6.48 | srv, FCVAR_CHEAT | Items per 100 yards square |
| director_music_dynamic_mob_size | 25 | srv, FCVAR_CHEAT | Spawning a mob this large can play music |
| director_music_dynamic_mobstop_size | 8 | srv, FCVAR_CHEAT | When a mob gets to this size we think about stopping the music |
| director_music_dynamic_scanmobstop_size | 3 | srv, FCVAR_CHEAT | When see less than this many of a mob, music stops |
| director_must_create_all_scavenge_items | 0 | srv, FCVAR_CHEAT | AI Director - controls must create all scavenge items. generated |
| director_no_bosses | 0 | srv, FCVAR_CHEAT | Disable boss spawns |
| director_no_death_check | 0 | srv, FCVAR_CHEAT | Disable survivor team death ending scenario |
| director_no_mobs | 0 | srv, FCVAR_CHEAT | Disable mob rushes |
| director_no_specials | 0 | srv, FCVAR_CHEAT | Disable PZ spawns |
| director_no_survivor_bots | 0 | srv, FCVAR_CHEAT | Disable filling out the survivor team with bots |
| director_num_reserved_wanderers | 0 | srv, FCVAR_CHEAT | AI Director - controls num reserved wanderers. generated |
| director_output_population_visit | 0 | srv, FCVAR_CHEAT | AI Director - controls output population visit. generated |
| director_oxygen_tank_density | 6.48 | srv, FCVAR_CHEAT | Items per 100 yards square |
| director_pain_pill_density | 6.48 | srv, FCVAR_CHEAT | Items per 100 yards square |
| director_panic_forever | 0 | srv, FCVAR_CHEAT | Panic events never end |
| director_panic_wave_pause_max | 7 | srv, FCVAR_CHEAT | AI Director - the maximum value for panic wave pause. generated |
| director_panic_wave_pause_min | 5 | srv, FCVAR_CHEAT | AI Director - the minimum value for panic wave pause. generated |
| director_per_map_weapon_upgrade_chance | 0.25 | srv, FCVAR_CHEAT | AI Director - the probability (0-1) for per map weapon upgrade. generated |
| director_pipe_bomb_density | 6.48 | srv, FCVAR_CHEAT | Items per 100 yards square |
| director_pistol_density | 4 | srv, FCVAR_CHEAT | Items per 100 yards square |
| director_print_player_counts | Command | srv, FCVAR_NONE | Prints out counts of connected players and transitioning players (for debugging) |
| director_propane_tank_density | 6.48 | srv, FCVAR_CHEAT | Items per 100 yards square |
| director_ready_duration | 60 | srv, FCVAR_CHEAT | If nonzero, survivor team has this amount of time to get ready before starting out |
| director_ready_radius | 300 | srv, FCVAR_CHEAT | The distance survivors can move from the starting weapons during the ready period |
| director_relax_max_flow_travel | 3000 | srv, FCVAR_CHEAT | AI Director - controls relax max flow travel. generated |
| director_relax_max_interval | 45 | srv, FCVAR_CHEAT | AI Director - the interval between occurrences for relax max. generated |
| director_relax_min_interval | 30 | srv, FCVAR_CHEAT | AI Director - the interval between occurrences for relax min. generated |
| director_report | Command | srv, FCVAR_CHEAT | Prints a snapshot of the director's state |
| director_report_scavenge_items | Command | srv, FCVAR_CHEAT | Dump to the log all the scavengable items |
| director_report_screen_delay | 10 | srv, FCVAR_NONE | AI Director - the delay before it happens for report screen. generated |
| director_scavenge_item_override | 0 | srv, FCVAR_CHEAT | Override map-specified item densities with cvar values for tuning |
| director_short_finale | 0 | srv, FCVAR_CHEAT | Short finale for testing escape vehicles |
| director_show_intensity | 0 | cl, FCVAR_CHEAT | AI Director - toggles intensity (1 = on, 0 = off). generated |
| director_solve_item_density | Command | srv, FCVAR_CHEAT | Pass the number of items you'd want in this map and this spits out the map density value |
| director_special_battlefield_respawn_interval | 10 | srv, FCVAR_CHEAT | AI Director - the interval between occurrences for special battlefield respawn. generated |
| director_special_finale_offer_length | 10 | srv, FCVAR_CHEAT | How long is given to a player to accept the offer of a special zombie during the finale. |
| director_special_initial_spawn_delay_max | 60 | srv, FCVAR_CHEAT | AI Director - the maximum value for special initial spawn delay. generated |
| director_special_initial_spawn_delay_max_extra | 180 | srv, FCVAR_CHEAT | AI Director - controls special initial spawn delay max extra. generated |
| director_special_initial_spawn_delay_min | 30 | srv, FCVAR_CHEAT | AI Director - the minimum value for special initial spawn delay. generated |
| director_special_original_offer_length | 30 | srv, FCVAR_CHEAT | How long is given to the first player to accept the offer of a special zombie. |
| director_special_respawn_interval | 45 | srv, FCVAR_CHEAT | AI Director - the interval between occurrences for special respawn. generated |
| director_spectate_specials | 0 | srv, FCVAR_CHEAT | Allow spectating zombies |
| director_start | Command | srv, FCVAR_CHEAT | Restores spawning of all wanderers, mobs, specials, and bosses |
| director_stop | Command | srv, FCVAR_CHEAT | Shuts off all wanderers, mobs, specials, and bosses |
| director_super_weapon_density | 6.48 | srv, FCVAR_CHEAT | Items per 100 yards square |
| director_survival_setup_time | 0 | srv, FCVAR_NONE | Time limit to set up before the round auto-starts. |
| director_survivor_movement_window | 10.0 | srv, FCVAR_CHEAT | AI Director - controls survivor movement window. generated |
| director_sustain_peak_max_time | 5 | srv, FCVAR_CHEAT | AI Director - the time for sustain peak max. generated |
| director_sustain_peak_min_time | 3 | srv, FCVAR_CHEAT | AI Director - the time for sustain peak min. generated |
| director_tank_bypass_max_flow_travel | 1500 | srv, FCVAR_CHEAT | AI Director - controls tank bypass max flow travel. generated |
| director_tank_checkpoint_interval | 15 | srv, FCVAR_CHEAT | Min time after leaving a checkpoint that a tank can spawn |
| director_tank_force_offer | 0 | srv, FCVAR_CHEAT | Forces the director to offer a tank |
| director_tank_lottery_entry_time | 0.1 | srv, FCVAR_CHEAT | Time it takes for entry into the tank lottery |
| director_tank_lottery_selection_time | 4 | srv, FCVAR_CHEAT | Time it takes for selection in the tank lottery |
| director_tank_max_interval | 500 | srv, FCVAR_CHEAT | AI Director - the interval between occurrences for tank max. generated |
| director_tank_min_interval | 350 | srv, FCVAR_CHEAT | AI Director - the interval between occurrences for tank min. generated |
| director_tank_offer_debug | 0 | srv, FCVAR_CHEAT | AI Director - toggles offer (1 = on, 0 = off). generated |
| director_test_loop | 0 | srv, FCVAR_CHEAT | Allow a team of nothing but bots, advance through maps and loop back to start |
| director_test_loop_restarts_before_rotate | 4 | srv, FCVAR_CHEAT | When looping and rotating, how many times to restart before moving to next campaign |
| director_test_loop_rotate_maps | 1 | srv, FCVAR_CHEAT | When looping, advance to the next map when reach end of campaign |
| director_test_loop_time | 3 | srv, FCVAR_CHEAT | When looping, stay in each map for at most the amount of time, in minutes, specified |
| director_threat_clear_radius | 500 | srv, FCVAR_CHEAT | Prevent wandering zombies within this radius of threats |
| director_threat_max_separation | 5000 | srv, FCVAR_CHEAT | AI Director - controls threat max separation. generated |
| director_threat_min_separation | 5000 | srv, FCVAR_CHEAT | AI Director - controls threat min separation. generated |
| director_threat_radius | 1000 | srv, FCVAR_CHEAT | AI Director - the effect radius for threat. generated |
| director_transition_timeout | 120 | srv, FCVAR_CHEAT | Duration (in seconds) to wait for survivors to transition across changelevels |
| director_unfreeze_time | 55 | srv, FCVAR_CHEAT | Duration (in seconds) to wait to unfreeze a team after the first player has connected |
| director_upgradepack_density | 6.48 | srv, FCVAR_CHEAT | Items per 100 yards square |
| director_vomitjar_density | 6.48 | srv, FCVAR_CHEAT | Items per 100 yards square |
| director_vs_convert_pills | 0.5 | srv, FCVAR_NONE | What fraction of pain pills should be converted to health kits in vs mode |
| director_weapon_cluster_range | 100 | srv, FCVAR_CHEAT | Scavenge weapons within this range are selected to be of the same tier, and not contain duplicate types |
| disable_dynamic_prop_loading | 0 | srv, FCVAR_CHEAT | If non-zero when a map loads, dynamic props won't be loaded |
| disable_static_prop_loading | 0 | eng, FCVAR_CHEAT | If non-zero when a map loads, static props won't be loaded |
| disconnect | Command | eng, FCVAR_NONE | Disconnect game from server. |
| dismount | Command | srv, FCVAR_CHEAT | Dismounts a survivor as a jockey |
| disp_dynamic | 0 | eng, FCVAR_NONE | none |
| dispcoll_drawplane | 0 | srv, FCVAR_NONE | none |
| display_elapsedtime | Command | eng, FCVAR_CHEAT | Displays how much time has elapsed since the game started |
| display_game_events | 0 | eng, FCVAR_CHEAT | none |
| displaysoundlist | 0 | srv, FCVAR_NONE | none |
| dlight_debug | Command | cl, FCVAR_CHEAT | Creates a dlight in front of the player |
| drawcross | Command | srv, FCVAR_CHEAT | Draws a cross at the given location Arguments: x y z |
| drawline | Command | srv, FCVAR_CHEAT | Draws line between two 3D Points. Green if no collision Red is collides with something Arguments: x1 y1 z1 x2 y2 z2 |
| dt_ShowPartialChangeEnts | 0 | eng, FCVAR_NONE | (SP only) - show entities that were copied using small optimized lists (FL_EDICT_PARTIAL_CHANGE). |
| dt_UsePartialChangeEnts | 1 | eng, FCVAR_NONE | (SP only) - enable FL_EDICT_PARTIAL_CHANGE optimization. |
| dti_flush | Command | eng, FCVAR_NONE | Write out the datatable instrumentation files (you must run with -dti for this to work). |
| dtwarning | 0 | eng, FCVAR_NONE | Print data table warnings? |
| dtwatchclass | 2914772 | eng, FCVAR_NONE | Watch all fields encoded with this table. |
| dtwatchent | -1 | eng, FCVAR_NONE | Watch this entities data table encoding. |
| dtwatchvar | 2914772 | eng, FCVAR_NONE | Watch the named variable. |
| dump_avatar_info | Command | srv, FCVAR_NONE | Print out avatar info of each plaeyr |
| dump_entity_sizes | Command | srv, FCVAR_CHEAT | Print sizeof(entclass) |
| dump_globals | Command | srv, FCVAR_NONE | Dump all global entities/states |
| dump_pz_data | Command | srv, FCVAR_NONE | Dump PZ data |
| dump_server_demo | Command | srv, FCVAR_NONE | dump_sever_demo <filename> |
| dumpentityfactories | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Lists all entity factory names. |
| dumpeventqueue | Command | srv, FCVAR_NONE | Dump the contents of the Entity I/O event queue to the console. |
| dumpgamestringtable | Command | srv, FCVAR_CHEAT | Dump the contents of the game string table to the console. |
| dumpstringtables | Command | eng, FCVAR_NONE | Print string tables to console. |
| echo | Command | eng, FCVAR_SERVER_CAN_EXECUTE | Echo text to console. |
| elevator_movedelay | 0.75 | srv, FCVAR_DEVELOPMENTONLY | Time delay for elevator movement start. |
| enable_skeleton_draw | 0 | cl, FCVAR_CHEAT | Render skeletons in wireframe |
| endround | Command | srv, FCVAR_CHEAT | End the current round. |
| engine_no_focus_sleep | 50 | eng, FCVAR_ARCHIVE | none |
| english | 1 | cl, FCVAR_USERINFO | If set to 1, running the english language set of assets. |
| ent_absbox | Command | srv, FCVAR_CHEAT | Displays the total bounding box for the given entity(s) in green. Some entites will also display entity specific overlays. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| ent_attachments | Command | srv, FCVAR_CHEAT | Displays the attachment points on an entity. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| ent_autoaim | Command | srv, FCVAR_CHEAT | Displays the entity's autoaim radius. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| ent_bbox | Command | srv, FCVAR_CHEAT | Displays the movement bounding box for the given entity(ies) in orange. Some entites will also display entity specific overlays. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| ent_call | Command | srv, FCVAR_CHEAT | ent_call <funcname> <option:entname> calls function on current look target or filtername, checks on ent, then root, then mode, then map scope |
| ent_cancelpendingentfires | Command | srv, FCVAR_NONE | Cancels all ent_fire created outputs that are currently waiting for their delay to expire. |
| ent_create | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Creates an entity of the given type where the player is looking. |
| ent_debugkeys | 13973954 | srv, FCVAR_NONE | none |
| ent_dump | Command | srv, FCVAR_CHEAT | Usage: ent_dump <entity name> |
| ent_fire | Command | srv, FCVAR_CHEAT | Usage: ent_fire <target> [action] [value] [delay] |
| ent_info | Command | srv, FCVAR_CHEAT | Usage: ent_info <class name> |
| ent_keyvalue | Command | srv, FCVAR_CHEAT | Applies the comma delimited key=value pairs to the entity with the given Hammer ID. Format: ent_keyvalue <entity id> <key1>=<value1>,<key2>=<value2>,...,<keyN>=<valueN> |
| ent_messages | Command | srv, FCVAR_CHEAT | Toggles input/output message display for the selected entity(ies). The name of the entity will be displayed as well as any messages that it sends or receives. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| ent_messages_draw | 0 | srv, FCVAR_CHEAT | Visualizes all entity input/output activity. |
| ent_name | Command | srv, FCVAR_CHEAT | Sets entity name debug bits on all entities matching the given name, causing them to display their targetname in the debug overlay. generated |
| ent_orient | Command | srv, FCVAR_CHEAT | Orient the specified entity to match the player's angles. By default, only orients target entity's YAW. Use the 'allangles' option to orient on all axis. Format: ent_orient <entity name> <optional: allangles> |
| ent_pause | Command | srv, FCVAR_CHEAT | Toggles pausing of input/output message processing for entities. When turned on processing of all message will stop. Any messages displayed with 'ent_messages' will stop fading and be displayed indefinitely. To step through the messages one by one use 'ent_step'. |
| ent_pivot | Command | srv, FCVAR_CHEAT | Displays the pivot for the given entity(ies). (y=up=green, z=forward=blue, x=left=red). Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| ent_rbox | Command | srv, FCVAR_CHEAT | Displays the total bounding box for the given entity(s) in green. Some entites will also display entity specific overlays. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| ent_remove | Command | srv, FCVAR_CHEAT | Removes the given entity(s) Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| ent_remove_all | Command | srv, FCVAR_CHEAT | Removes all entities of the specified type Arguments: {entity_name} / {class_name} |
| ent_rotate | Command | srv, FCVAR_CHEAT | Rotates an entity by a specified # of degrees |
| ent_script_dump | Command | srv, FCVAR_CHEAT | Dumps the names and values of this entity's script scope to the console Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| ent_setang | Command | srv, FCVAR_CHEAT | Set entity angles |
| ent_setname | Command | srv, FCVAR_CHEAT | Sets the targetname of the given entity(s) Arguments: {new entity name} {entity_name} / {class_name} / no argument picks what player is looking at |
| ent_setpos | Command | srv, FCVAR_CHEAT | Move entity to position |
| ent_show_contexts | 0 | srv, FCVAR_NONE | Show entity contexts in ent_text display |
| ent_show_response_criteria | Command | srv, FCVAR_CHEAT | Print, to the console, an entity's current criteria set used to select responses. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| ent_steadystate_batchsize | 20 | srv, FCVAR_NONE | Max number of entities to transmit to player |
| ent_steadystate_cooldown | 5.0 | srv, FCVAR_NONE | Time in seconds after player state changes before steady state changes can occur. |
| ent_steadystate_delay | 5 | srv, FCVAR_NONE | Time in seconds without network state changes until an entity is considered for trickle updates |
| ent_steadystate_enable | 1 | srv, FCVAR_NONE | toggles ent steadystate (1 = on, 0 = off). generated |
| ent_steadystate_interval | 0.1 | srv, FCVAR_NONE | Rate at which entities can be trickled to players |
| ent_step | Command | srv, FCVAR_CHEAT | When 'ent_pause' is set this will step through one waiting input / output message at a time. |
| ent_teleport | Command | srv, FCVAR_CHEAT | Teleport the specified entity to where the player is looking. Format: ent_teleport <entity name> |
| ent_text | Command | srv, FCVAR_CHEAT | Displays text debugging information about the given entity(ies) on top of the entity (See Overlay Text) Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| ent_text_allow_script | 0 | srv, FCVAR_CHEAT | toggles ent text script (1 = on, 0 = off). generated |
| ent_viewoffset | Command | srv, FCVAR_CHEAT | Displays the eye position for the given entity(ies) in red. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| env_sprite | CSprite | cl, FCVAR_CLIENTDLL, FCVAR_ARCHIVE, FCVAR_USERINFO, FCVAR_PRINTABLEONLY | none |
| env_sprite_oriented | CSpriteOriented | cl, FCVAR_CLIENTDLL, FCVAR_ARCHIVE, FCVAR_USERINFO, FCVAR_PRINTABLEONLY | none |
| exec | Command | eng, FCVAR_NONE | Execute script file. |
| exit | Command | eng, FCVAR_NONE | Exit the engine. |
| explode | Command | srv, FCVAR_CHEAT | Kills the player with explosive damage |
| explodevector | Command | srv, FCVAR_CHEAT | Kills a player applying an explosive force. Usage: explodevector <player> <x value> <y value> <z value> |
| +forward | Command | cl, FCVAR_NONE | none |
| -forward | Command | cl, FCVAR_NONE | none |
| fade_crosshair | Command | srv, FCVAR_CHEAT | Fades the prop being looked at |
| fade_immediately | 0 | srv, FCVAR_CHEAT | none |
| fadein | Command | srv, FCVAR_CHEAT | fadein {time r g b}: Fades the screen in from black or from the specified color over the given number of seconds. |
| fadeout | Command | srv, FCVAR_CHEAT | fadeout {time r g b}: Fades the screen to black or to the specified color over the given number of seconds. |
| fall_speed_fatal | 720 | srv, FCVAR_NONE | none |
| fall_speed_safe | 560 | srv, FCVAR_NONE | none |
| fidget_max_interval | 20 | srv, FCVAR_NONE | the interval between occurrences for max. generated |
| fidget_min_interval | 10 | srv, FCVAR_NONE | the interval between occurrences for min. generated |
| find_ent | Command | srv, FCVAR_CHEAT | Find and list all entities with classnames or targetnames that contain the specified substring. Format: find_ent <substring> |
| find_ent_index | Command | srv, FCVAR_CHEAT | Display data for entity matching specified index. Format: find_ent_index <index> |
| findflags | Command | eng, FCVAR_NONE | Find concommands by flags. |
| fire_absorbrate | 3 | srv, FCVAR_NONE | Fire/burn - controls absorbrate. generated |
| fire_dmgbase | 3 | srv, FCVAR_NONE | Fire/burn - controls dmgbase. generated |
| fire_dmginterval | 1.0 | srv, FCVAR_NONE | Fire/burn - controls dmginterval. generated |
| fire_dmgscale | 0.1 | srv, FCVAR_NONE | Fire/burn - controls dmgscale. generated |
| fire_extabsorb | 5 | srv, FCVAR_NONE | Fire/burn - controls extabsorb. generated |
| fire_extscale | 12 | srv, FCVAR_NONE | Fire/burn - controls extscale. generated |
| fire_growthrate | 1.0 | srv, FCVAR_NONE | Fire/burn - controls growthrate. generated |
| fire_heatscale | 1.0 | srv, FCVAR_NONE | Fire/burn - controls heatscale. generated |
| fire_incomingheatscale | 0.1 | srv, FCVAR_NONE | Fire/burn - controls incomingheatscale. generated |
| fire_maxabsorb | 50 | srv, FCVAR_NONE | Fire/burn - controls maxabsorb. generated |
| firetarget | Command | srv, FCVAR_CHEAT | Fires the console target, triggering the OnUser/Use input on entities matching the given name from the command client. generated |
| first_aid_heal_percent | 0.8 | srv, FCVAR_CHEAT | Percent of injuries to heal |
| first_aid_kit_max_heal | 100 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | none |
| first_aid_kit_use_duration | 5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | how long it lasts for aid kit use. generated |
| first_aid_kit_view_duration | 0.5 | cl, FCVAR_NONE | time it takes to rotate the view when healing others |
| firstperson | Command | cl, FCVAR_NONE | Switch to firstperson camera. |
| fish_debug | 0 | cl, FCVAR_CHEAT | Show debug info for fish |
| fish_dormant | 0 | srv, FCVAR_REPLICATED, FCVAR_CHEAT | Turns off interactive fish behavior. Fish become immobile and unresponsive. |
| flex_expression | - | srv, FCVAR_NONE | none |
| flex_rules | 1 | cl, FCVAR_NONE | Allow flex animation rules to run. |
| flex_smooth | 1 | cl, FCVAR_NONE | Applies smoothing/decay curve to flex animation controller changes. |
| flex_talk | 0 | srv, FCVAR_NONE | none |
| flush | Command | eng, FCVAR_CHEAT | Flush unlocked cache memory. |
| flush_locked | Command | eng, FCVAR_CHEAT | Flush unlocked and locked cache memory. |
| fly_add_keyframe | Command | cl, FCVAR_NONE | Adds a keyframe at the local player's current position and eye angles to the fly-path recorder, using a default time step. generated |
| fly_clear_all_keyframes | Command | cl, FCVAR_NONE | Clears all recorded fly-path keyframes by resetting the keyframe count to zero. generated |
| fly_show_path | Command | cl, FCVAR_NONE | Draws the recorded fly-path as debug lines connecting each consecutive pair of keyframe positions. generated |
| fly_speed | 200 | cl, FCVAR_NONE | Fly - movement speed. generated |
| fly_start | Command | cl, FCVAR_NONE | Starts playback of the recorded fly-path camera animation from the first keyframe. generated |
| fog_2dskyboxfogfactor | -1 | cl, FCVAR_CHEAT | none |
| fog_color | -1 -1 -1 | cl, FCVAR_CHEAT | Fog - the color. generated |
| fog_colorskybox | -1 -1 -1 | cl, FCVAR_CHEAT | none |
| fog_enable | 1 | cl, FCVAR_CHEAT | toggles fog (1 = on, 0 = off). generated |
| fog_enable_water_fog | 1 | eng, FCVAR_CHEAT | toggles fog water fog (1 = on, 0 = off). generated |
| fog_enableskybox | 1 | cl, FCVAR_CHEAT | none |
| fog_end | -1 | cl, FCVAR_CHEAT | none |
| fog_endskybox | -1 | cl, FCVAR_CHEAT | none |
| fog_hdrcolorscale | -1 | cl, FCVAR_CHEAT | none |
| fog_hdrcolorscaleskybox | -1 | cl, FCVAR_CHEAT | none |
| fog_maxdensity | -1 | cl, FCVAR_CHEAT | none |
| fog_maxdensityskybox | -1 | cl, FCVAR_CHEAT | none |
| fog_override | 0 | cl, FCVAR_CHEAT | Overrides the map's fog settings (-1 populates fog_ vars with map's values) |
| fog_start | -1 | cl, FCVAR_CHEAT | none |
| fog_startskybox | -1 | cl, FCVAR_CHEAT | none |
| force_centerview | Command | cl, FCVAR_NONE | Forces the local player's view pitch and yaw to zero, bypassing observer checks, if not in a third-person view. generated |
| force_disablex360 | 0 | srv, eng, cl, FCVAR_CHEAT | toggles disablex360 (1 = on, 0 = off). generated |
| forcebind | Command | eng, FCVAR_NONE | Bind a command to an available key. (forcebind command opt:suggestedKey) |
| foundry_engine_get_mouse_control | Command | srv, FCVAR_NONE | Give the engine control of the mouse. |
| foundry_engine_release_mouse_control | Command | srv, FCVAR_NONE | Give the control of the mouse back to Hammer. |
| foundry_select_entity | Command | srv, FCVAR_NONE | Select the entity under the crosshair or select entities with the specified name. |
| foundry_sync_hammer_view | Command | srv, FCVAR_NONE | Move Hammer's 3D view to the same position as the engine's 3D view. |
| foundry_update_entity | Command | srv, FCVAR_NONE | Updates the entity's position/angles when in edit mode |
| fov_desired | 90 | cl, FCVAR_ARCHIVE, FCVAR_USERINFO | Sets the base field-of-view for non-splitscreen. |
| fps_max | 300 | eng, FCVAR_NONE | Frame rate limiter |
| fps_max_splitscreen | 300 | eng, FCVAR_NONE | Frame rate limiter, splitscreen |
| fs_printopenfiles | Command | eng, FCVAR_NONE | Show all files currently opened by the engine. |
| fs_syncdvddevcache | Command | eng, FCVAR_NONE | Force the 360 to get updated files that are in your p4 changelist(s) from the host PC when running with -dvddev. |
| fs_warning_level | Command | eng, FCVAR_NONE | Set the filesystem warning level. |
| fuel_barrel_damage_amount | 25 | srv, FCVAR_CHEAT | none |
| fuel_barrel_damage_radius | 400 | srv, FCVAR_CHEAT | the effect radius for barrel damage. generated |
| fuel_barrel_debug | 0 | srv, FCVAR_CHEAT | toggles fuel barrel (1 = on, 0 = off). generated |
| fuel_barrel_flame_instances | 8 | srv, FCVAR_CHEAT | none |
| fuel_barrel_health | 20 | srv, FCVAR_CHEAT | health for barrel. generated |
| fuel_barrel_screen_shake_amplitude | 20 | srv, FCVAR_CHEAT | none |
| fuel_barrel_screen_shake_duration | 1.5 | srv, FCVAR_CHEAT | how long it lasts for barrel screen shake. generated |
| fuel_barrel_screen_shake_frequency | 2.5 | srv, FCVAR_CHEAT | none |
| fuel_barrel_screen_shake_radius | 1000 | srv, FCVAR_CHEAT | the effect radius for barrel screen shake. generated |
| func_break_max_pieces | 15 | srv, cl, FCVAR_ARCHIVE, FCVAR_REPLICATED | none |
| func_break_reduction_factor | .5 | srv, FCVAR_NONE | a scaling factor for break reduction. generated |
| func_breakdmg_bullet | 0.5 | srv, FCVAR_NONE | none |
| func_breakdmg_club | 1.5 | srv, FCVAR_NONE | none |
| func_breakdmg_explosive | 1.25 | srv, FCVAR_NONE | none |
| func_ragdoll_fader | CFuncRagdollFader | cl, FCVAR_CLIENTDLL, FCVAR_PROTECTED, FCVAR_USERINFO, FCVAR_PRINTABLEONLY | none |
| fx_drawimpactdebris | 1 | cl, FCVAR_DEVELOPMENTONLY | Draw impact debris effects. |
| fx_drawimpactdust | 1 | cl, FCVAR_DEVELOPMENTONLY | Draw impact dust effects. |
| fx_drawmetalspark | 1 | cl, FCVAR_DEVELOPMENTONLY | Draw metal spark effects. |
| fx_glass_velocity_cap | 0 | cl, FCVAR_NONE | Maximum downwards speed of shattered glass particles |
| +graph | Command | cl, FCVAR_NONE | none |
| +grenade1 | Command | cl, FCVAR_NONE | none |
| +grenade2 | Command | cl, FCVAR_NONE | none |
| -graph | Command | cl, FCVAR_NONE | none |
| -grenade1 | Command | cl, FCVAR_NONE | none |
| -grenade2 | Command | cl, FCVAR_NONE | none |
| g15_dumpplayer | Command | cl, FCVAR_NONE | Spew player data. |
| g15_reload | Command | cl, FCVAR_NONE | Reloads the Logitech G-15 Keyboard configs. |
| g15_update_msec | 250 | cl, FCVAR_ARCHIVE | Logitech G-15 Keyboard update interval. |
| g_cv_phys2_freeze_ragdolls | 0 | srv, cl, FCVAR_REPLICATED | none |
| g_debug_constraint_sounds | 0 | srv, FCVAR_CHEAT | Enable debug printing about constraint sounds. |
| g_debug_doors | 0 | srv, FCVAR_NONE | toggles g doors (1 = on, 0 = off). generated |
| g_debug_npc_vehicle_roles | 0 | srv, FCVAR_NONE | toggles g npc vehicle roles (1 = on, 0 = off). generated |
| g_debug_physcannon | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | toggles g physcannon (1 = on, 0 = off). generated |
| g_debug_ragdoll_removal | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | toggles g ragdoll removal (1 = on, 0 = off). generated |
| g_debug_ragdoll_visualize | 0 | cl, FCVAR_CHEAT | toggles g ragdoll visualize (1 = on, 0 = off). generated |
| g_debug_transitions | 0 | srv, FCVAR_NONE | Set to 1 and restart the map to be warned if the map has no trigger_transition volumes. Set to 2 to see a dump of all entities & associated results during a transition. |
| g_debug_vehiclebase | 0 | srv, FCVAR_CHEAT | toggles g vehiclebase (1 = on, 0 = off). generated |
| g_debug_vehicleexit | 0 | srv, FCVAR_CHEAT | toggles g vehicleexit (1 = on, 0 = off). generated |
| g_debug_vehiclesound | 0 | srv, FCVAR_CHEAT | toggles g vehiclesound (1 = on, 0 = off). generated |
| g_Language | 0 | srv, cl, FCVAR_REPLICATED | none |
| g_ragdoll_fadespeed | 600 | cl, FCVAR_NONE | none |
| g_ragdoll_lvfadespeed | 100 | cl, FCVAR_NONE | none |
| g_ragdoll_max_fps | 30 | srv, cl, FCVAR_REPLICATED | Clients with framerates less than this will reduce the ideal number of ragdolls to display |
| g_ragdoll_min_fps | 10 | srv, cl, FCVAR_REPLICATED | Clients with framerates less than this will only show 1 ragdoll of each type |
| gameinstructor_dump_open_lessons | Command | cl, FCVAR_CHEAT | Gives a list of all currently open lessons. |
| gameinstructor_enable | 1 | cl, FCVAR_CLIENTDLL, FCVAR_ARCHIVE | Display in game lessons that teach new players. |
| gameinstructor_find_errors | 0 | cl, FCVAR_CHEAT | Set to 1 and the game instructor will run EVERY scripted command to uncover errors. |
| gameinstructor_reload_lessons | Command | cl, FCVAR_NONE | Shuts down all open lessons and reloads them from the script file. |
| gameinstructor_reset_counts | Command | cl, FCVAR_NONE | Resets all display and success counts to zero. |
| gameinstructor_start_sound_cooldown | 4.0 | cl, FCVAR_NONE | Number of seconds forced between similar lesson start sounds. |
| gameinstructor_verbose | 0 | cl, FCVAR_CHEAT | Set to 1 for standard debugging or 2 (in combo with gameinstructor_verbose_lesson) to show update actions. |
| gameinstructor_verbose_lesson | 12196122 | cl, FCVAR_CHEAT | Display more verbose information for lessons have this name. |
| gameui_ingame_menu_active | 0 | cl, FCVAR_NONE | Holds the state of the in game menu. Do not set this manually. |
| gas_can_use_duration | 2 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Gas can - how long it lasts for can use. generated |
| gascan_spit_time | 2.9 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Gascans can survive this long in spit before they ignite. |
| gascan_throw_force | 32 | srv, FCVAR_CHEAT | the applied force for throw. generated |
| gascan_use_range | 65 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | the effective range for use. generated |
| gascan_use_tolerance | 0.1 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | none |
| getpos | Command | cl, FCVAR_NONE | dump position and angles to the console |
| getpos_exact | Command | cl, FCVAR_NONE | dump origin and angles to the console |
| give | Command | srv, FCVAR_CHEAT | Give item to player. Arguments: <item_name> |
| givecurrentammo | Command | srv, FCVAR_CHEAT | Give a supply of ammo for current weapon.. |
| gl_clear | 0 | cl, FCVAR_NONE | none |
| gl_clear_gray | 0 | cl, FCVAR_CHEAT | Clear the back buffer to gray every frame. |
| gl_clear_randomcolor | 0 | cl, FCVAR_CHEAT | Clear the back buffer to random colors every frame. Helps spot open seams in geometry. |
| global_set | Command | srv, FCVAR_CHEAT | global_set <globalname> <state>: Sets the state of the given env_global (0 = OFF, 1 = ON, 2 = DEAD). |
| glow_use_tolerance | 0.85 | cl, FCVAR_REPLICATED, FCVAR_CHEAT | none |
| go_away_from_keyboard | Command | srv, FCVAR_NONE | Go away from the keyboard so a bot will take over. |
| god | 0 | srv, FCVAR_NOTIFY, FCVAR_CHEAT | Survivors don't take damage |
| gpu_level | 3 | cl, FCVAR_NONE | GPU Level - Default: High |
| gpu_mem_level | 3 | cl, FCVAR_NONE | Memory Level - Default: High |
| grenadelauncher_damage | 400 | srv, FCVAR_CHEAT | Grenadelauncher - damage dealt. generated |
| grenadelauncher_ff_scale | 0.12 | srv, FCVAR_CHEAT | ff scale for grenade launcher damage to other players |
| grenadelauncher_ff_scale_self | 0.12 | srv, FCVAR_CHEAT | ff scale for grenade launcher damage to other players |
| grenadelauncher_force_kill | 2000.0 | srv, FCVAR_CHEAT | none |
| grenadelauncher_radius_kill | 180 | srv, FCVAR_CHEAT | none |
| grenadelauncher_radius_stumble | 250 | srv, FCVAR_CHEAT | none |
| grenadelauncher_show_radius | 0 | srv, FCVAR_CHEAT | the effect radius for show. generated |
| grenadelauncher_startpos_forward | 16.0 | srv, FCVAR_NONE | none |
| grenadelauncher_startpos_right | 4.0 | srv, FCVAR_NONE | none |
| grenadelauncher_startpos_up | 0.0 | srv, FCVAR_NONE | none |
| grenadelauncher_vel_up | 100.0f | srv, FCVAR_NONE | none |
| grenadelauncher_vel_variance | 10.0 | srv, FCVAR_NONE | none |
| grenadelauncher_velocity | 1200 | srv, FCVAR_CHEAT | none |
| groundlist | Command | srv, FCVAR_CHEAT | Display ground entity list <index> |
| hack_elevator_z_offset | 10 | srv, FCVAR_CHEAT | the offset for elevator z. generated |
| hammer_update_entity | Command | srv, FCVAR_NONE | Updates the entity's position/angles when in edit mode |
| hammer_update_safe_entities | Command | srv, FCVAR_NONE | Updates entities in the map that can safely be updated (don't have parents or are affected by constraints). Also excludes entities mentioned in any hammer_updateignorelist objects in this map. |
| heartbeat | Command | eng, FCVAR_NONE | Force heartbeat of master servers |
| help | Command | eng, FCVAR_NONE | Find help about a convar/concommand. |
| helping_hand_debug | 0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | toggles helping hand (1 = on, 0 = off). generated |
| hide_message_panel | Command | cl, FCVAR_NONE | Hides the message panel |
| hidehud | 0 | cl, FCVAR_CHEAT | bitmask: 1=weapon selection, 2=flashlight, 4=all, 8=health, 16=player dead, 32=needssuit, 64=misc, 128=chat, 256=crosshair, 512=vehicle crosshair, 1024=in vehicle |
| hidepanel | Command | cl, FCVAR_NONE | Hides a viewport panel <name> |
| hl2_episodic | 0 | srv, cl, FCVAR_REPLICATED | none |
| host_flush_threshold | 14 | eng, FCVAR_NONE | Memory threshold below which the host should flush caches between server instances |
| host_framerate | 0 | eng, FCVAR_NONE | Set to lock per-frame time elapse. |
| host_limitlocal | 0 | eng, FCVAR_NONE | Apply cl_cmdrate and cl_updaterate to loopback connection |
| host_map | 2914772 | eng, FCVAR_NONE | Current map name. |
| host_profile | 0 | eng, FCVAR_NONE | Host - controls profile. generated |
| host_runofftime | Command | eng, FCVAR_NONE | Run off some time without rendering/updating sounds |
| host_showcachemiss | 0 | eng, FCVAR_NONE | Print a debug message when the client or server cache is missed. |
| host_ShowIPCCallCount | 0 | eng, FCVAR_NONE | Print # of IPC calls this number of times per second. If set to -1, the # of IPC calls is shown every frame. |
| host_sleep | 0 | eng, FCVAR_CHEAT | Force the host to sleep a certain number of milliseconds each frame. |
| host_speeds | 0 | eng, FCVAR_NONE | Show general system running times. |
| host_thread_mode | 0 | eng, FCVAR_DEVELOPMENTONLY | Run the host in threaded mode, (0 == off, 1 == if multicore, 2 == force) |
| host_threaded_sound | 0 | eng, FCVAR_NONE | Run the sound on a thread (independent of mix) |
| host_timescale | 1.0 | eng, FCVAR_REPLICATED, FCVAR_CHEAT | Prescale the clock by this amount. |
| host_xbox_e3_restart | 15 | eng, FCVAR_NONE | E3 Demo Restart interval (in minutes). |
| hostfile | host.txt | srv, FCVAR_RELEASE | The HOST file to load. |
| hostip | 2914772 | eng, FCVAR_NONE | Host game server ip |
| hostname | 2914772 | eng, FCVAR_NONE | Hostname for server. |
| hostport | 27015 | eng, FCVAR_NONE | Host game server port |
| hud_autoreloadscript | 0 | cl, FCVAR_NONE | Automatically reloads the animation script each time one is ran |
| hud_backswap | 0 | cl, FCVAR_UNREGISTERED | HUD - controls backswap. generated |
| hud_classautokill | 1 | cl, FCVAR_CLIENTDLL, FCVAR_ARCHIVE | Automatically kill player after choosing a new playerclass. |
| hud_deathnotice_bots | 1 | cl, FCVAR_NONE | Show death notices for bots |
| hud_deathnotice_threats | 0 | cl, FCVAR_NONE | Show death notices for Tanks and Threats |
| hud_dmgrecord_persisttime_deaths | 4.0 | cl, FCVAR_NONE | Time to show death related lines in the damage record. |
| hud_dmgrecord_persisttime_other | 2.0 | cl, FCVAR_NONE | Time to show non-death related lines in the damage record. |
| hud_drawhistory_time | 5 | cl, FCVAR_NONE | HUD - the time for drawhistory. generated |
| hud_fastswitch | 1 | cl, FCVAR_UNREGISTERED | HUD - controls fastswitch. generated |
| hud_reloadscheme | Command | cl, FCVAR_NONE | Reloads hud layout and animation scripts. |
| hud_saytext_time | 12 | cl, FCVAR_NONE | HUD - the time for saytext. generated |
| hud_scavenge_timer_warning_range | 10 | cl, FCVAR_NONE | HUD - the effective range for scavenge timer warning. generated |
| hud_showtargetid | 1 | cl, FCVAR_NONE | HUD - controls showtargetid. generated |
| hud_survival_target_time_range | 5 | cl, FCVAR_NONE | HUD - the effective range for survival target time. generated |
| hud_takesshots | 0 | cl, FCVAR_CLIENTDLL, FCVAR_ARCHIVE | Auto-save a scoreboard screenshot at the end of a map. |
| hud_targetid_health | 0 | cl, FCVAR_NONE | HUD - health for targetid. generated |
| hud_targetid_name_height | 12 | cl, FCVAR_NONE | Player names are this many inches over player eye positions |
| hud_targetid_name_height_boomer | 12 | cl, FCVAR_NONE | Player names are this many inches over player eye positions |
| hud_targetid_name_height_hunter | 10 | cl, FCVAR_NONE | Player names are this many inches over player eye positions |
| hud_targetid_name_height_smoker | 25 | cl, FCVAR_NONE | Player names are this many inches over player eye positions |
| hud_targetid_name_height_tank | 12 | cl, FCVAR_NONE | Player names are this many inches over player eye positions |
| hud_targetid_player_view_cone | 0.92 | cl, FCVAR_NONE | View cone for survivors seeing names of other survivors |
| hud_targetid_pz_ss_view_cone | 0.98 | cl, FCVAR_NONE | View cone for seeing player names as a PZ in splitscreen |
| hud_targetid_rangefinder | 12196122 | cl, FCVAR_CHEAT | shows range for different masks |
| hud_targetid_skill | 0 | cl, FCVAR_NONE | HUD - controls targetid skill. generated |
| hud_targetid_upgrades | 0 | cl, FCVAR_NONE | HUD - controls targetid upgrades. generated |
| hud_winpanel_scoreanim_chingdelay | 0.2 | cl, FCVAR_NONE | HUD - controls winpanel scoreanim chingdelay. generated |
| hud_winpanel_scoreanim_effectdelay | 1.0 | cl, FCVAR_NONE | HUD - controls winpanel scoreanim effectdelay. generated |
| hud_winpanel_scoreanim_effectdelay_mult | 0.7 | cl, FCVAR_NONE | HUD - controls winpanel scoreanim effectdelay mult. generated |
| hud_winpanel_scoreanim_scoredelay | 1.8 | cl, FCVAR_NONE | HUD - controls winpanel scoreanim scoredelay. generated |
| hud_winpanel_tiebreak_anim | 2.5 | cl, FCVAR_NONE | HUD - controls winpanel tiebreak anim. generated |
| hud_winpanel_tiebreak_intro | 0.5 | cl, FCVAR_NONE | HUD - controls winpanel tiebreak intro. generated |
| hud_winpanel_tiebreak_outro | 1.5 | cl, FCVAR_NONE | HUD - controls winpanel tiebreak outro. generated |
| hud_zombieteam | 1 | cl, FCVAR_RELEASE | Show infected team status on the HUD |
| hud_zombieteam_showself | 0 | cl, FCVAR_RELEASE | Show your own status in the zombie team display |
| hunk_print_allocations | Command | eng, FCVAR_CHEAT | Prints a formatted table of all hunk memory allocations and their sizes to the console, sorted by name. generated |
| hunk_track_allocation_types | 0 | eng, FCVAR_CHEAT | none |
| hunter_committed_attack_range | 75 | srv, FCVAR_CHEAT | Hunter - the effective range for committed attack. generated |
| hunter_leap_away_give_up_range | 1000 | srv, FCVAR_CHEAT | Hunter - the effective range for leap away give up. generated |
| hunter_pounce_air_speed | 700 | srv, FCVAR_CHEAT | Hunter - movement speed for pounce air. generated |
| hunter_pounce_loft_rate | .035 | srv, FCVAR_CHEAT | Hunter adds this angle/distance when pouncing |
| hunter_pounce_max_loft_angle | 45 | srv, FCVAR_CHEAT | Maximum loft angle for Hunter Pounce angle adjustment |
| hunter_pounce_ready_range | 500 | srv, FCVAR_CHEAT | If victim is this close, crouch and get ready |
| hunter_pz_claw_dmg | 6 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Amount of damage done by a PZ hunter's regular melee attack |
| hurtme | Command | srv, FCVAR_CHEAT | Hurts the player. Arguments: <health to lose> |
| +invaction | Command | cl, FCVAR_NONE | none |
| -invaction | Command | cl, FCVAR_NONE | none |
| IgnoreReflectGlassFrustumCheck | 0 | cl, FCVAR_NONE | none |
| impulse | Command | cl, FCVAR_NONE | Sends an impulse number to the local player's input system for the current split-screen slot. generated |
| in_forceuser | 0 | eng, cl, FCVAR_CHEAT | Force user input to this split screen player. |
| in_usekeyboardsampletime | 1 | cl, FCVAR_NONE | Use keyboard sample time smoothing. |
| incendiary_ammo_burn_time | 4.0 | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Time to burn when hit by incendiary ammo |
| incrementvar | Command | eng, FCVAR_DONTRECORD | Increment specified convar value. |
| inferno_acid_spawn_angle | 120 | srv, FCVAR_CHEAT | Angular change from parent |
| inferno_child_spawn_interval_multiplier | 1 | srv, FCVAR_CHEAT | Amount spawn interval increases for each child |
| inferno_child_spawn_max_depth | 4 | srv, FCVAR_CHEAT | none |
| inferno_damage | 40 | srv, FCVAR_CHEAT | Damage per second |
| inferno_debug | 0 | srv, FCVAR_CHEAT | toggles inferno (1 = on, 0 = off). generated |
| inferno_dlight_spacing | 200 | cl, FCVAR_CHEAT | Inferno dlights are at least this far apart |
| inferno_dlights | 30 | cl, FCVAR_NONE | Min FPS at which molotov dlights will be created |
| inferno_entity_flame_scale | 0 | cl, FCVAR_NONE | a scaling multiplier for entity flame. generated |
| inferno_fire | 2 | cl, FCVAR_NONE | none |
| inferno_flame_lifetime | 15 | srv, FCVAR_CHEAT | Average lifetime of each flame in seconds |
| inferno_flame_spacing | 50 | srv, FCVAR_CHEAT | Minimum distance between separate flame spawns |
| inferno_forward_reduction_factor | 0.9 | srv, FCVAR_CHEAT | a scaling factor for forward reduction. generated |
| inferno_friendly_fire_duration | 6 | srv, FCVAR_CHEAT | For this long, FF is credited back to the thrower. |
| inferno_initial_spawn_interval | 0.05 | srv, FCVAR_CHEAT | Time between spawning flames for first fire |
| inferno_max_child_spawn_interval | 1 | srv, FCVAR_CHEAT | Largest time interval for child flame spawning |
| inferno_max_flames | 32 | srv, FCVAR_CHEAT | Maximum number of flames that can be created |
| inferno_max_range | 500 | srv, FCVAR_CHEAT | Maximum distance flames can spread from their initial ignition point |
| inferno_max_trace_per_tick | 16 | srv, FCVAR_NONE | none |
| inferno_per_flame_spawn_duration | 5 | srv, FCVAR_CHEAT | Duration each new flame will attempt to spawn new flames |
| inferno_scorch_decals | 0 | srv, FCVAR_CHEAT | none |
| inferno_spawn_angle | 45 | srv, FCVAR_CHEAT | Angular change from parent |
| inferno_surface_offset | 20 | srv, FCVAR_CHEAT | the offset for surface. generated |
| inferno_velocity_decay_factor | 0.2 | srv, FCVAR_CHEAT | a scaling factor for velocity decay. generated |
| inferno_velocity_factor | 0.003 | srv, FCVAR_CHEAT | a scaling factor for velocity. generated |
| inferno_velocity_normal_factor | 0 | srv, FCVAR_CHEAT | a scaling factor for velocity normal. generated |
| intensity_averaged_following_decay | 20 | srv, FCVAR_CHEAT | Seconds for the 'time averaged intensity' to meet the baseline intensity |
| intensity_decay_time | 30 | srv, FCVAR_CHEAT | Seconds to decay full intensity to zero |
| intensity_enemy_death_far_range | 500 | srv, FCVAR_CHEAT | the effective range for enemy death far. generated |
| intensity_enemy_death_near_range | 150 | srv, FCVAR_CHEAT | the effective range for enemy death near. generated |
| intensity_factor | 0.25 | srv, FCVAR_CHEAT | How quickly intensity increases |
| intensity_lock | -1 | srv, FCVAR_CHEAT | Lock players' intensities at this value |
| invnext | Command | cl, FCVAR_SERVER_CAN_EXECUTE | Selects the next weapon in the CHudWeaponSelection inventory cycle. generated |
| invprev | Command | cl, FCVAR_SERVER_CAN_EXECUTE | Selects the previous weapon in the CHudWeaponSelection inventory cycle. generated |
| ip | localhost | eng, FCVAR_NONE | Overrides IP for multihomed hosts |
| +jlook | Command | cl, FCVAR_NONE | none |
| +jump | Command | cl, FCVAR_NONE | none |
| -jlook | Command | cl, FCVAR_NONE | none |
| -jump | Command | cl, FCVAR_NONE | none |
| jockey | Command | srv, FCVAR_CHEAT | Giddyup. |
| jockey_pounce_air_speed | 700 | srv, FCVAR_CHEAT | Jockey - movement speed for pounce air. generated |
| jockey_pounce_loft_rate | .035 | srv, FCVAR_CHEAT | Jockey adds this angle/distance when pouncing |
| jockey_pounce_max_loft_angle | 45 | srv, FCVAR_CHEAT | Maximum loft angle for Jockey Pounce angle adjustment |
| jockey_pz_claw_dmg | 4 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Amount of damage done by a PZ jockey's regular melee attack |
| jockeyme | Command | srv, FCVAR_CHEAT | Giddyup. |
| joy_accel_filter | 0.2 | cl, FCVAR_NONE | none |
| joy_accelmax | 1.0 | cl, FCVAR_ARCHIVE | none |
| joy_accelscale | 0.6 | cl, FCVAR_ARCHIVE | none |
| joy_advanced | 0 | cl, FCVAR_ARCHIVE | none |
| joy_advaxisr | 0 | cl, FCVAR_ARCHIVE | none |
| joy_advaxisu | 0 | cl, FCVAR_ARCHIVE | none |
| joy_advaxisv | 0 | cl, FCVAR_ARCHIVE | none |
| joy_advaxisx | 0 | cl, FCVAR_ARCHIVE | none |
| joy_advaxisy | 0 | cl, FCVAR_ARCHIVE | none |
| joy_advaxisz | 0 | cl, FCVAR_ARCHIVE | none |
| joy_autoaimdampen | 0 | cl, FCVAR_ARCHIVE, FCVAR_USERINFO | How much to scale user stick input when the gun is pointing at a valid target. |
| joy_autoaimdampenrange | 0 | cl, FCVAR_ARCHIVE | The stick range where autoaim dampening is applied. 0 = off |
| joy_autosprint | 0 | cl, FCVAR_NONE | Automatically sprint when moving with an analog joystick |
| joy_cfg_preset | 0 | cl, FCVAR_SS | none |
| joy_circle_correct | 1 | cl, FCVAR_ARCHIVE | none |
| joy_diagonalpov | 0 | cl, FCVAR_ARCHIVE | POV manipulator operates on diagonal axes, too. |
| joy_display_input | 0 | cl, FCVAR_ARCHIVE | none |
| joy_forwardsensitivity | -1 | cl, FCVAR_ARCHIVE | none |
| joy_forwardthreshold | 0.15 | cl, FCVAR_ARCHIVE | none |
| joy_inverty | 0 | cl, FCVAR_ARCHIVE, FCVAR_SS | Whether to invert the Y axis of the joystick for looking. |
| joy_legacy | 0 | cl, FCVAR_ARCHIVE, FCVAR_SS | Turn on/off 'Legacy' mapping for control sticks. |
| joy_lookspin_default | 0.35 | cl, FCVAR_NONE | none |
| joy_lowend | 1 | cl, FCVAR_ARCHIVE | none |
| joy_lowmap | 1 | cl, FCVAR_ARCHIVE | none |
| joy_movement_stick | 0 | cl, FCVAR_ARCHIVE, FCVAR_SS | Which stick controls movement (0 is left stick) |
| joy_name | joystick | cl, FCVAR_ARCHIVE | none |
| joy_pegged | 0.75 | cl, FCVAR_NONE | none |
| joy_pitchsensitivity | 1 | cl, FCVAR_ARCHIVE, FCVAR_SS | none |
| joy_pitchsensitivity_default | -1.5 | cl, FCVAR_NONE | none |
| joy_pitchthreshold | 0.15 | cl, FCVAR_ARCHIVE | none |
| joy_response_look | 0 | cl, FCVAR_ARCHIVE | 'Look' stick response mode: 0=Default, 1=Acceleration Promotion |
| joy_response_move | 1 | cl, FCVAR_ARCHIVE | 'Movement' stick response mode: 0=Linear, 1=quadratic, 2=cubic, 3=quadratic extreme, 4=power function(i.e., pow(x,1/sensitivity)), 5=two-stage |
| joy_response_move_vehicle | 6 | cl, FCVAR_NONE | none |
| joy_sensitive_step0 | 0.1 | cl, FCVAR_ARCHIVE | none |
| joy_sensitive_step1 | 0.4 | cl, FCVAR_ARCHIVE | none |
| joy_sensitive_step2 | 0.90 | cl, FCVAR_ARCHIVE | none |
| joy_sidesensitivity | 1 | cl, FCVAR_ARCHIVE | none |
| joy_sidethreshold | 0.15 | cl, FCVAR_ARCHIVE | none |
| joy_variable_frametime | 1 | cl, FCVAR_NONE | none |
| joy_vehicle_turn_lowend | 0.7 | cl, FCVAR_NONE | none |
| joy_vehicle_turn_lowmap | 0.4 | cl, FCVAR_NONE | none |
| joy_vibration | 1 | cl, FCVAR_ARCHIVE, FCVAR_SS, FCVAR_RELEASE | Controller vibration. |
| joy_virtual_peg | 0 | cl, FCVAR_NONE | none |
| joy_wingmanwarrior_turnhack | 0 | cl, FCVAR_ARCHIVE | Wingman warrior hack related to turn axes. |
| joy_xcontroller_cfg_loaded | 0 | cl, FCVAR_NONE | If 0, the 360controller.cfg file will be executed on startup & option changes. |
| joy_yawsensitivity | -1 | cl, FCVAR_ARCHIVE, FCVAR_SS | none |
| joy_yawsensitivity_default | -1.5 | cl, FCVAR_NONE | none |
| joy_yawthreshold | 0.15 | cl, FCVAR_ARCHIVE | none |
| joyadvancedupdate | Command | cl, FCVAR_CLIENTCMD_CAN_EXECUTE | Triggers an advanced joystick parameter update, passing whether the command was issued with an argument as the refresh flag. generated |
| joystick | 0 | cl, FCVAR_ARCHIVE | none |
| +klook | Command | cl, FCVAR_NONE | none |
| -klook | Command | cl, FCVAR_NONE | none |
| kdtree_test | Command | srv, FCVAR_CHEAT | Tests spatial partition for entities queries. |
| key_findbinding | Command | eng, FCVAR_NONE | Find key bound to specified command string. |
| key_listboundkeys | Command | eng, FCVAR_NONE | List bound keys with bindings. |
| kick | Command | eng, FCVAR_NONE | Kick a player by name. |
| kick_transitioning | Command | srv, FCVAR_NONE | Kick a transitioning player by userID |
| kickid | Command | eng, FCVAR_NONE | Kick a player by userid or uniqueid, with a message. |
| kill | Command | srv, FCVAR_CHEAT | Kills the player with generic damage |
| killserver | Command | eng, FCVAR_NONE | Shutdown the server. |
| killvector | Command | srv, FCVAR_CHEAT | Kills a player applying force. Usage: killvector <player> <x value> <y value> <z value> |
| +left | Command | cl, FCVAR_NONE | none |
| +lookdown | Command | cl, FCVAR_NONE | none |
| +lookspin | Command | cl, FCVAR_NONE | none |
| +lookup | Command | cl, FCVAR_NONE | none |
| -left | Command | cl, FCVAR_NONE | none |
| -lookdown | Command | cl, FCVAR_NONE | none |
| -lookspin | Command | cl, FCVAR_NONE | none |
| -lookup | Command | cl, FCVAR_NONE | none |
| l4d1_survivor_give_item | 0 | srv, FCVAR_DEVELOPMENTONLY | none |
| l4d2_snd_adrenaline | Command | srv, FCVAR_CHEAT | Triggers the adrenaline sound effect on the command client; with no argument uses the default adrenaline sound, with an argument uses the alternate sound path. generated |
| l4d_delete_temp_files | 1 | cl, FCVAR_CLIENTDLL, FCVAR_ARCHIVE, FCVAR_RELEASE | Delete custom player sprays and other temp files during shutdown |
| l4d_show_incapupdate | 0 | srv, FCVAR_NONE | toggles l4d incapupdate (1 = on, 0 = off). generated |
| l4d_show_weaponequip | 0 | srv, FCVAR_NONE | toggles l4d weaponequip (1 = on, 0 = off). generated |
| l4d_stats_nogameplaycheck | 0 | srv, FCVAR_REPLICATED | Disable normal check for valid gameplay, send stats regardless. |
| l4d_stats_track | 1 | srv, FCVAR_HIDDEN | Turn on//off L4D stats tracking. |
| ladder_autocenter | 1 | srv, cl, FCVAR_REPLICATED | Auto-center players on ladders. |
| ladder_console_controls | 0 | srv, cl, FCVAR_REPLICATED | Use absolute (up is always up and down always down) ladder controls. |
| ladder_horizon | -0.3 | srv, cl, FCVAR_REPLICATED | none |
| lastinv | Command | cl, FCVAR_SERVER_CAN_EXECUTE | Switches back to the previously held weapon via CHudWeaponSelection. generated |
| listid | Command | eng, FCVAR_NONE | Lists banned users. |
| listip | Command | eng, FCVAR_NONE | List IP addresses on the ban list. |
| listissues | Command | srv, FCVAR_NONE | List all the issues that can be voted on. |
| listmodels | Command | eng, FCVAR_NONE | List loaded models. |
| listRecentNPCSpeech | Command | srv, FCVAR_GAMEDLL, FCVAR_DONTRECORD | Displays a list of the last 5 lines of speech from NPCs. |
| locator_fade_time | 0.3 | cl, FCVAR_NONE | Number of seconds it takes for a lesson to fully fade in/out. |
| locator_lerp_rest | 2.25f | cl, FCVAR_NONE | Number of seconds before moving from the center. |
| locator_lerp_speed | 5.0f | cl, FCVAR_NONE | Speed that static lessons move along the Y axis. |
| locator_lerp_time | 1.75f | cl, FCVAR_NONE | Number of seconds to lerp before reaching final destination |
| locator_pulse_time | 1.0f | cl, FCVAR_NONE | Number of seconds to pulse after changing icon or position |
| locator_split_len | 0.5f | cl, FCVAR_CHEAT | none |
| locator_split_maxwide_percent | 0.80f | cl, FCVAR_CHEAT | the percentage for split maxwide. generated |
| log | Command | eng, FCVAR_NONE | Enables logging to file, console, and udp < on \| off >. |
| logaddress_add | Command | eng, FCVAR_NONE | Set address and port for remote host <ip:port>. |
| logaddress_del | Command | eng, FCVAR_NONE | Remove address and port for remote host <ip:port>. |
| logaddress_delall | Command | eng, FCVAR_NONE | Remove all udp addresses being logged to |
| logaddress_list | Command | eng, FCVAR_NONE | List all addresses currently being used by logaddress. |
| lookspring | 0 | cl, FCVAR_ARCHIVE | none |
| lookstrafe | 0 | cl, FCVAR_ARCHIVE | none |
| lower_body | 1 | cl, FCVAR_NONE | none |
| lower_body_debug | 0 | cl, FCVAR_CHEAT | toggles lower body (1 = on, 0 = off). generated |
| lower_body_hulk_layers | 0 | cl, FCVAR_NONE | none |
| lservercfgfile | listenserver.cfg | srv, FCVAR_NONE | none |
| +menuAccept | Command | cl, FCVAR_NONE | none |
| +menuDown | Command | cl, FCVAR_NONE | none |
| +menuUp | Command | cl, FCVAR_NONE | none |
| +mouse_menu | Command | cl, FCVAR_NONE | Opens a menu while held |
| +movedown | Command | cl, FCVAR_NONE | none |
| +moveleft | Command | cl, FCVAR_NONE | none |
| +moveright | Command | cl, FCVAR_NONE | none |
| +moveup | Command | cl, FCVAR_NONE | none |
| -menuAccept | Command | cl, FCVAR_NONE | none |
| -menuDown | Command | cl, FCVAR_NONE | none |
| -menuUp | Command | cl, FCVAR_NONE | none |
| -mouse_menu | Command | cl, FCVAR_NONE | Executes the highlighted button on the radial menu (if cl_fastradial is 1) |
| -movedown | Command | cl, FCVAR_NONE | none |
| -moveleft | Command | cl, FCVAR_NONE | none |
| -moveright | Command | cl, FCVAR_NONE | none |
| -moveup | Command | cl, FCVAR_NONE | none |
| m_customaccel | 0 | cl, FCVAR_ARCHIVE | Custom mouse acceleration: 0: custom accelaration disabled 1: mouse_acceleration = min(m_customaccel_max, pow(raw_mouse_delta, m_customaccel_exponent) * m_customaccel_scale + sensitivity) 2: Same as 1, with but x and y sensitivity are scaled by m_pitch and m_yaw respectively. 3: mouse_acceleration = pow(raw_mouse_delta, m_customaccel_exponent - 1) * sensitivity |
| m_customaccel_exponent | 1 | cl, FCVAR_ARCHIVE | Mouse move is raised to this power before being scaled by scale factor. |
| m_customaccel_max | 0 | cl, FCVAR_ARCHIVE | Max mouse move scale factor, 0 for no limit |
| m_customaccel_scale | 0.04 | cl, FCVAR_ARCHIVE | Custom mouse acceleration value. |
| m_filter | 0 | cl, FCVAR_ARCHIVE, FCVAR_SS | Mouse filtering (set this to 1 to average the mouse over 2 frames). |
| m_forward | 1 | cl, FCVAR_ARCHIVE | Mouse forward factor. |
| m_mouseaccel1 | 0 | cl, FCVAR_ARCHIVE | Windows mouse acceleration initial threshold (2x movement). |
| m_mouseaccel2 | 0 | cl, FCVAR_ARCHIVE | Windows mouse acceleration secondary threshold (4x movement). |
| m_mousespeed | 1 | cl, FCVAR_ARCHIVE | Windows mouse acceleration (0 to disable, 1 to enable [Windows 2000: enable initial threshold], 2 to enable secondary threshold [Windows 2000 only]). |
| m_pitch | 0.022 | cl, FCVAR_ARCHIVE, FCVAR_SS | Mouse pitch factor. |
| m_rawinput | 0 | cl, FCVAR_ARCHIVE | Use Raw Input for mouse input. |
| m_side | 0.8 | cl, FCVAR_ARCHIVE | Mouse side factor. |
| m_yaw | 0.022 | cl, FCVAR_ARCHIVE | Mouse yaw factor. |
| map | Command | eng, FCVAR_DONTRECORD | Start playing on specified map. |
| map_background | Command | eng, FCVAR_DONTRECORD | Runs a map as the background to the main menu. |
| map_commentary | Command | eng, FCVAR_DONTRECORD | Start playing, with commentary, on a specified map. |
| map_noareas | 0 | eng, FCVAR_NONE | Disable area to area connection testing. |
| map_showspawnpoints | Command | srv, FCVAR_NONE | Shows player spawn points (red=invalid) |
| mapcyclefile | mapcycle.txt | srv, FCVAR_NONE | Name of the .txt file used to cycle the maps on multiplayer servers |
| maps | Command | eng, FCVAR_NONE | Displays list of maps. |
| mark | Command | srv, FCVAR_CHEAT | Set attribute of selected area. |
| mat_360_aa_override | 0.0 | eng, FCVAR_NONE | Materials - controls 360 aa override. generated |
| mat_accelerate_adjust_exposure_down | 3.0 | cl, FCVAR_CHEAT | Materials - controls accelerate adjust exposure down. generated |
| mat_autoexposure_max | 8 | cl, FCVAR_NONE | Materials - the maximum value for autoexposure. generated |
| mat_autoexposure_min | 0.1 | cl, FCVAR_NONE | Materials - the minimum value for autoexposure. generated |
| mat_bloom_scalefactor_scalar | 1.0 | cl, FCVAR_RELEASE | Materials - controls bloom scalefactor scalar. generated |
| mat_bloomamount_rate | 0.05f | cl, FCVAR_CHEAT | Materials - the rate for bloomamount. generated |
| mat_bloomscale | 1 | cl, FCVAR_NONE | Materials - controls bloomscale. generated |
| mat_bumpbasis | 0 | eng, FCVAR_CHEAT | Materials - controls bumpbasis. generated |
| mat_camerarendertargetoverlaysize | 128 | cl, FCVAR_CHEAT | Materials - controls camerarendertargetoverlaysize. generated |
| mat_clipz | 1 | cl, FCVAR_NONE | Materials - controls clipz. generated |
| mat_colcorrection_disableentities | 0 | cl, FCVAR_NONE | Disable map color-correction entities |
| mat_colcorrection_editor | 0 | cl, FCVAR_NONE | Materials - controls colcorrection editor. generated |
| mat_colcorrection_forceentitiesclientside | 0 | cl, FCVAR_CHEAT | Forces color correction entities to be updated on the client |
| mat_colorcorrection | 1 | cl, FCVAR_DEVELOPMENTONLY | Materials - controls colorcorrection. generated |
| mat_configcurrent | Command | eng, FCVAR_NONE | show the current video control panel config for the material system |
| mat_debug | Command | eng, FCVAR_CHEAT | Activates debugging spew for a specific material. |
| mat_debug_bloom | 0 | cl, FCVAR_CHEAT | Materials - toggles bloom (1 = on, 0 = off). generated |
| mat_debug_postprocessing_effects | 0 | cl, FCVAR_NONE | 0 = off, 1 = show post-processing passes in quadrants of the screen, 2 = only apply post-processing to the centre of the screen |
| mat_debugalttab | 0 | eng, FCVAR_CHEAT | Materials - controls debugalttab. generated |
| mat_depthbias_normal | 0.0f | eng, FCVAR_CHEAT | Materials - controls depthbias normal. generated |
| mat_disable_bloom | 0 | cl, FCVAR_NONE | Materials - toggles whether bloom is disabled (1 = disabled, 0 = active). generated |
| mat_dof_enabled | 1 | cl, FCVAR_NONE | Materials - toggles dof (1 = on, 0 = off). generated |
| mat_dof_far_blur_depth | 1000.0 | cl, FCVAR_NONE | Materials - controls dof far blur depth. generated |
| mat_dof_far_blur_radius | 5.0 | cl, FCVAR_NONE | Materials - the effect radius for dof far blur. generated |
| mat_dof_far_focus_depth | 250.0 | cl, FCVAR_NONE | Materials - controls dof far focus depth. generated |
| mat_dof_near_blur_depth | 20.0 | cl, FCVAR_NONE | Materials - controls dof near blur depth. generated |
| mat_dof_near_blur_radius | 10.0 | cl, FCVAR_NONE | Materials - the effect radius for dof near blur. generated |
| mat_dof_near_focus_depth | 100.0 | cl, FCVAR_NONE | Materials - controls dof near focus depth. generated |
| mat_dof_override | 0 | cl, FCVAR_NONE | Materials - controls dof override. generated |
| mat_dof_quality | 0 | cl, FCVAR_NONE | Materials - controls dof quality. generated |
| mat_drawTexture | 12196122 | cl, FCVAR_NONE | Enable debug view texture |
| mat_drawTextureScale | 1.0 | cl, FCVAR_NONE | Debug view texture scale |
| mat_drawwater | 1 | cl, FCVAR_CHEAT | Materials - controls drawwater. generated |
| mat_dump_rts | 0 | cl, FCVAR_DEVELOPMENTONLY | Materials - controls dump rts. generated |
| mat_dynamic_tonemapping | 1 | cl, FCVAR_CHEAT | Materials - controls dynamic tonemapping. generated |
| mat_envmapsize | 128 | eng, FCVAR_NONE | Materials - controls envmapsize. generated |
| mat_envmaptgasize | 32.0 | eng, FCVAR_NONE | Materials - controls envmaptgasize. generated |
| mat_excludetextures | 0 | eng, FCVAR_NONE | Materials - controls excludetextures. generated |
| mat_exposure_center_region_x | 0.9 | cl, FCVAR_CHEAT | Materials - controls exposure center region x. generated |
| mat_exposure_center_region_y | 0.85 | cl, FCVAR_CHEAT | Materials - controls exposure center region y. generated |
| mat_fastspecular | 1 | eng, FCVAR_NONE | Enable/Disable specularity for visual testing. Will not reload materials and will not affect perf. |
| mat_force_bloom | 0 | cl, FCVAR_CHEAT | Materials - toggles bloom (1 = on, 0 = off). generated |
| mat_force_tonemap_min_avglum | -1 | cl, FCVAR_CHEAT | Override. Old default was 3.0 |
| mat_force_tonemap_percent_bright_pixels | -1 | cl, FCVAR_CHEAT | Override. Old value was 1.0 |
| mat_force_tonemap_percent_target | -1 | cl, FCVAR_CHEAT | Override. Old default was 45. |
| mat_force_tonemap_scale | 0.0 | cl, FCVAR_CHEAT | Materials - a scaling multiplier for force tonemap. generated |
| mat_forcedynamic | 0 | eng, FCVAR_CHEAT | Materials - controls forcedynamic. generated |
| mat_framebuffercopyoverlaysize | 128 | cl, FCVAR_NONE | Materials - controls framebuffercopyoverlaysize. generated |
| mat_fullbright | 0 | eng, cl, FCVAR_CHEAT | Materials - controls fullbright. generated |
| mat_grain_enable | 1 | cl, FCVAR_NONE | Materials - toggles grain (1 = on, 0 = off). generated |
| mat_hdr_level | 2 | eng, cl, FCVAR_NONE | Set to 0 for no HDR, 1 for LDR+bloom on HDR maps, and 2 for full HDR on HDR maps. |
| mat_hdr_manual_tonemap_rate | 1.0 | cl, FCVAR_NONE | Materials - the rate for hdr manual tonemap. generated |
| mat_hdr_tonemapscale | 1.0 | srv, FCVAR_CHEAT | The HDR tonemap scale. 1 = Use autoexposure, 0 = eyes fully closed, 16 = eyes wide open. |
| mat_hdr_uncapexposure | 0 | cl, FCVAR_CHEAT | Materials - controls hdr uncapexposure. generated |
| mat_hsv | 0 | cl, FCVAR_CHEAT | Materials - controls hsv. generated |
| mat_info | Command | eng, FCVAR_NONE | Shows material system info |
| mat_levelflush | 1 | eng, FCVAR_NONE | Materials - controls levelflush. generated |
| mat_loadtextures | 1 | eng, FCVAR_CHEAT | Materials - controls loadtextures. generated |
| mat_local_contrast_enable | 1 | cl, FCVAR_NONE | Materials - toggles local contrast (1 = on, 0 = off). generated |
| mat_lpreview_mode | -1 | cl, FCVAR_CHEAT | Materials - controls lpreview mode. generated |
| mat_luxels | 0 | eng, FCVAR_CHEAT | Materials - controls luxels. generated |
| mat_maxframelatency | 1 | eng, FCVAR_NONE | Materials - controls maxframelatency. generated |
| mat_monitorgamma | 2.2 | eng, FCVAR_ARCHIVE | monitor gamma (typically 2.2 for CRT and 1.7 for LCD) |
| mat_monitorgamma_tv_enabled | 0 | eng, FCVAR_ARCHIVE | Materials - toggles monitorgamma tv (1 = on, 0 = off). generated |
| mat_monitorgamma_tv_exp | 2.5 | eng, FCVAR_NONE | Materials - controls monitorgamma tv exp. generated |
| mat_monitorgamma_tv_range_max | 255 | eng, FCVAR_NONE | Materials - the maximum value for monitorgamma tv range. generated |
| mat_monitorgamma_tv_range_min | 16 | eng, FCVAR_NONE | Materials - the minimum value for monitorgamma tv range. generated |
| mat_motion_blur_enabled | 1 | eng, cl, FCVAR_NONE | Materials - toggles motion blur (1 = on, 0 = off). generated |
| mat_motion_blur_falling_intensity | 1.0 | cl, FCVAR_NONE | Materials - controls motion blur falling intensity. generated |
| mat_motion_blur_falling_max | 20.0 | cl, FCVAR_NONE | Materials - the maximum value for motion blur falling. generated |
| mat_motion_blur_falling_min | 10.0 | cl, FCVAR_NONE | Materials - the minimum value for motion blur falling. generated |
| mat_motion_blur_forward_enabled | 0 | cl, FCVAR_NONE | Materials - toggles motion blur forward (1 = on, 0 = off). generated |
| mat_motion_blur_rotation_intensity | 1.0 | cl, FCVAR_NONE | Materials - controls motion blur rotation intensity. generated |
| mat_motion_blur_strength | 1.0 | cl, FCVAR_NONE | Materials - controls motion blur strength. generated |
| mat_non_hdr_bloom_scalefactor | .3 | cl, FCVAR_NONE | Materials - controls non hdr bloom scalefactor. generated |
| mat_norendering | 0 | eng, FCVAR_CHEAT | Materials - controls norendering. generated |
| mat_normals | 0 | eng, FCVAR_CHEAT | Materials - controls normals. generated |
| mat_postprocess_enable | 1 | cl, FCVAR_CHEAT | Materials - toggles postprocess (1 = on, 0 = off). generated |
| mat_postprocess_x | 4 | cl, FCVAR_NONE | Materials - controls postprocess x. generated |
| mat_postprocess_y | 1 | cl, FCVAR_NONE | Materials - controls postprocess y. generated |
| mat_savechanges | Command | eng, FCVAR_NONE | saves current video configuration to the registry |
| mat_shadowstate | 1 | eng, FCVAR_NONE | Materials - controls shadowstate. generated |
| mat_show_ab_hdr_hudelement | 0 | cl, FCVAR_NONE | HDR Demo HUD Element toggle. |
| mat_show_histogram | 0 | cl, FCVAR_NONE | Materials - toggles histogram (1 = on, 0 = off). generated |
| mat_showcamerarendertarget | 0 | cl, FCVAR_CHEAT | Materials - controls showcamerarendertarget. generated |
| mat_showframebuffertexture | 0 | cl, FCVAR_CHEAT | Materials - controls showframebuffertexture. generated |
| mat_showlightmappage | -1 | cl, FCVAR_NONE | Materials - controls showlightmappage. generated |
| mat_showwatertextures | 0 | cl, FCVAR_CHEAT | Materials - controls showwatertextures. generated |
| mat_skybox_reflection_clip | 0 | cl, FCVAR_NONE | Materials - controls skybox reflection clip. generated |
| mat_skybox_water_reflection | 1 | cl, FCVAR_NONE | Materials - controls skybox water reflection. generated |
| mat_software_aa_blur_one_pixel_lines | 0.5 | cl, FCVAR_NONE | How much software AA should blur one-pixel thick lines: (0.0 - none), (1.0 - lots) |
| mat_software_aa_debug | 0 | cl, FCVAR_NONE | Software AA debug mode: (0 - off), (1 - show number of 'unlike' samples: 0->black, 1->red, 2->green, 3->blue), (2 - show anti-alias blend strength), (3 - show averaged 'unlike' colour) |
| mat_software_aa_edge_threshold | 1.0 | cl, FCVAR_NONE | Software AA - adjusts the sensitivity of the software AA shader's edge detection (default 1.0 - a lower value will soften more edges, a higher value will soften fewer) |
| mat_software_aa_quality | 0 | cl, FCVAR_NONE | Software AA quality mode: (0 - 5-tap filter), (1 - 9-tap filter) |
| mat_software_aa_strength | -1.0 | cl, FCVAR_NONE | Software AA - perform a software anti-aliasing post-process (an alternative/supplement to MSAA). This value sets the strength of the effect: (0.0 - off), (1.0 - full) |
| mat_software_aa_strength_vgui | -1.0 | cl, FCVAR_NONE | Same as mat_software_aa_strength, but forced to this value when called by the post vgui AA pass. |
| mat_software_aa_tap_offset | 1.0 | cl, FCVAR_NONE | Software AA - adjusts the displacement of the taps used by the software AA shader (default 1.0 - a lower value will make the image sharper, higher will make it blurrier) |
| mat_softwareskin | 0 | eng, FCVAR_CHEAT | Materials - controls softwareskin. generated |
| mat_stub | 0 | cl, FCVAR_CHEAT | Materials - controls stub. generated |
| mat_suppress | Command | eng, FCVAR_CHEAT | Supress a material from drawing |
| mat_tonemap_algorithm | 1 | cl, FCVAR_CHEAT | 0 = Original Algorithm 1 = New Algorithm |
| mat_tonemapping_occlusion_use_stencil | 0 | cl, FCVAR_NONE | Materials - toggles tonemapping occlusion stencil (1 = on, 0 = off). generated |
| mat_viewportscale | 1.0 | cl, FCVAR_CHEAT | Scale down the main viewport (to reduce GPU impact on CPU profiling) |
| mat_viewportupscale | 1 | cl, FCVAR_CHEAT | Scale the viewport back up |
| mat_vignette_enable | 1 | cl, FCVAR_NONE | Materials - toggles vignette (1 = on, 0 = off). generated |
| mat_wateroverlaysize | 128 | cl, FCVAR_NONE | Materials - controls wateroverlaysize. generated |
| mat_wireframe | 0 | eng, cl, FCVAR_CHEAT | Materials - controls wireframe. generated |
| mat_yuv | 0 | cl, FCVAR_CHEAT | Materials - controls yuv. generated |
| maxplayers | Command | eng, FCVAR_NONE | Change the maximum number of players allowed on this server. |
| melee_collateral_shove_count | 16 | srv, FCVAR_CHEAT | Melee - the count for collateral shove. generated |
| melee_combo_reset_time | 1.2 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Seconds after a swing until we reset the combo activities |
| melee_dump_weapons | Command | cl, FCVAR_CHEAT | Spew the melee weapon infos that are currently loaded |
| melee_dump_weapons_server | Command | srv, FCVAR_CHEAT | Spew the melee weapon infos that are currently loaded |
| melee_force_scalar | 20 | srv, FCVAR_REPLICATED, FCVAR_CHEAT | Melee - controls force scalar. generated |
| melee_force_scalar_combat_character | 5 | srv, FCVAR_REPLICATED, FCVAR_CHEAT | Melee - controls force scalar combat character. generated |
| melee_range | 70 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Melee - the effective range. generated |
| melee_reload_info | Command | cl, FCVAR_CHEAT | Reloads Melee weapon scripts to the MeleeWeaponInfoStore |
| melee_reload_info_server | Command | srv, FCVAR_CHEAT | Reloads Melee weapon scripts to the MeleeWeaponInfoStore |
| melee_show_swing | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Melee - toggles swing (1 = on, 0 = off). generated |
| mem_compact | Command | eng, FCVAR_NONE | Requests a heap compaction pass; compiled as a no-op stub in this Linux server build. generated |
| mem_dump | Command | eng, FCVAR_NONE | Dump memory stats to text file. |
| mem_dumpstats | 0 | eng, FCVAR_NONE | Dump current and max heap usage info to console at end of frame ( set to 2 for continuous output ) |
| mem_eat | Command | eng, FCVAR_NONE | Debug command intended to consume heap memory; compiled as a no-op stub in this Linux server build. generated |
| mem_incremental_compact | Command | eng, FCVAR_NONE | Requests an incremental heap compaction pass; compiled as a no-op stub in this Linux server build. generated |
| mem_incremental_compact_rate | .5 | eng, FCVAR_CHEAT | Rate at which to attempt internal heap compation |
| mem_level | 3 | cl, FCVAR_NONE | Memory Level - Default: High |
| mem_max_heapsize | 256 | eng, FCVAR_NONE | Maximum amount of memory to dedicate to engine hunk and datacache (in mb) |
| mem_max_heapsize_dedicated | 64 | eng, FCVAR_NONE | Maximum amount of memory to dedicate to engine hunk and datacache, for dedicated server (in mb) |
| mem_min_heapsize | 48 | eng, FCVAR_NONE | Minimum amount of memory to dedicate to engine hunk and datacache (in mb) |
| mem_periodicdumps | 0 | eng, FCVAR_NONE | Write periodic memstats dumps every n seconds. |
| mem_test | Command | eng, FCVAR_NONE | Runs the engine memory allocator test suite (MemTest), checking heap integrity. generated |
| mem_test_each_frame | 0 | eng, FCVAR_NONE | Run heap check at end of every frame |
| mem_test_every_n_seconds | 0 | eng, FCVAR_NONE | Run heap check at a specified interval |
| mem_test_quiet | 0 | eng, FCVAR_NONE | Don't print stats when memtesting |
| mem_vcollide | Command | eng, FCVAR_NONE | Dumps the memory used by vcollides |
| memory | Command | eng, FCVAR_NONE | Print memory stats. |
| memory_diff | Command | eng, FCVAR_CHEAT | show memory stats relative to snapshot |
| memory_list | Command | eng, FCVAR_CHEAT | dump memory list (linux only) |
| memory_mark | Command | eng, FCVAR_CHEAT | snapshot current allocation status |
| memory_status | Command | eng, FCVAR_CHEAT | show memory stats (linux only) |
| menuselect | Command | cl, FCVAR_CLIENTCMD_CAN_EXECUTE | menuselect |
| mission_debug_print | Command | mmds, mm, FCVAR_DEVELOPMENTONLY | Print all mission metadata |
| mission_reload | Command | mmds, mm, FCVAR_NONE | Reload mission metadata |
| mix_dynamic_cull_max_CI_emitters | 0 | srv, FCVAR_CHEAT | none |
| mix_dynamic_debug_CI | 0 | srv, FCVAR_CHEAT | toggles mix dynamic ci (1 = on, 0 = off). generated |
| mix_dynamic_max_CI_emitters | 30 | srv, FCVAR_CHEAT | none |
| mix_dynamic_num_attack_vox_CI | 2 | srv, FCVAR_CHEAT | none |
| mm_datacenter_debugprint | Command | mmds, mm, FCVAR_NONE | Shows information retrieved from data center |
| mm_datacenter_delay_mount_frames | 6 | mmds, mm, FCVAR_DEVELOPMENTONLY | How many frames to delay before attempting to mount the xlsp patch. |
| mm_datacenter_query_delay | 5 | mmds, mm, FCVAR_DEVELOPMENTONLY | Delay after datacenter update is enabled before data is actually queried. |
| mm_datacenter_report_version | 5 | mmds, mm, FCVAR_DEVELOPMENTONLY | Data version to report to DC. |
| mm_datacenter_retry_infochunks_attempts | 3 | mmds, mm, FCVAR_DEVELOPMENTONLY | How many times can we retry retrieving each info chunk before failing. |
| mm_datacenter_retry_interval | 75 | mmds, mm, FCVAR_DEVELOPMENTONLY | Interval between datacenter stats retries. |
| mm_datacenter_update_interval | 3600 | mmds, mm, FCVAR_DEVELOPMENTONLY | Interval between datacenter stats updates. |
| mm_debugprint | Command | mm, FCVAR_NONE | Show debug information about current matchmaking session |
| mm_dedicated_allow | 1 | mm, FCVAR_DEVELOPMENTONLY | 1 = allow searches for dedicated servers |
| mm_dedicated_fake | 0 | mm, FCVAR_DEVELOPMENTONLY | 1 = pretend like search is going, but abort after some time |
| mm_dedicated_force_official_servers | none | mm, FCVAR_RELEASE | Comma delimited list of server IPs used to search for official dedicated servers. Use syntax `publicip1,publicip2`. |
| mm_dedicated_force_servers | none | mm, FCVAR_RELEASE | Comma delimited list of ip:port of servers used to search for public dedicated servers. Use syntax `publicip1:port\|privateip1:port,publicip2:port\|privateip2:port` if your server is behind NAT. If the server is behind NAT, you can specify `0.0.0.0\|privateip:port` and if server port is in the list of `mm_server_search_lan_ports` its public address should be automatically detected. |
| mm_dedicated_ip | none | mm, FCVAR_DEVELOPMENTONLY | IP address of dedicated servers to consider available |
| mm_dedicated_min_request_time | 4 | mm, FCVAR_DEVELOPMENTONLY | the time for dedicated min request. generated |
| mm_dedicated_search_maxping | 150 | mm, FCVAR_RELEASE | Longest preferred ping to dedicated servers for games |
| mm_dedicated_search_maxresults | 75 | mm, FCVAR_DEVELOPMENTONLY | none |
| mm_dedicated_timeout_request | 20 | mm, FCVAR_DEVELOPMENTONLY | none |
| mm_dlcs_mask_extras | none | mm, FCVAR_NONE | none |
| mm_dlcs_mask_fake | none | mm, FCVAR_NONE | none |
| mm_events_listeners_validation | 0 | mmds, mm, FCVAR_DEVELOPMENTONLY | none |
| mm_heartbeat_seconds | 300 | eng, FCVAR_NONE | none |
| mm_heartbeat_seconds_xlsp | 60 | eng, FCVAR_NONE | none |
| mm_heartbeat_timeout | 10 | eng, FCVAR_NONE | none |
| mm_heartbeat_timeout_legacy | 15 | eng, FCVAR_NONE | none |
| mm_ignored_sessions_forget_pass | 2 | mm, FCVAR_DEVELOPMENTONLY | none |
| mm_ignored_sessions_forget_time | 120 | mm, FCVAR_DEVELOPMENTONLY | the time for ignored sessions forget. generated |
| mm_match_search_update_interval | 10 | mm, FCVAR_DEVELOPMENTONLY | Interval between matchsearcher updates. |
| mm_matchmaking_dlcsquery | 2 | mmds, mm, FCVAR_NONE | none |
| mm_matchmaking_version | 10 | mmds, mm, FCVAR_NONE | none |
| mm_player_search_count | 5 | mm, FCVAR_DEVELOPMENTONLY | the count for player search. generated |
| mm_player_search_lan_ping_duration | 3.5 | mm, FCVAR_DEVELOPMENTONLY | Duration of LAN discovery ping phase. |
| mm_player_search_lan_ping_interval | 0.5 | mm, FCVAR_DEVELOPMENTONLY | Interval between LAN discovery pings. |
| mm_player_search_update_interval | 10 | mm, FCVAR_DEVELOPMENTONLY | Interval between players searches. |
| mm_server_search_inet_ping_interval | 1.0 | mmds, mm, FCVAR_DEVELOPMENTONLY | How long to wait between pinging internet server details. |
| mm_server_search_inet_ping_refresh | 15 | mmds, mm, FCVAR_DEVELOPMENTONLY | How often to refresh a listed server. |
| mm_server_search_inet_ping_timeout | 3.0 | mmds, mm, FCVAR_DEVELOPMENTONLY | How long to wait for internet server details. |
| mm_server_search_inet_ping_window | 10 | mmds, mm, FCVAR_DEVELOPMENTONLY | How many servers can be pinged for server details in a batch. |
| mm_server_search_lan_ping_duration | 1.0 | mmds, mm, FCVAR_DEVELOPMENTONLY | Duration of LAN discovery ping phase. |
| mm_server_search_lan_ping_interval | 0.4 | mmds, mm, FCVAR_DEVELOPMENTONLY | Interval between LAN discovery pings. |
| mm_server_search_lan_ports | 27015,27016,27017,27018,27019,27020 | mmds, mm, FCVAR_ARCHIVE, FCVAR_RELEASE | Ports to scan during LAN games discovery. Also used to discover and correctly connect to dedicated LAN servers behind NATs. |
| mm_server_search_server_lifetime | 180 | mmds, mm, FCVAR_DEVELOPMENTONLY | How long until a server is no longer returned by the master till we remove it. |
| mm_server_search_update_interval | 60 | mmds, mm, FCVAR_DEVELOPMENTONLY | Interval between servers updates. |
| mm_session_search_num_results | 50 | mm, FCVAR_DEVELOPMENTONLY | none |
| mm_session_search_ping_limit | 200 | mm, FCVAR_DEVELOPMENTONLY | the limit for session search ping. generated |
| mm_session_search_qos_timeout | 8.0 | mm, FCVAR_DEVELOPMENTONLY | none |
| mm_session_sys_delay_create | 0 | mm, FCVAR_DEVELOPMENTONLY | none |
| mm_session_sys_timeout | 3 | mm, FCVAR_DEVELOPMENTONLY | none |
| mm_teamsearch_errortime | 3.0 | mm, FCVAR_DEVELOPMENTONLY | Time team search is in error state until it self-cancels |
| mm_teamsearch_nostart | 0 | mm, FCVAR_DEVELOPMENTONLY | Team search will fake cancel before searching for server |
| mm_tu_string | 00000000 | mm, FCVAR_NONE | none |
| mod_forcetouchdata | 1 | eng, FCVAR_NONE | Forces all model file data into cache on model load. |
| mod_load_showstall | 0 | srv, eng, cl, FCVAR_NONE | 1 - show hitches , 2 - show stalls |
| mod_touchalldata | 1 | eng, FCVAR_NONE | Touch model data during level startup |
| motd_enabled | 1 | srv, FCVAR_RELEASE | Toggles whether or not to show the MOTD to clients when they connect. |
| motd_intros | 0 | cl, FCVAR_ARCHIVE | none |
| motdfile | motd.txt | srv, FCVAR_RELEASE | The MOTD file to load. |
| mounted_gun_cooldown_time | 60 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Mounted gun cooldown time |
| mounted_gun_mount_cooldown_time | 0.5 | srv, FCVAR_CHEAT | the time for gun mount cooldown. generated |
| mounted_gun_overheat_penalty_time | 60 | srv, FCVAR_CHEAT | the time for gun overheat penalty. generated |
| mounted_gun_overheat_time | 15 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Mouted gun overheat time |
| mounted_gun_rate_of_fire | 8 | srv, FCVAR_CHEAT | none |
| mp_allowNPCs | 1 | srv, FCVAR_NOTIFY | Multiplayer - controls allownpcs. generated |
| mp_allowspectators | 1.0 | srv, cl, FCVAR_REPLICATED | toggles whether the server allows spectator mode or not |
| mp_autocrosshair | 1 | srv, FCVAR_NOTIFY | Multiplayer - controls autocrosshair. generated |
| mp_autokick | 0 | srv, FCVAR_REPLICATED | Kick idle/team-killing players |
| mp_autoteambalance | 1 | srv, FCVAR_NOTIFY | Multiplayer - controls autoteambalance. generated |
| mp_blockstyle | 1 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Sets the style of capture point blocking used. 0 = Blocks break captures completely. 1 = Blocks only pause captures. |
| mp_bonusroundtime | 15 | srv, cl, FCVAR_REPLICATED | Time after round win until round restarts |
| mp_buytime | 1.5 | srv, cl, FCVAR_REPLICATED | How many minutes after round start players can buy items for. |
| mp_c4timer | 45 | srv, FCVAR_NOTIFY, FCVAR_REPLICATED | how long from when the C4 is armed until it blows |
| mp_capdeteriorate_time | 90.0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Time it takes for a full capture point to deteriorate. |
| mp_capstyle | 1 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Sets the style of capture points used. 0 = Fixed players required to cap. 1 = More players cap faster, but longer cap times. |
| mp_chattime | 10 | srv, cl, FCVAR_REPLICATED | amount of time players can chat after the game is over |
| mp_clan_ready_signal | ready | srv, FCVAR_GAMEDLL | Text that team leader from each team must speak for the match to begin |
| mp_clan_readyrestart | 0 | srv, FCVAR_GAMEDLL | If non-zero, game will restart once someone from each team gives the ready signal |
| mp_defaultteam | 0 | srv, FCVAR_NONE | Multiplayer - controls defaultteam. generated |
| mp_disable_autokick | Command | srv, FCVAR_NONE | Prevents a userid from being auto-kicked |
| mp_disable_respawn_times | 0 | srv, cl, FCVAR_NOTIFY, FCVAR_REPLICATED | Multiplayer - toggles whether respawn times is disabled (1 = disabled, 0 = active). generated |
| mp_enableroundwaittime | 1 | srv, FCVAR_REPLICATED | Enable timers to wait between rounds. |
| mp_facefronttime | 2 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | After this amount of time of standing in place but aiming to one side, go ahead and move feet to face upper body. |
| mp_fadetoblack | 0 | srv, cl, FCVAR_NOTIFY, FCVAR_REPLICATED | fade a player's screen to black when he dies |
| mp_falldamage | 0 | srv, FCVAR_NOTIFY | Multiplayer - controls falldamage. generated |
| mp_feetmaxyawrate | 100.0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Multiplayer - controls feetmaxyawrate. generated |
| mp_feetyawrate | 180 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | How many degrees per second that we can turn our feet or upper body. |
| mp_feetyawrate_max | 360 | srv, cl, FCVAR_REPLICATED | How many degrees per second that we can turn our feet or upper body when we're outside the max body yaw. |
| mp_flashlight | 1 | srv, FCVAR_NOTIFY | Multiplayer - controls flashlight. generated |
| mp_footsteps | 1 | srv, FCVAR_NOTIFY | Multiplayer - controls footsteps. generated |
| mp_forcecamera | 0 | srv, cl, FCVAR_REPLICATED | Restricts spectator modes for dead players |
| mp_forcerespawn | 1 | srv, FCVAR_NOTIFY | Multiplayer - controls forcerespawn. generated |
| mp_forcerespawnplayers | Command | srv, FCVAR_CHEAT | Force all players to respawn. |
| mp_forcewin | Command | srv, FCVAR_CHEAT | Forces team to win |
| mp_fraglimit | 0 | srv, FCVAR_NOTIFY | Multiplayer - controls fraglimit. generated |
| mp_freezetime | 6 | srv, FCVAR_NOTIFY, FCVAR_REPLICATED | how many seconds to keep players frozen when the round starts |
| mp_friendlyfire | 1 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_NOTIFY, FCVAR_REPLICATED | Allows team members to injure other members of their team |
| mp_gamemode | coop | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Current game mode, acceptable values are coop, realism, versus, survival, scavenge and holdout; changed using map command, eg: map mapname versus |
| mp_humanteam | any | srv, FCVAR_REPLICATED | Restricts human players to a single team {any, CT, T} |
| mp_ik | 1 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Use IK on in-place turns. |
| mp_limitteams | 2 | srv, FCVAR_NOTIFY, FCVAR_REPLICATED | Max # of players 1 team can have over another (0 disables check) |
| mp_logdetail | 0 | srv, FCVAR_NONE | Logs attacks. Values are: 0=off, 1=enemy, 2=teammate, 3=both) |
| mp_maxrounds | 0 | srv, cl, FCVAR_NOTIFY, FCVAR_REPLICATED | max number of rounds to play before server changes maps |
| mp_playerid | 1 | srv, cl, FCVAR_REPLICATED | Controls what information player see in the status bar: 0 all names; 1 team names; 2 no names |
| mp_playerid_delay | 0 | srv, cl, FCVAR_REPLICATED | Number of seconds to delay showing information in the status bar |
| mp_playerid_hold | 0.25 | srv, cl, FCVAR_REPLICATED | Number of seconds to keep showing old information in the status bar |
| mp_respawnwavetime | 10.0 | srv, cl, FCVAR_UNREGISTERED, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED, FCVAR_CHEAT | Time between respawn waves. |
| mp_restartgame | 0 | srv, FCVAR_GAMEDLL | If non-zero, game will restart in the specified number of seconds |
| mp_restartround | 0 | srv, FCVAR_UNREGISTERED, FCVAR_GAMEDLL | If non-zero, the current round will restart in the specified number of seconds |
| mp_roundlimit | 3 | srv, FCVAR_RELEASE | Maximum number of rounds |
| mp_roundtime | 5 | srv, FCVAR_NOTIFY, FCVAR_REPLICATED | How many minutes each round takes. |
| mp_scrambleteams | Command | srv, FCVAR_NONE | Scramble the teams and restart the game |
| mp_showcleanedupents | 0 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Show entities that are removed on round respawn. |
| mp_showgestureslots | 0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED, FCVAR_CHEAT | Show multiplayer client/server gesture slot information for the specified player index (-1 for no one). |
| mp_showroundtransitions | 0 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Show gamestate round transitions. |
| mp_slammoveyaw | 0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Force movement yaw along an animation path. |
| mp_spawnprotectiontime | 5 | srv, FCVAR_REPLICATED | Kick players who team-kill within this many seconds of a round restart. |
| mp_stalemate_at_timelimit | 0 | srv, FCVAR_NOTIFY | Allow the match to end when mp_timelimit hits instead of waiting for the end of the current round. |
| mp_stalemate_enable | 0 | srv, FCVAR_NOTIFY | Enable/Disable stalemate mode. |
| mp_stalemate_timelimit | 240 | srv, FCVAR_REPLICATED | Timelimit (in seconds) of the stalemate round. |
| mp_startmoney | 800 | srv, FCVAR_REPLICATED | amount of money each player gets when they reset |
| mp_switchteams | Command | srv, FCVAR_NONE | Switch teams and restart the game |
| mp_teamlist | hgrunt;scientist | srv, FCVAR_NOTIFY | Multiplayer - controls teamlist. generated |
| mp_teamoverride | 1 | srv, FCVAR_NONE | Multiplayer - controls teamoverride. generated |
| mp_teamplay | 0 | srv, FCVAR_NOTIFY | Multiplayer - controls teamplay. generated |
| mp_teams_unbalance_limit | 1 | srv, cl, FCVAR_NOTIFY, FCVAR_REPLICATED | Teams are unbalanced when one team has this many more players than the other team. (0 disables check) |
| mp_timelimit | 0 | srv, cl, FCVAR_NOTIFY, FCVAR_REPLICATED | game time per map in minutes |
| mp_tkpunish | 0 | srv, FCVAR_REPLICATED | Will a TK'er be punished in the next round? {0=no, 1=yes} |
| mp_tournament | 0 | srv, cl, FCVAR_NOTIFY, FCVAR_REPLICATED | Multiplayer - controls tournament. generated |
| mp_tournament_restart | Command | srv, FCVAR_NONE | Restart Tournament Mode on the current level. |
| mp_usehwmmodels | 0 | cl, FCVAR_NONE | Enable the use of the hw morph models. (-1 = never, 1 = always, 0 = based upon GPU) |
| mp_usehwmvcds | 0 | cl, FCVAR_NONE | Enable the use of the hw morph vcd(s). (-1 = never, 1 = always, 0 = based upon GPU) |
| mp_waitingforplayers_cancel | 0 | srv, FCVAR_GAMEDLL | Set to 1 to end the WaitingForPlayers period. |
| mp_waitingforplayers_restart | 0 | srv, FCVAR_GAMEDLL | Set to 1 to start or restart the WaitingForPlayers period. |
| mp_waitingforplayers_time | 0 | srv, FCVAR_GAMEDLL | WaitingForPlayers time length in seconds |
| mp_weapon_ak47_price | 2500 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon ak47 price. generated |
| mp_weapon_aug_price | 3500 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon aug price. generated |
| mp_weapon_awp_price | 4750 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon awp price. generated |
| mp_weapon_deagle_price | 650 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon deagle price. generated |
| mp_weapon_elite_price | 800 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon elite price. generated |
| mp_weapon_famas_price | 2250 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon famas price. generated |
| mp_weapon_fiveseven_price | 750 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon fiveseven price. generated |
| mp_weapon_g3sg1_price | 5000 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon g3sg1 price. generated |
| mp_weapon_galil_price | 2000 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon galil price. generated |
| mp_weapon_glock_price | 400 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon glock price. generated |
| mp_weapon_m249_price | 5750 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon m249 price. generated |
| mp_weapon_m3_price | 1700 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon m3 price. generated |
| mp_weapon_m4a1_price | 3100 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon m4a1 price. generated |
| mp_weapon_mac10_price | 1400 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon mac10 price. generated |
| mp_weapon_mp5navy_price | 1500 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon mp5navy price. generated |
| mp_weapon_p228_price | 600 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon p228 price. generated |
| mp_weapon_p90_price | 2350 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon p90 price. generated |
| mp_weapon_scout_price | 2750 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon scout price. generated |
| mp_weapon_sg550_price | 4200 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon sg550 price. generated |
| mp_weapon_sg552_price | 3500 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon sg552 price. generated |
| mp_weapon_tmp_price | 1250 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon tmp price. generated |
| mp_weapon_ump45_price | 1700 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon ump45 price. generated |
| mp_weapon_usp_price | 500 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon usp price. generated |
| mp_weapon_xm1014_price | 3000 | srv, cl, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED, FCVAR_REPLICATED | Multiplayer - controls weapon xm1014 price. generated |
| mp_weaponstay | 0 | srv, FCVAR_NOTIFY | Multiplayer - controls weaponstay. generated |
| mp_winlimit | 0 | srv, cl, FCVAR_NOTIFY, FCVAR_REPLICATED | Max score one team can reach before server changes maps |
| multiplayerendgame | Command | srv, FCVAR_CHEAT | Take all of the connected clients and take them to the end game state. |
| multvar | Command | eng, FCVAR_DONTRECORD | Multiply specified convar value. |
| music_bank_max_duration | 900 | srv, FCVAR_NONE | how long it lasts for bank max. generated |
| music_bank_min_duration | 900 | srv, FCVAR_NONE | how long it lasts for bank min. generated |
| music_calm_min_interval | 45 | srv, FCVAR_CHEAT | Minimum time between DisturbingAtmosphere performances |
| music_dynamic_action_decay | 10 | srv, FCVAR_CHEAT | none |
| music_dynamic_ambient_decay | 7 | srv, FCVAR_CHEAT | none |
| music_dynamic_ambient_in_max | .8 | srv, FCVAR_CHEAT | the maximum value for dynamic ambient in. generated |
| music_dynamic_ambient_in_min | .5 | srv, FCVAR_CHEAT | the minimum value for dynamic ambient in. generated |
| music_dynamic_ambient_out_max | 1.0 | srv, FCVAR_CHEAT | the maximum value for dynamic ambient out. generated |
| music_dynamic_ambient_out_min | 0.0 | srv, FCVAR_CHEAT | the minimum value for dynamic ambient out. generated |
| music_dynamic_ambient_vol_min_alert | 0.4 | srv, FCVAR_CHEAT | none |
| music_dynamic_attack_CI_close_decay | .2 | srv, FCVAR_CHEAT | none |
| music_dynamic_attack_CI_close_distmax | 600 | srv, FCVAR_CHEAT | none |
| music_dynamic_attack_CI_distmax | 2400 | srv, FCVAR_CHEAT | none |
| music_dynamic_attack_CI_near_decay | .2 | srv, FCVAR_CHEAT | none |
| music_dynamic_attack_CI_near_distmax | 300 | srv, FCVAR_CHEAT | none |
| music_dynamic_attack_CI_num | 30 | srv, FCVAR_CHEAT | none |
| music_dynamic_attack_CI_veryclose_decay | .2 | srv, FCVAR_CHEAT | none |
| music_dynamic_attack_CI_veryclose_distmax | 94 | srv, FCVAR_CHEAT | none |
| music_dynamic_calm_decay | 15 | srv, FCVAR_CHEAT | none |
| music_dynamic_CI_sight_decay | 8 | srv, FCVAR_CHEAT | none |
| music_dynamic_damage_decay | 10.0 | srv, FCVAR_CHEAT | none |
| music_dynamic_damage_duck_damage_max | 1.0 | srv, FCVAR_CHEAT | the maximum value for dynamic damage duck damage. generated |
| music_dynamic_damage_duck_damage_min | 0.5 | srv, FCVAR_CHEAT | the minimum value for dynamic damage duck damage. generated |
| music_dynamic_damage_duck_max | 0.37 | srv, FCVAR_CHEAT | the maximum value for dynamic damage duck. generated |
| music_dynamic_damage_duck_min | 0.0 | srv, FCVAR_CHEAT | the minimum value for dynamic damage duck. generated |
| music_dynamic_damage_increment | .1 | srv, FCVAR_CHEAT | none |
| music_dynamic_debug | 0 | srv, FCVAR_CHEAT | Draw parameter meters |
| music_dynamic_dodamage_decay | 4 | srv, FCVAR_CHEAT | none |
| music_dynamic_dodamage_increment | .02 | srv, FCVAR_CHEAT | none |
| music_dynamic_gunfire_decay | 1 | srv, FCVAR_CHEAT | none |
| music_dynamic_gunfire_increment | .4 | srv, FCVAR_CHEAT | none |
| music_dynamic_gunfireslow_decay | 3 | srv, FCVAR_CHEAT | none |
| music_dynamic_gunfireslow_increment | .3 | srv, FCVAR_CHEAT | none |
| music_dynamic_mob_action_close_max | 0.42 | srv, FCVAR_CHEAT | the maximum value for dynamic mob action close. generated |
| music_dynamic_mob_action_close_min | 0.0 | srv, FCVAR_CHEAT | the minimum value for dynamic mob action close. generated |
| music_dynamic_mob_action_decay | 15 | srv, FCVAR_CHEAT | none |
| music_dynamic_mob_action_increment | .1 | srv, FCVAR_CHEAT | none |
| music_dynamic_mob_action_max | 1.0 | srv, FCVAR_CHEAT | the maximum value for dynamic mob action. generated |
| music_dynamic_mob_action_min | 0.0 | srv, FCVAR_CHEAT | the minimum value for dynamic mob action. generated |
| music_dynamic_mob_choir_BPM | 90 | srv, FCVAR_CHEAT | none |
| music_dynamic_mob_choir_interval_beats | 16 | srv, FCVAR_CHEAT | none |
| music_dynamic_mob_choir_interval_randmultmax | 3 | srv, FCVAR_CHEAT | none |
| music_dynamic_mob_damage_max | 1.0 | srv, FCVAR_CHEAT | the maximum value for dynamic mob damage. generated |
| music_dynamic_mob_damage_min | 0.6 | srv, FCVAR_CHEAT | the minimum value for dynamic mob damage. generated |
| music_dynamic_mob_decay | 15 | srv, FCVAR_CHEAT | none |
| music_dynamic_mob_increment | .1 | srv, FCVAR_CHEAT | none |
| music_dynamic_mob_large | 49 | srv, FCVAR_CHEAT | Spawning a large mob |
| music_dynamic_mob_max | 1.0 | srv, FCVAR_CHEAT | the maximum value for dynamic mob. generated |
| music_dynamic_mob_med | 29 | srv, FCVAR_CHEAT | Spawning a med mob |
| music_dynamic_mob_min | 0.5 | srv, FCVAR_CHEAT | the minimum value for dynamic mob. generated |
| music_dynamic_mob_small | 20 | srv, FCVAR_CHEAT | Spawning a small mob |
| music_dynamic_on | 1 | srv, FCVAR_CHEAT | none |
| music_dynamic_play | Command | cl, FCVAR_NONE | Plays a dynamic music cue by name on the local player's music system at the default volume. generated |
| music_dynamic_PZ_BPM | 80 | srv, FCVAR_CHEAT | none |
| music_dynamic_PZ_interval_randmultmax | 5 | srv, FCVAR_CHEAT | none |
| music_dynamic_scavenge_beat | 1 | srv, FCVAR_CHEAT | play beat music during scavenge mode |
| music_dynamic_SI_close_distmax | 1200 | srv, FCVAR_CHEAT | none |
| music_dynamic_SI_far_distmin | 1800 | srv, FCVAR_CHEAT | none |
| music_dynamic_SI_inrange_distmax | 2400 | srv, FCVAR_CHEAT | none |
| music_dynamic_solosuccess_damagemin | .3 | srv, FCVAR_CHEAT | none |
| music_dynamic_solosuccess_decay | 4 | srv, FCVAR_CHEAT | none |
| music_dynamic_solosuccess_increment | 1.0 | srv, FCVAR_CHEAT | none |
| music_dynamic_specials_interval_beats | 5 | srv, FCVAR_CHEAT | none |
| music_dynamic_stop_playing | Command | cl, FCVAR_NONE | Stops a currently playing dynamic music cue by name on the local player's music system. generated |
| music_dynamic_threat_decay | 6 | srv, FCVAR_CHEAT | none |
| music_dynamic_update_interval | .1 | srv, FCVAR_CHEAT | interval between music status/action update |
| music_dynamic_witch_alert_interval | 37 | srv, FCVAR_CHEAT | the interval between occurrences for dynamic witch alert. generated |
| music_dynamic_witch_near_max | 1800 | srv, FCVAR_CHEAT | the maximum value for dynamic witch near. generated |
| music_dynamic_witch_near_min | 360 | srv, FCVAR_CHEAT | the minimum value for dynamic witch near. generated |
| music_intensity_override | -1 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Overrides the player's music intensity track for testing |
| music_intensity_threshold | 0.3 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | the threshold for intensity. generated |
| music_large_area_reveal_repeat_threshold | 60 | srv, FCVAR_CHEAT | The minimum time in seconds between performances of this music |
| music_large_area_reveal_threshold | 500000 | srv, FCVAR_CHEAT | How much new area must be revealed to trigger the reveal music |
| music_manager | 1 | srv, FCVAR_CHEAT | Using the new music manager system. |
| music_master_debug | 0 | cl, FCVAR_CHEAT | toggles music master (1 = on, 0 = off). generated |
| music_master_latency_report | 0 | cl, FCVAR_NONE | none |
| music_master_spew | 0 | cl, FCVAR_NONE | none |
| music_master_tag_threshold | 0.0 | cl, FCVAR_CHEAT | the threshold for master tag. generated |
| music_min_pending_threat_time | 10 | srv, FCVAR_CHEAT | Minimum time until the next mob or boss. Used when deciding to play MomentOfSilence |
| music_min_safe_time | 3 | srv, FCVAR_CHEAT | Minimum time that we haven't seen a threat or been injured. Used when deciding to play MomentOfSilence |
| music_moment_of_silence_repeat_interval | 600 | srv, FCVAR_CHEAT | Minimum time between successive MomentOfSilence performances |
| music_moment_of_silence_start_delay | 60 | srv, FCVAR_CHEAT | Minimum time before we can play a MomentOfSilence after leaving a Checkpoint |
| music_print | Command | cl, FCVAR_NONE | client |
| muzzleflash_light | 1 | cl, FCVAR_ARCHIVE | none |
| name | unnamed | eng, FCVAR_ARCHIVE, FCVAR_USERINFO, FCVAR_PRINTABLEONLY, FCVAR_SS, FCVAR_SERVER_CAN_EXECUTE | Current user name |
| nav_add_to_selected_set | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Add current area to the selected set. |
| nav_add_to_selected_set_by_id | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Add specified area id to the selected set. |
| nav_analyze | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Re-analyze the current Navigation Mesh and save it to disk. |
| nav_analyze_scripted | Command | srv, FCVAR_GAMEDLL, FCVAR_HIDDEN, FCVAR_CHEAT | commandline hook to run a nav_analyze and then quit. |
| nav_area_bgcolor | 0 0 0 30 | srv, FCVAR_CHEAT | RGBA color to draw as the background color for nav areas while editing. |
| nav_area_max_size | 50 | srv, FCVAR_CHEAT | Max area size created in nav generation |
| nav_auto_build_area | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Build out high-precision areas around the edit cursor and create them. |
| nav_avoid | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Toggles the 'avoid this area when possible' flag used by the AI system. |
| nav_begin_area | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Defines a corner of a new Area or Ladder. To complete the Area or Ladder, drag the opposite corner to the desired location and issue a 'nav_end_area' command. |
| nav_begin_deselecting | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Start continuously removing from the selected set. |
| nav_begin_drag_deselecting | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Start dragging a selection area. |
| nav_begin_drag_selecting | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Start dragging a selection area. |
| nav_begin_selecting | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Start continuously adding to the selected set. |
| nav_begin_shift_xy | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Begin shifting the Selected Set. |
| nav_blockers_can_affect_flow | 1 | srv, FCVAR_CHEAT | Navigation mesh - controls blockers can affect flow. generated |
| nav_build_ladder | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Attempts to build a nav ladder on the climbable surface under the cursor. |
| nav_check_file_consistency | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Scans the maps directory and reports any missing/out-of-date navigation files. |
| nav_check_floor | Command | srv, FCVAR_GAMEDLL | Updates the blocked/unblocked status for every nav area. |
| nav_check_stairs | Command | srv, FCVAR_NONE | Update the nav mesh STAIRS attribute |
| nav_chop_selected | Command | srv, FCVAR_CHEAT | Chops all selected areas into their component 1x1 areas |
| nav_clear_attribute | Command | srv, FCVAR_CHEAT | Remove given nav attribute from all areas in the selected set. |
| nav_clear_selected_set | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Clear the selected set. |
| nav_clear_walkable_marks | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Erase any previously placed walkable positions. |
| nav_compress_id | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Re-orders area and ladder ID's so they are continuous. |
| nav_connect | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | To connect two Areas, mark the first Area, highlight the second Area, then invoke the connect command. Note that this creates a ONE-WAY connection from the first to the second Area. To make a two-way connection, also connect the second area to the first. |
| nav_coplanar_slope_limit | 0.99 | srv, FCVAR_CHEAT | Navigation mesh - the limit for coplanar slope. generated |
| nav_coplanar_slope_limit_displacement | 0.7 | srv, FCVAR_CHEAT | Navigation mesh - controls coplanar slope limit displacement. generated |
| nav_corner_adjust_adjacent | 18 | srv, FCVAR_CHEAT | radius used to raise/lower corners in nearby areas when raising/lowering corners. |
| nav_corner_lower | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Lower the selected corner of the currently marked Area. |
| nav_corner_place_on_ground | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Places the selected corner of the currently marked Area on the ground. |
| nav_corner_raise | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Raise the selected corner of the currently marked Area. |
| nav_corner_select | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Select a corner of the currently marked Area. Use multiple times to access all four corners. |
| nav_create_area_at_feet | 0 | srv, FCVAR_CHEAT | Anchor nav_begin_area Z to editing player's feet |
| nav_create_place_on_ground | 0 | srv, FCVAR_CHEAT | If true, nav areas will be placed flush with the ground when created by hand. |
| nav_crouch | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Toggles the 'must crouch in this area' flag used by the AI system. |
| nav_debug_blocked | 0 | srv, FCVAR_CHEAT | Navigation mesh - toggles blocked (1 = on, 0 = off). generated |
| nav_debug_finale_area | 0 | srv, FCVAR_CHEAT | Show extents of finale area and selected finale center |
| nav_delete | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Deletes the currently highlighted Area. |
| nav_delete_marked | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Deletes the currently marked Area (if any). |
| nav_disconnect | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | To disconnect two Areas, mark an Area, highlight a second Area, then invoke the disconnect command. This will remove all connections between the two Areas. |
| nav_displacement_test | 10000 | srv, FCVAR_CHEAT | Checks for nodes embedded in displacements (useful for in-development maps) |
| nav_dont_hide | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Toggles the 'area is not suitable for hiding spots' flag used by the AI system. |
| nav_drag_selection_volume_zmax_offset | 32 | srv, FCVAR_REPLICATED | The offset of the nav drag volume top from center |
| nav_drag_selection_volume_zmin_offset | 32 | srv, FCVAR_REPLICATED | The offset of the nav drag volume bottom from center |
| nav_draw_limit | 500 | srv, FCVAR_CHEAT | The maximum number of areas to draw in edit mode |
| nav_edit | 0 | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Set to one to interactively edit the Navigation Mesh. Set to zero to leave edit mode. |
| nav_end_area | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Defines the second corner of a new Area or Ladder and creates it. |
| nav_end_deselecting | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Stop continuously removing from the selected set. |
| nav_end_drag_deselecting | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Stop dragging a selection area. |
| nav_end_drag_selecting | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Stop dragging a selection area. |
| nav_end_selecting | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Stop continuously adding to the selected set. |
| nav_end_shift_xy | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Finish shifting the Selected Set. |
| nav_fix_playerclips | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Fixup nodes marked with NAV_PLAYERCLIP. |
| nav_flood_select | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Selects the current Area and all Areas connected to it, recursively. To clear a selection, use this command again. |
| nav_flood_select_tolerance | 0 | srv, FCVAR_CHEAT | Allowable z distance of selectable areas from the start area. |
| nav_flow_max_survivor_climb_height | 66 | srv, FCVAR_CHEAT | Maximum Survivor climb-up height used during flow computation |
| nav_flow_max_survivor_drop_height | 240 | srv, FCVAR_CHEAT | Maximum Survivor drop-down height used during flow computation |
| nav_fog_edit | 0 | srv, FCVAR_CHEAT | Navigation mesh - controls fog edit. generated |
| nav_fog_mark | Command | srv, FCVAR_CHEAT | Sets fog value for selected areas. |
| nav_fog_pick | Command | srv, FCVAR_CHEAT | Sets fog value for selected areas. |
| nav_fog_set | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | If used without arguments, all available Fog values will be listed. If a Fog argument is given, the current Fog is set. |
| nav_gen_cliffs_approx | Command | srv, FCVAR_CHEAT | Mark cliff areas, post-processing approximation |
| nav_generate | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Generate a Navigation Mesh for the current map and save it to disk. |
| nav_generate_fencetops | 1 | srv, FCVAR_CHEAT | Autogenerate nav areas on fence and obstacle tops |
| nav_generate_fixup_jump_areas | 1 | srv, FCVAR_CHEAT | Convert obsolete jump areas into 2-way connections |
| nav_generate_incremental | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Generate a Navigation Mesh for the current map and save it to disk. |
| nav_generate_incremental_range | 2000 | srv, FCVAR_CHEAT | Navigation mesh - the effective range for generate incremental. generated |
| nav_generate_incremental_tolerance | 0 | srv, FCVAR_CHEAT | Z tolerance for adding new nav areas. |
| nav_jump | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Toggles the 'traverse this area by jumping' flag used by the AI system. |
| nav_ladder_flip | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Flips the selected ladder's direction. |
| nav_load | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Loads the Navigation Mesh for the current map. |
| nav_lower_drag_volume_max | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Lower the top of the drag select volume. |
| nav_lower_drag_volume_min | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Lower the bottom of the drag select volume. |
| nav_lying_down_percent | 50 | srv, FCVAR_CHEAT | Chance that wandering infected will be lying down in a SPAWN_LYINGDOWN area. |
| nav_make_sniper_spots | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Chops the marked area into disconnected sub-areas suitable for sniper spots. |
| nav_mark | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Marks the Area or Ladder under the cursor for manipulation by subsequent editing commands. |
| nav_mark_attribute | Command | srv, FCVAR_CHEAT | Set nav attribute for all areas in the selected set. |
| nav_mark_unnamed | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Mark an Area with no Place name. Useful for finding stray areas missed when Place Painting. |
| nav_mark_walkable | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Mark the current location as a walkable position. These positions are used as seed locations when sampling the map to generate a Navigation Mesh. |
| nav_max_auto_area_size | 16384 | srv, FCVAR_CHEAT | Max size in x/y of any auto-generated nav area |
| nav_max_view_distance | 0 | srv, FCVAR_CHEAT | Maximum range for precomputed nav mesh visibility (0 = default 1500 units) |
| nav_max_vis_delta_list_length | 64 | srv, FCVAR_CHEAT | Navigation mesh - controls max vis delta list length. generated |
| nav_merge | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | To merge two Areas into one, mark the first Area, highlight the second by pointing your cursor at it, and invoke the merge command. |
| nav_merge_mesh | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Merges a saved selected set into the current mesh. |
| nav_no_hostages | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Toggles the 'hostages cannot use this area' flag used by the AI system. |
| nav_no_jump | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Toggles the 'dont jump in this area' flag used by the AI system. |
| nav_obscure_range | 400 | srv, FCVAR_CHEAT | Navigation mesh - the effective range for obscure. generated |
| nav_place_floodfill | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Sets the Place of the Area under the cursor to the curent Place, and 'flood-fills' the Place to all adjacent Areas. Flood-filling stops when it hits an Area with the same Place, or a different Place than that of the initial Area. |
| nav_place_list | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Lists all place names used in the map. |
| nav_place_pick | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Sets the current Place to the Place of the Area under the cursor. |
| nav_place_replace | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Replaces all instances of the first place with the second place. |
| nav_place_set | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Sets the Place of all selected areas to the current Place. |
| nav_potentially_visible_dot_tolerance | 0.98 | srv, FCVAR_CHEAT | Navigation mesh - controls potentially visible dot tolerance. generated |
| nav_precise | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Toggles the 'dont avoid obstacles' flag used by the AI system. |
| nav_print_visibility_info | Command | srv, FCVAR_CHEAT | Dumps some visibility-related data to the console. |
| nav_print_visible_set_counts | Command | srv, FCVAR_CHEAT | Outputs the sizes of the visible sets |
| nav_quicksave | 1 | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Set to one to skip the time consuming phases of the analysis. Useful for data collection and testing. |
| nav_raise_drag_volume_max | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Raise the top of the drag select volume. |
| nav_raise_drag_volume_min | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Raise the bottom of the drag select volume. |
| nav_recall_selected_set | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Re-selects the stored selected set. |
| nav_recompute_flow | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Recomputes flow distance |
| nav_recompute_flow_optimization | 1 | srv, FCVAR_CHEAT | Navigation mesh - controls recompute flow optimization. generated |
| nav_remove_from_selected_set | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Remove current area from the selected set. |
| nav_remove_jump_areas | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Removes legacy jump areas, replacing them with connections. |
| nav_run | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Toggles the 'traverse this area by running' flag used by the AI system. |
| nav_save | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Saves the current Navigation Mesh to disk. |
| nav_save_history | 10 | srv, FCVAR_NONE | Keep this many backup copies of nav files. |
| nav_save_selected | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Writes the selected set to disk for merging into another mesh via nav_merge_mesh. |
| nav_select_blocked_areas | Command | srv, FCVAR_CHEAT | Adds all blocked areas to the selected set |
| nav_select_completely_visible | Command | srv, FCVAR_CHEAT | Selects all areas completely visible to the selected area. |
| nav_select_damaging_areas | Command | srv, FCVAR_CHEAT | Adds all damaging areas to the selected set |
| nav_select_half_space | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Selects any areas that intersect the given half-space. |
| nav_select_invalid_areas | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Adds all invalid areas to the Selected Set. |
| nav_select_obstructed_areas | Command | srv, FCVAR_CHEAT | Adds all obstructed areas to the selected set |
| nav_select_overlapping | Command | srv, FCVAR_GAMEDLL | Selects nav areas that are overlapping others. |
| nav_select_partially_visible | Command | srv, FCVAR_CHEAT | Selects all areas at least partially visible to the selected area. |
| nav_select_radius | Command | srv, FCVAR_CHEAT | Adds all areas in a radius to the selection set |
| nav_select_stairs | Command | srv, FCVAR_CHEAT | Adds all stairway areas to the selected set |
| nav_select_threat | Command | srv, FCVAR_CHEAT | Selects all threat areas |
| nav_select_view_distance | Command | srv, FCVAR_CHEAT | Selects all areas within nav_max_view_distance. |
| nav_select_visible_set_size | Command | srv, FCVAR_CHEAT | Selects all areas with visible sets this size or greater. |
| nav_selected_set_border_color | 100 100 0 255 | srv, FCVAR_CHEAT | Color used to draw the selected set borders while editing. |
| nav_selected_set_color | 255 255 200 96 | srv, FCVAR_CHEAT | Color used to draw the selected set background while editing. |
| nav_set_place_mode | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Sets the editor into or out of Place mode. Place mode allows labelling of Area with Place names. |
| nav_shift | Command | srv, FCVAR_CHEAT | Shifts the selected areas by the specified amount |
| nav_show_approach_points | 0 | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Show Approach Points in the Navigation Mesh. |
| nav_show_area_info | 0.5 | srv, FCVAR_ARCHIVE, FCVAR_CHEAT | Duration in seconds to show nav area ID and attributes while editing. (-1 = never hide) |
| nav_show_compass | 0 | srv, FCVAR_CHEAT | Navigation mesh - toggles compass (1 = on, 0 = off). generated |
| nav_show_connectionblockers | 0 | srv, FCVAR_CHEAT | Debug: Show connection blocker models. |
| nav_show_danger | 0 | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Show current 'danger' levels. |
| nav_show_ladder_bounds | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Draws the bounding boxes of all func_ladders in the map. |
| nav_show_light_intensity | 0 | srv, FCVAR_CHEAT | Navigation mesh - toggles light intensity (1 = on, 0 = off). generated |
| nav_show_node_grid | 0 | srv, FCVAR_CHEAT | Navigation mesh - toggles node grid (1 = on, 0 = off). generated |
| nav_show_node_id | 0 | srv, FCVAR_CHEAT | Navigation mesh - toggles node id (1 = on, 0 = off). generated |
| nav_show_nodes | 0 | srv, FCVAR_CHEAT | Navigation mesh - toggles nodes (1 = on, 0 = off). generated |
| nav_show_player_area | 0 | srv, FCVAR_CHEAT | Draws the last known area for the given entindex |
| nav_show_player_counts | 0 | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Show current player counts in each area. |
| nav_simplify_selected | Command | srv, FCVAR_CHEAT | Chops all selected areas into their component 1x1 areas and re-merges them together into larger areas |
| nav_slope_limit | 0.7 | srv, FCVAR_CHEAT | The ground unit normal's Z component must be greater than this for nav areas to be generated. |
| nav_slope_tolerance | 0.1 | srv, FCVAR_CHEAT | The ground unit normal's Z component must be this close to the nav area's Z component to be generated. |
| nav_snap_to_grid | 0 | srv, FCVAR_CHEAT | Snap to the nav generation grid when creating new nav areas |
| nav_solid_props | 0 | srv, FCVAR_CHEAT | Make props solid to nav generation/editing |
| nav_splice | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | To splice, mark an area, highlight a second area, then invoke the splice command to create a new, connected area between them. |
| nav_split | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | To split an Area into two, align the split line using your cursor and invoke the split command. |
| nav_split_place_on_ground | 0 | srv, FCVAR_CHEAT | If true, nav areas will be placed flush with the ground when split. |
| nav_stand | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Toggles the 'stand while hiding' flag used by the AI system. |
| nav_stop | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Toggles the 'must stop when entering this area' flag used by the AI system. |
| nav_store_selected_set | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Stores the current selected set for later retrieval. |
| nav_strip | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Strips all Hiding Spots, Approach Points, and Encounter Spots from the current Area. |
| nav_subdivide | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Subdivides all selected areas. |
| nav_test_node | 0 | srv, FCVAR_CHEAT | Navigation mesh - controls test node. generated |
| nav_test_node_crouch | 0 | srv, FCVAR_CHEAT | Navigation mesh - controls test node crouch. generated |
| nav_test_node_crouch_dir | 4 | srv, FCVAR_CHEAT | Navigation mesh - controls test node crouch dir. generated |
| nav_test_stairs | Command | srv, FCVAR_CHEAT | Test the selected set for being on stairs |
| nav_test_visibility | Command | srv, FCVAR_CHEAT | Tests visibility from the selected area to the one under the cursor. |
| nav_toggle_deselecting | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Start or stop continuously removing from the selected set. |
| nav_toggle_in_selected_set | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Remove current area from the selected set. |
| nav_toggle_place_mode | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Toggle the editor into and out of Place mode. Place mode allows labelling of Area with Place names. |
| nav_toggle_place_painting | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Toggles Place Painting mode. When Place Painting, pointing at an Area will 'paint' it with the current Place. |
| nav_toggle_selected_set | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Toggles all areas into/out of the selected set. |
| nav_toggle_selecting | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Start or stop continuously adding to the selected set. |
| nav_transient | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Toggles the 'area is transient and may become blocked' flag used by the AI system. |
| nav_trouble_report | Command | srv, FCVAR_CHEAT | Selects areas that may be breaking the map checklist for inspection |
| nav_trouble_report_corner_to_corner | Command | srv, FCVAR_CHEAT | Selects areas that can break game mechanics |
| nav_trouble_report_invalid | Command | srv, FCVAR_CHEAT | Selects areas that can break game mechanics |
| nav_trouble_report_suggestions | Command | srv, FCVAR_CHEAT | Selects areas that do not have a population set, only if any area has a population |
| nav_trouble_test_area | 0 | srv, FCVAR_CHEAT | If nonzero, tests will be run against this areaID only |
| nav_trouble_test_debug_duration | 10 | srv, FCVAR_CHEAT | Navigation mesh - how long it lasts for trouble test debug. generated |
| nav_trouble_walkable_backtrace | 0 | srv, FCVAR_CHEAT | Navigation mesh - controls trouble walkable backtrace. generated |
| nav_unmark | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Clears the marked Area or Ladder. |
| nav_update_blocked | Command | srv, FCVAR_GAMEDLL | Updates the blocked/unblocked status for every nav area. |
| nav_update_lighting | Command | srv, FCVAR_CHEAT | Recomputes lighting values |
| nav_update_visibility_on_edit | 0 | srv, FCVAR_CHEAT | If nonzero editing the mesh will incrementally recompue visibility |
| nav_use_place | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | If used without arguments, all available Places will be listed. If a Place argument is given, the current Place is set. |
| nav_walk | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Toggles the 'traverse this area by walking' flag used by the AI system. |
| nav_warp_to_mark | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Warps the player to the marked area. |
| nav_world_center | Command | srv, FCVAR_CHEAT | Centers the nav mesh in the world |
| nb_acceleration | 500 | srv, FCVAR_CHEAT | Navigation/AI bots - controls acceleration. generated |
| nb_allow_avoiding | 1 | srv, FCVAR_CHEAT | Navigation/AI bots - toggles avoiding (1 = on, 0 = off). generated |
| nb_allow_climbing | 1 | srv, FCVAR_CHEAT | Navigation/AI bots - toggles climbing (1 = on, 0 = off). generated |
| nb_allow_gap_jumping | 1 | srv, FCVAR_CHEAT | Navigation/AI bots - toggles gap jumping (1 = on, 0 = off). generated |
| nb_assault | Command | srv, FCVAR_CHEAT | Tell all NextBots to assault |
| nb_avoid | 2 | srv, FCVAR_NONE | 0=no avoidance, 1=avoid nearest, 2=avoid all |
| nb_avoid_interval | 0.5 | srv, FCVAR_NONE | Interval to update nearest for avoidance |
| nb_blind | 0 | srv, FCVAR_CHEAT | Disable vision |
| nb_chase_lead_time | 2.0 | srv, FCVAR_CHEAT | Navigation/AI bots - the time for chase lead. generated |
| nb_command | Command | srv, FCVAR_CHEAT | Sends a command string to all bots |
| nb_debug | Command | srv, FCVAR_CHEAT | Debug NextBots. Categories are: BEHAVIOR, LOOK_AT, PATH, ANIMATION, LOCOMOTION, VISION, HEARING, EVENTS, ERRORS. |
| nb_debug_climbing | 0 | srv, FCVAR_CHEAT | Navigation/AI bots - toggles climbing (1 = on, 0 = off). generated |
| nb_debug_filter | Command | srv, FCVAR_CHEAT | Add items to the NextBot debug filter. Items can be entindexes or part of the indentifier of one or more bots. |
| nb_debug_history | 0 | srv, FCVAR_RELEASE | If true, each bot keeps a history of debug output in memory |
| nb_delete_all | Command | srv, FCVAR_CHEAT | Delete all non-player NextBot entities. |
| nb_direct_chase_nav_check | 1 | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Set to zero to stop bots that use the direct chase path follower from performing a 2D check through the nav to validate a direct chase. |
| nb_dump_debug_history | Command | srv, FCVAR_NONE | Dumps debug history for the bot under the cursor to the blackbox |
| nb_force_look_at | Command | srv, FCVAR_CHEAT | Force selected bot to look at the local player's position |
| nb_friction_forward | 0 | srv, FCVAR_CHEAT | Navigation/AI bots - controls friction forward. generated |
| nb_friction_sideways | 3 | srv, FCVAR_CHEAT | Navigation/AI bots - controls friction sideways. generated |
| nb_goal_look_ahead_range | 50 | srv, FCVAR_CHEAT | Navigation/AI bots - the effective range for goal look ahead. generated |
| nb_gravity | 1000 | srv, FCVAR_CHEAT | Navigation/AI bots - controls gravity. generated |
| nb_head_aim_settle_duration | 0.3 | srv, FCVAR_CHEAT | Navigation/AI bots - how long it lasts for head aim settle. generated |
| nb_head_aim_steady_max_rate | 100 | srv, FCVAR_CHEAT | Navigation/AI bots - the rate for head aim steady max. generated |
| nb_ladder_align_range | 50 | srv, FCVAR_CHEAT | Navigation/AI bots - the effective range for ladder align. generated |
| nb_lean_forward_accel | 100 | srv, FCVAR_CHEAT | Navigation/AI bots - controls lean forward accel. generated |
| nb_lean_max_angle | 30 | srv, FCVAR_CHEAT | Navigation/AI bots - controls lean max angle. generated |
| nb_lean_rate | 3 | srv, FCVAR_CHEAT | Navigation/AI bots - the rate for lean. generated |
| nb_move_to_cursor | Command | srv, FCVAR_CHEAT | Tell all NextBots to move to the cursor position |
| nb_move_to_position | Command | srv, FCVAR_CHEAT | Tell all NextBots to move to the specified absolute position |
| nb_path_draw_inc | 100 | srv, FCVAR_CHEAT | Navigation/AI bots - controls path draw inc. generated |
| nb_path_segment_influence_radius | 100 | srv, FCVAR_CHEAT | Navigation/AI bots - the effect radius for path segment influence. generated |
| nb_player_crouch | 0 | srv, FCVAR_CHEAT | Force bots to crouch |
| nb_player_move | 1 | srv, FCVAR_CHEAT | Prevents bots from moving |
| nb_player_move_direct | 0 | srv, FCVAR_NONE | Navigation/AI bots - controls player move direct. generated |
| nb_player_stop | 0 | srv, FCVAR_CHEAT | Stop all NextBotPlayers from updating |
| nb_player_walk | 0 | srv, FCVAR_CHEAT | Force bots to walk |
| nb_rush | Command | srv, FCVAR_CHEAT | Causes all infected to rush the survivors. |
| nb_saccade_speed | 1000 | srv, FCVAR_CHEAT | Navigation/AI bots - movement speed for saccade. generated |
| nb_saccade_time | 0.1 | srv, FCVAR_CHEAT | Navigation/AI bots - the time for saccade. generated |
| nb_select | Command | srv, FCVAR_CHEAT | Select the bot you are aiming at for further debug operations. |
| nb_shadow_blobby_dist | 400 | cl, FCVAR_NONE | Navigation/AI bots - controls shadow blobby dist. generated |
| nb_shadow_cull_dist | 1600 | cl, FCVAR_NONE | Navigation/AI bots - controls shadow cull dist. generated |
| nb_speed_look_ahead_range | 150 | srv, FCVAR_CHEAT | Navigation/AI bots - the effective range for speed look ahead. generated |
| nb_stop | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Stop all NextBots |
| nb_stuck_dump_display | Command | srv, FCVAR_CHEAT | Given a bot stuck dump filename, display the stuck locations in the environment |
| nb_stuck_dump_filter_entindex | 0 | srv, FCVAR_CHEAT | If nonzero, only display stuck data for entities with the given entindex |
| nb_stuck_dump_filter_identifier | 13973954 | srv, FCVAR_CHEAT | Only display stuck data for entities whose identifier matches this substring |
| nb_stuck_dump_filter_min_duration | 0 | srv, FCVAR_CHEAT | Only display stuck data for entities who were stuck longer than this duration |
| nb_stuck_dump_filter_time_end | 99999 | srv, FCVAR_CHEAT | Do not display stuck data with a timestamp greater than this value |
| nb_stuck_dump_filter_time_start | 0 | srv, FCVAR_CHEAT | Do not display stuck data with a timestamp less than this value |
| nb_stuck_dump_show_details | 0 | srv, FCVAR_CHEAT | If nonzero, include more data in stuck display |
| nb_stuck_dump_threshold | -1 | srv, FCVAR_RELEASE | If a bot is stuck equal to or longer than this value in seconds, dump debug data to console and logfile. -1 to disable |
| nb_update_debug | 0 | srv, FCVAR_CHEAT | Navigation/AI bots - toggles update (1 = on, 0 = off). generated |
| nb_update_framelimit | 15 | srv, FCVAR_CHEAT | Navigation/AI bots - controls update framelimit. generated |
| nb_update_frequency | .1 | srv, FCVAR_CHEAT | Navigation/AI bots - controls update frequency. generated |
| nb_update_maxslide | 2 | srv, FCVAR_CHEAT | Navigation/AI bots - controls update maxslide. generated |
| nb_vision_ignore_survivors | 0 | srv, FCVAR_CHEAT | Navigation/AI bots - controls vision ignore survivors. generated |
| nb_vision_notice_hidden_range | 50 | srv, FCVAR_CHEAT | Navigation/AI bots - the effective range for vision notice hidden. generated |
| nb_warp_selected_here | Command | srv, FCVAR_CHEAT | Teleport the selected bot to your cursor position |
| nb_yaw_rate | 250 | srv, FCVAR_CHEAT | Navigation/AI bots - the rate for yaw. generated |
| net_allow_multicast | 1 | mmds, mm, FCVAR_ARCHIVE, FCVAR_RELEASE | Networking - toggles multicast (1 = on, 0 = off). generated |
| net_allow_syslink | 1 | mmds, mm, FCVAR_DEVELOPMENTONLY | Networking - toggles syslink (1 = on, 0 = off). generated |
| net_blockmsg | 0 | eng, FCVAR_CHEAT | Discards incoming message: <0\|1\|name> |
| net_chan_limit_disabled | 0 | eng, FCVAR_NONE | Disable netchannel processing limits |
| net_chan_limit_in_debug_session | 0 | eng, FCVAR_NONE | Netchannel processing can be limited in debug session to test actual disconnects |
| net_chan_limit_msec | 0 | eng, FCVAR_NONE | Netchannel processing is limited to so many milliseconds, abort connection if exceeding budget |
| net_chan_stats_dump | 0 | eng, FCVAR_NONE | Netchannel statistics will dump in the logs upon request |
| net_chan_stats_dump_top_msgs | 5 | eng, FCVAR_NONE | Netchannel statistics will dump so many top messages in each category |
| net_chan_stats_lru | 3 | eng, FCVAR_NONE | Netchannel statistics LRU accumulation buffer size |
| net_channels | Command | eng, FCVAR_NONE | Shows net channel info |
| net_chokeloop | 0 | eng, FCVAR_DEVELOPMENTONLY | Apply bandwidth choke to loopback packets |
| net_compresspackets | 1 | eng, FCVAR_DEVELOPMENTONLY | Use lz compression on game packets. |
| net_compresspackets_minsize | 1000 | eng, FCVAR_DEVELOPMENTONLY | Don't bother compressing packets below this size. |
| net_compressvoice | 0 | eng, FCVAR_NONE | Attempt to compress out of band voice payloads (360 only). |
| net_drawslider | 0 | eng, FCVAR_NONE | Draw completion slider during signon |
| net_droppackets | 0 | eng, FCVAR_CHEAT | Drops next n packets on client |
| net_dumpeventstats | Command | eng, FCVAR_NONE | Dumps out a report of game event network usage |
| net_dumptest | 0 | eng, FCVAR_NONE | Networking - controls dumptest. generated |
| net_fakejitter | 0 | eng, FCVAR_CHEAT | Jitter fakelag packet time |
| net_fakelag | 0 | eng, FCVAR_CHEAT | Lag all incoming network data (including loopback) by this many milliseconds. |
| net_fakeloss | 0 | eng, FCVAR_CHEAT | Simulate packet loss as a percentage (negative means drop 1/n packets) |
| net_graph | 0 | cl, FCVAR_ARCHIVE | Draw the network usage graph, = 2 draws data on payload, = 3 draws payload legend. |
| net_graphheight | 64 | cl, FCVAR_ARCHIVE | Height of netgraph panel |
| net_graphmsecs | 400 | cl, FCVAR_ARCHIVE | The latency graph represents this many milliseconds. |
| net_graphpos | 1 | cl, FCVAR_ARCHIVE | Networking - controls graphpos. generated |
| net_graphproportionalfont | 1 | cl, FCVAR_ARCHIVE | Determines whether netgraph font is proportional or not |
| net_graphshowinterp | 1 | cl, FCVAR_ARCHIVE | Draw the interpolation graph. |
| net_graphshowlatency | 1 | cl, FCVAR_ARCHIVE | Draw the ping/packet loss graph. |
| net_graphsolid | 1 | cl, FCVAR_ARCHIVE | Networking - controls graphsolid. generated |
| net_graphtext | 1 | cl, FCVAR_ARCHIVE | Draw text fields |
| net_maxcleartime | 4.0 | eng, FCVAR_NONE | Max # of seconds we can wait for next packets to be sent based on rate setting (0 == no limit). |
| net_maxfilesize | 16 | eng, FCVAR_NONE | Maximum allowed file size for uploading in MB |
| net_maxfragments | 1200 | eng, FCVAR_NONE | Max fragment bytes per packet |
| net_maxroutable | 1200 | eng, FCVAR_ARCHIVE, FCVAR_USERINFO | Requested max packet size before packets are 'split'. |
| net_megasnapshot | 1 | eng, FCVAR_NONE | Networking - controls megasnapshot. generated |
| net_minroutable | 16 | eng, FCVAR_DEVELOPMENTONLY | Forces larger payloads. |
| net_paranoid | 1 | eng, FCVAR_NONE | Networking - controls paranoid. generated |
| net_public_adr | 2914772 | eng, FCVAR_NONE | For servers behind NAT/DHCP meant to be exposed to the public internet, this is the public facing ip address string: ("x.x.x.x" ) |
| net_queue_trace | 0 | eng, FCVAR_ACCESSIBLE_FROM_THREADS | Networking - controls queue trace. generated |
| net_queued_packet_thread | 1 | eng, FCVAR_NONE | Use a high priority thread to send queued packets out instead of sending them each frame. |
| net_reloadgameevents | Command | eng, FCVAR_DEVELOPMENTONLY | Reload the game events |
| net_scale | 5 | cl, FCVAR_ARCHIVE | Networking - a scaling multiplier. generated |
| net_showdrop | 0 | eng, FCVAR_DEVELOPMENTONLY | Show dropped packets in console |
| net_showeventlisteners | 0 | eng, FCVAR_NONE | Show listening addition/removals |
| net_showevents | 0 | eng, FCVAR_NONE | Dump game events to console (1=client only, 2=all). |
| net_showfragments | 0 | eng, FCVAR_NONE | Show netchannel fragments |
| net_showmsg | 0 | eng, FCVAR_DEVELOPMENTONLY | Show incoming message: <0\|1\|name> |
| net_showpeaks | 0 | eng, FCVAR_NONE | Show messages for large packets only: <size> |
| net_showreliablesounds | 0 | eng, FCVAR_CHEAT | Networking - controls showreliablesounds. generated |
| net_showsplit_errors | 1 | eng, FCVAR_NONE | Show info about invalid packet split |
| net_showsplits | 0 | eng, FCVAR_NONE | Show info about packet splits |
| net_showtcp | 0 | eng, FCVAR_NONE | Dump TCP stream summary to console |
| net_showudp | 0 | eng, FCVAR_NONE | Dump UDP packets summary to console |
| net_showudp_remoteonly | 0 | eng, FCVAR_NONE | Dump non-loopback udp only |
| net_showusercmd | 0 | cl, FCVAR_NONE | Show user command encoding |
| net_showusermessages | 0 | cl, FCVAR_CHEAT | Networking - controls showusermessages. generated |
| net_splitpacket_maxrate | 15000 | eng, FCVAR_NONE | Max bytes per second when queueing splitpacket chunks |
| net_splitrate | 1 | eng, FCVAR_NONE | Number of fragments for a splitpacket that can be sent per frame |
| net_start | Command | eng, FCVAR_NONE | Inits multiplayer network sockets |
| net_status | Command | eng, FCVAR_NONE | Shows current network status |
| net_steamcnx_status | Command | eng, FCVAR_NONE | Print status of steam connection sockets. |
| net_usesocketsforloopback | 0 | eng, FCVAR_NONE | Use network sockets layer even for listen server local player's packets (multiplayer only). |
| next | 0 | eng, FCVAR_CHEAT | Set to 1 to advance to next frame ( when singlestep == 1 ) |
| next_scavenge_cluster | Command | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | spawn the next scavenge cluster |
| next_weapon_timer | 1.25 | cl, FCVAR_ARCHIVE | none |
| nextlevel | 13973954 | srv, FCVAR_GAMEDLL, FCVAR_NOTIFY | If set to a valid map name, will trigger a changelevel to the specified map at the end of the round |
| noclip | Command | srv, FCVAR_CHEAT | Toggle. Player becomes non-solid and flies. Optional argument of 0 or 1 to force enable/disable |
| noclip_fixup | 1 | srv, FCVAR_CHEAT | none |
| notarget | Command | srv, FCVAR_CHEAT | Toggle. Player becomes hidden to NPCs. |
| npc_height_adjust | 1 | srv, FCVAR_ARCHIVE | Enable test mode for ik height adjustment |
| npc_vphysics | 0 | srv, FCVAR_NONE | none |
| old_radiusdamage | 0.0 | srv, cl, FCVAR_REPLICATED | none |
| outtro_stats_done | Command | srv, FCVAR_HIDDEN | Fire an output when the outtro stats are finished |
| overview_alpha | 1.0 | cl, FCVAR_ARCHIVE, FCVAR_CLIENTCMD_CAN_EXECUTE | Overview map translucency. |
| overview_health | 1 | cl, FCVAR_ARCHIVE, FCVAR_CLIENTCMD_CAN_EXECUTE | Show player's health in map overview. |
| overview_locked | 1 | cl, FCVAR_ARCHIVE, FCVAR_CLIENTCMD_CAN_EXECUTE | Locks map angle, doesn't follow view angle. |
| overview_mode | Command | cl, FCVAR_NONE | Sets overview map mode off,small,large: <0\|1\|2> |
| overview_names | 1 | cl, FCVAR_ARCHIVE, FCVAR_CLIENTCMD_CAN_EXECUTE | Show player's names in map overview. |
| overview_tracks | 1 | cl, FCVAR_ARCHIVE, FCVAR_CLIENTCMD_CAN_EXECUTE | Show player's tracks in map overview. |
| overview_zoom | Command | cl, FCVAR_NONE | Sets overview map zoom: <zoom> [<time>] [rel] |
| +posedebug | Command | cl, FCVAR_CHEAT | Turn on pose debugger or add ents to pose debugger UI |
| -posedebug | Command | cl, FCVAR_CHEAT | Turn off pose debugger or hide ents from pose debugger UI |
| pain_pills_decay_rate | 0.27 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | the rate for pills decay. generated |
| pain_pills_health_threshold | 99 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Pills can't be used unless total health is less than this amount |
| pain_pills_health_value | 50 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | none |
| panel_test_title_safe | 0 | cl, FCVAR_CHEAT | Test vgui panel positioning with title safe indentation |
| particle_sim_alt_cores | 2 | cl, FCVAR_NONE | none |
| particle_simulateoverflow | 0 | cl, FCVAR_CHEAT | Used for stress-testing particle systems. Randomly denies creation of particles. |
| particle_test_attach_attachment | 0 | srv, FCVAR_CHEAT | Attachment index for attachment mode |
| particle_test_attach_mode | follow_attachment | srv, FCVAR_CHEAT | Possible Values: 'start_at_attachment', 'follow_attachment', 'start_at_origin', 'follow_origin' |
| particle_test_file | 13973954 | srv, FCVAR_CHEAT | Name of the particle system to dynamically spawn |
| particle_test_start | Command | srv, FCVAR_CHEAT | Dispatches the test particle system with the parameters specified in particle_test_file, particle_test_attach_mode and particle_test_attach_param on the entity the player is looking at. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| particle_test_stop | Command | srv, FCVAR_CHEAT | Stops all particle systems on the selected entities. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| password | 2914772 | eng, FCVAR_ARCHIVE, FCVAR_DONTRECORD, FCVAR_SERVER_CANNOT_QUERY | Current server access password |
| path | Command | eng, FCVAR_NONE | Show the engine filesystem path. |
| pause | Command | eng, FCVAR_NONE | Toggle the server pause state. |
| perf_fire_bullet_firstpredictedonly | 1 | srv, cl, FCVAR_REPLICATED | Only do effects tracing, etc., first time a CUserCmd is predicted. |
| perf_fire_bullet_single | 0 | srv, cl, FCVAR_REPLICATED | none |
| perfvisualbenchmark | Command | cl, FCVAR_NONE | Starts a visual performance benchmark run using the benchmark state object. generated |
| perfvisualbenchmark_abort | Command | cl, FCVAR_NONE | Aborts an in-progress visual performance benchmark run. generated |
| peril_notice_timer | 5.0 | cl, FCVAR_NONE | none |
| personalstats | Command | cl, FCVAR_NONE | Shows the player stats dialog |
| phonemedelay | 0 | cl, FCVAR_NONE | Phoneme delay to account for sound system latency. |
| phonemefilter | 0.08 | cl, FCVAR_NONE | Time duration of box filter to pass over phonemes. |
| phonemesnap | 2 | cl, FCVAR_NONE | Lod at level at which visemes stops always considering two phonemes, regardless of duration. |
| phys2_cmodels | 1 | eng, FCVAR_NONE | none |
| phys2_debug_draw | 0 | cl, FCVAR_NONE | toggles phys2 (1 = on, 0 = off). generated |
| phys2_debug_draw_scale | 1.0 | cl, FCVAR_NONE | a scaling multiplier for debug draw. generated |
| phys2_debug_dump_entities | 0 | srv, cl, FCVAR_REPLICATED | toggles phys2 dump entities (1 = on, 0 = off). generated |
| phys2_debug_traceray | 0 | eng, FCVAR_NONE | toggles phys2 traceray (1 = on, 0 = off). generated |
| phys2_debug_wireframe | 0 | cl, FCVAR_CHEAT | Render Phys2 collision models in wireframe |
| phys2_dump_exclude_list | 0 | eng, FCVAR_NONE | none |
| phys2_dump_runtime_sizes | 0 | eng, FCVAR_REPLICATED, FCVAR_CHEAT | none |
| phys2_load | Command | srv, FCVAR_CHEAT | Saves physics SDK state |
| phys2_merge_static_props | 1 | eng, FCVAR_REPLICATED | none |
| phys2_preload_models | 1 | eng, FCVAR_REPLICATED, FCVAR_CHEAT | none |
| phys2_ragdoll_clamp_angular_velocity | 30 | srv, cl, FCVAR_REPLICATED | none |
| phys2_ragdoll_clamp_linear_velocity | 600 | srv, cl, FCVAR_REPLICATED | none |
| phys2_ragdoll_create_constraints | 1 | srv, cl, FCVAR_REPLICATED | none |
| phys2_ragdoll_force_magnitude | 5 | srv, cl, FCVAR_REPLICATED | none |
| phys2_ragdoll_log | 0 | srv, cl, FCVAR_REPLICATED | none |
| phys2_ragdoll_torque_magnitude | 0.03 | srv, cl, FCVAR_REPLICATED | none |
| phys2_ragdoll_velocity | 1 | srv, cl, FCVAR_REPLICATED | none |
| phys2_save | Command | srv, FCVAR_CHEAT | Saves physics SDK state |
| phys2_save_client | Command | cl, FCVAR_CHEAT | Saves client physics scene |
| phys2_save_server | Command | srv, FCVAR_CHEAT | Saves server physics scene |
| phys2_shoot | Command | srv, FCVAR_CHEAT | Shoots a phys2 object. |
| phys2_shoot_speed | 250 | srv, FCVAR_NONE | movement speed for shoot. generated |
| phys2_stats | Command | cl, FCVAR_CHEAT | Dumps physics stats |
| phys_debug_check_contacts | 0 | cl, FCVAR_NONE | Physics - toggles check contacts (1 = on, 0 = off). generated |
| phys_explosion_force | 7.0 | srv, FCVAR_CHEAT | Physics - the applied force for explosion. generated |
| phys_impactforcescale | 1.0 | srv, FCVAR_NONE | Physics - controls impactforcescale. generated |
| phys_penetration_error_time | 10 | srv, FCVAR_NONE | Controls the duration of vphysics penetration error boxes. |
| phys_pushscale | 1 | srv, cl, FCVAR_REPLICATED | Physics - controls pushscale. generated |
| phys_ragdoll_force_magnitude | 0.3 | srv, cl, FCVAR_REPLICATED | Physics - controls ragdoll force magnitude. generated |
| phys_shoot | Command | srv, FCVAR_CHEAT | Shoots a phys object. |
| phys_shoot_torque | 100000000 | srv, FCVAR_NONE | Physics - controls shoot torque. generated |
| phys_speeds | 0 | srv, FCVAR_NONE | Physics - controls speeds. generated |
| phys_stressbodyweights | 5.0 | srv, FCVAR_NONE | Physics - controls stressbodyweights. generated |
| phys_timescale | 1 | srv, FCVAR_NONE | Scale time for physics |
| phys_upimpactforcescale | 0.375 | srv, FCVAR_NONE | Physics - controls upimpactforcescale. generated |
| physics_budget | Command | srv, FCVAR_NONE | Times the cost of each active object |
| physics_constraints | Command | srv, FCVAR_NONE | Highlights constraint system graph for an entity |
| physics_debug_entity | Command | srv, FCVAR_NONE | Dumps debug info for an entity |
| physics_highlight_active | Command | srv, FCVAR_NONE | Turns on the absbox for all active physics objects |
| physics_report_active | Command | srv, FCVAR_NONE | Lists all active physics objects |
| physics_select | Command | srv, FCVAR_NONE | Dumps debug info for an entity |
| physicsshadowupdate_render | 0 | srv, FCVAR_NONE | none |
| picker | Command | srv, FCVAR_CHEAT | Toggles 'picker' mode. When picker is on, the bounding box, pivot and debugging text is displayed for whatever entity the player is looking at. Arguments: full - enables all debug information |
| ping | Command | eng, FCVAR_NONE | Display ping to server. |
| pingserver | Command | eng, FCVAR_NONE | Ping a server for info |
| pipe_bomb_beep_interval_delta | 0.025 | srv, FCVAR_NONE | Pipe bomb - controls bomb beep interval delta. generated |
| pipe_bomb_beep_min_interval | 0.1 | srv, FCVAR_NONE | Pipe bomb - the interval between occurrences for bomb beep min. generated |
| pipe_bomb_initial_beep_interval | 0.5 | srv, FCVAR_NONE | Pipe bomb - the interval between occurrences for bomb initial beep. generated |
| pipe_bomb_shake_amplitude | 50 | srv, FCVAR_NONE | Pipe bomb - controls bomb shake amplitude. generated |
| pipe_bomb_shake_radius | 750 | srv, FCVAR_NONE | Pipe bomb - the effect radius for bomb shake. generated |
| pipe_bomb_timer_duration | 6 | srv, FCVAR_NONE | Pipe bomb - how long it lasts for bomb timer. generated |
| pipeline_static_props | 1 | eng, FCVAR_NONE | none |
| pixelvis_debug | Command | cl, FCVAR_NONE | Dump debug info |
| player | C_BasePlayer | cl, FCVAR_CLIENTDLL, FCVAR_HIDDEN, FCVAR_PROTECTED, FCVAR_UNLOGGED, FCVAR_NEVER_AS_STRING | none |
| player_debug_print_damage | 0 | srv, FCVAR_CHEAT | When true, print amount and type of all damage received by player to console. |
| player_incap_use_radius | 96 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | the effect radius for incap use. generated |
| player_old_armor | 0 | srv, FCVAR_NONE | none |
| player_pickup | CPlayerPickupController | cl, FCVAR_HIDDEN, FCVAR_PROTECTED, FCVAR_ARCHIVE, FCVAR_USERINFO, FCVAR_PRINTABLEONLY, FCVAR_REPLICATED | none |
| player_throwforce | 2000 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | none |
| player_use_radius | 96 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | the effect radius for use. generated |
| playgamesound | Command | cl, FCVAR_SERVER_CAN_EXECUTE, FCVAR_CLIENTCMD_CAN_EXECUTE | Play a sound from the game sounds txt file |
| playsoundscape | Command | cl, FCVAR_CHEAT | Forces a soundscape to play |
| playvideo | Command | cl, FCVAR_NONE | Plays a video: <filename> [width height] |
| playvideo_exitcommand | Command | cl, FCVAR_NONE | Plays a video and fires and exit command when it is stopped or finishes: <filename> <exit command> |
| plugin_load | Command | eng, FCVAR_NONE | plugin_load <filename> : loads a plugin |
| plugin_notify_non_valid | Command | eng, FCVAR_CLIENTCMD_CAN_EXECUTE | Notify's the user if any invalid plug-ins are loaded |
| plugin_pause | Command | eng, FCVAR_NONE | plugin_pause <index> : pauses a loaded plugin |
| plugin_pause_all | Command | eng, FCVAR_NONE | pauses all loaded plugins |
| plugin_print | Command | eng, FCVAR_NONE | Prints details about loaded plugins |
| plugin_unload | Command | eng, FCVAR_NONE | plugin_unload <index> : unloads a plugin |
| plugin_unpause | Command | eng, FCVAR_NONE | plugin_unpause <index> : unpauses a disabled plugin |
| plugin_unpause_all | Command | eng, FCVAR_NONE | unpauses all disabled plugins |
| precache_all_survivors | 0 | srv, FCVAR_CHEAT | none |
| predicted_viewmodel | CTerrorViewModel | cl, FCVAR_GAMEDLL, FCVAR_CLIENTDLL, FCVAR_HIDDEN, FCVAR_SPONLY, FCVAR_ARCHIVE, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED | none |
| Print_Steam_Stats | Command | cl, FCVAR_DEVELOPMENTONLY | Prints the current state of the steam stats to file. |
| prop_active_gib_limit | 999999 | srv, FCVAR_NONE | the limit for active gib. generated |
| prop_active_gib_max_fade_time | 999999 | srv, FCVAR_NONE | the time for active gib max fade. generated |
| prop_crosshair | Command | eng, FCVAR_CHEAT | Shows name for prop looking at |
| prop_debug | Command | srv, FCVAR_CHEAT | Toggle prop debug mode. If on, props will show colorcoded bounding boxes. Red means ignore all damage. White means respond physically to damage but never break. Green maps health in the range of 100 down to 1. |
| prop_dynamic_create | Command | srv, FCVAR_CHEAT | Creates a dynamic prop with a specific .mdl aimed away from where the player is looking. Arguments: {.mdl name} |
| prop_physics_create | Command | srv, FCVAR_CHEAT | Creates a physics prop with a specific .mdl aimed away from where the player is looking. Arguments: {.mdl name} |
| prop_use | 0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | toggles prop (1 = on, 0 = off). generated |
| props_break_max_pieces | -1 | srv, cl, FCVAR_REPLICATED | Maximum prop breakable piece count (-1 = model default) |
| props_break_max_pieces_perframe | -1 | srv, cl, FCVAR_REPLICATED | Maximum prop breakable piece count per frame (-1 = model default) |
| punch_angle_decay_rate | 20 | srv, cl, FCVAR_REPLICATED | the rate for angle decay. generated |
| pwatchent | -1 | cl, FCVAR_CHEAT | Entity to watch for prediction system changes. |
| pwatchvar | 12196122 | cl, FCVAR_CHEAT | Entity variable to watch in prediction system for changes. |
| pz_damages | Command | srv, FCVAR_CHEAT | List player zombie damages |
| quit | Command | eng, FCVAR_NONE | Exit the engine. |
| +reload | Command | cl, FCVAR_NONE | none |
| +resetcamera | Command | cl, FCVAR_NONE | none |
| +right | Command | cl, FCVAR_NONE | none |
| -reload | Command | cl, FCVAR_NONE | none |
| -resetcamera | Command | cl, FCVAR_NONE | none |
| -right | Command | cl, FCVAR_NONE | none |
| r_3dsky | 1 | cl, FCVAR_NONE | Enable the rendering of 3d sky boxes |
| r_3dskyonly | 0 | cl, FCVAR_CHEAT | Only draw the 3d skybox. . skip the rest of the world. |
| r_AirboatViewDampenDamp | 1.0 | srv, cl, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_CHEAT | Rendering - controls airboatviewdampendamp. generated |
| r_AirboatViewDampenFreq | 7.0 | srv, cl, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_CHEAT | Rendering - controls airboatviewdampenfreq. generated |
| r_AirboatViewZHeight | 0.0 | srv, cl, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_CHEAT | Rendering - controls airboatviewzheight. generated |
| r_ambientboost | 1 | eng, FCVAR_NONE | Set to boost ambient term if it is totally swamped by local lights |
| r_ambientfactor | 5 | eng, FCVAR_NONE | Boost ambient cube by no more than this factor |
| r_ambientfraction | 0.2 | eng, FCVAR_CHEAT | Fraction of direct lighting used to boost lighting when model requests |
| r_ambientmin | 0.3 | eng, FCVAR_NONE | Threshold above which ambient cube will not boost (i.e. it's already sufficiently bright |
| r_bloomtintexponent | 2.2 | cl, FCVAR_NONE | Rendering - controls bloomtintexponent. generated |
| r_bloomtintexponent_ghost | 0.1 | cl, FCVAR_NONE | Rendering - controls bloomtintexponent ghost. generated |
| r_cheapwaterend | Command | cl, FCVAR_NONE | Sets the cheap-water end distance threshold; with no argument prints the current value. generated |
| r_cheapwaterstart | Command | cl, FCVAR_NONE | Sets the cheap-water start distance threshold; with no argument prints the current value. generated |
| r_clip3Dskyboxneartoworldfar | -1 | cl, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | -1: do whatever the sky_camera clip_3D_skybox_near_to_world_far says, 0: force no clip, 1: force clip |
| r_clip3Dskyboxneartoworldfarfudge | 0.0 | cl, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | offset to pull the near clip plane in for the 3dskybox when using r_clip3Dskyboxneartoworldfar. This ensures that there is some overlap between the 3dskybox and the world, PROFIT! |
| r_colorstaticprops | 0 | eng, FCVAR_CHEAT | Rendering - controls colorstaticprops. generated |
| r_debug_sequencesets | -2 | cl, FCVAR_NONE | Rendering - controls debug sequencesets. generated |
| r_debugcheapwater | 0 | cl, FCVAR_CHEAT | Rendering - controls debugcheapwater. generated |
| r_debugrandomstaticlighting | 0 | eng, FCVAR_CHEAT | Set to 1 to randomize static lighting for debugging. Must restart for change to take affect. |
| r_decal_cover_count | 4 | eng, FCVAR_NONE | Rendering - the count for decal cover. generated |
| r_decal_overlap_area | 0.4 | eng, FCVAR_NONE | Rendering - controls decal overlap area. generated |
| r_decal_overlap_count | 3 | eng, FCVAR_NONE | Rendering - the count for decal overlap. generated |
| r_decals | 2048 | eng, cl, FCVAR_NONE | Rendering - controls decals. generated |
| r_decalstaticprops | 1 | eng, FCVAR_NONE | Decal static props test |
| r_depthoverlay | 0 | cl, FCVAR_CHEAT | Replaces opaque objects with their grayscaled depth values. r_showz_power scales the output. |
| r_DispBuildable | 0 | eng, FCVAR_CHEAT | Rendering - controls dispbuildable. generated |
| r_DispWalkable | 0 | eng, FCVAR_CHEAT | Rendering - controls dispwalkable. generated |
| r_dopixelvisibility | 1 | cl, FCVAR_NONE | Rendering - controls dopixelvisibility. generated |
| r_draw_flashlight_3rd_person | 1 | cl, FCVAR_NONE | Draw flashlight beams for other players |
| r_draw_lasersight_1st_person | 1 | cl, FCVAR_NONE | Draw laser sight for the local player |
| r_draw_lasersight_3rd_person | 1 | cl, FCVAR_NONE | Draw laser sights for other players |
| r_drawallrenderables | 0 | cl, FCVAR_CHEAT | Draw all renderables, even ones inside solid leaves. |
| r_drawbatchdecals | 1 | eng, FCVAR_NONE | Render decals batched. |
| r_DrawBeams | 1 | cl, FCVAR_CHEAT | 0=Off, 1=Normal, 2=Wireframe |
| r_drawbrushmodels | 1 | eng, FCVAR_CHEAT | Render brush models. 0=Off, 1=Normal, 2=Wireframe |
| r_drawdecals | 1 | eng, FCVAR_CHEAT | Render decals. |
| r_DrawDetailProps | 1 | cl, FCVAR_NONE | 0=Off, 1=Normal, 2=Wireframe |
| r_DrawDisp | 1 | eng, FCVAR_CHEAT | Toggles rendering of displacment maps |
| r_drawentities | 1 | eng, FCVAR_CHEAT | Rendering - controls drawentities. generated |
| r_drawflecks | 1 | cl, FCVAR_NONE | Rendering - controls drawflecks. generated |
| r_drawfuncdetail | 1 | eng, FCVAR_CHEAT | Render func_detail |
| r_drawleaf | -1 | eng, FCVAR_CHEAT | Draw the specified leaf. |
| r_drawlightcache | 0 | eng, FCVAR_CHEAT | 0: off 1: draw light cache entries 2: draw rays |
| r_drawmodeldecals | 1 | eng, cl, FCVAR_NONE | Rendering - controls drawmodeldecals. generated |
| r_DrawModelLightOrigin | 0 | eng, cl, FCVAR_CHEAT | Rendering - controls drawmodellightorigin. generated |
| r_drawmodelstatsoverlay | 0 | eng, cl, FCVAR_CHEAT | Rendering - controls drawmodelstatsoverlay. generated |
| r_drawmodelstatsoverlaydistance | 500 | eng, FCVAR_CHEAT | Rendering - controls drawmodelstatsoverlaydistance. generated |
| r_drawmodelstatsoverlaymax | 1.5 | eng, FCVAR_ARCHIVE | time in milliseconds beyond which a model overlay is fully red in r_drawmodelstatsoverlay 2 |
| r_drawmodelstatsoverlaymin | 0.1 | eng, FCVAR_ARCHIVE | time in milliseconds that a model must take to render before showing an overlay in r_drawmodelstatsoverlay 2 |
| r_drawopaquerenderables | 1 | cl, FCVAR_CHEAT | Rendering - controls drawopaquerenderables. generated |
| r_drawopaqueworld | 1 | cl, FCVAR_CHEAT | Rendering - controls drawopaqueworld. generated |
| r_drawothermodels | 1 | cl, FCVAR_CHEAT | 0=Off, 1=Normal, 2=Wireframe |
| r_drawparticles | 1 | cl, FCVAR_CHEAT | Enable/disable particle rendering |
| r_drawpixelvisibility | 0 | cl, FCVAR_NONE | Show the occlusion proxies |
| r_DrawRain | 1 | cl, FCVAR_CHEAT | Enable/disable rain rendering. |
| r_drawrenderboxes | 0 | cl, FCVAR_CHEAT | Rendering - controls drawrenderboxes. generated |
| r_drawropes | 1 | cl, FCVAR_CHEAT | Rendering - controls drawropes. generated |
| r_DrawSpecificStaticProp | -1 | eng, FCVAR_NONE | Rendering - controls drawspecificstaticprop. generated |
| r_drawsprites | 1 | cl, FCVAR_CHEAT | Rendering - controls drawsprites. generated |
| r_drawstaticprops | 1 | eng, FCVAR_CHEAT | 0=Off, 1=Normal, 2=Wireframe |
| r_drawtracers | 1 | cl, FCVAR_CHEAT | Rendering - controls drawtracers. generated |
| r_drawtracers_firstperson | 1 | cl, FCVAR_NONE | Rendering - controls drawtracers firstperson. generated |
| r_drawtranslucentrenderables | 1 | cl, FCVAR_CHEAT | Rendering - controls drawtranslucentrenderables. generated |
| r_drawtranslucentworld | 1 | eng, cl, FCVAR_CHEAT | Rendering - controls drawtranslucentworld. generated |
| r_drawunderwaterfogblocker | 1 | cl, FCVAR_DEVELOPMENTONLY | Rendering - controls drawunderwaterfogblocker. generated |
| r_drawviewmodel | 1 | cl, FCVAR_CHEAT | Rendering - controls drawviewmodel. generated |
| r_drawworld | 1 | eng, FCVAR_CHEAT | Render the world. |
| r_dscale_basefov | 90 | eng, FCVAR_CHEAT | Rendering - controls dscale basefov. generated |
| r_dscale_fardist | 2000 | eng, FCVAR_CHEAT | Rendering - controls dscale fardist. generated |
| r_dscale_farscale | 4 | eng, FCVAR_CHEAT | Rendering - controls dscale farscale. generated |
| r_dscale_neardist | 100 | eng, FCVAR_CHEAT | Rendering - controls dscale neardist. generated |
| r_dscale_nearscale | 1 | eng, FCVAR_CHEAT | Rendering - controls dscale nearscale. generated |
| r_dynamic | 1 | eng, FCVAR_NONE | Rendering - controls dynamic. generated |
| r_entity | -1 | eng, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Rendering - controls entity. generated |
| r_entityclips | 1 | cl, FCVAR_NONE | Rendering - controls entityclips. generated |
| r_eyeglintlodpixels | 20.0 | eng, FCVAR_NONE | The number of pixels wide an eyeball has to be before rendering an eyeglint. Is a floating point value. |
| r_eyemove | 1 | eng, FCVAR_ARCHIVE | Rendering - controls eyemove. generated |
| r_eyes | 1 | eng, FCVAR_NONE | Rendering - controls eyes. generated |
| r_eyeshift_x | 0 | eng, FCVAR_ARCHIVE | Rendering - controls eyeshift x. generated |
| r_eyeshift_y | 0 | eng, FCVAR_ARCHIVE | Rendering - controls eyeshift y. generated |
| r_eyeshift_z | 0 | eng, FCVAR_ARCHIVE | Rendering - controls eyeshift z. generated |
| r_eyesize | 0 | eng, FCVAR_ARCHIVE | Rendering - controls eyesize. generated |
| r_eyewaterepsilon | 7.0f | cl, FCVAR_CHEAT | Rendering - controls eyewaterepsilon. generated |
| r_fade360style | 1 | cl, FCVAR_NONE | Rendering - controls fade360style. generated |
| r_farz | -1 | cl, FCVAR_CHEAT | Override the far clipping plane. -1 means to use the value in env_fog_controller. |
| r_fastzreject | 0 | eng, cl, FCVAR_NONE | Activate/deactivates a fast z-setting algorithm to take advantage of hardware with fast z reject. Use -1 to default to hardware settings |
| r_fastzrejectdisp | 0 | eng, FCVAR_NONE | Activates/deactivates fast z rejection on displacements (360 only). Only active when r_fastzreject is on. |
| r_flashlight_3rd_person_range | 60 | cl, FCVAR_NONE | Distance to draw flashlight beams for other players |
| r_flashlight_attach_to_viewmodel | 1 | cl, FCVAR_CHEAT | Attach the flashlight effect to the viewmodel |
| r_flashlight_topdown | 0 | cl, FCVAR_NONE | Rendering - controls flashlight topdown. generated |
| r_flashlightambient | 0.0 | cl, FCVAR_CHEAT | Rendering - controls flashlightambient. generated |
| r_flashlightbacktraceoffset | 0.4 | cl, FCVAR_CHEAT | Rendering - controls flashlightbacktraceoffset. generated |
| r_flashlightconstant | 0.0 | cl, FCVAR_CHEAT | Rendering - controls flashlightconstant. generated |
| r_flashlightdepthres | 1024 | cl, FCVAR_NONE | Rendering - controls flashlightdepthres. generated |
| r_flashlightdepthtexture | 1 | eng, cl, FCVAR_NONE | Rendering - controls flashlightdepthtexture. generated |
| r_FlashlightDetailProps | 1 | cl, FCVAR_NONE | Enable a flashlight drawing pass on detail props. 0 = off, 1 = single pass, 2 = multipass (multipass is PC ONLY) |
| r_flashlightdrawdepth | 0 | cl, FCVAR_NONE | Rendering - controls flashlightdrawdepth. generated |
| r_flashlightdrawfrustum | 0 | cl, FCVAR_NONE | Rendering - controls flashlightdrawfrustum. generated |
| r_flashlightfar | 750.0 | cl, FCVAR_CHEAT | Rendering - controls flashlightfar. generated |
| r_flashlightfov | 53.0 | cl, FCVAR_CHEAT | Rendering - controls flashlightfov. generated |
| r_flashlightinfectedfar | 750 | cl, FCVAR_NONE | Rendering - controls flashlightinfectedfar. generated |
| r_flashlightinfectedfov | 90 | cl, FCVAR_NONE | Rendering - controls flashlightinfectedfov. generated |
| r_flashlightinfectedlinear | 100 | cl, FCVAR_NONE | Rendering - controls flashlightinfectedlinear. generated |
| r_flashlightinfectedshadows | 0 | cl, FCVAR_NONE | Rendering - controls flashlightinfectedshadows. generated |
| r_flashlightinfectedtexture | effects/flashlight001_infected | cl, FCVAR_CHEAT | Rendering - controls flashlightinfectedtexture. generated |
| r_flashlightladderdist | 40.0 | cl, FCVAR_CHEAT | Rendering - controls flashlightladderdist. generated |
| r_flashlightlinear | 100.0 | cl, FCVAR_CHEAT | Rendering - controls flashlightlinear. generated |
| r_flashlightlockposition | 0 | cl, FCVAR_CHEAT | Rendering - controls flashlightlockposition. generated |
| r_flashlightmodels | 1 | cl, FCVAR_NONE | Rendering - controls flashlightmodels. generated |
| r_flashlightmuzzleflash | 1 | cl, FCVAR_NONE | Rendering - controls flashlightmuzzleflash. generated |
| r_flashlightmuzzleflashfov | 120 | cl, FCVAR_CHEAT | Rendering - controls flashlightmuzzleflashfov. generated |
| r_flashlightnear | 4.0 | cl, FCVAR_CHEAT | Rendering - controls flashlightnear. generated |
| r_flashlightnearoffsetscale | 0.3 | cl, FCVAR_CHEAT | Rendering - controls flashlightnearoffsetscale. generated |
| r_flashlightoffsetforward | 0.0 | cl, FCVAR_CHEAT | Rendering - controls flashlightoffsetforward. generated |
| r_flashlightoffsetforward_low | 0.0 | cl, FCVAR_CHEAT | Rendering - controls flashlightoffsetforward low. generated |
| r_flashlightoffsetright | 5.0 | cl, FCVAR_CHEAT | Rendering - controls flashlightoffsetright. generated |
| r_flashlightoffsetright_low | 10.0 | cl, FCVAR_CHEAT | Rendering - controls flashlightoffsetright low. generated |
| r_flashlightoffsetup | -5.0 | cl, FCVAR_CHEAT | Rendering - controls flashlightoffsetup. generated |
| r_flashlightoffsetup_low | -16.0 | cl, FCVAR_CHEAT | Rendering - controls flashlightoffsetup low. generated |
| r_flashlightquadratic | 0.0 | cl, FCVAR_CHEAT | Rendering - controls flashlightquadratic. generated |
| r_flashlightshadowatten | 0.35 | cl, FCVAR_CHEAT | Rendering - controls flashlightshadowatten. generated |
| r_flashlighttracedistcutoff | 32 | cl, FCVAR_CHEAT | Rendering - controls flashlighttracedistcutoff. generated |
| r_flashlighttracedistwatercutoff | 80 | cl, FCVAR_CHEAT | Rendering - controls flashlighttracedistwatercutoff. generated |
| r_flashlightvisualizetrace | 0 | cl, FCVAR_CHEAT | Rendering - controls flashlightvisualizetrace. generated |
| r_flashlightvolumetrics | 1 | cl, FCVAR_NONE | Rendering - controls flashlightvolumetrics. generated |
| r_flashlightvolumetricsdrawnatend | 1 | cl, FCVAR_NONE | Rendering - controls flashlightvolumetricsdrawnatend. generated |
| r_flex | 1 | eng, FCVAR_NONE | Rendering - controls flex. generated |
| r_flushlod | Command | eng, FCVAR_NONE | Flush and reload LODs. |
| r_ForceRestore | 0 | eng, FCVAR_NONE | Rendering - controls forcerestore. generated |
| r_ForceWaterLeaf | 1 | cl, FCVAR_NONE | Enable for optimization to water - considers view in leaf under water for purposes of culling |
| r_hunkalloclightmaps | 1 | eng, FCVAR_NONE | Rendering - controls hunkalloclightmaps. generated |
| r_impactparticles | 1 | cl, FCVAR_NONE | Rendering - controls impactparticles. generated |
| r_itemblinkmax | .3 | eng, FCVAR_CHEAT | Rendering - controls itemblinkmax. generated |
| r_itemblinkrate | 4.5 | eng, FCVAR_CHEAT | Rendering - controls itemblinkrate. generated |
| r_JeepFOV | 90 | srv, FCVAR_REPLICATED, FCVAR_CHEAT | Rendering - controls jeepfov. generated |
| r_JeepViewBlendTo | 1 | cl, FCVAR_CHEAT | Rendering - controls jeepviewblendto. generated |
| r_JeepViewBlendToScale | 0.03 | cl, FCVAR_CHEAT | Rendering - controls jeepviewblendtoscale. generated |
| r_JeepViewBlendToTime | 1.5 | cl, FCVAR_CHEAT | Rendering - controls jeepviewblendtotime. generated |
| r_JeepViewDampenDamp | 1.0 | srv, cl, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_CHEAT | Rendering - controls jeepviewdampendamp. generated |
| r_JeepViewDampenFreq | 7.0 | srv, cl, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_CHEAT | Rendering - controls jeepviewdampenfreq. generated |
| r_JeepViewZHeight | 10.0 | srv, cl, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_CHEAT | Rendering - controls jeepviewzheight. generated |
| r_jiggle_bones | 1 | cl, FCVAR_NONE | Rendering - controls jiggle bones. generated |
| r_lightaverage | 1 | eng, FCVAR_NONE | Activates/deactivate light averaging |
| r_lightcachemodel | -1 | eng, FCVAR_CHEAT | Rendering - controls lightcachemodel. generated |
| r_lightinterp | 5 | eng, FCVAR_CHEAT | Controls the speed of light interpolation, 0 turns off interpolation |
| r_lightmap | -1 | eng, FCVAR_CHEAT, FCVAR_MATERIAL_SYSTEM_THREAD | Rendering - controls lightmap. generated |
| r_lightstyle | -1 | eng, FCVAR_CHEAT, FCVAR_MATERIAL_SYSTEM_THREAD | Rendering - controls lightstyle. generated |
| r_lockpvs | 0 | eng, FCVAR_CHEAT | Lock the PVS so you can fly around and inspect what is being drawn. |
| r_lod | -1 | eng, cl, FCVAR_NONE | Rendering - controls lod. generated |
| r_mapextents | 16384 | cl, FCVAR_CHEAT | Set the max dimension for the map. This determines the far clipping plane |
| r_maxmodeldecal | 50 | eng, FCVAR_NONE | Rendering - controls maxmodeldecal. generated |
| r_modelwireframedecal | 0 | eng, FCVAR_CHEAT | Rendering - controls modelwireframedecal. generated |
| r_nohw | 0 | eng, FCVAR_CHEAT | Rendering - controls nohw. generated |
| r_norefresh | 0 | eng, FCVAR_NONE | Rendering - controls norefresh. generated |
| r_nosw | 0 | eng, FCVAR_CHEAT | Rendering - controls nosw. generated |
| r_novis | 0 | eng, cl, FCVAR_CHEAT | Turn off the PVS. |
| r_occludeemaxarea | 0 | eng, FCVAR_NONE | Prevents occlusion testing for entities that take up more than X% of the screen. 0 means use whatever the level said to use. |
| r_occluderminarea | 0 | eng, FCVAR_NONE | Prevents this occluder from being used if it takes up less than X% of the screen. 0 means use whatever the level said to use. |
| r_occludermincount | 0 | eng, FCVAR_NONE | At least this many occluders will be used, no matter how big they are. |
| r_occlusion | 1 | eng, FCVAR_NONE | Activate/deactivate the occlusion system. |
| r_occlusionspew | 0 | eng, FCVAR_CHEAT | Activate/deactivates spew about what the occlusion system is doing. |
| r_overlayfadeenable | 0 | eng, FCVAR_NONE | Rendering - controls overlayfadeenable. generated |
| r_overlayfademax | 2000 | eng, FCVAR_NONE | Rendering - controls overlayfademax. generated |
| r_overlayfademin | 1750 | eng, FCVAR_NONE | Rendering - controls overlayfademin. generated |
| r_overlaywireframe | 0 | eng, FCVAR_NONE | Rendering - controls overlaywireframe. generated |
| r_particle_sim_spike_threshold_ms | 5 | cl, FCVAR_NONE | Rendering - controls particle sim spike threshold ms. generated |
| r_particle_timescale | 1.0 | cl, FCVAR_NONE | Rendering - controls particle timescale. generated |
| r_partition_level | -1 | eng, FCVAR_CHEAT | Displays a particular level of the spatial partition system. Use -1 to disable it. |
| r_PhysPropStaticLighting | 0 | cl, FCVAR_RELEASE | Rendering - controls physpropstaticlighting. generated |
| r_pixelvisibility_partial | 1 | cl, FCVAR_NONE | Rendering - controls pixelvisibility partial. generated |
| r_pixelvisibility_spew | 0 | cl, FCVAR_NONE | Rendering - controls pixelvisibility spew. generated |
| r_portalsopenall | 0 | cl, FCVAR_CHEAT | Open all portals |
| r_PortalTestEnts | 1 | cl, FCVAR_CHEAT | Clip entities against portal frustums. |
| r_printdecalinfo | Command | eng, FCVAR_NONE | Prints the total decal count broken down into permanent and dynamic decals, along with the r_decals limit, to the console. generated |
| r_proplightingfromdisk | 1 | eng, FCVAR_NONE | 0=Off, 1=On, 2=Show Errors |
| r_proplightingpooling | -1.0 | eng, FCVAR_CHEAT | 0 - off, 1 - static prop color meshes are allocated from a single shared vertex buffer (on hardware that supports stream offset) |
| r_propsmaxdist | 1200 | cl, FCVAR_NONE | Maximum visible distance |
| r_queued_decals | 0 | eng, FCVAR_NONE | Offloads a bit of decal rendering setup work to the material system queue when enabled. |
| r_queued_post_processing | 0 | cl, FCVAR_NONE | Rendering - controls queued post processing. generated |
| r_queued_ropes | 1 | cl, FCVAR_NONE | Rendering - controls queued ropes. generated |
| r_RainAllowInSplitScreen | 1 | cl, FCVAR_NONE | Allows rain in splitscreen |
| r_rainalpha | 0.4 | cl, FCVAR_CHEAT | Rendering - controls rainalpha. generated |
| r_rainalphapow | 0.8 | cl, FCVAR_CHEAT | Rendering - controls rainalphapow. generated |
| r_RainCheck | 0 | cl, FCVAR_CHEAT | Enable/disable IsInAir() check for rain drops? |
| r_RainDebugDuration | 0 | cl, FCVAR_CHEAT | Shows rain tracelines for this many seconds (0 disables) |
| r_raindensity | 0.001 | cl, FCVAR_CHEAT | Rendering - controls raindensity. generated |
| r_RainHack | 0 | cl, FCVAR_CHEAT | Rendering - controls rainhack. generated |
| r_rainlength | 0.1f | cl, FCVAR_CHEAT | Rendering - controls rainlength. generated |
| r_RainParticleDensity | 1 | cl, FCVAR_NONE | Density of Particle Rain 0-1 |
| r_RainProfile | 0 | cl, FCVAR_CHEAT | Enable/disable rain profiling. |
| r_RainRadius | 1500 | cl, FCVAR_CHEAT | Rendering - controls rainradius. generated |
| r_RainSideVel | 10 | cl, FCVAR_CHEAT | How much sideways velocity rain gets. |
| r_RainSimulate | 1 | cl, FCVAR_CHEAT | Enable/disable rain simulation. |
| r_rainspeed | 600.0f | cl, FCVAR_CHEAT | Rendering - controls rainspeed. generated |
| r_RainSplashPercentage | 20 | cl, FCVAR_CHEAT | Rendering - controls rainsplashpercentage. generated |
| r_rainwidth | 0.5 | cl, FCVAR_CHEAT | Rendering - controls rainwidth. generated |
| r_renderoverlayfragment | 1 | eng, FCVAR_NONE | Rendering - controls renderoverlayfragment. generated |
| r_rootlod | 0 | eng, FCVAR_MATERIAL_SYSTEM_THREAD | Root LOD |
| r_ropetranslucent | 1 | cl, FCVAR_NONE | Rendering - controls ropetranslucent. generated |
| r_screenoverlay | Command | cl, FCVAR_CHEAT, FCVAR_SERVER_CAN_EXECUTE | Draw specified material as an overlay |
| r_sequence_debug | 12196122 | cl, FCVAR_NONE | Rendering - controls sequence debug. generated |
| r_shadow_debug_spew | 0 | cl, FCVAR_CHEAT | Rendering - toggles shadow spew (1 = on, 0 = off). generated |
| r_shadow_half_update_rate | 0 | cl, FCVAR_NONE | Updates shadows at half the framerate |
| r_shadow_lightpos_lerptime | 0.5 | cl, FCVAR_NONE | Rendering - controls shadow lightpos lerptime. generated |
| r_shadow_shortenfactor | 2 | cl, FCVAR_NONE | Makes shadows cast from local lights shorter |
| r_shadowangles | Command | cl, FCVAR_CHEAT | Set shadow angles |
| r_shadowblobbycutoff | Command | cl, FCVAR_CHEAT | some shadow stuff |
| r_shadowcolor | Command | cl, FCVAR_CHEAT | Set shadow color |
| r_shadowdir | Command | cl, FCVAR_CHEAT | Set shadow direction |
| r_shadowdist | Command | cl, FCVAR_CHEAT | Set shadow distance |
| r_shadowfromanyworldlight | 0 | cl, FCVAR_CHEAT | Rendering - controls shadowfromanyworldlight. generated |
| r_shadowfromworldlights | 1 | cl, FCVAR_NONE | Enable shadowing from world lights |
| r_shadowfromworldlights_debug | 0 | cl, FCVAR_CHEAT | Rendering - toggles shadowfromworldlights (1 = on, 0 = off). generated |
| r_shadowlod | -1 | eng, cl, FCVAR_NONE | Rendering - controls shadowlod. generated |
| r_shadowlodbias | 2 | eng, FCVAR_NONE | Rendering - controls shadowlodbias. generated |
| r_shadowmaxrendered | 32 | cl, FCVAR_NONE | Rendering - controls shadowmaxrendered. generated |
| r_shadowrendertotexture | 0 | eng, cl, FCVAR_NONE | Rendering - controls shadowrendertotexture. generated |
| r_shadows | 1 | cl, FCVAR_NONE | Rendering - controls shadows. generated |
| r_shadows_gamecontrol | -1 | cl, FCVAR_CHEAT | Rendering - controls shadows gamecontrol. generated |
| r_shadows_on_renderables_enable | 0 | cl, FCVAR_NONE | Support casting RTT shadows onto other renderables |
| r_showenvcubemap | 0 | eng, FCVAR_CHEAT | Rendering - controls showenvcubemap. generated |
| r_skin | 0 | eng, FCVAR_CHEAT | Rendering - controls skin. generated |
| r_skybox | 1 | cl, FCVAR_CHEAT | Enable the rendering of sky boxes |
| r_skyboxfogfactor | Command | cl, FCVAR_NONE | Lerp between 2D skybox rendering and fog color. 0.0 means regular 2D skybox rendering, 1.0 is fully fog color. |
| r_slowpathwireframe | 0 | eng, FCVAR_CHEAT | Rendering - controls slowpathwireframe. generated |
| r_SnowColorBlue | 200 | cl, FCVAR_CHEAT | Snow. |
| r_SnowColorGreen | 175 | cl, FCVAR_CHEAT | Snow. |
| r_SnowColorRed | 150 | cl, FCVAR_CHEAT | Snow. |
| r_SnowDebugBox | 0 | cl, FCVAR_CHEAT | Snow Debug Boxes. |
| r_SnowEnable | 1 | cl, FCVAR_CHEAT | Snow Enable |
| r_SnowEndAlpha | 255 | cl, FCVAR_CHEAT | Snow. |
| r_SnowEndSize | 0 | cl, FCVAR_CHEAT | Snow. |
| r_SnowFallSpeed | 1.5 | cl, FCVAR_CHEAT | Snow fall speed scale. |
| r_SnowInsideRadius | 256 | cl, FCVAR_CHEAT | Snow. |
| r_SnowOutsideRadius | 1024 | cl, FCVAR_CHEAT | Snow. |
| r_SnowParticles | 500 | cl, FCVAR_CHEAT | Snow. |
| r_SnowPosScale | 1 | cl, FCVAR_CHEAT | Snow. |
| r_SnowRayEnable | 1 | cl, FCVAR_CHEAT | Snow. |
| r_SnowRayLength | 8192.0f | cl, FCVAR_CHEAT | Snow. |
| r_SnowRayRadius | 256 | cl, FCVAR_CHEAT | Snow. |
| r_SnowSpeedScale | 1 | cl, FCVAR_CHEAT | Snow. |
| r_SnowStartAlpha | 25 | cl, FCVAR_CHEAT | Snow. |
| r_SnowStartSize | 1 | cl, FCVAR_CHEAT | Snow. |
| r_SnowWindScale | 0.0035 | cl, FCVAR_CHEAT | Snow. |
| r_SnowZoomOffset | 384.0f | cl, FCVAR_CHEAT | Snow. |
| r_SnowZoomRadius | 512.0f | cl, FCVAR_CHEAT | Snow. |
| r_spray_lifetime | 10 | eng, FCVAR_NONE | Number of rounds player sprays are visible |
| r_staticlight_streams | 1 | eng, FCVAR_NONE | Rendering - controls staticlight streams. generated |
| r_staticprop_lod | -1 | eng, FCVAR_NONE | Rendering - controls staticprop lod. generated |
| r_staticpropinfo | 0 | eng, FCVAR_NONE | Rendering - controls staticpropinfo. generated |
| r_swingflashlight | 1 | cl, FCVAR_CHEAT | Rendering - controls swingflashlight. generated |
| r_teeth | 1 | eng, FCVAR_NONE | Rendering - controls teeth. generated |
| r_threaded_particles | 1 | cl, FCVAR_NONE | Rendering - controls threaded particles. generated |
| r_threadeddetailprops | 1 | cl, FCVAR_NONE | enable threading of detail prop drawing |
| r_unlimitedrefract | 0 | cl, FCVAR_NONE | Rendering - controls unlimitedrefract. generated |
| r_unloadlightmaps | 0 | eng, FCVAR_NONE | Rendering - controls unloadlightmaps. generated |
| r_updaterefracttexture | 1 | cl, FCVAR_CHEAT | Rendering - controls updaterefracttexture. generated |
| r_vehicleBrakeRate | 1.5 | srv, FCVAR_CHEAT | Rendering - controls vehiclebrakerate. generated |
| r_VehicleViewClamp | 1 | cl, FCVAR_CHEAT | Rendering - controls vehicleviewclamp. generated |
| r_VehicleViewDampen | 1 | srv, cl, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_CHEAT | Rendering - controls vehicleviewdampen. generated |
| r_visocclusion | 0 | eng, cl, FCVAR_CHEAT | Activate/deactivate wireframe rendering of what the occlusion system is doing. |
| r_visualizeproplightcaching | 0 | cl, FCVAR_NONE | Rendering - controls visualizeproplightcaching. generated |
| r_visualizetraces | 0 | srv, cl, FCVAR_CHEAT | Rendering - controls visualizetraces. generated |
| r_WaterDrawReflection | 1 | cl, FCVAR_NONE | Enable water reflection |
| r_WaterDrawRefraction | 1 | cl, FCVAR_NONE | Enable water refraction |
| r_waterforceexpensive | 0 | cl, FCVAR_NONE | Rendering - controls waterforceexpensive. generated |
| r_waterforcereflectentities | 0 | cl, FCVAR_NONE | Rendering - controls waterforcereflectentities. generated |
| r_worldlistcache | 1 | cl, FCVAR_NONE | Rendering - controls worldlistcache. generated |
| radialmenu | Command | cl, FCVAR_NONE | Opens a radial menu |
| radius_damage_show_hits | 0 | srv, FCVAR_REPLICATED, FCVAR_CHEAT | toggles radius damage hits (1 = on, 0 = off). generated |
| ragdoll_collide | 0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | none |
| ragdoll_door_uncollide_time | 4.0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | the time for door uncollide. generated |
| ragdoll_force_to_sleep_time | 10 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | the time for force to sleep. generated |
| ragdoll_self_collision | 1 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | none |
| ragdoll_sleepaftertime | 5 | srv, cl, FCVAR_REPLICATED | After this many seconds of being basically stationary, the ragdoll will go to sleep. |
| ragdoll_slowdown | 1.0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | none |
| ragdoll_slowdown_time | 5.0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | the time for slowdown. generated |
| ragdoll_velocity_multiplier | 0 | cl, FCVAR_CLIENTDLL, FCVAR_CHEAT | Acceleration to last living velocity given to new ragdolls |
| rangefinder | Command | srv, FCVAR_CHEAT | Measures distance along a ray |
| rcon_password | 2914772 | eng, FCVAR_DONTRECORD, FCVAR_RELEASE, FCVAR_SERVER_CANNOT_QUERY | remote console password. |
| recompute_speed | Command | eng, FCVAR_CHEAT | Recomputes clock speed (for debugging purposes). |
| reload | Command | eng, FCVAR_NONE | Reload the most recent saved game (add setpos to jump to current view position on reload). |
| removeid | Command | eng, FCVAR_NONE | Remove a user ID from the ban list. |
| removeip | Command | eng, FCVAR_NONE | Remove an IP address from the ban list. |
| report | Command | srv, FCVAR_NONE | Prints a player stat report to the console; can filter by player name ('me', 'all', 'survivor', or a specific name) and report section ('injuries', 'victims', 'death', 'medic', 'skill'). generated |
| report_cliententitysim | 0 | cl, FCVAR_CHEAT | List all clientside simulations and time - will report and turn itself off. |
| report_clientthinklist | 0 | cl, FCVAR_CHEAT | List all clientside entities thinking and time - will report and turn itself off. |
| report_entities | Command | srv, FCVAR_CHEAT | Lists all entities |
| report_simthinklist | Command | srv, FCVAR_NONE | Lists all simulating/thinking entities |
| report_soundpatch | Command | srv, FCVAR_NONE | reports sound patch count |
| report_touchlinks | Command | srv, FCVAR_CHEAT | Lists all touchlinks |
| rescue_distance | 4500 | srv, FCVAR_CHEAT | Living survivors must travel this far past a dead survivor's corpse to be able to rescue him |
| rescue_finale_ignore_distance | 4000 | srv, FCVAR_CHEAT | If living survivors are this far past a rescuable survivor, he stops calling for help |
| rescue_finale_spawn_range | 4000 | srv, FCVAR_CHEAT | info_survivor_rescue ents will be considered if they are this close to the leading survivor |
| rescue_ignore_distance | 2000 | srv, FCVAR_CHEAT | If living survivors are this far past a rescuable survivor, he stops calling for help |
| rescue_interval | 2.5 | srv, FCVAR_CHEAT | Dead survivors are checked to start calling for help this often |
| rescue_min_dead_time | 60 | srv, FCVAR_CHEAT | Duration in seconds a survivor must be dead before being rescuable |
| rescue_range | 1000 | srv, FCVAR_CHEAT | if a survivor gets this close to an active info_survivor_rescue, it will be triggered |
| rescue_show | Command | srv, FCVAR_CHEAT | Shows debugging info for info_survivor_rescue ents |
| rescue_show_blocked | Command | srv, FCVAR_CHEAT | Shows bboxes for blocked info_survivor_rescue ents |
| rescue_spawn_flow | 400 | srv, FCVAR_CHEAT | info_survivor_rescue ents will be considered if they are no more than this far ahead in flow distance from the leading survivor |
| rescue_spawn_range | 2000 | srv, FCVAR_CHEAT | info_survivor_rescue ents will be considered if they are this close to the leading survivor |
| rescue_update_nav | Command | srv, FCVAR_CHEAT | Updates RESCUE_CLOSET nav flags |
| rescue_yell_delay | 1 | srv, FCVAR_CHEAT | Delay before yelling when activating |
| rescue_yell_interval | 6 | srv, FCVAR_CHEAT | Interval at which an info_survivor_rescue yells for help |
| reset_gameconvars | Command | eng, FCVAR_CHEAT | Reset a bunch of game convars to default values |
| reset_spawnmenu_counts | Command | cl, FCVAR_NONE | Iterates all connected players and resets their spawn-menu stat counters (slots 0x18 through 0x1e) to zero via the stats interface. generated |
| Reset_Steam_Stats | Command | cl, FCVAR_DEVELOPMENTONLY | Resets your currently signed in Steam stats!!! |
| respawn_entities | Command | srv, FCVAR_SPONLY, FCVAR_CHEAT | Respawn all the entities in the map. |
| restart | Command | eng, FCVAR_NONE | Restart the game on the same level (add setpos to jump to current view position on restart). |
| rope_averagelight | 1 | cl, FCVAR_NONE | Makes ropes use average of cubemap lighting instead of max intensity. |
| rope_collide | 1 | cl, FCVAR_NONE | Collide rope with the world |
| rope_rendersolid | 1 | cl, FCVAR_NONE | Rope - controls rendersolid. generated |
| rope_shake | 0 | cl, FCVAR_NONE | Rope - controls shake. generated |
| rope_smooth | 1 | cl, FCVAR_NONE | Do an antialiasing effect on ropes |
| rope_smooth_enlarge | 1.4 | cl, FCVAR_NONE | How much to enlarge ropes in screen space for antialiasing effect |
| rope_smooth_maxalpha | 0.5 | cl, FCVAR_NONE | Alpha for rope antialiasing effect |
| rope_smooth_maxalphawidth | 1.75 | cl, FCVAR_NONE | Rope - controls smooth maxalphawidth. generated |
| rope_smooth_minalpha | 0.2 | cl, FCVAR_NONE | Alpha for rope antialiasing effect |
| rope_smooth_minwidth | 0.3 | cl, FCVAR_NONE | When using smoothing, this is the min screenspace width it lets a rope shrink to |
| rope_solid_maxalpha | 1 | cl, FCVAR_NONE | Rope - controls solid maxalpha. generated |
| rope_solid_maxwidth | 1 | cl, FCVAR_NONE | Rope - controls solid maxwidth. generated |
| rope_solid_minalpha | 0.0 | cl, FCVAR_NONE | Rope - controls solid minalpha. generated |
| rope_solid_minwidth | 0.3 | cl, FCVAR_NONE | Rope - controls solid minwidth. generated |
| rope_subdiv | 2 | cl, FCVAR_MATERIAL_SYSTEM_THREAD | Rope subdivision amount |
| rope_wind_dist | 1000 | cl, FCVAR_NONE | Don't use CPU applying small wind gusts to ropes when they're past this distance. |
| rpt_vprof_time | 0.25 | eng, FCVAR_HIDDEN, FCVAR_DONTRECORD | the time for vprof. generated |
| rr_debugplayer | -1 | srv, FCVAR_NONE | Player entindex for which to print speech attempts (0 for all) |
| rr_debugresponseconcept | 13973954 | srv, FCVAR_NONE | If set, rr_debugresponses will print only responses testing for the specified concept |
| rr_debugresponseconcept_exclude | Command | srv, FCVAR_NONE | Set a list of concepts to exclude from rr_debugresponseconcept. Separate multiple concepts with spaces. Call with no arguments to see current list. Call 'rr_debug_responseconcept_exclude !' to reset. |
| rr_debugresponses | 0 | srv, FCVAR_NONE | Show verbose matching output (1 for simple, 2 for rule scoring, 3 for noisy). If set to 4, it will only show response success/failure for npc_selected NPCs. |
| rr_debugrule | 13973954 | srv, FCVAR_NONE | If set to the name of the rule, that rule's score will be shown whenever a concept is passed into the response rules system. |
| rr_dumpresponses | 0 | srv, FCVAR_NONE | Dump all response_rules.txt and rules (requires restart) |
| rr_followup_maxdist | 1800 | srv, FCVAR_CHEAT | 'then ANY' or 'then ALL' response followups will be dispatched only to characters within this distance. |
| rr_forceconcept | Command | srv, FCVAR_CHEAT | fire a response concept directly at a given character. USAGE: rr_forceconcept <target> <concept> "criteria1:value1,criteria2:value2,..." criteria values are optional. target may also be 'any', 'all', etc. |
| rr_reloadresponsesystems | Command | srv, FCVAR_NONE | Reload all response system scripts. |
| rr_remarkable_maxdist | 1500 | srv, FCVAR_CHEAT | info_remarkables more distant than this from a player will not even be tested to see if a rule matches them. |
| rr_remarkable_world_entities_replay_limit | 1 | srv, FCVAR_CHEAT | TLK_REMARKs will be dispatched no more than this many times for any given info_remarkable |
| rr_thenany_score_slop | 0.0 | srv, FCVAR_ARCHIVE, FCVAR_CHEAT | When computing respondents for a 'THEN ANY' rule, all rule-matching scores within this much of the best score will be considered. |
| +score | Command | cl, FCVAR_NONE | none |
| +showscores | Command | cl, FCVAR_NONE | none |
| +showstats | Command | cl, FCVAR_DEVELOPMENTONLY | none |
| +speed | Command | cl, FCVAR_NONE | none |
| +strafe | Command | cl, FCVAR_NONE | none |
| -score | Command | cl, FCVAR_NONE | none |
| -showscores | Command | cl, FCVAR_NONE | none |
| -showstats | Command | cl, FCVAR_DEVELOPMENTONLY | none |
| -speed | Command | cl, FCVAR_NONE | none |
| -strafe | Command | cl, FCVAR_NONE | none |
| say | Command | srv, FCVAR_NONE | Display player message |
| say_team | Command | srv, FCVAR_NONE | Display player message to team |
| sb_add | Command | srv, FCVAR_GAMEDLL | Add a Survivor Bot. |
| sb_all_bot_game | 0 | srv, FCVAR_CHEAT | Allow a server of nothing but bots |
| sb_allow_leading | 0 | srv, FCVAR_NONE | If nonzero, SurvivorBots can take the lead and won't always wait behind the lead human player |
| sb_allow_shoot_through_survivors | 1 | srv, FCVAR_CHEAT | Allow survivorbots to shoot through fellow survivors |
| sb_battlestation_give_up_range_from_human | 1500 | srv, FCVAR_CHEAT | Survivor bots - controls battlestation give up range from human. generated |
| sb_battlestation_human_hold_time | 4 | srv, FCVAR_CHEAT | How long the nearest human must hold their place before SurvivorBots will re-evaluate their Battlestations |
| sb_close_checkpoint_door_interval | 2 | srv, FCVAR_CHEAT | Survivor bots - the interval between occurrences for close checkpoint door. generated |
| sb_close_threat_range | 200 | srv, FCVAR_CHEAT | Survivor bots - the effective range for close threat. generated |
| sb_combat_saccade_speed | 1000 | srv, FCVAR_CHEAT | Survivor bots - movement speed for combat saccade. generated |
| sb_crouch | 0 | srv, FCVAR_CHEAT | Forces survivor bots to crouch |
| sb_debug_apoproach_wait_time | 5 | srv, FCVAR_CHEAT | How long a SurvivorBot waits once it reaches its debug move-to spot |
| sb_debug_buddy | 0 | srv, FCVAR_CHEAT | Survivor bots - toggles buddy (1 = on, 0 = off). generated |
| sb_debug_locomotion | 0 | srv, FCVAR_CHEAT | Survivor bots - toggles locomotion (1 = on, 0 = off). generated |
| sb_debug_retreat | 0 | srv, FCVAR_CHEAT | Survivor bots - toggles retreat (1 = on, 0 = off). generated |
| sb_debug_team_avoidance | 0 | srv, FCVAR_CHEAT | Survivor bots - toggles avoidance (1 = on, 0 = off). generated |
| sb_dont_bash | 0 | srv, FCVAR_CHEAT | Force SurvivorBots to not bash |
| sb_dont_shoot | 0 | srv, FCVAR_CHEAT | Force SurvivorBots to not fire their weapons |
| sb_enforce_proximity_lookat_timeout | 10 | srv, FCVAR_CHEAT | Survivor bots - controls enforce proximity lookat timeout. generated |
| sb_enforce_proximity_range | 1500 | srv, FCVAR_CHEAT | Survivor bots - the effective range for enforce proximity. generated |
| sb_escort | 0 | srv, FCVAR_CHEAT | Survivor bots - controls escort. generated |
| sb_far_hearing_range | 1500 | srv, FCVAR_CHEAT | Survivor bots - the effective range for far hearing. generated |
| sb_flashlight | 0 | srv, FCVAR_CHEAT | Forces survivor bots to use flashlights (-1 to force off) |
| sb_follow_stress_factor | 0.5 | srv, FCVAR_CHEAT | Survivor bots - a scaling factor for follow stress. generated |
| sb_force_max_intensity | Command | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Force intensity of selected SurvivorBot to maximum level. |
| sb_friend_immobilized_reaction_time_expert | 0.5 | srv, FCVAR_CHEAT | How quickly a SurvivorBot realizes a friend has been Pounced or Tongued |
| sb_friend_immobilized_reaction_time_hard | 1.0 | srv, FCVAR_CHEAT | How quickly a SurvivorBot realizes a friend has been Pounced or Tongued |
| sb_friend_immobilized_reaction_time_normal | 2.0 | srv, FCVAR_CHEAT | How quickly a SurvivorBot realizes a friend has been Pounced or Tongued |
| sb_friend_immobilized_reaction_time_vs | 0.5 | srv, FCVAR_CHEAT | How quickly a SurvivorBot realizes a friend has been Pounced or Tongued |
| sb_friendlyfire | 0 | srv, FCVAR_CHEAT | Survivor bots - controls friendlyfire. generated |
| sb_give | Command | srv, FCVAR_CHEAT | Give an item to each Survivor bot |
| sb_give_random_weapon | Command | srv, FCVAR_CHEAT | Give a random weapon to each Survivor bot |
| sb_hindrance_range | 150 | srv, FCVAR_CHEAT | Survivor bots - the effective range for hindrance. generated |
| sb_hold_position | 0 | srv, FCVAR_CHEAT | Force SurvivorBots to stand still |
| sb_l4d1_survivor_behavior | 1 | srv, FCVAR_CHEAT | Survivor bots - controls l4d1 survivor behavior. generated |
| sb_locomotion_wait_threshold | 10 | srv, FCVAR_CHEAT | Survivor bots - the threshold for locomotion wait. generated |
| sb_max_battlestation_range_from_human | 750 | srv, FCVAR_CHEAT | Survivor bots - controls max battlestation range from human. generated |
| sb_max_scavenge_separation | 750 | srv, FCVAR_CHEAT | SurvivorBots won't scavenge items farther away from the group than this |
| sb_max_team_melee_weapons | 0 | srv, FCVAR_CHEAT | The total number of melee weapons allowed on the team. 0 = bots never use melee |
| sb_melee_approach_victim | 0 | srv, FCVAR_NONE | Survivor bots - controls melee approach victim. generated |
| sb_min_attention_notice_time | 0.5 | srv, FCVAR_CHEAT | If someone looks at me longer than this, I'll notice |
| sb_min_orphan_time_to_cover | 1 | srv, FCVAR_CHEAT | Survivor bots - controls min orphan time to cover. generated |
| sb_minigun_distance | 30.0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Survivor bots - the distance for minigun. generated |
| sb_move | 1 | srv, FCVAR_CHEAT | Stop all SurvivorBots from moving |
| sb_move_to_cursor | Command | srv, FCVAR_GAMEDLL | Sends survivor bots to cursor target |
| sb_narrow_corridor_width | 100 | srv, FCVAR_CHEAT | Survivor bots - the width for narrow corridor. generated |
| sb_near_hearing_range | 500 | srv, FCVAR_CHEAT | Survivor bots - the effective range for near hearing. generated |
| sb_neighbor_range | 300 | srv, FCVAR_CHEAT | How close a friend needs to be to feel safe |
| sb_normal_saccade_speed | 350 | srv, FCVAR_CHEAT | Survivor bots - movement speed for normal saccade. generated |
| sb_open_fire | 0 | srv, FCVAR_CHEAT | Forces survivor bots to fire continuously |
| sb_path_lookahead_range | 200 | srv, FCVAR_CHEAT | Survivor bots - the effective range for path lookahead. generated |
| sb_perf_collect | 0 | cl, FCVAR_DEVELOPMENTONLY | Collect perf for Steam stats |
| sb_perf_crawl | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | If true, survivor bot will be doing a perf-crawl walk through the map |
| sb_perf_crawl_ang | 5 | srv, FCVAR_CHEAT | Rotation angles at perf-crawl snapshots in the map |
| sb_perf_crawl_dist | 128 | srv, FCVAR_CHEAT | Distance between perf-crawl snapshots in the map |
| sb_perf_crawl_time | 1.0 | srv, FCVAR_CHEAT | How much time is spent at each perf-crawl spot/ang in the map |
| sb_perf_dump | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | If true, low perf places will be dumped |
| sb_perf_dump_bots | 13973954 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Which bots to use for dumping: namvet, girl, biker, manager |
| sb_perf_dump_low | 40 | cl, FCVAR_DEVELOPMENTONLY | Low perf threshold |
| sb_perf_dump_low_dist | 64 | cl, FCVAR_DEVELOPMENTONLY | Dump low perf points at least this distance apart |
| sb_pushscale | 1.0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Survivor bots - controls pushscale. generated |
| sb_reachability_cache_lifetime | 3 | srv, FCVAR_CHEAT | Survivor bots - controls reachability cache lifetime. generated |
| sb_reachable_cache_paranoia | 0 | srv, FCVAR_NONE | Survivor bots - controls reachable cache paranoia. generated |
| sb_replacement_interval | 0 | srv, FCVAR_CHEAT | Force SurvivorBots to be replaced after this many seconds for stress testing |
| sb_rescue_vehicle_loading_range | 300 | srv, FCVAR_CHEAT | How close to the arrival point of the rescue vehicle SurvivorBots try to get |
| sb_revive_friend_distance | 125.0 | srv, FCVAR_CHEAT | Survivor bots - the distance for revive friend. generated |
| sb_separation_danger_max_range | 600 | srv, FCVAR_CHEAT | A Survivor teammate this far away needs to be gathered back into the group |
| sb_separation_danger_min_range | 200 | srv, FCVAR_CHEAT | A Survivor teammate this far away is straying from the group |
| sb_separation_range | 200 | srv, FCVAR_CHEAT | Desired distance between Survivors |
| sb_show_threat_areas | 0 | srv, FCVAR_CHEAT | Survivor bots - toggles threat areas (1 = on, 0 = off). generated |
| sb_sidestep_for_horde | 0 | srv, FCVAR_CHEAT | Allow sidestepping left/right to acquire common infected targets |
| sb_skill | survivor | srv, FCVAR_NONE | Survivor bots - controls skill. generated |
| sb_stop | 0 | srv, FCVAR_CHEAT | Forces survivor bots to stand still |
| sb_takecontrol | Command | srv, FCVAR_CHEAT | Take control of a bot. |
| sb_temp_health_consider_factor | 0.5 | srv, FCVAR_NONE | Temporary health is multiplied by this when SurvivorBots consider who needs healing |
| sb_threat_close_range | 150 | srv, FCVAR_CHEAT | Very close range for threats |
| sb_threat_exposure_stop | 200000 | srv, FCVAR_CHEAT | Survivor bots - controls threat exposure stop. generated |
| sb_threat_exposure_walk | 50000 | srv, FCVAR_CHEAT | Survivor bots - controls threat exposure walk. generated |
| sb_threat_far_range | 600 | srv, FCVAR_CHEAT | Close enough to be a threat if near several other threats |
| sb_threat_medium_range | 300 | srv, FCVAR_CHEAT | Too close for comfort, even when neutral |
| sb_threat_very_close_range | 150 | srv, FCVAR_CHEAT | Survivor bots - the effective range for threat very close. generated |
| sb_threat_very_far_range | 1500 | srv, FCVAR_CHEAT | Too far to be a threat, even for boss infected |
| sb_toughness_buffer | 15 | srv, FCVAR_NONE | How much more SurvivorBots must be hurt to conider themselves equally valid as a healing target |
| sb_transition | 1 | srv, FCVAR_NONE | If true, survivor bots will be used as placeholders for survivors who are still changing levels |
| sb_unstick | 1 | srv, FCVAR_CHEAT | Survivor bots - controls unstick. generated |
| sb_use_button_range | 1000 | srv, FCVAR_CHEAT | Survivor bots - the effective range for use button. generated |
| sb_use_upgrades | 1 | srv, FCVAR_CHEAT | Survivor bots - toggles upgrades (1 = on, 0 = off). generated |
| sb_vomit_blind_time | 5 | srv, FCVAR_CHEAT | How long Boomer vomit/explosion gore blinds us |
| sc_draw_inv_slot_glyphs | 0 | cl, FCVAR_ARCHIVE | Whether or not to draw Steam Input glyphs for weapon slots. |
| sc_enable | 1.0 | cl, FCVAR_ARCHIVE, FCVAR_SS | Enable SteamController |
| sc_mouse_sensitivity | 0.10 | cl, FCVAR_ARCHIVE, FCVAR_SS | SteamInput global mouse sensitivity factor |
| sc_pitch_sensitivity | 0.9 | cl, FCVAR_ARCHIVE, FCVAR_SS | SteamController pitch factor. |
| sc_pitch_sensitivity_default | 0.9 | cl, FCVAR_NONE | none |
| sc_say | Command | cl, FCVAR_NONE | Opens the Steam keyboard for Deck |
| sc_yaw_sensitivity | 1.0 | cl, FCVAR_ARCHIVE, FCVAR_SS | SteamController yaw factor. |
| sc_yaw_sensitivity_default | 1.0 | cl, FCVAR_NONE | none |
| scavenge_cluster_bonus_time | 15 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Time added to the clock every time a cluster is cleared (in linear scavenge) |
| scavenge_cluster_range_squared | 100000 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Cans closer than this range will be combined into a single cluster. |
| scavenge_cluster_remove_on_pour | 1 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Scavenge mode - controls cluster remove on pour. generated |
| scavenge_increment_score | Command | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Increment the scavenge team score |
| scavenge_item_respawn_delay | 20 | srv, FCVAR_CHEAT | After being destroyed, time until a scavenge item will respawn |
| scavenge_match_finished_delay | 5 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | After a match ends, move on to post-round state after this many seconds. |
| scavenge_overtime_grace_time | 1 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | How long survivors can go without a scavenge item before overtime will end. |
| scavenge_round_initial_time | 90 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Initial time on the clock when a scavenge round starts |
| scavenge_round_restart_delay | 10 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | After a round, restart the round after this many seconds. |
| scavenge_round_restart_delay_tied | 15 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | After a tie, restart the round after this many seconds. |
| scavenge_round_setup_time | 45 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Setup time before the round starts |
| scavenge_score_bonus_time | 20 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Time added to the clock every time a team scores |
| scavenge_scoreboard_round_sound_effect_interval | 0.1 | cl, FCVAR_DEVELOPMENTONLY | Scavenge mode - the interval between occurrences for scoreboard round sound effect. generated |
| scavenge_scoreboard_round_time_effect_delay | 0.05 | cl, FCVAR_DEVELOPMENTONLY | Scavenge mode - the delay before it happens for scoreboard round time effect. generated |
| scavenge_scoreboard_round_time_effect_duration | 3.0 | cl, FCVAR_DEVELOPMENTONLY | Scavenge mode - how long it lasts for scoreboard round time effect. generated |
| scavenge_scoreboard_survivor_score_effect_delay | 0.25 | cl, FCVAR_DEVELOPMENTONLY | Scavenge mode - the delay before it happens for scoreboard survivor score effect. generated |
| scavenge_start | Command | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Force the scavenge round to start |
| scavenge_wanderer_respawn_chance | 3 | srv, FCVAR_CHEAT | Percent chance that a new wanderer will spawn in a cleared nav area. |
| scenario_end | Command | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Force the current scenario to end |
| scene_async_prefetch_spew | 0 | srv, FCVAR_NONE | Display async .ani file loading info. |
| scene_clientflex | 1 | srv, cl, FCVAR_REPLICATED | Do client side flex animation. |
| scene_clientplayback | 1 | srv, FCVAR_NONE | Play all vcds on the clients. |
| scene_flush | Command | srv, FCVAR_NONE | Flush all .vcds from the cache and reload from disk. |
| scene_forcecombined | 0 | srv, FCVAR_NONE | When playing back, force use of combined .wav files even in english. |
| scene_maxcaptionradius | 1200 | srv, FCVAR_NONE | Only show closed captions if recipient is within this many units of speaking actor (0==disabled). |
| scene_print | 0 | srv, cl, FCVAR_REPLICATED | When playing back a scene, print timing and event info to console. |
| scene_showlook | 0 | srv, FCVAR_ARCHIVE | When playing back, show the directions of look events. |
| scene_showmoveto | 0 | srv, FCVAR_ARCHIVE | When moving, show the end location. |
| scene_showunlock | 0 | srv, FCVAR_ARCHIVE | Show when a vcd is playing but normal AI is running. |
| scene_vcdautosave | 0 | cl, FCVAR_NONE | Create a savegame before VCD playback |
| scr_centertime | 2 | cl, FCVAR_NONE | none |
| script | Command | srv, FCVAR_CHEAT | Run the text as a script |
| script_add_debug_filter | Command | srv, FCVAR_CHEAT | Add a filter to the game debug overlay |
| script_add_watch | Command | srv, FCVAR_CHEAT | Add a watch to the game debug overlay |
| script_add_watch_pattern | Command | srv, FCVAR_CHEAT | Add a watch to the game debug overlay |
| script_attach_debugger | Command | srv, FCVAR_CHEAT | Connect the vscript VM to the script debugger |
| script_attach_debugger_at_startup | 0 | srv, FCVAR_NONE | none |
| script_break_in_native_debugger_on_error | 0 | srv, FCVAR_NONE | none |
| script_clear_watches | Command | srv, FCVAR_CHEAT | Clear all watches from the game debug overlay |
| script_debug | Command | srv, FCVAR_CHEAT | Toggle the in-game script debug features |
| script_dump_all | Command | srv, FCVAR_CHEAT | Dump the state of the VM to the console |
| script_execute | Command | srv, FCVAR_CHEAT | Run a vscript file |
| script_find | Command | srv, FCVAR_CHEAT | Find a key in the VM |
| script_help | Command | srv, FCVAR_CHEAT | Output help for script functions, optionally with a search string |
| script_reload_code | Command | srv, FCVAR_CHEAT | Execute a vscript file, replacing existing functions with the functions in the run script |
| script_reload_enity_code | Command | srv, FCVAR_CHEAT | Execute all of this entity's VScripts, replacing existing functions with the functions in the run scripts |
| script_reload_think | Command | srv, FCVAR_CHEAT | Execute an activation script, replacing existing functions with the functions in the run script |
| script_remove_debug_filter | Command | srv, FCVAR_CHEAT | Remove a filter from the game debug overlay |
| script_remove_watch | Command | srv, FCVAR_CHEAT | Remove a watch from the game debug overlay |
| script_remove_watch_pattern | Command | srv, FCVAR_CHEAT | Remove a watch from the game debug overlay |
| script_resurrect_unreachable | Command | srv, FCVAR_CHEAT | Use the garbage collector to track down reference cycles |
| script_trace_disable | Command | srv, FCVAR_CHEAT | Turn off a particular trace output by file or function name |
| script_trace_disable_all | Command | srv, FCVAR_CHEAT | Turn off all trace output |
| script_trace_disable_key | Command | srv, FCVAR_CHEAT | Turn off a particular trace output by table/instance |
| script_trace_enable | Command | srv, FCVAR_CHEAT | Turn on a particular trace output by file or function name |
| script_trace_enable_all | Command | srv, FCVAR_CHEAT | Turn on all trace output |
| script_trace_enable_key | Command | srv, FCVAR_CHEAT | Turn on a particular trace output by table/instance |
| scripted_mode_activate | Command | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Activate scripted mode. |
| scripted_mode_increment_stage | Command | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Force the scripted mode to move to the next stage in the script. |
| scripted_mode_shutdown | Command | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Shutdown scripted mode. |
| scripted_user_func | Command | srv, FCVAR_NONE | Call script from this user, with the value |
| scriptedmode_journal | Command | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Toggle journaling - defaults to logging special location. |
| select_cliff | Command | srv, FCVAR_CHEAT | Selects all NAV_MESH_CLIFF areas. |
| select_invalid_finale_nospawn | Command | srv, FCVAR_CHEAT | Selects all FINALE_NOSPAWN areas that aren't also FINALE. |
| select_with_attribute | Command | srv, FCVAR_CHEAT | Selects areas with the given attribute. |
| sensitivity | 3 | cl, FCVAR_ARCHIVE | Mouse sensitivity. |
| server_game_time | Command | srv, FCVAR_NONE | Gives the game time in seconds (server's curtime) |
| servercfgfile | server.cfg | srv, FCVAR_NONE | none |
| setang | Command | srv, FCVAR_CHEAT | Snap player eyes to specified pitch yaw <roll:optional> (must have sv_cheats). |
| setang_exact | Command | srv, FCVAR_CHEAT | Snap player eyes and orientation to specified pitch yaw <roll:optional> (must have sv_cheats). |
| setmaster | Command | eng, FCVAR_NONE | add/remove/enable/disable master servers |
| setmodel | Command | srv, FCVAR_CHEAT | Changes's player's model |
| setpause | Command | eng, FCVAR_NONE | Set the pause state of the server. |
| setpos | Command | srv, FCVAR_CHEAT | Move player to specified origin (must have sv_cheats). |
| setpos_exact | Command | srv, FCVAR_CHEAT | Move player to an exact specified origin (must have sv_cheats). |
| setpos_player | Command | srv, FCVAR_CHEAT | Move specified player to specified origin (must have sv_cheats). |
| sfm_record_hz | 30 | cl, FCVAR_NONE | none |
| shake | Command | srv, FCVAR_CHEAT | Shake the screen. |
| shake_show | 0 | cl, FCVAR_NONE | Displays a list of the active screen shakes. |
| shake_stop | Command | cl, FCVAR_CHEAT | Stops all active screen shakes. |
| shotgun_reload_cancel_delay | 0.5 | srv, cl, FCVAR_REPLICATED | On reload from empty, time before a fire command is recognized to cancel the reload. |
| shout_going_to_die_interval | 20 | srv, FCVAR_CHEAT | the interval between occurrences for going to die. generated |
| shout_make_way_interval | 2 | srv, FCVAR_CHEAT | the interval between occurrences for make way. generated |
| shout_max_warn_range | 2000 | srv, FCVAR_CHEAT | the effective range for max warn. generated |
| shout_min_special_warn_interval | 5 | srv, FCVAR_CHEAT | the interval between occurrences for min special warn. generated |
| shout_min_use_range | 200 | srv, FCVAR_CHEAT | the effective range for min use. generated |
| shout_min_warn_interval | 10 | srv, FCVAR_CHEAT | the interval between occurrences for min warn. generated |
| shout_threat_range | 500 | srv, FCVAR_CHEAT | the effective range for threat. generated |
| shout_view_motion_threshold | 0.01 | srv, FCVAR_CHEAT | the threshold for view motion. generated |
| shout_view_target_threahold | 0.01 | srv, FCVAR_CHEAT | none |
| show_addon_load_order | Command | eng, FCVAR_NONE | Display's the load order for custom addon files. |
| show_addon_metadata | Command | eng, FCVAR_NONE | Display's the collected metadata for custom addon files. |
| show_menu | Command | cl, FCVAR_NONE | Opens a menu |
| showinfo | Command | cl, FCVAR_NONE | Shows a info panel: <type> <title> <message> [<command>] |
| showpanel | Command | cl, FCVAR_NONE | Shows a viewport panel <name> |
| showparticlecounts | 0 | cl, FCVAR_NONE | Display number of particles drawn per frame |
| showschemevisualizer | Command | cl, FCVAR_NONE | Show borders, fonts and colors for a particular scheme. The default is ClientScheme.res |
| ShowSteamStatsSessionID | Command | cl, FCVAR_DEVELOPMENTONLY | Prints out the client and server session ID's (developer convar must be set to non-zero). |
| showtriggers | 0 | srv, FCVAR_CHEAT | Shows trigger brushes |
| showtriggers_toggle | Command | srv, FCVAR_CHEAT | Toggle show triggers |
| singlestep | 0 | eng, FCVAR_CHEAT | Run engine in single step mode ( set next to 1 to advance a frame ) |
| sk_autoaim_mode | 1 | srv, cl, FCVAR_ARCHIVE, FCVAR_REPLICATED | none |
| sk_player_arm | 1 | srv, FCVAR_NONE | none |
| sk_player_chest | 1 | srv, FCVAR_NONE | none |
| sk_player_head | 2 | srv, FCVAR_NONE | none |
| sk_player_leg | 1 | srv, FCVAR_NONE | none |
| sk_player_stomach | 1 | srv, FCVAR_NONE | none |
| skill | 1 | srv, eng, FCVAR_ARCHIVE | Game skill level (1-3). |
| slot0 | Command | cl, FCVAR_SERVER_CAN_EXECUTE | Selects inventory slot 0 (grenade/throwable quick-select) via CHudWeaponSelection. generated |
| slot1 | Command | cl, FCVAR_SERVER_CAN_EXECUTE | Selects inventory slot 1 (primary weapon quick-select) via CHudWeaponSelection. generated |
| slot10 | Command | cl, FCVAR_SERVER_CAN_EXECUTE | Selects inventory slot 10 via CHudWeaponSelection. generated |
| slot2 | Command | cl, FCVAR_SERVER_CAN_EXECUTE | Selects inventory slot 2 (secondary weapon quick-select) via CHudWeaponSelection. generated |
| slot3 | Command | cl, FCVAR_SERVER_CAN_EXECUTE | Selects inventory slot 3 (melee weapon quick-select) via CHudWeaponSelection. generated |
| slot4 | Command | cl, FCVAR_SERVER_CAN_EXECUTE | Selects inventory slot 4 (health item quick-select) via CHudWeaponSelection. generated |
| slot5 | Command | cl, FCVAR_SERVER_CAN_EXECUTE | Selects inventory slot 5 via CHudWeaponSelection. generated |
| slot6 | Command | cl, FCVAR_SERVER_CAN_EXECUTE | Selects inventory slot 6 via CHudWeaponSelection. generated |
| slot7 | Command | cl, FCVAR_SERVER_CAN_EXECUTE | Selects inventory slot 7 via CHudWeaponSelection. generated |
| slot8 | Command | cl, FCVAR_SERVER_CAN_EXECUTE | Selects inventory slot 8 via CHudWeaponSelection. generated |
| slot9 | Command | cl, FCVAR_SERVER_CAN_EXECUTE | Selects inventory slot 9 via CHudWeaponSelection. generated |
| Smoker_escape_range | 750 | srv, FCVAR_CHEAT | Smoker - the effective range for escape. generated |
| smoker_pz_claw_dmg | 4 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Amount of damage done by a PZ smoker's regular melee attack |
| smoker_tongue_delay | 1.5 | srv, FCVAR_CHEAT | Smoker - the delay before it happens for tongue. generated |
| smoothstairs | 1 | srv, cl, FCVAR_REPLICATED | Smooth player eye z coordinate when traversing stairs. |
| snapto | Command | cl, FCVAR_NONE | Toggles the snap-to-grid flag in the view angle system based on whether the player is not currently using a controller. generated |
| snd_foliage_db_loss | 4 | eng, FCVAR_CHEAT | foliage dB loss per 1200 units |
| snd_gain | 1 | eng, FCVAR_CHEAT | Sound - controls gain. generated |
| snd_gain_max | 1 | eng, FCVAR_CHEAT | Sound - the maximum value for gain. generated |
| snd_gain_min | 0.01 | eng, FCVAR_CHEAT | Sound - the minimum value for gain. generated |
| snd_play_in_out | Command | srv, FCVAR_CHEAT | Plays one of two sounds from entity depending on players in/out location |
| snd_playsounds | Command | cl, FCVAR_SERVER_CAN_EXECUTE, FCVAR_CLIENTCMD_CAN_EXECUTE | Play sounds from the game sounds txt file at a given location |
| snd_refdb | 60 | eng, FCVAR_CHEAT | Reference dB at snd_refdist |
| snd_refdist | 36 | eng, FCVAR_CHEAT | Reference distance for snd_refdb |
| snd_restart | Command | eng, FCVAR_NONE | Restart sound system. |
| snd_set_custom_zombat_suffix | Command | srv, FCVAR_CHEAT | Overrides the per campaign zombat music suffix |
| snd_setsoundparam | Command | cl, FCVAR_SERVER_CAN_EXECUTE, FCVAR_CLIENTCMD_CAN_EXECUTE | Set a sound paramater |
| snd_vox_captiontrace | 0 | eng, FCVAR_NONE | Shows sentence name for sentences which are set not to show captions. |
| snd_vox_globaltimeout | 300 | eng, FCVAR_NONE | Sound - controls vox globaltimeout. generated |
| snd_vox_sectimetout | 300 | eng, FCVAR_NONE | Sound - controls vox sectimetout. generated |
| snd_vox_seqtimetout | 300 | eng, FCVAR_NONE | Sound - controls vox seqtimetout. generated |
| soundpatch_captionlength | 2.0 | srv, cl, FCVAR_REPLICATED | How long looping soundpatch captions should display for. |
| soundscape_debug | 0 | srv, FCVAR_CHEAT | When on, draws lines to all env_soundscape entities. Green lines show the active soundscape, red lines show soundscapes that aren't in range, and white lines show soundscapes that are in range, but not the active soundscape. |
| soundscape_dumpclient | Command | cl, FCVAR_CHEAT | Dumps the client's soundscape data. |
| soundscape_fadetime | 3.0 | cl, FCVAR_CHEAT | Time to crossfade sound effects between soundscapes |
| soundscape_flush | Command | srv, FCVAR_NONE | Flushes the server & client side soundscapes |
| soundscape_message | 0 | cl, FCVAR_NONE | none |
| soundscape_radius_debug | 0 | cl, FCVAR_CHEAT | Prints current volume of radius sounds |
| spawn_behind_survivors_distance | 0 | srv, FCVAR_CHEAT | Spawn - the distance for behind survivors. generated |
| spawnboomermenu | Command | cl, FCVAR_NONE | Show the Spawn Mode menu for boomers |
| spawnchargermenu | Command | cl, FCVAR_NONE | Show the Spawn Mode menu for chargers |
| spawnhuntermenu | Command | cl, FCVAR_NONE | Show the Spawn Mode menu for hunters |
| spawnjockeymenu | Command | cl, FCVAR_NONE | Show the Spawn Mode menu for jockeys |
| spawnmodemenu | Command | cl, FCVAR_NONE | Show the Spawn Mode menu |
| spawnsmokermenu | Command | cl, FCVAR_NONE | Show the Spawn Mode menu for smokers |
| spawnspittermenu | Command | cl, FCVAR_NONE | Show the Spawn Mode menu for spitters |
| spec_allowroaming | 0 | cl, FCVAR_ARCHIVE, FCVAR_USERINFO | none |
| spec_autodirector | 1 | cl, FCVAR_CLIENTDLL, FCVAR_CLIENTCMD_CAN_EXECUTE | Auto-director chooses best view modes while spectating |
| spec_centerchasecam | 0 | cl, FCVAR_ARCHIVE | Looks at the target player's center, instead of his eye position, in chase came mode |
| spec_chasedistance | 96 | cl, FCVAR_NONE | Chase cam's ideal distance from target |
| spec_chasedistancestep | 10 | cl, FCVAR_ARCHIVE | Amount to adjust the chase cam's distance on a zoom request |
| spec_cinematic | 0 | cl, FCVAR_ARCHIVE, FCVAR_USERINFO | none |
| spec_closeup_range | 10 | cl, FCVAR_NONE | Range at which we framing the head of our subject |
| spec_filter | any | srv, FCVAR_NONE | Spectate a subset of all players (any\|human\|bot\|survivor\|infected) |
| spec_filter_infected | any | srv, FCVAR_NONE | Spectate filter for infected players (any\|human\|bot\|survivor\|infected) |
| spec_filter_survivors | survivor | srv, FCVAR_NONE | Spectate filter for survivor players (any\|human\|bot\|survivor\|infected) |
| spec_freeze_distance_max | 200 | cl, FCVAR_CHEAT | Maximum random distance from the target to stop when framing them in observer freeze cam. |
| spec_freeze_distance_min | 96 | cl, FCVAR_CHEAT | Minimum random distance from the target to stop when framing them in observer freeze cam. |
| spec_freeze_time | 4.0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Time spend frozen in observer freeze cam. |
| spec_freeze_traveltime | 0.4 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Time taken to zoom in to frame a target in observer freeze cam. |
| spec_help | Command | cl, FCVAR_CLIENTCMD_CAN_EXECUTE | Show spectator help screen |
| spec_keep_team_cc | 1 | cl, FCVAR_CHEAT | Use team color correction even when spectating in vs mode |
| spec_keep_team_glows | 1 | cl, FCVAR_CHEAT | Use team glows even when spectating in vs mode |
| spec_lockedchasecam | 1 | cl, FCVAR_NONE | Spectator chase camera centers behind the spectated player |
| spec_lockedchasecam_center_speed | 1.5 | cl, FCVAR_NONE | Controls rate that camera is centered on the target |
| spec_lockedchasecam_delay | 3 | cl, FCVAR_NONE | Locked chasecam doesn't auto-center this many seconds after mouse movement |
| spec_lockedchasecam_pitch | 15 | cl, FCVAR_NONE | none |
| spec_lockedchasecam_yaw | 15 | cl, FCVAR_NONE | none |
| spec_longshot_range | 75 | cl, FCVAR_NONE | Range at which we framing the whole body of our subject |
| spec_max_tracking_error | 1000 | cl, FCVAR_NONE | none |
| spec_menu | Command | cl, FCVAR_CLIENTCMD_CAN_EXECUTE | Activates spectator menu |
| spec_mode | Command | cl, FCVAR_CLIENTCMD_CAN_EXECUTE | Set spectator mode |
| spec_next | Command | cl, FCVAR_CLIENTCMD_CAN_EXECUTE | Spectate next player |
| spec_player | Command | cl, FCVAR_CLIENTCMD_CAN_EXECUTE | Spectate player by name |
| spec_pos | Command | cl, FCVAR_NONE | dump position and angles to the console |
| spec_prev | Command | cl, FCVAR_CLIENTCMD_CAN_EXECUTE | Spectate previous player |
| spec_scoreboard | 0 | cl, FCVAR_CLIENTDLL, FCVAR_ARCHIVE | none |
| spec_target | Command | srv, FCVAR_NONE | Sets the observer's spectator target: with no argument performs a trace from the player's eye and targets whatever entity is hit; with a player name targets that player. generated |
| spec_target_clear | Command | srv, FCVAR_NONE | Clears the command client's current spectator target, returning the observer to free-roam mode. generated |
| spec_track | 0 | cl, FCVAR_NONE | Tracks an entity in spec mode |
| spec_tracking_power | 5 | cl, FCVAR_NONE | none |
| spew_consolelog_to_debugstring | 0 | eng, FCVAR_NONE | Send console log to PLAT_DebugString() |
| spike | Command | eng, FCVAR_CHEAT | generates a fake spike |
| spit_scaling_min_scale | 0.5 | srv, FCVAR_GAMEDLL, FCVAR_RELEASE | minimum percent of maximum common dps required to start scaling down spit damage |
| spitter_pz_claw_dmg | 4 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Amount of damage done by a PZ spitter's regular melee attack |
| ss_debug_draw_player | -1 | cl, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | none |
| ss_map | Command | eng, FCVAR_DONTRECORD | Start playing on specified map with max allowed splitscreen players. |
| ss_mimic | 0 | cl, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Split screen users mimic base player's CUserCmds |
| ss_splitmode | 0 | cl, FCVAR_ARCHIVE | Two player split screen mode (0 - recommended settings base on the width, 1 - horizontal, 2 - vertical (only allowed in widescreen) |
| ss_teleport | Command | cl, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Teleport other splitscreen player to my location. |
| ss_verticalsplit | 0 | cl, FCVAR_NONE | Two player split screen uses vertical split (do not set this directly, use ss_splitmode instead). |
| ss_voice_hearpartner | 0 | eng, FCVAR_NONE | Route voice between splitscreen players on same system. |
| star_memory | Command | eng, FCVAR_NONE | Dump memory stats |
| stats | Command | eng, FCVAR_NONE | Prints server performance variables |
| stats_highlight_interval | 10 | cl, FCVAR_NONE | Interval between hightlight screens in the transition stats panel |
| stats_nexthighlight | Command | cl, FCVAR_NONE | Advances to the next stat-highlight entry in the end-of-round stats panel and refreshes the display. generated |
| stats_show_empty | 0 | cl, FCVAR_CHEAT | toggles stats empty (1 = on, 0 = off). generated |
| status | Command | eng, FCVAR_NONE | Display map and connection status. |
| steam_controller_haptics | 1 | srv, cl, FCVAR_REPLICATED, FCVAR_RELEASE | none |
| steam_stats_write_to_keyvalue | 0 | cl, FCVAR_DEVELOPMENTONLY | If enabled, steam stats will be written to a keyvalue. |
| steamworks_client_sessionid | 0 | cl, FCVAR_HIDDEN | The client session ID for the new steam works gamestats. |
| steamworks_immediate_upload | 1 | srv, cl, FCVAR_HIDDEN, FCVAR_REPLICATED | If set to zero the stats will only be uploaded at the end of the session. If set to non-zero, stats will immediately be uploaded. |
| steamworks_server_sessionid | 0 | srv, cl, FCVAR_HIDDEN, FCVAR_REPLICATED | The server session ID for the new steam works gamestats. |
| steamworks_show_uploads | 0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | If set to non-zero, will show when submitting tables. |
| steamworks_stats_disable | 0 | srv, cl, FCVAR_HIDDEN, FCVAR_REPLICATED | If set to non-zero then no steam works game stats will be used. |
| step_spline | 0 | srv, FCVAR_NONE | none |
| still_vel_limit | 5 | srv, cl, FCVAR_REPLICATED | if player velocity is lower than this, he is 'still' |
| still_view_accel_limit | 1500 | srv, cl, FCVAR_REPLICATED | if player's view is accelerating less than this, his view is 'still' |
| stopsoundscape | Command | cl, FCVAR_CHEAT | Stops all soundscape processing and fades current looping sounds |
| stringtable_alwaysrebuilddictionaries | 0 | eng, FCVAR_NONE | Rebuild dictionary file on every level load |
| stringtable_usedictionaries | 1 | eng, FCVAR_NONE | Use dictionaries for string table networking |
| stringtabledictionary | Command | eng, FCVAR_NONE | Create dictionary for current strings. |
| stuffcmds | Command | eng, FCVAR_NONE | Parses and stuffs command line + commands to command buffer. |
| suitvolume | 0.25 | srv, FCVAR_ARCHIVE | none |
| surfaceprop | Command | srv, FCVAR_CHEAT | Reports the surface properties at the cursor |
| survival_boomer_limit_increase | 0 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | After each special wave, increase max boomers by this amount. |
| survival_charger_limit_increase | 0 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | After each special wave, increase max chargers by this amount. |
| survival_generate_fake_times | 1 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED, FCVAR_CHEAT | none |
| survival_horde_stage_interval | 60 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Seconds between horde attacks |
| survival_horde_stage_interval_decay | 2 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | After each horde attack, reduce the interval by this many seconds |
| survival_hunter_limit_increase | 1 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | After each special wave, increase max hunters by this amount. |
| survival_jockey_limit_increase | 1 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | After each special wave, increase max jockeys by this amount. |
| survival_lull_time | 15 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Lull duration between survival waves. |
| survival_lull_time_increment | 15 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Increment for the lull time per wave. |
| survival_lull_time_max | 60 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Max lull duration. |
| survival_max_boomers | 2 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Max boomers alive at one time. |
| survival_max_chargers | 2 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Max chargers alive at one time. |
| survival_max_hunters | 3 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Max hunters alive at one time. |
| survival_max_jockeys | 2 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Max jockeys alive at one time. |
| survival_max_smokers | 4 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Max smokers alive at one time. |
| survival_max_specials | 8 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Max number of special zombies alive at one time. |
| survival_max_spitters | 3 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Max spitters alive at one time. |
| survival_round_restart_delay | 15 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | After a loss, restart the round after this many seconds. |
| survival_smoker_limit_increase | 1 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | After each special wave, increase max smokers by this amount. |
| survival_special_limit_increase | 1 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | After each special wave, increase max specials by this amount. |
| survival_special_spawn_interval | 20 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Seconds between special spawn waves |
| survival_special_spawn_interval_decay | 1 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | After each special wave, reduce the spawn interval by this many seconds |
| survival_special_stage_interval | 60 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | After this many seconds, increase special zombie limits |
| survival_spitter_limit_increase | 1 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | After each special wave, increase max spitters by this amount. |
| survival_start | Command | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Force the survival round to start |
| survival_tank_multiple_spawn_delay | 10 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Delay between the two tanks during double spawns. |
| survival_tank_stage_interval | 80 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Seconds between tank attacks |
| survival_tank_stage_interval_decay | 20 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | After some number of waves, reduce the interval by this many seconds |
| survivor_accuracy_upgrade_factor | 0.5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Survivors - a scaling factor for accuracy upgrade. generated |
| survivor_allow_crawling | 0 | srv, cl, FCVAR_REPLICATED | Survivors - toggles crawling (1 = on, 0 = off). generated |
| survivor_autolook_voc_delay | 1 | cl, FCVAR_CHEAT | After staring an object for this many seconds, a survivor will say a smartlook concept for it if available. |
| survivor_burn_factor_easy | 0.2 | srv, FCVAR_CHEAT | Flame damage multiplier |
| survivor_burn_factor_expert | 1 | srv, FCVAR_CHEAT | Flame damage multiplier |
| survivor_burn_factor_hard | 0.4 | srv, FCVAR_CHEAT | Flame damage multiplier |
| survivor_burn_factor_normal | 0.2 | srv, FCVAR_CHEAT | Flame damage multiplier |
| survivor_calm_damage_delay | 5 | srv, FCVAR_CHEAT | survivors are not calm for this many seconds after taking damage |
| survivor_calm_deploy_delay | 2 | srv, FCVAR_CHEAT | survivors are not calm for this many seconds after switching weapons |
| survivor_calm_intensity | 0.25 | srv, FCVAR_CHEAT | survivors are not calm if their intensity level is above this point |
| survivor_calm_no_flashlight | 1 | srv, FCVAR_CHEAT | survivors are not calm if they have their flashlight on, to keep the weapon pointing along the flashlight beam |
| survivor_calm_recent_enemy_delay | 5 | srv, FCVAR_CHEAT | survivors are not calm for this many seconds after seeing an enemy |
| survivor_calm_weapon_delay | 5 | srv, FCVAR_CHEAT | survivors are not calm for this many seconds after firing |
| survivor_crawl_speed | 15 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Survivors - movement speed for crawl. generated |
| survivor_crouch_speed | 75 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Survivors - movement speed for crouch. generated |
| survivor_damage_speed_factor | 0.25f | srv, FCVAR_CHEAT | How much a Survivor is slowed when hit by an Infected |
| survivor_death_anims | 0 | srv, FCVAR_NONE | Survivors - controls death anims. generated |
| survivor_debug_active_area_set | 0 | srv, FCVAR_CHEAT | Survivors - toggles active area set (1 = on, 0 = off). generated |
| survivor_debug_in_combat | 0 | srv, FCVAR_CHEAT | Survivors - toggles in combat (1 = on, 0 = off). generated |
| survivor_debug_visibility | 0 | srv, FCVAR_CHEAT | Survivors - toggles visibility (1 = on, 0 = off). generated |
| survivor_drag_continuous_fire | 1 | srv, cl, FCVAR_REPLICATED | Survivors need to hold +attack2 to drag incapacitated survivors |
| survivor_drag_speed_multiplier | .5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Multiplier to speed when we are dragging somebody. |
| survivor_drag_type | 0 | srv, FCVAR_CHEAT | 0: no dragging, 1: short tug, 2: continuous drag |
| survivor_expressions | 1 | cl, FCVAR_NONE | Survivors - controls expressions. generated |
| survivor_expressions_anger | -1 | cl, FCVAR_NONE | Survivors - controls expressions anger. generated |
| survivor_expressions_fear | -1 | cl, FCVAR_NONE | Survivors - controls expressions fear. generated |
| survivor_ff_avoidance | 0 | srv, FCVAR_CHEAT | Survivors - controls ff avoidance. generated |
| survivor_ff_avoidance_pitch | 20 | srv, FCVAR_CHEAT | Survivors - controls ff avoidance pitch. generated |
| survivor_ff_avoidance_yaw | 10 | srv, FCVAR_CHEAT | Survivors - controls ff avoidance yaw. generated |
| survivor_ff_tolerance | 26 | srv, FCVAR_CHEAT | Survivors - controls ff tolerance. generated |
| survivor_fog_vocalize_percent | .23 | srv, FCVAR_CHEAT | The percent of the fog end distance that stops vocalizations. |
| survivor_friendly_fire_factor_easy | 0 | srv, FCVAR_CHEAT | Survivors - controls friendly fire factor easy. generated |
| survivor_friendly_fire_factor_expert | 0.5 | srv, FCVAR_CHEAT | Survivors - controls friendly fire factor expert. generated |
| survivor_friendly_fire_factor_hard | 0.3 | srv, FCVAR_CHEAT | Survivors - controls friendly fire factor hard. generated |
| survivor_friendly_fire_factor_normal | 0.1 | srv, FCVAR_CHEAT | Survivors - controls friendly fire factor normal. generated |
| survivor_fumes_walk_speed | 85 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Survivors - movement speed for fumes walk. generated |
| survivor_give_attract_timeout | 12 | srv, FCVAR_CHEAT | How long to try and attract a recipient for an item give before giving up |
| survivor_hanging_eye_height | 85 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Survivors - the height for hanging eye. generated |
| survivor_hanging_from_tongue_eye_height | 40 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Survivors - the height for hanging from tongue eye. generated |
| survivor_helping_hand_inhibit_duration | 1 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Survivors - how long it lasts for helping hand inhibit. generated |
| survivor_hitsound_interval_timer | 0.1 | srv, FCVAR_CHEAT | Survivors - controls hitsound interval timer. generated |
| survivor_incap_decay_rate | 3 | srv, cl, FCVAR_REPLICATED | Survivors - the rate for incap decay. generated |
| survivor_incap_health | 300 | srv, cl, FCVAR_REPLICATED | Survivors - health for incap. generated |
| survivor_incap_hopeless_decay_rate | 12 | srv, FCVAR_NONE | If all survivors are incapacitated, their health decays at this speed |
| survivor_incap_max_fall_damage | 200 | srv, FCVAR_NONE | Taking falling damage greater than this will kill survivors outright instead of incapacitating them |
| survivor_incap_tongued_decay_rate | 12 | srv, FCVAR_NONE | Survivors - the rate for incap tongued decay. generated |
| survivor_incapacitated_accuracy_penalty | 0.4 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Penalty given for shooting while incapacitated. |
| survivor_incapacitated_cycle_time | 0.3 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | New cycle time (RoF) used when incapacitated, overriding weapon. |
| survivor_incapacitated_dizzy_severity | 2.0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | From negative to positive this, how much bump we add to a incap'd player's mouse. |
| survivor_incapacitated_dizzy_timer | 2.5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | How often our incap'd dizzy-drift changes directions. |
| survivor_incapacitated_eye_height | 24 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Survivors - the height for incapacitated eye. generated |
| survivor_incapacitated_reload_multiplier | 1.25 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Multiplier to reload time when incapacitated. |
| survivor_incapacitated_roll | 20 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Survivors - controls incapacitated roll. generated |
| survivor_intensity_decay_threat_range | 750 | srv, FCVAR_CHEAT | Survivors - the effective range for intensity decay threat. generated |
| survivor_intensity_recent_enemy_duration | 5 | srv, FCVAR_CHEAT | Survivors - how long it lasts for intensity recent enemy. generated |
| survivor_it_duration | 20 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Survivors - how long it lasts for it. generated |
| survivor_it_fade_in_interval | 0.2 | cl, FCVAR_NONE | Survivors - the interval between occurrences for it fade in. generated |
| survivor_it_fade_out_interval | 2 | cl, FCVAR_NONE | Survivors - the interval between occurrences for it fade out. generated |
| survivor_knockdown_roll | -20 | srv, FCVAR_CHEAT | Survivors - controls knockdown roll. generated |
| survivor_lazy_active_set | 1 | srv, FCVAR_CHEAT | Survivors - controls lazy active set. generated |
| survivor_lean | 0 | srv, cl, FCVAR_REPLICATED | Survivors - controls lean. generated |
| survivor_ledge_grab_ground_check_time | 3.0 | srv, FCVAR_CHEAT | Survivors - the time for ledge grab ground check. generated |
| survivor_ledge_grab_health | 300 | srv, cl, FCVAR_REPLICATED | Survivors - health for ledge grab. generated |
| survivor_ledge_scales_health | 1 | srv, FCVAR_CHEAT | Survivors - health for ledge scales. generated |
| survivor_limit | 4 | srv, FCVAR_NOTIFY | Max # of survivors |
| survivor_limp_health | 40 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Survivors - health for limp. generated |
| survivor_limp_walk_speed | 85 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Survivors - movement speed for limp walk. generated |
| survivor_max_incapacitated_count | 2 | srv, FCVAR_CHEAT | How many times you can be incapacitated instead of killed between health kits. |
| survivor_max_lunge_stagger_distance | 30 | srv, FCVAR_CHEAT | Max distance a stationary, crouched survivor can stagger after being lunged. |
| survivor_max_lunge_stagger_speed | 220 | srv, FCVAR_CHEAT | Hunters lunging this fast stagger survivors with full power. |
| survivor_max_tongue_stagger_distance | 200 | srv, FCVAR_CHEAT | Survivors - the distance for max tongue stagger. generated |
| survivor_max_tongue_stagger_duration | 1.5 | srv, FCVAR_CHEAT | Survivors - how long it lasts for max tongue stagger. generated |
| survivor_max_tug_distance | 300 | srv, FCVAR_CHEAT | Survivors - the distance for max tug. generated |
| survivor_max_tug_duration | 1.5 | srv, FCVAR_CHEAT | Survivors - how long it lasts for max tug. generated |
| survivor_min_lunge_stagger_speed | 50 | srv, FCVAR_CHEAT | Hunters must be lunging this fast to stagger a survivor. |
| survivor_model_selection | -1 | srv, FCVAR_NONE | Survivors - controls model selection. generated |
| survivor_no_pounce_or_hang | 0 | srv, FCVAR_CHEAT | Survivors - toggles whether pounce or hang is disabled (1 = disabled, 0 = active). generated |
| survivor_pounce_victim_eye_height | 12 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Survivors - the height for pounce victim eye. generated |
| survivor_push | 0 | srv, FCVAR_CHEAT | Survivors - controls push. generated |
| survivor_respawn_with_guns | 1 | srv, FCVAR_NONE | 0: Just a pistol, 1: Downgrade of last primary weapon, 2: Last primary weapon. |
| survivor_revive_after_drag | 0 | srv, cl, FCVAR_REPLICATED | Standing still after dragging someone will start reviving him |
| survivor_revive_continuous_fire | 1 | srv, cl, FCVAR_REPLICATED | Players need to hold +attack to revive |
| survivor_revive_duration | 5 | srv, FCVAR_CHEAT | Survivors - how long it lasts for revive. generated |
| survivor_revive_health | 30 | srv, FCVAR_CHEAT | How much temp health you get revived with. |
| survivor_shove_teammates | 0 | srv, FCVAR_CHEAT | Survivors - controls shove teammates. generated |
| survivor_speed | 210 | srv, FCVAR_CHEAT | Survivors - movement speed. generated |
| survivor_speed_boost_factor | 1.2 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Speed boost from upgrade |
| survivor_sprint_multiplier | 1.5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Survivors - a scaling multiplier for sprint. generated |
| survivor_stun_immunity_duration | 0 | srv, FCVAR_CHEAT | Survivors - how long it lasts for stun immunity. generated |
| survivor_team_hit_pitch_max | 10 | srv, FCVAR_CHEAT | Survivors - the maximum value for team hit pitch. generated |
| survivor_team_hit_pitch_min | -10 | srv, FCVAR_CHEAT | Survivors - the minimum value for team hit pitch. generated |
| survivor_team_hit_yaw_max | 10 | srv, FCVAR_CHEAT | Survivors - the maximum value for team hit yaw. generated |
| survivor_team_hit_yaw_min | -10 | srv, FCVAR_CHEAT | Survivors - the minimum value for team hit yaw. generated |
| survivor_teammatefocus_enabled | 0 | srv, cl, FCVAR_REPLICATED | Enable or disable focusing on teammates via the use key |
| survivor_teammatefocus_speed | 10.0 | srv, cl, FCVAR_REPLICATED | Scalar speed for locking on a teammate in focus |
| survivor_teammatefocus_stickyness | 5 | srv, cl, FCVAR_REPLICATED | Amount the look controller must move before unlocking a teammate in focus |
| survivor_unstoppable_speed | 150 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Survivors - movement speed for unstoppable. generated |
| survivor_upgrade_reload_duration | 0.5 | srv, cl, FCVAR_REPLICATED | Upgraded survivors reload in this fraction of the base time. |
| survivor_vision_range | 1500 | srv, FCVAR_CHEAT | Survivors - the effective range for vision. generated |
| survivor_vision_range_obscured | 750 | srv, FCVAR_CHEAT | Survivors - controls vision range obscured. generated |
| sv__ragdoll_max_remove_per_frame | 1 | srv, FCVAR_NONE | Server - controls ragdoll max remove per frame. generated |
| sv_accelerate | 5 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_NOTIFY, FCVAR_REPLICATED | Server - controls accelerate. generated |
| sv_airaccelerate | 10 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_NOTIFY, FCVAR_REPLICATED | Server - controls airaccelerate. generated |
| sv_allow_lobby_connect_only | 1 | eng, FCVAR_NONE | If set, players may only join this server from matchmaking lobby, may not connect directly. |
| sv_allow_votes | 1 | srv, FCVAR_NONE | Allow voting? (Requires mod's support first.) |
| sv_allow_wait_command | 1 | eng, FCVAR_REPLICATED, FCVAR_RELEASE | Allow or disallow the wait command on clients connected to this server. |
| sv_allowdownload | 1 | eng, FCVAR_NONE | Allow clients to download files |
| sv_allowupload | 1 | eng, FCVAR_NONE | Allow clients to upload customizations files |
| sv_alltalk | 0 | srv, FCVAR_NOTIFY, FCVAR_RELEASE | Players can hear all other players' voice communication, no team restrictions |
| sv_alternateticks | 0 | srv, eng, cl, FCVAR_SPONLY | If set, server only simulates entities on even numbered ticks. |
| sv_always_full_flush | 0 | eng, FCVAR_CHEAT | Server - controls always full flush. generated |
| sv_anim_dumpstate | Command | srv, FCVAR_DEVELOPMENTONLY, FCVAR_GAMEDLL, FCVAR_CHEAT | Dump the animation state for all the player classes. |
| sv_autosave | 1 | srv, FCVAR_NONE | Set to 1 to autosave game on level transition. Does not affect autosave triggers. |
| sv_backspeed | 0.6 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | How much to slow down backwards motion |
| sv_banid_dev_enabled | 0 | eng, FCVAR_NONE | Server - toggles banid dev (1 = on, 0 = off). generated |
| sv_banid_enabled | 1 | eng, FCVAR_NONE | Whether server supports banid command |
| sv_benchmark_autovprofrecord | 0 | srv, FCVAR_NONE | If running a benchmark and this is set, it will record a vprof file over the duration of the benchmark with filename benchmark.vprof. |
| sv_benchmark_force_start | Command | srv, FCVAR_NONE | Force start the benchmark. This is only for debugging. It's better to set sv_benchmark to 1 and restart the level. |
| sv_benchmark_numticks | 3300 | srv, FCVAR_NONE | If > 0, then it only runs the benchmark for this # of ticks. |
| sv_bonus_challenge | 0 | srv, FCVAR_REPLICATED | Set to values other than 0 to select a bonus map challenge type. |
| sv_bounce | 0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_NOTIFY, FCVAR_REPLICATED | Bounce multiplier for when physically simulated objects collide with other objects. |
| sv_cacheencodedents | 1 | eng, FCVAR_NONE | If set to 1, does an optimization to prevent extra SendTable_Encode calls. |
| sv_cheats | 0 | eng, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_RELEASE | Allow cheats on server |
| sv_clearhinthistory | Command | srv, FCVAR_NONE | Clear memory of server side hints displayed to the player. |
| sv_client_cmdrate_difference | 20 | eng, FCVAR_REPLICATED | cl_cmdrate is moved to within sv_client_cmdrate_difference units of cl_updaterate before it is clamped between sv_mincmdrate and sv_maxcmdrate. |
| sv_client_max_interp_ratio | 5 | eng, FCVAR_REPLICATED | This can be used to limit the value of cl_interp_ratio for connected clients (only while they are connected). If sv_client_min_interp_ratio is -1, then this cvar has no effect. |
| sv_client_min_interp_ratio | 1 | eng, FCVAR_REPLICATED | This can be used to limit the value of cl_interp_ratio for connected clients (only while they are connected). -1 = let clients set cl_interp_ratio to anything any other value = set minimum value for cl_interp_ratio |
| sv_client_predict | -1 | eng, FCVAR_REPLICATED | This can be used to force the value of cl_predict for connected clients (only while they are connected). -1 = let clients set cl_predict to anything 0 = force cl_predict to 0 1 = force cl_predict to 1 |
| sv_clockcorrection_msecs | 60 | srv, FCVAR_NONE | The server tries to keep each player's m_nTickBase withing this many msecs of the server absolute tickcount |
| sv_consistency | 1 | eng, FCVAR_REPLICATED, FCVAR_RELEASE | Whether the server enforces file consistency for critical files |
| sv_contact | 2914772 | eng, FCVAR_NOTIFY, FCVAR_RELEASE | Contact email for server sysop |
| sv_crash | Command | srv, FCVAR_CHEAT | Causes a server crash for testing |
| sv_creationtickcheck | 1 | eng, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Do extended check for encoding of timestamps against tickcount |
| sv_cycle_latch_timer | 0.2 | srv, FCVAR_CHEAT | How often to transmit our cycle to the client for corrections. |
| sv_debug_entity | 13973954 | srv, FCVAR_NONE | Server - controls debug entity. generated |
| sv_debug_player_use | 0 | srv, cl, FCVAR_REPLICATED | Visualizes +use logic. Green cross=trace success, Red cross=trace too far, Green box=radius success |
| sv_debugmanualmode | 0 | eng, FCVAR_NONE | Make sure entities correctly report whether or not their network data has changed. |
| sv_debugtempentities | 0 | eng, FCVAR_NONE | Show temp entity bandwidth usage. |
| sv_deltaprint | 0 | eng, FCVAR_NONE | Print accumulated CalcDelta profiling data (only if sv_deltatime is on) |
| sv_deltatime | 0 | eng, FCVAR_NONE | Enable profiling of CalcDelta calls |
| sv_demo_entity_record_rate | 30 | srv, FCVAR_GAMEDLL, FCVAR_SPONLY, FCVAR_CHEAT | Set the server demo record rate for entities. |
| sv_disable_glow_faritems | 0 | srv, cl, FCVAR_REPLICATED | Disable glows around items that are too far away to pickup. |
| sv_disable_glow_survivors | 0 | srv, cl, FCVAR_REPLICATED | Disable glows around Survivors. |
| sv_disable_querycache | 0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED, FCVAR_CHEAT | debug - disable trace query cache |
| sv_doors_push_players | 0 | srv, FCVAR_CHEAT | If true, a door will push players out of the way as it opens and closes. |
| sv_downloadurl | 2914772 | eng, FCVAR_REPLICATED, FCVAR_RELEASE | Location from which clients can download missing files |
| sv_dumpstringtables | 0 | eng, FCVAR_CHEAT | Server - controls dumpstringtables. generated |
| sv_enableoldqueries | 0 | eng, FCVAR_NONE | Enable support for old style (HL1) server queries |
| sv_extra_client_connect_time | 15.0 | eng, FCVAR_NONE | Seconds after client connect during which extra frames are buffered to prevent non-delta'd update |
| sv_fallen_survivor_health_multiplier | 20.0 | srv, FCVAR_CHEAT | Server - a scaling multiplier for fallen survivor health. generated |
| sv_filterban | 1 | eng, FCVAR_NONE | Set packet filtering by IP mode |
| sv_findsoundname | Command | srv, FCVAR_DEVELOPMENTONLY | Find sound names which reference the specified wave files. |
| sv_footstepinterval | 0.22 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Server - controls footstepinterval. generated |
| sv_footsteps | 1 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_NOTIFY, FCVAR_REPLICATED | Play footstep sound for players |
| sv_force_time_of_day | -1 | srv, FCVAR_CHEAT | 0 - midnight, 3 - afternoon |
| sv_force_transmit_ents | 0 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Will transmit all entities to client, regardless of PVS conditions (will still skip based on transmit flags, however). |
| sv_forcepreload | 0 | eng, FCVAR_ARCHIVE | Force server side preloading. |
| sv_friction | 4 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_NOTIFY, FCVAR_REPLICATED | World friction. |
| sv_gameinstructor_disable | 0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Force all clients to disable their game instructors. |
| sv_gametypes | 13973954 | srv, FCVAR_RELEASE | Allowable game types, usually set on server launch command line. |
| sv_glowenable | 1 | cl, FCVAR_REPLICATED | Turns on and off the terror glow highlight effects |
| sv_gravity | 800 | srv, cl, FCVAR_NOTIFY, FCVAR_REPLICATED | World gravity. |
| sv_healing_gnome_replenish_rate | 1.5 | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Server - the rate for healing gnome replenish. generated |
| sv_hibernate_ms | 20 | eng, FCVAR_NONE | # of milliseconds to sleep per frame while hibernating |
| sv_hibernate_ms_vgui | 20 | eng, FCVAR_NONE | # of milliseconds to sleep per frame while hibernating but running the vgui dedicated server frontend |
| sv_hibernate_postgame_delay | 5 | eng, FCVAR_NONE | # of seconds to wait after final client leaves before hibernating. |
| sv_hibernate_when_empty | 1 | srv, eng, FCVAR_NONE | Puts the server into extremely low CPU usage mode when no clients connected |
| sv_hosting_lobby | 0 | eng, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Server - controls hosting lobby. generated |
| sv_infected_ceda_vomitjar_probability | 0.1 | srv, FCVAR_CHEAT | Server - controls infected ceda vomitjar probability. generated |
| sv_infected_police_tonfa_probability | 0.03 | srv, FCVAR_CHEAT | Server - controls infected police tonfa probability. generated |
| sv_infected_riot_control_tonfa_probability | 0.15 | srv, FCVAR_CHEAT | Server - controls infected riot control tonfa probability. generated |
| sv_infected_scale_max | 1 | srv, FCVAR_NONE | Server - the maximum value for infected scale. generated |
| sv_infected_scale_min | 1 | srv, FCVAR_NONE | Server - the minimum value for infected scale. generated |
| sv_infinite_ammo | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Player's active weapon will never run out of ammo |
| sv_infinite_primary_ammo | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Player's primary weapon will never run out of ammo |
| sv_instancebaselines | 1 | eng, FCVAR_DEVELOPMENTONLY | Enable instanced baselines. Saves network overhead. |
| sv_lagcompensationforcerestore | 1 | srv, FCVAR_CHEAT | Don't test validity of a lag comp restore, just do it. |
| sv_lagflushbonecache | 1 | srv, FCVAR_DEVELOPMENTONLY | Flushes entity bone cache on lag compensation |
| sv_lagpushticks | 0 | srv, FCVAR_DEVELOPMENTONLY | Push computed lag compensation amount by this many ticks. |
| sv_lan | 0 | eng, FCVAR_NONE | Server is a lan server ( no heartbeat, no authentication, no non-class C addresses ) |
| sv_log_onefile | 0 | eng, FCVAR_ARCHIVE | Log server information to only one file. |
| sv_logbans | 0 | eng, FCVAR_ARCHIVE | Log server bans in the server logs. |
| sv_logblocks | 0 | eng, FCVAR_NONE | If true when log when a query is blocked (can cause very large log files) |
| sv_logblocks_summary | 1 | eng, FCVAR_NONE | If true, log once when a query was blocked over the previous window |
| sv_logdownloadlist | 0 | eng, FCVAR_NONE | Server - controls logdownloadlist. generated |
| sv_logecho | 1 | eng, FCVAR_ARCHIVE | Echo log information to the console. |
| sv_logfile | 1 | eng, FCVAR_ARCHIVE | Log server information in the log file. |
| sv_logflush | 0 | eng, FCVAR_ARCHIVE | Flush the log file to disk on each write (slow). |
| sv_logsdir | logs | eng, FCVAR_ARCHIVE | Folder in the game directory where server logs will be stored. |
| sv_massreport | 0 | srv, FCVAR_NONE | Server - controls massreport. generated |
| sv_master_legacy_mode | 0 | eng, FCVAR_NONE | Use (outside-of-Steam) code to communicate with master servers. |
| sv_master_share_game_socket | 1 | eng, FCVAR_NONE | Use the game's socket to communicate to the master server. If this is 0, then it will create a socket on -steamport + 1 to communicate to the master server on. |
| sv_max_queries_sec | 3.0 | eng, FCVAR_NONE | Maximum queries per second to respond to from a single IP address. |
| sv_max_queries_sec_global | 60 | eng, FCVAR_NONE | Maximum queries per second to respond to from anywhere. |
| sv_max_queries_window | 15 | eng, FCVAR_NONE | Window over which to average queries per second averages. |
| sv_max_usercmd_future_ticks | 8 | srv, FCVAR_NONE | Prevents clients from running usercmds too far in the future. Prevents speed hacks. |
| sv_maxclientframes | 128 | eng, FCVAR_NONE | Server - controls maxclientframes. generated |
| sv_maxcmdrate | 40 | eng, FCVAR_REPLICATED, FCVAR_RELEASE | (If sv_mincmdrate is > 0), this sets the maximum value for cl_cmdrate. |
| sv_maxrate | 0 | eng, FCVAR_REPLICATED, FCVAR_RELEASE | Max bandwidth rate allowed on server, 0 == unlimited |
| sv_maxreplay | 0 | eng, FCVAR_NONE | Maximum replay time in seconds |
| sv_maxroutable | 1200 | eng, FCVAR_NONE | Server upper bound on net_maxroutable that a client can use. |
| sv_maxspeed | 320 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_NOTIFY, FCVAR_REPLICATED | Server - controls maxspeed. generated |
| sv_maxunlag | 1.0 | srv, FCVAR_DEVELOPMENTONLY | Maximum lag compensation in seconds |
| sv_maxupdaterate | 60 | eng, FCVAR_REPLICATED | Maximum updates per second that the server will allow |
| sv_maxvelocity | 3500 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Maximum speed any ballistically moving object is allowed to attain per axis. |
| sv_memlimit | 0 | eng, FCVAR_CHEAT | If set, whenever a game ends, if the total memory used by the server is greater than this # of megabytes, the server will exit. |
| sv_mincmdrate | 0 | eng, FCVAR_REPLICATED, FCVAR_RELEASE | This sets the minimum value for cl_cmdrate. 0 == unlimited. |
| sv_minrate | 5000 | eng, FCVAR_REPLICATED, FCVAR_RELEASE | Min bandwidth rate allowed on server, 0 == unlimited |
| sv_minupdaterate | 10 | eng, FCVAR_REPLICATED | Minimum updates per second that the server will allow |
| sv_multiplayer_maxtempentities | 32 | eng, FCVAR_NONE | Server - controls multiplayer maxtempentities. generated |
| sv_multiplayer_sounds | 20 | eng, FCVAR_NONE | Server - controls multiplayer sounds. generated |
| sv_music_debug | 0 | srv, FCVAR_NONE | Server - toggles music (1 = on, 0 = off). generated |
| sv_netvisdist | 10000 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Test networking visibility distance |
| sv_new_delta_bits | 1 | eng, FCVAR_NONE | Server - controls new delta bits. generated |
| sv_no_navmesh | 0 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Block loading of the navmesh. Unplayable, only used for memory sampling. |
| sv_noclipaccelerate | 5 | srv, cl, FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED | Server - controls noclipaccelerate. generated |
| sv_noclipduringpause | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | If cheats are enabled, then you can noclip with the game paused (for doing screenshots, etc.). |
| sv_noclipfriction | 4 | srv, cl, FCVAR_NOTIFY, FCVAR_REPLICATED | Friction during noclip move. |
| sv_noclipspeed | 5 | srv, cl, FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED | Server - controls noclipspeed. generated |
| sv_optimizedmovement | 1 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Server - controls optimizedmovement. generated |
| sv_parallel_packentities | 1 | eng, FCVAR_NONE | Server - controls parallel packentities. generated |
| sv_parallel_sendsnapshot | 1 | eng, FCVAR_NONE | Server - controls parallel sendsnapshot. generated |
| sv_password | 2914772 | eng, FCVAR_PROTECTED, FCVAR_NOTIFY, FCVAR_DONTRECORD, FCVAR_RELEASE | Server password for entry into multiplayer games |
| sv_pausable | 0 | eng, FCVAR_NONE | Is the server pausable. |
| sv_pausable_dev | 1 | eng, FCVAR_DEVELOPMENTONLY | Whether listen server is pausable when running -dev and playing solo against bots |
| sv_pausable_dev_ds | 0 | eng, FCVAR_DEVELOPMENTONLY | Whether dedicated server is pausable when running -dev and playing solo against bots |
| sv_permawipe | 0 | srv, FCVAR_CHEAT | If set, the campaign will restart fully if the Survivors die. |
| sv_phys2_stats | Command | srv, FCVAR_CHEAT | Dumps server physics stats |
| sv_play_music | Command | srv, FCVAR_CHEAT | Play some music through the music engine |
| sv_player_max_separation_force | 500 | srv, FCVAR_DEVELOPMENTONLY | Server - the applied force for player max separation. generated |
| sv_player_stuck_tolerance | 10 | srv, FCVAR_CHEAT | Server - controls player stuck tolerance. generated |
| sv_playerperfhistorycount | 20 | srv, FCVAR_NONE | Number of samples to maintain in player perf history |
| sv_precacheinfo | Command | eng, FCVAR_NONE | Show precache info. |
| sv_prop_door_max_close_attempts | 8 | srv, FCVAR_CHEAT | Number of times blocked doors will try to close before becoming non-solid and forcing a close. |
| sv_pure | Command | eng, FCVAR_NONE | Show user data. |
| sv_pure_kick_clients | 1 | eng, FCVAR_NONE | If set to 1, the server will kick clients with mismatching files. Otherwise, it will issue a warning to the client. |
| sv_pure_trace | 0 | eng, FCVAR_NONE | If set to 1, the server will print a message whenever a client is verifying a CRC for a file. |
| sv_pushaway_clientside | 0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Clientside physics push away (0=off, 1=only localplayer, 1=all players) |
| sv_pushaway_clientside_size | 15 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Minimum size of pushback objects |
| sv_pushaway_force | 300000 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | How hard physics objects are pushed away from the players on the server. |
| sv_pushaway_max_force | 2000 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Maximum amount of force applied to physics objects by players. |
| sv_pushaway_max_player_force | 10000 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED, FCVAR_CHEAT | Maximum of how hard the player is pushed away from physics objects. |
| sv_pushaway_min_force | 500 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Minimum amount of force applied to physics objects by players. |
| sv_pushaway_min_player_speed | 75 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | If a player is moving slower than this, don't push away physics objects (enables ducking behind things). |
| sv_pushaway_player_force | 200000 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED, FCVAR_CHEAT | How hard the player is pushed away from physics objects (falls off with inverse square of distance). |
| sv_pvsskipanimation | 1 | srv, FCVAR_ARCHIVE | Skips SetupBones when npc's are outside the PVS |
| sv_pz_endgame_vote_period | 12 | srv, FCVAR_NONE | How long players get to vote to play again in a game with player controlled zombies. |
| sv_pz_endgame_vote_post_period | 5 | srv, FCVAR_NONE | Post period after end game vote. |
| sv_querycache_stats | Command | srv, FCVAR_NONE | Display status of the query cache (client only) |
| sv_quota_stringcmdspersecond | 1024 | eng, FCVAR_NONE | How many string commands per second clients are allowed to submit, 0 to disallow all string commands |
| sv_ragdoll_maxcount | 75 | srv, FCVAR_DEVELOPMENTONLY | Clients will only show this many ragdolls overall |
| sv_ragdoll_maxcount_boss | 3 | srv, FCVAR_DEVELOPMENTONLY | Clients will only show this many boss ragdolls |
| sv_ragdoll_maxcount_generic | 45 | srv, FCVAR_DEVELOPMENTONLY | Clients will only show this many generic infected ragdolls |
| sv_ragdoll_maxcount_gib | 30 | srv, FCVAR_DEVELOPMENTONLY | Clients will only show this many gib ragdolls |
| sv_ragdoll_maxcount_special | 9 | srv, FCVAR_DEVELOPMENTONLY | Clients will only show this many special ragdolls |
| sv_ragdoll_maxcount_survivor | 3 | srv, FCVAR_DEVELOPMENTONLY | Clients will only show this many survivor ragdolls |
| sv_ragdoll_version | 1 | srv, FCVAR_NONE | Server - controls ragdoll version. generated |
| sv_rcon_banpenalty | 0 | eng, FCVAR_NONE | Number of minutes to ban users who fail rcon authentication |
| sv_rcon_log | 1 | eng, FCVAR_NONE | Enable/disable rcon logging. |
| sv_rcon_maxfailures | 10 | eng, FCVAR_NONE | Max number of times a user can fail rcon authentication before being banned |
| sv_rcon_minfailures | 5 | eng, FCVAR_NONE | Number of times a user can fail rcon authentication in sv_rcon_minfailuretime before being banned |
| sv_rcon_minfailuretime | 30 | eng, FCVAR_NONE | Number of seconds to track failed rcon authentications |
| sv_regeneration_force_on | 0 | srv, FCVAR_CHEAT | Cheat to test regenerative health systems |
| sv_regeneration_wait_time | 1.0 | srv, FCVAR_REPLICATED | Server - the time for regeneration wait. generated |
| sv_region | -1 | eng, FCVAR_NONE | The region of the world to report this server in. |
| sv_rescue_disabled | 0 | srv, FCVAR_NONE | If set to 1, dead survivors will never be rescue-able. |
| sv_reservation_grace | 5 | eng, FCVAR_NONE | Time in seconds given for a lobby reservation. |
| sv_reservation_timeout | 120 | eng, FCVAR_NONE | Time in seconds before lobby reservation expires. |
| sv_rollangle | 0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_NOTIFY, FCVAR_REPLICATED | Max view roll angle |
| sv_rollspeed | 200 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_NOTIFY, FCVAR_REPLICATED | Server - controls rollspeed. generated |
| sv_runcmds | 1 | srv, FCVAR_NONE | Server - controls runcmds. generated |
| sv_script_think_interval | 0.1 | srv, FCVAR_NONE | Server - the interval between occurrences for script think. generated |
| sv_search_key | 2914772 | eng, FCVAR_NONE | When searching for a dedicated server from lobby, restrict search to only dedicated servers having the same sv_search_key. |
| sv_search_team_key | public | mm, FCVAR_RELEASE | When initiating team search, set this key to match with known opponents team |
| sv_sendtables | 0 | eng, FCVAR_DEVELOPMENTONLY | Force full sendtable sending path. |
| sv_show_whitelist_msg | 0 | eng, FCVAR_HIDDEN | Server - toggles whitelist msg (1 = on, 0 = off). generated |
| sv_showanimstate | -1 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Show the (server) animation state for the specified entity (-1 for none). |
| sv_showanimstate_activities | 1 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Show activities in the (server) animation state display. |
| sv_showanimstate_log | 0 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | 1 to output sv_showanimstate to Msg(). 2 to store in AnimStateServer.log. 3 for both. |
| sv_showdamage | 0 | srv, cl, FCVAR_REPLICATED | Shows base damage below what sv_showimpacts would show, and if a player was hit he'll show the damage he took above it (as healthdamage (armorabsorbed)). 1 = show hits. 2 = show hits and misses |
| sv_showdebugtracers | 0 | srv, cl, FCVAR_REPLICATED | 1: Shows a line following bullet path. Blue on client, red on server. (They should always match.) 2:Show autoaim candidates. |
| sv_showfootsteps | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Shows client (red) and server (green) footsteps (1=client-only, 2=server-only, 3=both) |
| sv_showhitboxes | -1 | srv, FCVAR_CHEAT | Send server-side hitboxes for specified entity to client (NOTE: this uses lots of bandwidth, use on listen server only). |
| sv_showhitboxes_cursor | Command | srv, FCVAR_CHEAT | Show the hitboxes of the pointed-at entity |
| sv_showimpacts | 0 | srv, cl, FCVAR_REPLICATED | Shows client (red) and server (blue) bullet impact point (1=both, 2=client-only, 3=server-only) |
| sv_showladders | 0 | srv, FCVAR_NONE | Show bbox and dismount points for all ladders (must be set before level load.) |
| sv_showlagcompensation | 0 | srv, FCVAR_CHEAT | Show lag compensated hitboxes whenever a player is lag compensated. |
| sv_showonlyhitbox | -1 | srv, FCVAR_CHEAT | Server - controls showonlyhitbox. generated |
| sv_showplayerhitboxes | 0 | srv, cl, FCVAR_REPLICATED | Show lag compensated hitboxes for the specified player index whenever a player fires. |
| sv_showprecachedsounds | 0 | eng, FCVAR_DEVELOPMENTONLY | Enumerate all sounds being precached (with index). |
| sv_showtags | Command | eng, FCVAR_NONE | Describe current gametags. |
| sv_shutdown | Command | eng, FCVAR_NONE | Sets the server to shutdown when all games have completed |
| sv_skyname | sky_urb01 | srv, cl, FCVAR_ARCHIVE, FCVAR_REPLICATED | Current name of the skybox texture |
| sv_sound_discardextraunreliable | 1 | eng, FCVAR_NONE | Server - controls sound discardextraunreliable. generated |
| sv_soundemitter_filecheck | Command | srv, FCVAR_DEVELOPMENTONLY | Report missing wave files for sounds and game_sounds files. |
| sv_soundemitter_flush | Command | srv, FCVAR_DEVELOPMENTONLY | Flushes the sounds.txt system (server only) |
| sv_soundemitter_reload | Command | srv, FCVAR_NONE | Flushes the sounds.txt system |
| sv_soundemitter_spew | Command | srv, FCVAR_DEVELOPMENTONLY | Print details about a sound. |
| sv_soundemitter_trace | -1 | srv, cl, FCVAR_REPLICATED | Show all EmitSound calls including their symbolic name and the actual wave file they resolved to. (-1 = for nobody, 0 = for everybody, n = for one entity) |
| sv_soundscape_printdebuginfo | Command | srv, FCVAR_CHEAT | print soundscapes |
| sv_specaccelerate | 5 | srv, cl, FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED | Server - controls specaccelerate. generated |
| sv_specnoclip | 1 | srv, cl, FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED | Server - controls specnoclip. generated |
| sv_specspeed | 3 | srv, cl, FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED | Server - controls specspeed. generated |
| sv_spectatoridletime | 3 | srv, FCVAR_CHEAT | Server - controls spectatoridletime. generated |
| sv_stats | 1 | eng, FCVAR_NONE | Collect CPU usage stats |
| sv_steamgroup | 2914772 | eng, FCVAR_NOTIFY, FCVAR_RELEASE | The ID of the steam group that this server belongs to. You can find your group's ID on the admin profile page in the steam community. |
| sv_steamgroup_exclusive | 0 | eng, FCVAR_NONE | If set, only members of Steam group will be able to join the server when it's empty, public people will be able to join the server only if it has players. |
| sv_stepsize | 18 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_NOTIFY, FCVAR_REPLICATED | Server - controls stepsize. generated |
| sv_stickysprint_default | 0 | cl, FCVAR_NONE | Server - controls stickysprint default. generated |
| sv_stop_music | Command | srv, FCVAR_CHEAT | Stop some music through the music engine |
| sv_stopspeed | 75 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_NOTIFY, FCVAR_REPLICATED | Minimum stopping speed when on ground. |
| sv_stressbots | 0 | eng, FCVAR_DEVELOPMENTONLY | If set to 1, the server calculates data and fills packets to bots. Used for perf testing. |
| sv_strict_notarget | 0 | srv, FCVAR_NONE | If set, notarget will cause entities to never think they are in the pvs |
| sv_suppress_viewpunch | 0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED, FCVAR_CHEAT | Server - controls suppress viewpunch. generated |
| sv_sync_anims_spawn | 0 | srv, FCVAR_CHEAT | Server - controls sync anims spawn. generated |
| sv_sync_client_updates | 0 | eng, FCVAR_NONE | (Only used when hosting xbox games). Send clients updates at the same time. This saves CPU because the server will encode and calc deltas on less frames. |
| sv_tags | 2914772 | eng, FCVAR_NOTIFY, FCVAR_RELEASE | Server tags. Used to provide extra information to clients when they're browsing for servers. Separate tags with a comma. |
| sv_tankpropfade | 1 | srv, FCVAR_CHEAT | Server - controls tankpropfade. generated |
| sv_teststepsimulation | 1 | srv, FCVAR_NONE | Server - controls teststepsimulation. generated |
| sv_thinktimecheck | 0 | srv, FCVAR_NONE | Check for thinktimes all on same timestamp. |
| sv_threaded_init | 0 | srv, FCVAR_NONE | Server - controls threaded init. generated |
| sv_timeout | 65 | eng, FCVAR_NONE | After this many seconds without a message from a client, the client is dropped |
| sv_tracereffects_limit_general | 15 | srv, cl, FCVAR_REPLICATED | Limits the number of visible tracers per frame |
| sv_turbophysics | 1 | srv, cl, FCVAR_REPLICATED | Turns on turbo physics |
| sv_turbophysics_shadow | 0 | srv, FCVAR_CHEAT | players have physics shadows even when sv_turbophysics is 1 |
| sv_unlag | 1 | srv, FCVAR_DEVELOPMENTONLY | Enables player lag compensation |
| sv_unlag_debug | 0 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_GAMEDLL | Server - toggles unlag (1 = on, 0 = off). generated |
| sv_unlag_fixstuck | 0 | srv, FCVAR_DEVELOPMENTONLY | Disallow backtracking a player for lag compensation if it will cause them to become stuck |
| sv_unlockedchapters | 1 | srv, FCVAR_ARCHIVE | Server - controls unlockedchapters. generated |
| sv_useexplicitdelete | 1 | eng, FCVAR_DEVELOPMENTONLY | Explicitly delete dormant client entities caused by AllowImmediateReuse(). |
| sv_vehicle_autoaim_scale | 8 | srv, FCVAR_NONE | Server - a scaling multiplier for vehicle autoaim. generated |
| sv_visiblemaxplayers | -1 | eng, FCVAR_NONE | Overrides the max players reported to prospective clients |
| sv_voicecodec | vaudio_speex | eng, FCVAR_NONE | Specifies which voice codec DLL to use in a game. Set to the name of the DLL without the extension. |
| sv_voiceenable | 1 | eng, FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_RELEASE | Server - controls voiceenable. generated |
| sv_vote_command_delay | 2 | srv, FCVAR_DEVELOPMENTONLY | How long after a vote passes until the action happens |
| sv_vote_creation_timer | 180 | srv, FCVAR_REPLICATED, FCVAR_CHEAT | How often someone can individually call a vote. |
| sv_vote_failure_timer | 0 | srv, FCVAR_DEVELOPMENTONLY | A vote that fails cannot be re-submitted for this long |
| sv_vote_issue_change_difficulty_allowed | 1 | srv, FCVAR_NONE | Can people hold votes to change the difficulty? |
| sv_vote_issue_change_map_later_allowed | 1 | srv, FCVAR_NONE | Can people hold votes to change the map after this round? |
| sv_vote_issue_change_map_now_allowed | 1 | srv, FCVAR_NONE | Can people hold votes to immediately change the map? |
| sv_vote_issue_change_mission_allowed | 1 | srv, FCVAR_NONE | Can people hold votes to change missions? |
| sv_vote_issue_kick_allowed | 1 | srv, FCVAR_NONE | Can people hold votes to kick players from the server? |
| sv_vote_issue_restart_game_allowed | 1 | srv, FCVAR_NONE | Can people hold votes to restart the game? |
| sv_vote_kick_ban_duration | 5 | srv, FCVAR_NONE | How long should a kick vote ban someone from the server? (in minutes) |
| sv_vote_plr_map_limit | 3 | srv, FCVAR_REPLICATED, FCVAR_CHEAT | Number of failed votes a user can call per map |
| sv_vote_show_caller | 1 | srv, FCVAR_REPLICATED, FCVAR_CHEAT | Show the name of the person that called the vote? (1: Yes, 0: No) |
| sv_vote_timer_duration | 15 | srv, FCVAR_DEVELOPMENTONLY | How long to allow voting on an issue |
| sv_wateraccelerate | 10 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_NOTIFY, FCVAR_REPLICATED | Server - controls wateraccelerate. generated |
| sv_waterdist | 12 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Vertical view fixup when eyes are near water plane. |
| sv_waterfriction | 1 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_NOTIFY, FCVAR_REPLICATED | Server - controls waterfriction. generated |
| sv_zombie_touch_trigger_delay | 0.5 | srv, FCVAR_CHEAT | Time between trigger tests for infected. This is throttled for perf reasons. |
| sv_zoo_model_filter | 13973954 | srv, FCVAR_DEVELOPMENTONLY | Only models matching the substring will be displayed |
| sv_zoo_spacing | 64 | srv, FCVAR_DEVELOPMENTONLY | How much space between models in a row |
| sv_zoo_spacing_rows | 192 | srv, FCVAR_DEVELOPMENTONLY | How much space between subsequent rows |
| sv_zoo_spacing_wrap | 80 | srv, FCVAR_DEVELOPMENTONLY | How much space between wrapped rows |
| sv_zoo_tint_clr | 153 153 153 255 | srv, FCVAR_DEVELOPMENTONLY | Tint color to force on all model variations (needs sv_zoo_tint_loop 0) |
| sv_zoo_tint_loop | 1 | srv, FCVAR_DEVELOPMENTONLY | 1: Tint colors will loop across model variations in a row, 0: will use sv_zoo_tint_clr |
| sv_zoo_wrap_skin | 1 | srv, FCVAR_DEVELOPMENTONLY | Whether model rows wrap when changing skins |
| sys_minidumpexpandedspew | 1 | eng, FCVAR_NONE | none |
| sys_minidumpspewlines | 500 | eng, FCVAR_NONE | Lines of crash dump console spew to keep. |
| tank_attack_range | 50 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Distance from Survivor that tank triggers own swing. |
| tank_auto_swing | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Tank - controls auto swing. generated |
| tank_burn_duration | 75 | srv, FCVAR_CHEAT | Number of seconds a burning Tank takes to die in easy, normal, versus and survival |
| tank_burn_duration_expert | 85 | srv, FCVAR_CHEAT | Number of seconds a burning Tank takes to die in expert |
| tank_burn_duration_hard | 80 | srv, FCVAR_CHEAT | Number of seconds a burning Tank takes to die in hard |
| tank_fist_radius | 15 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Tank - the effect radius for fist. generated |
| tank_ground_pound_duration | 1.5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Tank - how long it lasts for ground pound. generated |
| tank_ground_pound_reveal_distance | 500 | srv, FCVAR_CHEAT | Tank - the distance for ground pound reveal. generated |
| tank_pz_forward | -0.5 | srv, cl, FCVAR_REPLICATED | Tank - controls player Infected forward. generated |
| tank_raffle_debug | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Fill the tank raffle with dummy values for debugging |
| tank_rock_overhead_percent | 100 | srv, FCVAR_NONE | Percent of time the tank throws overhand (0-100) |
| tank_run_spawn_delay | 15 | srv, FCVAR_CHEAT | Tank - the delay before it happens for run spawn. generated |
| tank_stasis_time_suicide | 30 | srv, FCVAR_CHEAT | Tank - controls stasis time suicide. generated |
| tank_stuck_failsafe | 1 | srv, FCVAR_CHEAT | Tank - controls stuck failsafe. generated |
| tank_stuck_time_choose_new_target | 2 | srv, FCVAR_CHEAT | Tank - controls stuck time choose new target. generated |
| tank_stuck_time_suicide | 10 | srv, FCVAR_CHEAT | Tank - controls stuck time suicide. generated |
| tank_stuck_visibility_tolerance_choose_new_target | 5 | srv, FCVAR_CHEAT | Tank - controls stuck visibility tolerance choose new target. generated |
| tank_stuck_visibility_tolerance_suicide | 15 | srv, FCVAR_CHEAT | Tank - controls stuck visibility tolerance suicide. generated |
| tank_swing_arc | 180 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Tank - controls swing arc. generated |
| tank_swing_duration | 0.2 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Duration of the actual swing |
| tank_swing_fast_interval | 0.6 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Interval between tank swings when he is clearing zombies out of his path |
| tank_swing_interval | 1.5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Interval between tank swings |
| tank_swing_miss_interval | 1.0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Interval between tank swings after a miss |
| tank_swing_physics_prop_force | 4.0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Multiplier for tank hitting a phys prop. |
| tank_swing_range | 56 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Range of the actual swing |
| tank_swing_yaw | 80 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Tank - controls swing yaw. generated |
| tank_throw_aim_error | 100 | srv, FCVAR_CHEAT | Margin of error for Easy mode Tank rock throws |
| tank_throw_allow_range | 250 | srv, FCVAR_CHEAT | How far away our victim must be before we'll try to throw debris at them |
| tank_throw_lead_time_factor | 0.5 | srv, FCVAR_CHEAT | How much to lead a moving target |
| tank_throw_loft_rate | .01 | srv, FCVAR_CHEAT | Beyond no-loft range, Tank adds this angle/distance when throwing |
| tank_throw_max_loft_angle | 30 | srv, FCVAR_CHEAT | Maximum loft angle for Tank throw angle adjustment |
| tank_throw_min_interval | 8 | srv, FCVAR_CHEAT | Minimum interval between Tank rock throws |
| tank_visibility_tolerance_suicide | 60 | srv, FCVAR_CHEAT | Tank - controls visibility tolerance suicide. generated |
| tank_windup_time | .5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Time from intent to swing that swing actually happens. |
| target_scan_use_query_cache | 1 | srv, FCVAR_NONE | toggles target scan query cache (1 = on, 0 = off). generated |
| tauntfrequency | 1 | srv, FCVAR_NOTIFY | none |
| teamwork_event_display_time | 8.0 | cl, FCVAR_NONE | the time for event display. generated |
| teamwork_event_fade_in_time | 0.25 | cl, FCVAR_NONE | the time for event fade in. generated |
| teamwork_event_fade_out_time | 2.0 | cl, FCVAR_NONE | the time for event fade out. generated |
| teamwork_event_min_interval | 3.0 | cl, FCVAR_NONE | the interval between occurrences for event min. generated |
| telemetry_demoend | 0 | eng, FCVAR_NONE | When playing demo, stop telemetry on tick # |
| telemetry_demostart | 0 | eng, FCVAR_NONE | When playing demo, start telemetry on tick # |
| telemetry_filtervalue | 500 | eng, FCVAR_NONE | Set Telemetry ZoneFilterVal (MicroSeconds) |
| telemetry_framecount | 0 | eng, FCVAR_NONE | Set Telemetry count of frames to capture |
| telemetry_level | 0 | eng, FCVAR_NONE | Set Telemetry profile level: 0 being off. Hight bit set for mask: 0x8####### |
| telemetry_pause | 0 | eng, FCVAR_NONE | Pause Telemetry |
| telemetry_resume | 0 | eng, FCVAR_NONE | Resume Telemetry |
| telemetry_server | localhost | eng, FCVAR_NONE | Set Telemetry server |
| template_debug | 0 | srv, FCVAR_NONE | toggles template (1 = on, 0 = off). generated |
| terror_ammo_multiplier | 2 | srv, FCVAR_CHEAT | a scaling multiplier for ammo. generated |
| terror_gamerules | CTerrorGameRulesProxy | cl, FCVAR_CLIENTDLL, FCVAR_PROTECTED, FCVAR_USERINFO, FCVAR_PRINTABLEONLY | none |
| terror_reload_team_display | Command | cl, FCVAR_DEVELOPMENTONLY | Reload team display |
| terror_test_hud_glow | Command | cl, FCVAR_DEVELOPMENTONLY | Tests hud glow |
| Test_CreateEntity | Command | srv, FCVAR_CHEAT | Creates a server entity by classname using CreateEntityByName and prints an error if creation fails. generated |
| test_dispatcheffect | Command | srv, FCVAR_CHEAT | Test a clientside dispatch effect. Usage: test_dispatcheffect <effect name> <distance away> <flags> <magnitude> <scale> Defaults are: <distance 1024> <flags 0> <magnitude 0> <scale 0> |
| Test_EHandle | Command | srv, FCVAR_CHEAT | Tests entity handle (EHANDLE) round-trip fidelity by creating handle_test and handle_dummy entities, linking them, and toggling their visibility to verify network transmission; run once to create, again to transmit. generated |
| test_entity_blocker | Command | srv, FCVAR_CHEAT | Test command that drops an entity blocker out in front of the player. |
| test_freezeframe | Command | cl, FCVAR_CHEAT | Test the freeze frame code. |
| Test_InitRandomEntitySpawner | Command | srv, FCVAR_CHEAT | Initialises the random entity stress-spawner by collecting all registered stress-entity types and allocating a slot array of the specified size. generated |
| Test_Loop | Command | eng, FCVAR_NONE | Test_Loop <loop name> - loop back to the specified loop start point unconditionally. |
| Test_LoopCount | Command | eng, FCVAR_NONE | Test_LoopCount <loop name> <count> - loop back to the specified loop start point the specified # of times. |
| Test_LoopForNumSeconds | Command | eng, FCVAR_NONE | Test_LoopForNumSeconds <loop name> <time> - loop back to the specified start point for the specified # of seconds. |
| test_outtro_pzendgame | Command | srv, FCVAR_CHEAT | Triggers the 'PZEndGame' output on the env_outtro_stats entity, creating one if it does not exist, to test the end-game outro sequence. generated |
| test_outtro_stats | Command | srv, FCVAR_CHEAT | Triggers the 'RollStatsCrawl' output on the env_outtro_stats entity to test the stat-crawl outro sequence; does nothing if the entity does not exist. generated |
| test_point | Command | srv, FCVAR_NONE | Checks whether a given world coordinate is inside the playable area of the current map and prints the result to the developer console. generated |
| Test_ProxyToggle_EnableProxy | Command | srv, FCVAR_CHEAT | Enables or disables the test proxy toggle system used for network proxy testing. generated |
| Test_ProxyToggle_EnsureValue | Command | cl, FCVAR_CHEAT | Test_ProxyToggle_EnsureValue |
| Test_ProxyToggle_SetValue | Command | srv, FCVAR_CHEAT | Sets the integer value on the active proxy-toggle test entity and marks it dirty for network transmission. generated |
| Test_RandomChance | Command | eng, FCVAR_NONE | Test_RandomChance <percent chance, 0-100> <token1> <token2...> - Roll the dice and maybe run the command following the percentage chance. |
| Test_RandomizeInPVS | Command | srv, FCVAR_CHEAT | Randomly toggles the EF_NODRAW flag on stress-spawned entities based on a percentage chance, testing PVS transmit state updates. generated |
| Test_RandomPlayerPosition | Command | srv, FCVAR_CHEAT | Teleports the local player to a random position within the world entity's bounding box using RandomFloat on each axis. generated |
| Test_RemoveAllRandomEntities | Command | srv, FCVAR_CHEAT | Removes all entities currently tracked by the random entity stress-spawner via UTIL_Remove. generated |
| Test_RunFrame | Command | eng, FCVAR_NONE | Tells the test script manager to pause execution until the end of the current frame (sets a 'frame_end' wait checkpoint). generated |
| Test_SendKey | Command | eng, FCVAR_NONE | Injects a synthetic key event into the engine's test input system. generated |
| Test_SpawnRandomEntities | Command | srv, FCVAR_CHEAT | Spawns a random number of stress-test entities (between min and max) into the pre-allocated spawner slots, replacing existing occupants. generated |
| Test_StartLoop | Command | eng, FCVAR_NONE | Test_StartLoop <loop name> - Denote the start of a loop. Really just defines a named point you can jump to. |
| Test_StartScript | Command | eng, FCVAR_NONE | Start a test script running.. |
| Test_Wait | Command | eng, FCVAR_NONE | Pauses the test script for a specified number of seconds by setting a timestamp in the test script manager. generated |
| Test_WaitForCheckPoint | Command | eng, FCVAR_NONE | Pauses the test script until a named checkpoint is signalled; optionally waits only until the checkpoint fires once. generated |
| testhudanim | Command | cl, FCVAR_CHEAT | Test a hud element animation. Arguments: <anim name> |
| testscript_debug | 0 | eng, FCVAR_NONE | Debug test scripts. |
| tf_arena_max_streak | 5 | srv, cl, FCVAR_NOTIFY, FCVAR_REPLICATED | Teams will be scrambled if one team reaches this streak |
| tf_arena_preround_time | 10 | srv, cl, FCVAR_NOTIFY, FCVAR_REPLICATED | Length of the Pre-Round time |
| tf_arena_round_time | 0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_CHEAT | the time for arena round. generated |
| tf_escort_score_rate | 1 | srv, FCVAR_CHEAT | Score for escorting the train, in points per second |
| think_limit | 10 | srv, cl, FCVAR_REPLICATED, FCVAR_RELEASE | Maximum think time in milliseconds, warning is printed if this is exceeded. |
| thirdperson | Command | cl, FCVAR_CHEAT | Switch to thirdperson camera. |
| thirdperson_mayamode | Command | cl, FCVAR_CHEAT | Switch to thirdperson Maya-like camera controls. |
| thirdperson_platformer | 0 | cl, FCVAR_NONE | Player will aim in the direction they are moving. |
| thirdperson_screenspace | 0 | cl, FCVAR_NONE | Movement will be relative to the camera, eg: left means screen-left |
| thirdpersonshoulder | Command | cl, FCVAR_NONE | Switch to thirdperson-shoulder camera. |
| thread_test_tslist | Command | eng, FCVAR_NONE | Runs the thread-safe list (CTSList) stress test for a given number of iterations, defaulting to 10000. generated |
| thread_test_tsqueue | Command | eng, FCVAR_NONE | Runs the thread-safe queue (CTSQueue) stress test for a given number of iterations, defaulting to 10000. generated |
| threadpool_affinity | 1 | eng, FCVAR_NONE | Enable setting affinity |
| threadpool_cycle_reserve | Command | eng, FCVAR_NONE | Cycles threadpool reservation by powers of 2 |
| threadpool_reserve | 0 | eng, FCVAR_NONE | Consume the specified number of threads in the thread pool |
| threadpool_run_tests | Command | eng, FCVAR_NONE | Runs the thread pool test suite a specified number of times, defaulting to 1 run. generated |
| timeline_show_all_events | 0 | cl, FCVAR_NONE | toggles timeline all events (1 = on, 0 = off). generated |
| toggle | Command | eng, FCVAR_NONE | Toggles a convar on or off, or cycles through a set of values. |
| toggle_duck | Command | cl, FCVAR_NONE | Toggles the duck (crouch) state for the local player using the current convar value; optionally accepts a convar name argument to use instead. generated |
| togglescores | Command | cl, FCVAR_CLIENTCMD_CAN_EXECUTE | Toggles score panel |
| tongue_allow_voluntary_release | 0 | srv, FCVAR_CHEAT | Can a Smoker let go with his tongue by clicking or turning away? |
| tongue_bend_point_deflection | 5 | srv, FCVAR_CHEAT | How far off the first obstacle the tongue bends. |
| tongue_bend_point_needs_LOS | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Does a bent tongue still need LOS from the bend point? |
| tongue_break_from_damage_amount | 50 | srv, FCVAR_CHEAT | How much damage to the smoker makes him let go of his victim. |
| tongue_bullet_radius | 6 | srv, FCVAR_NONE | the effect radius for bullet. generated |
| tongue_choke_damage_amount | 10 | srv, FCVAR_CHEAT | How much damage the choke does. |
| tongue_choke_damage_interval | 1 | srv, FCVAR_CHEAT | How often the choke does damage. |
| tongue_cone_start_tolerance | .1 | srv, FCVAR_CHEAT | How wide the cone is for a tongue hit. |
| tongue_debug | 0 | srv, FCVAR_CHEAT | Print debug info for tongue |
| tongue_drag_damage_amount | 3 | srv, FCVAR_CHEAT | How much damage the tongue drag does. |
| tongue_dropping_to_ground_time | 2 | srv, FCVAR_CHEAT | A miss or a wall hit will wait this long before pulling back. |
| tongue_fly_speed | 1000 | srv, FCVAR_CHEAT | How fast a tongue flies through the air. |
| tongue_force_break | 0 | srv, FCVAR_CHEAT | Force an existing attached tongue to break, for debugging |
| tongue_gravity_force | 4000 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | The speed that gravity tries to pull us downwards while being tongued. |
| tongue_health | 100 | srv, FCVAR_CHEAT | Tongue health |
| tongue_hit_delay | 20 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | How long a smoker must wait to shoot his tongue after a hit, from the time he lets go. |
| tongue_los_forgiveness_time | 1.0 | srv, FCVAR_CHEAT | A traveling tongue can lose LOS for this amount of time and still hit. |
| tongue_miss_delay | 15 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | How long a smoker must wait to shoot his tongue after a miss. |
| tongue_no_progress_break_interval | 10 | srv, FCVAR_CHEAT | How long of the victim making no progress until we break the tongue. |
| tongue_no_progress_choke_early_ambush_delay | 0.5 | srv, FCVAR_CHEAT | Use a smaller delay if the smoker started choking us from behind. So this plus TongueNoProgressChokeTime equals the earliest start of a ground choke in the event of an ambush. |
| tongue_no_progress_choke_early_delay | 1.5 | srv, FCVAR_CHEAT | We won't think about ground choking for this long after the hit. So this plus TongueNoProgressChokeTime equals the earliest start of a ground choke. |
| tongue_no_progress_choke_time | .5 | srv, FCVAR_CHEAT | If our victim doesn't make tongue_no_progress_tolerance progress towards in this time, start to hurt him. |
| tongue_no_progress_damage_interval | .5 | srv, FCVAR_CHEAT | How long of the victim making no progress until we start choking him. |
| tongue_no_progress_tolerance | 25 | srv, FCVAR_CHEAT | If our victim doesn't make this much progress in tongue_no_progress_release_time, start to hurt him. |
| tongue_player_dropping_to_ground_time | 1 | srv, FCVAR_CHEAT | How long after the tongue disconnects will a player need to wait. |
| tongue_range | 750 | srv, FCVAR_CHEAT | How far a smoker can shoot his tongue. |
| tongue_release_fatigue_penalty | 2500 | srv, FCVAR_CHEAT | How much fatigue the victim gets when released, to slow him down. |
| tongue_start_pull_delay | 0.1 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | How long from tongue contact to tongue pulling. |
| tongue_unbend | 1 | srv, FCVAR_CHEAT | Can the smoker tongue unbend? |
| tongue_vertical_choke_dot | 0 | srv, FCVAR_CHEAT | DotProduct between tongue and vertical required to start choking. |
| tongue_vertical_choke_height | 40 | srv, FCVAR_CHEAT | Need to have victim this high off ground to choke him. |
| tongue_vertical_choke_time_off_ground | .5 | srv, FCVAR_CHEAT | Need to have victim off ground for this long to choke him. |
| tongue_victim_acceleration | 30 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Acceleration while tongued. |
| tongue_victim_accuracy_penalty | 0.133 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | How much someone's accuracy suffers while being dragged by a tongue. |
| tongue_victim_max_speed | 175 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | The fastest the tongue can get you going. |
| tongue_vs_cone_start_tolerance | 0.015 | srv, FCVAR_CHEAT | How wide the cone is for a tongue hit in versus. |
| tp_schedule_post_think | 1 | srv, FCVAR_CHEAT | Schedule post-think operations to run at 10hz |
| trace_report | 0 | srv, FCVAR_NONE | none |
| traceline_spin | 1 | srv, FCVAR_NONE | none |
| tracer_extra | 1 | cl, FCVAR_NONE | none |
| TransmitEvents | Command | eng, FCVAR_DEVELOPMENTONLY | Transmits Game Events to <address:port> |
| travel_distance | Command | srv, FCVAR_CHEAT | Build the shortest path from the previously marked area to the currently selected one and print the length of that path. |
| tutor | 0 | srv, FCVAR_NONE | Enable the tutor to learn to play the game |
| tv_allow_camera_man | 1 | srv, FCVAR_NONE | Auto director allows spectators to become camera man |
| tv_allow_static_shots | 1 | srv, FCVAR_NONE | Auto director uses fixed level cameras for shots |
| tv_autorecord | 0 | eng, FCVAR_NONE | Automatically records all games as SourceTV demos. |
| tv_autoretry | 1 | eng, FCVAR_NONE | Relay proxies retry connection after network timeout |
| tv_chatgroupsize | 0 | eng, FCVAR_NONE | Set the default chat group size |
| tv_chattimelimit | 8 | eng, FCVAR_NONE | Limits spectators to chat only every n seconds |
| tv_clients | Command | eng, FCVAR_NONE | Shows list of connected SourceTV clients. |
| tv_debug | 0 | eng, FCVAR_NONE | SourceTV debug info. |
| tv_delay | 30 | srv, FCVAR_NONE | SourceTV broadcast delay in seconds |
| tv_delaymapchange | 0 | srv, FCVAR_NONE | Delays map change until broadcast is complete |
| tv_deltacache | 2 | eng, FCVAR_NONE | Enable delta entity bit stream cache |
| tv_dispatchmode | 1 | eng, FCVAR_NONE | Dispatch clients to relay proxies: 0=never, 1=if appropriate, 2=always |
| tv_enable | 0 | eng, FCVAR_NOTIFY | Activates SourceTV on server. |
| tv_maxclients | 128 | eng, FCVAR_NONE | Maximum client number on SourceTV server. |
| tv_maxrate | 8000 | eng, FCVAR_NONE | Max SourceTV spectator bandwidth rate allowed, 0 == unlimited |
| tv_msg | Command | eng, FCVAR_NONE | Send a screen message to all clients. |
| tv_name | SourceTV | eng, FCVAR_NONE | SourceTV host name |
| tv_overridemaster | 0 | eng, FCVAR_NONE | Overrides the SourceTV master root address. |
| tv_password | 2914772 | eng, FCVAR_PROTECTED, FCVAR_NOTIFY, FCVAR_DONTRECORD | SourceTV password for all clients |
| tv_port | 27020 | eng, FCVAR_NONE | Host SourceTV port |
| tv_record | Command | eng, FCVAR_NONE | Starts SourceTV demo recording. |
| tv_relay | Command | eng, FCVAR_NONE | Connect to SourceTV server and relay broadcast. |
| tv_relaypassword | 2914772 | eng, FCVAR_PROTECTED, FCVAR_NOTIFY, FCVAR_DONTRECORD | SourceTV password for relay proxies |
| tv_relayvoice | 1 | eng, FCVAR_NONE | Relay voice data: 0=off, 1=on |
| tv_retry | Command | eng, FCVAR_NONE | Reconnects the SourceTV relay proxy. |
| tv_snapshotrate | 16 | eng, FCVAR_NONE | Snapshots broadcasted per second |
| tv_status | Command | eng, FCVAR_NONE | Show SourceTV server status. |
| tv_stop | Command | eng, FCVAR_NONE | Stops the SourceTV broadcast. |
| tv_stoprecord | Command | eng, FCVAR_NONE | Stops SourceTV demo recording. |
| tv_timeout | 30 | eng, FCVAR_NONE | SourceTV connection timeout in seconds. |
| tv_title | SourceTV | eng, FCVAR_NONE | Set title for SourceTV spectator UI |
| tv_transmitall | 0 | eng, FCVAR_REPLICATED | Transmit all entities (not only director view) |
| +use | Command | cl, FCVAR_NONE | none |
| -use | Command | cl, FCVAR_NONE | none |
| ui_posedebug_fade_in_time | 0.2 | cl, FCVAR_NONE | Time during which a new pose activity layer is shown in green in +posedebug UI |
| ui_posedebug_fade_out_time | 0.8 | cl, FCVAR_NONE | Time to keep a no longer active pose activity layer in red until removing it from +posedebug UI |
| unbind | Command | eng, FCVAR_NONE | Unbind a key. |
| unbindall | Command | eng, FCVAR_NONE | Unbind all keys. |
| unload_all_addons | Command | eng, FCVAR_NONE | Unloads all addons and addon search paths. |
| unpause | Command | eng, FCVAR_NONE | Unpause the game. |
| update_addon_paths | Command | eng, FCVAR_NONE | Reloads the search paths for game addons. |
| upgrade_add | Command | srv, FCVAR_CHEAT | Adds an upgrade to the survivor |
| upgrade_explosive_bullet_force | 2 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | the applied force for explosive bullet. generated |
| upgrade_explosive_slug_force | 4 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | the applied force for explosive slug. generated |
| upgrade_laser_sight_spread_factor | 0.4 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | a scaling factor for laser sight spread. generated |
| upgrade_pack_use_duration | 1.9 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | how long it lasts for pack use. generated |
| upgrade_remove | Command | srv, FCVAR_CHEAT | Removes an upgrade from the survivor |
| upgrade_show_explosive_ammo_radius | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | the effect radius for show explosive ammo. generated |
| upgradepack_forward_dist | 30 | srv, FCVAR_CHEAT | none |
| upgradepack_max_drop_dist | 30 | srv, FCVAR_CHEAT | none |
| use | Command | srv, FCVAR_NONE | Use a particular weapon Arguments: <weapon_name> |
| user | Command | eng, FCVAR_NONE | Show user data. |
| users | Command | eng, FCVAR_NONE | Show user info for players on server. |
| v_centermove | 0.15 | cl, FCVAR_NONE | none |
| v_centerspeed | 500 | cl, FCVAR_NONE | none |
| vcollide_wireframe | 0 | cl, FCVAR_CHEAT | Render physics collision models in wireframe |
| vcr_verbose | 0 | eng, FCVAR_NONE | Write extra information into .vcr file. |
| vehicle_flushscript | Command | srv, FCVAR_NONE | Flush and reload all vehicle scripts |
| verbose_tank_music | 0 | cl, FCVAR_NONE | none |
| version | Command | eng, FCVAR_NONE | Print version info string. |
| versus_boss_buffer | 2200 | srv, FCVAR_CHEAT | Versus mode - controls boss buffer. generated |
| versus_boss_debug | 0 | srv, FCVAR_CHEAT | Enable debug output for versus tank/witch spawning logic |
| versus_boss_flow_max | 0.9 | srv, FCVAR_CHEAT | Max fraction of map flow for tank/witch spawn location |
| versus_boss_flow_max_finale | 0.6 | srv, FCVAR_CHEAT | Max fraction of map flow for tank/witch spawn location within the finale map of a campaign |
| versus_boss_flow_max_intro | 0.75 | srv, FCVAR_CHEAT | Max fraction of map flow for tank/witch spawn location within the first map of a campaign |
| versus_boss_flow_min | 0.25 | srv, FCVAR_CHEAT | Min fraction of map flow for tank/witch spawn location |
| versus_boss_flow_min_finale | 0.25 | srv, FCVAR_CHEAT | Min fraction of map flow for tank/witch spawn location within the finale map of a campaign |
| versus_boss_flow_min_intro | 0.5 | srv, FCVAR_CHEAT | Min fraction of map flow for tank/witch spawn location within the first map of a campaign |
| versus_boss_flow_test | Command | srv, FCVAR_CHEAT | Force start the versus game, so PZs can spawn even if survivors are still in the safe room |
| versus_boss_padding_max | 0.3 | srv, FCVAR_CHEAT | How far apart the tank/witch have to be along the flow |
| versus_boss_padding_min | 0.1 | srv, FCVAR_CHEAT | How far apart the tank/witch have to be along the flow |
| versus_force_start_time | 90 | srv, FCVAR_NONE | Starts versus game after this amount of time, even if survivors are still inside the safe room |
| versus_level_restart_delay | 4 | srv, FCVAR_CHEAT | After a successful vote, restart the map after this many seconds. |
| versus_marker_num | 3 | srv, FCVAR_DEVELOPMENTONLY | Number of travel markers we expose to survivors in Versus mode. |
| versus_round_restarttimer | 15 | srv, FCVAR_NONE | Versus mode - controls round restarttimer. generated |
| versus_round_restarttimer_finale | 10 | srv, FCVAR_NONE | Versus mode - controls round restarttimer finale. generated |
| versus_shove_hunter_fov | 90 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Angle that survivor shove will hit hunters |
| versus_shove_hunter_fov_pouncing | 45 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Angle that survivor shove will hit hunters while pouncing |
| versus_shove_jockey_fov_leaping | 45 | srv, FCVAR_REPLICATED, FCVAR_CHEAT | Angle that survivor shove will hit jockeys while leaping |
| versus_special_respawn_interval | 20 | srv, FCVAR_CHEAT | Versus mode - the interval between occurrences for special respawn. generated |
| versus_stats_highlight_interval | 5 | cl, FCVAR_NONE | Interval between hightlight screens in the transition stats panel for versus mode |
| versus_tank_chance | 0.75 | srv, FCVAR_CHEAT | Chance of a tank spawning within a regular versus map |
| versus_tank_chance_finale | 0.1 | srv, FCVAR_CHEAT | Chance of a tank spawning within the finale map of a campaign |
| versus_tank_chance_intro | 0.3 | srv, FCVAR_CHEAT | Chance of a tank spawning within the first map of a campaign |
| versus_tank_flow_team_variation | 0.1 | srv, FCVAR_CHEAT | Window of flow distance that the tank can spawn in for the second team in versus |
| versus_wandering_zombie_density | 0.027 | srv, FCVAR_HIDDEN, FCVAR_CHEAT | Versus mode - controls wandering zombie density. generated |
| versus_winning_team_goes_last | 1 | srv, FCVAR_CHEAT | In versus mode, the team that is losing plays as survivors first |
| versus_witch_chance | 0.75 | srv, FCVAR_CHEAT | Chance of a witch spawning within a regular versus map |
| versus_witch_chance_finale | 0.1 | srv, FCVAR_CHEAT | Chance of a witch spawning within the finale map of a campaign |
| versus_witch_chance_intro | 0.3 | srv, FCVAR_CHEAT | Chance of a witch spawning within the first map of a campaign |
| versus_witch_flow_team_variation | 0.0 | srv, FCVAR_CHEAT | Window of flow distance that the witch can spawn in for the second team in versus |
| view_offset | 0 | srv, cl, FCVAR_REPLICATED | View - the offset. generated |
| view_offset_down | 16 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | none |
| view_offset_forward | 8 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | none |
| view_offset_up | -16 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | none |
| viewangleanim | CViewAngleAnimation | cl, FCVAR_CLIENTDLL, FCVAR_HIDDEN, FCVAR_SPONLY, FCVAR_USERINFO, FCVAR_PRINTABLEONLY | none |
| viewanim_addkeyframe | Command | cl, FCVAR_CHEAT | Adds a keyframe at the current eye position to the active view animation sequence; optionally takes a blend time and frame index. generated |
| viewanim_create | Command | cl, FCVAR_CHEAT | viewanim_create |
| viewanim_load | Command | cl, FCVAR_CHEAT | load animation from file |
| viewanim_reset | Command | cl, FCVAR_CHEAT | reset view angles! |
| viewanim_save | Command | cl, FCVAR_CHEAT | Save current animation to file |
| viewanim_test | Command | cl, FCVAR_CHEAT | test view animation |
| viewmodel | CBaseViewModel | cl, FCVAR_CLIENTDLL, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED | none |
| viewmodel_fov | 50 | cl, FCVAR_RELEASE | View model - controls field of view. generated |
| viewmodel_offset_x | 0.0 | cl, FCVAR_ARCHIVE | View model - controls offset x. generated |
| viewmodel_offset_y | 0.0 | cl, FCVAR_ARCHIVE | View model - controls offset y. generated |
| viewmodel_offset_z | 0.0 | cl, FCVAR_ARCHIVE | View model - controls offset z. generated |
| violence_ablood | 1 | srv, eng, cl, FCVAR_NONE | Draw alien blood |
| violence_agibs | 1 | srv, eng, cl, FCVAR_NONE | Show alien gib entities |
| violence_hblood | 1 | srv, eng, cl, FCVAR_NONE | Draw human blood |
| violence_hgibs | 1 | srv, eng, cl, FCVAR_NONE | Show human gib entities |
| vis_debug | 0 | srv, FCVAR_CHEAT | toggles vis (1 = on, 0 = off). generated |
| vis_force | 0 | srv, FCVAR_CHEAT | Vis - the applied force. generated |
| vismon_poll_frequency | .5 | srv, FCVAR_CHEAT | none |
| vismon_trace_limit | 12 | srv, FCVAR_CHEAT | the limit for trace. generated |
| vm_camera | 1 | cl, FCVAR_NONE | none |
| vm_camera_interp_speed | 8.0 | cl, FCVAR_NONE | movement speed for camera interp. generated |
| vm_camera_no_roll | 0 | cl, FCVAR_NONE | toggles whether vm camera roll is disabled (1 = disabled, 0 = active). generated |
| vm_camera_scale | 1.0f | cl, FCVAR_NONE | a scaling multiplier for camera. generated |
| vm_debug | 0 | cl, FCVAR_CHEAT | toggles vm (1 = on, 0 = off). generated |
| vm_draw_addon | 1 | cl, FCVAR_NONE | toggles vm addon (1 = on, 0 = off). generated |
| vm_draw_always | 0 | cl, FCVAR_NONE | toggles vm always (1 = on, 0 = off). generated |
| vm_fade | 1 | cl, FCVAR_NONE | none |
| voice_all_icons | 0 | cl, FCVAR_CHEAT | Draw all players' voice icons |
| voice_clientdebug | 0 | cl, FCVAR_NONE | none |
| voice_debugfeedbackfrom | 0 | eng, FCVAR_NONE | none |
| voice_head_icon_height | 20 | cl, FCVAR_NONE | Voice icons are this many inches over player eye positions |
| voice_head_icon_size | 6 | cl, FCVAR_NONE | Size of voice icon over player heads in inches |
| voice_inputfromfile | 0 | eng, FCVAR_NONE | Get voice input from 'voice_input.wav' rather than from the microphone. |
| voice_local_icon | 0 | cl, FCVAR_NONE | Draw local player's voice icon |
| voice_modenable | 1 | cl, FCVAR_ARCHIVE, FCVAR_CLIENTCMD_CAN_EXECUTE | Enable/disable voice in this mod. |
| voice_mute | Command | mmds, mm, FCVAR_NONE | Mute a specific Steam user |
| voice_recordtofile | 0 | eng, FCVAR_NONE | Record mic data and decompressed voice data into 'voice_micdata.wav' and 'voice_decompressed.wav' |
| voice_reset_mutelist | Command | mmds, mm, FCVAR_NONE | Reset all mute information for all players who were ever muted. |
| voice_serverdebug | 0 | srv, FCVAR_NONE | none |
| voice_show_mute | Command | mmds, mm, FCVAR_NONE | Show whether current players are muted. |
| voice_spatialize | 0 | cl, FCVAR_USERINFO | Spatializes voice chat |
| voice_unmute | Command | mmds, mm, FCVAR_NONE | Unmute a specific Steam user, or `all` to unmute all connected players. |
| voice_vox | 0 | cl, FCVAR_ARCHIVE | Voice chat uses a vox-style always on |
| voice_xsend_debug | 0 | eng, FCVAR_NONE | toggles voice xsend (1 = on, 0 = off). generated |
| vomitjar_duration_infected_bot | 20 | srv, FCVAR_REPLICATED, FCVAR_CHEAT | Bile jar - controls duration infected bot. generated |
| vomitjar_duration_infected_pz | 20 | srv, FCVAR_REPLICATED, FCVAR_CHEAT | Bile jar - controls duration infected player Infected. generated |
| vomitjar_duration_survivor | 5 | srv, FCVAR_REPLICATED, FCVAR_CHEAT | Bile jar - controls duration survivor. generated |
| vomitjar_radius | 110 | srv, FCVAR_REPLICATED, FCVAR_CHEAT | Bile jar - the effect radius. generated |
| vomitjar_radius_survivors | 0 | srv, FCVAR_REPLICATED, FCVAR_CHEAT | Bile jar - controls radius survivors. generated |
| vox_reload | Command | eng, FCVAR_CHEAT | Reload sentences.txt file |
| voxeltree_box | Command | srv, FCVAR_CHEAT | View entities in the voxel-tree inside box <Vector(min), Vector(max)>. |
| voxeltree_playerview | Command | srv, FCVAR_CHEAT | View entities in the voxel-tree at the player position. |
| voxeltree_sphere | Command | srv, FCVAR_CHEAT | View entities in the voxel-tree inside sphere <Vector(center), float(radius)>. |
| voxeltree_view | Command | srv, FCVAR_CHEAT | View entities in the voxel-tree. |
| vphysics_client_threaded | 1 | cl, FCVAR_NONE | Physics - controls client threaded. generated |
| vphysics_client_threaded_min_cpus | 4 | cl, FCVAR_DEVELOPMENTONLY | Physics - controls client threaded min cpus. generated |
| vprof | Command | eng, FCVAR_NONE | Toggle VProf profiler |
| vprof_cachemiss | Command | eng, FCVAR_NONE | Toggle VProf cache miss checking |
| vprof_cachemiss_off | Command | eng, FCVAR_NONE | Turn off VProf cache miss checking |
| vprof_cachemiss_on | Command | eng, FCVAR_NONE | Turn on VProf cache miss checking |
| vprof_counters | 0 | eng, FCVAR_NONE | none |
| vprof_counters_show_minmax | 0 | eng, FCVAR_NONE | toggles vprof counters minmax (1 = on, 0 = off). generated |
| vprof_dump_counters | Command | eng, FCVAR_NONE | Dump vprof counters to the console |
| vprof_dump_groupnames | Command | eng, FCVAR_NONE | Write the names of all of the vprof groups to the console. |
| vprof_dump_oninterval | 0 | eng, FCVAR_NONE | Interval (in seconds) at which vprof will batch up data and dump it to the console. |
| vprof_dump_spikes | 0 | eng, FCVAR_NONE | Framerate at which vprof will begin to dump spikes to the console. 0 = disabled, negative to reset after dump |
| vprof_dump_spikes_budget_group | 2914772 | eng, FCVAR_NONE | Budget gtNode to start report from when doing a dump spikes |
| vprof_dump_spikes_hiearchy | 0 | eng, FCVAR_NONE | Set to 1 to get a hierarchy report whith vprof_dump_spikes |
| vprof_dump_spikes_node | 2914772 | eng, FCVAR_NONE | Node to start report from when doing a dump spikes |
| vprof_dump_spikes_terse | 0 | eng, FCVAR_NONE | Whether to use most terse output |
| vprof_generate_report | Command | eng, FCVAR_NONE | Generate a report to the console. |
| vprof_generate_report_AI | Command | eng, FCVAR_NONE | Generate a report to the console. |
| vprof_generate_report_AI_only | Command | eng, FCVAR_NONE | Generate a report to the console. |
| vprof_generate_report_budget | Command | eng, FCVAR_NONE | Generate a report to the console based on budget group. |
| vprof_generate_report_hierarchy | Command | eng, FCVAR_NONE | Generate a report to the console. |
| vprof_generate_report_hierarchy_per_frame_and_count_only | Command | eng, FCVAR_NONE | Generate a minimal hiearchical report to the console. |
| vprof_generate_report_map_load | Command | eng, FCVAR_NONE | Generate a report to the console. |
| vprof_off | Command | eng, FCVAR_NONE | Turn off VProf profiler |
| vprof_on | Command | eng, FCVAR_NONE | Turn on VProf profiler |
| vprof_playback_average | Command | eng, FCVAR_NONE | Average the next N frames. |
| vprof_playback_start | Command | eng, FCVAR_NONE | Start playing back a recorded .vprof file. |
| vprof_playback_step | Command | eng, FCVAR_NONE | While playing back a .vprof file, step to the next tick. |
| vprof_playback_stepback | Command | eng, FCVAR_NONE | While playing back a .vprof file, step to the previous tick. |
| vprof_playback_stop | Command | eng, FCVAR_NONE | Stop playing back a recorded .vprof file. |
| vprof_record_start | Command | eng, FCVAR_NONE | Start recording vprof data for playback later. |
| vprof_record_stop | Command | eng, FCVAR_NONE | Stop recording vprof data |
| vprof_reset | Command | eng, FCVAR_NONE | Reset the stats in VProf profiler |
| vprof_reset_peaks | Command | eng, FCVAR_NONE | Reset just the peak time in VProf profiler |
| vprof_scope_entity_gamephys | 0 | srv, FCVAR_NONE | none |
| vprof_scope_entity_thinks | 0 | srv, FCVAR_NONE | none |
| vprof_server_spike_threshold | 999.0 | eng, FCVAR_NONE | the threshold for server spike. generated |
| vprof_server_thread | 0 | eng, FCVAR_NONE | none |
| vprof_think_limit | 0 | srv, FCVAR_NONE | the limit for think. generated |
| vprof_to_csv | Command | eng, FCVAR_NONE | Convert a recorded .vprof file to .csv. |
| vprof_vtune_group | Command | eng, FCVAR_NONE | enable vtune for a particular vprof group ("disable" to disable) |
| vs_defib_penalty | 25 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Score penalty for each time a defibrillator is used |
| vs_incap_bonus | 10 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Bonus score for infected, per incap in a chapter |
| vs_max_team_switches | 1 | srv, FCVAR_CHEAT | Versus mode - controls max team switches. generated |
| vs_score_pp_health | 0.5 | srv, FCVAR_NONE | Versus mode - health for score pp. generated |
| vs_score_pp_healthbuffer | 0.25 | srv, FCVAR_NONE | Versus mode - controls score pp healthbuffer. generated |
| vs_survival_bonus | 25 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Bonus score per survivor for completing a chapter |
| vs_survivor_damage_reduction | 0.8 | srv, FCVAR_CHEAT | Versus mode - controls survivor damage reduction. generated |
| vs_tank_damage | 24 | srv, FCVAR_CHEAT | Amount of damage done by a vs tank's melee attack |
| vs_threat_initial_distance_first_map_max | 12000 | srv, FCVAR_CHEAT | Max distance of starting threat area in vs mode on the first map |
| vs_threat_initial_distance_first_map_min | 8000 | srv, FCVAR_CHEAT | Min distance of starting threat area in vs mode on the first map |
| vs_threat_initial_distance_max | 8000 | srv, FCVAR_CHEAT | Max distance of starting threat area in vs mode |
| vs_threat_initial_distance_min | 3000 | srv, FCVAR_CHEAT | Min distance of starting threat area in vs mode |
| vs_threat_radius | 200 | srv, FCVAR_CHEAT | Distance from the escape route for placing threats |
| vs_tiebreak_bonus | 25 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Score awarded for winning a versus tiebreaker |
| +walk | Command | cl, FCVAR_NONE | none |
| -walk | Command | cl, FCVAR_NONE | none |
| warp_all_survivors_here | Command | srv, FCVAR_CHEAT | Warp all survivors to the player's cursor |
| warp_all_survivors_to_battlefield | Command | srv, FCVAR_CHEAT | Warp all Survivors to the battlefield |
| warp_all_survivors_to_checkpoint | Command | srv, FCVAR_CHEAT | Warp all Survivors to the exit checkpoint |
| warp_all_survivors_to_finale | Command | srv, FCVAR_CHEAT | Warp all Survivors to the finale radio |
| warp_far_survivor_here | Command | srv, FCVAR_CHEAT | Teleport the farthest away Survivor to your cursor position |
| warp_to_start_area | Command | srv, FCVAR_CHEAT | Warp yourself to a survivor spawn area |
| weapon_cola_bottles | CColaBottles | cl, FCVAR_GAMEDLL, FCVAR_PROTECTED, FCVAR_SPONLY, FCVAR_ARCHIVE, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED | Weapon - controls cola bottles. generated |
| weapon_cubemap | C_WeaponCubemap | cl, FCVAR_HIDDEN, FCVAR_PROTECTED, FCVAR_SPONLY, FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_UNLOGGED | Weapon - controls cubemap. generated |
| weapon_defibrillator | CItemDefibrillator | cl, FCVAR_GAMEDLL, FCVAR_CLIENTDLL, FCVAR_PROTECTED, FCVAR_SPONLY, FCVAR_ARCHIVE, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED | Weapon - controls defibrillator. generated |
| weapon_first_aid_kit | CFirstAidKit | cl, FCVAR_PROTECTED, FCVAR_SPONLY, FCVAR_ARCHIVE, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED | Weapon - controls first aid kit. generated |
| weapon_gascan | CGasCan | cl, FCVAR_CLIENTDLL, FCVAR_PROTECTED, FCVAR_SPONLY, FCVAR_ARCHIVE, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED | Weapon - controls gascan. generated |
| weapon_melee | CTerrorMeleeWeapon | cl, FCVAR_PROTECTED, FCVAR_NOTIFY, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED | Weapon - controls melee. generated |
| weapon_pain_pills | CPainPills | cl, FCVAR_CLIENTDLL, FCVAR_HIDDEN, FCVAR_SPONLY, FCVAR_ARCHIVE, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED | Weapon - controls pain pills. generated |
| weapon_reparse_client | Command | cl, FCVAR_CHEAT | Reloads the weapon script files |
| weapon_reparse_server | Command | srv, FCVAR_CHEAT | Reloads the weapon script files |
| weapon_showproficiency | 0 | srv, FCVAR_NONE | Weapon - controls showproficiency. generated |
| weapon_spawn_fade_distance | 1000 | cl, FCVAR_NONE | Maximum visible distance of weapon spawns |
| weapon_tank_claw | CTankClaw | cl, FCVAR_NOTIFY, FCVAR_PRINTABLEONLY, FCVAR_UNLOGGED | Weapon - controls tank claw. generated |
| wipe_attributes | Command | srv, FCVAR_CHEAT | Clear all attributes of selected area. |
| wipe_nav_attributes | Command | srv, FCVAR_CHEAT | Clear all nav attributes of selected area. |
| witch_force_wander | 0 | srv, FCVAR_CHEAT | Witch - toggles wander (1 = on, 0 = off). generated |
| witch_rage_ramp_duration | 5.0 | srv, FCVAR_DEVELOPMENTONLY | Witch - how long it lasts for rage ramp. generated |
| workshop_filter_items_by_history | 0 | eng, FCVAR_CHEAT | Tells the client if it should filter items using the play history. |
| writeid | Command | eng, FCVAR_NONE | Writes a list of permanently-banned user IDs to banned_user.cfg. |
| writeip | Command | eng, FCVAR_NONE | Save the ban list to banned_ip.cfg. |
| xbox_autothrottle | 1 | srv, FCVAR_ARCHIVE | none |
| xbox_steering_deadzone | 0.0 | srv, FCVAR_NONE | none |
| xbox_throttlebias | 100 | srv, FCVAR_ARCHIVE | none |
| xbox_throttlespoof | 200 | srv, FCVAR_ARCHIVE | none |
| xc_crouch_debounce | 0 | srv, FCVAR_NONE | none |
| xlook | Command | cl, FCVAR_NONE | Stub for joystick horizontal look input; compiled to a no-op in this build. generated |
| xmove | Command | cl, FCVAR_NONE | Stub for joystick horizontal move input; shares the same no-op implementation as xlook in this build. generated |
| +zoom | Command | cl, FCVAR_NONE | none |
| -zoom | Command | cl, FCVAR_NONE | none |
| z_acquire_far_range | 2500 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for acquire far. generated |
| z_acquire_far_time | 5.0 | srv, FCVAR_CHEAT | Director/Infected tuning - the time for acquire far. generated |
| z_acquire_near_range | 200 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for acquire near. generated |
| z_acquire_near_time | 0.5 | srv, FCVAR_CHEAT | Director/Infected tuning - the time for acquire near. generated |
| z_acquire_time_variance_factor | 0.25 | srv, FCVAR_CHEAT | Director/Infected tuning - a scaling factor for acquire time variance. generated |
| z_add | Command | srv, FCVAR_CHEAT | Add an Infected - optional x y z arguments for world position to add them |
| z_added_light_debug | 0 | cl, FCVAR_CHEAT | Director/Infected tuning - toggles added light (1 = on, 0 = off). generated |
| z_added_light_max | 0.25 | srv, cl, FCVAR_REPLICATED | Director/Infected tuning - the maximum value for added light. generated |
| z_added_light_min | 0.025 | srv, cl, FCVAR_REPLICATED | Director/Infected tuning - the minimum value for added light. generated |
| z_added_light_scale | 0.2 | cl, FCVAR_NONE | Scales added light after min/max clamping |
| z_alert_dot | 0.3 | srv, FCVAR_CHEAT | Director/Infected tuning - controls alert dot. generated |
| z_alert_range | 1000 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for alert. generated |
| z_allow_ai_to_use_abilities | 1 | srv, FCVAR_CHEAT | If zero, Hunters wont pounce, Tanks wont throw rocks, etc |
| z_anim_idle_speed_max | 85 | srv, cl, FCVAR_REPLICATED | Players moving slower than this and not pressing any movement buttons use an ACT_IDLE variant |
| z_anim_idle_speed_min | 20 | srv, cl, FCVAR_REPLICATED | Players moving slower than this use an ACT_IDLE variant |
| z_atomize_gibbed_limbs_probability | 100 | cl, FCVAR_NONE | Director/Infected tuning - controls atomize gibbed limbs probability. generated |
| z_attack_change_target_range | 100 | srv, FCVAR_REPLICATED | Director/Infected tuning - the effective range for attack change target. generated |
| z_attack_flow_range | 1500 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for attack flow. generated |
| z_attack_incapacitated_damage | 10 | srv, FCVAR_CHEAT | Director/Infected tuning - damage dealt for attack incapacitated. generated |
| z_attack_infected_it_damage | 10 | srv, FCVAR_CHEAT | Damage done per claw hit by infected on other infected who are IT |
| z_attack_interval | 1 | srv, FCVAR_REPLICATED | Director/Infected tuning - the interval between occurrences for attack. generated |
| z_attack_max_range | 20 | srv, FCVAR_REPLICATED | Director/Infected tuning - the effective range for attack max. generated |
| z_attack_min_range | 10 | srv, FCVAR_REPLICATED | Director/Infected tuning - the effective range for attack min. generated |
| z_attack_movement_penalty | 0.5 | srv, FCVAR_NONE | Director/Infected tuning - the penalty amount for attack movement. generated |
| z_attack_on_the_run_range | 35 | srv, FCVAR_REPLICATED | Director/Infected tuning - the effective range for attack on the run. generated |
| z_attack_pz_it_damage | 20 | srv, FCVAR_CHEAT | Damage done by infected on IT PZs |
| z_attention_range_lying_modifier | 0.15 | srv, FCVAR_CHEAT | Director/Infected tuning - controls attention range lying modifier. generated |
| z_attention_range_sitting_modifier | 0.35 | srv, FCVAR_CHEAT | Director/Infected tuning - controls attention range sitting modifier. generated |
| z_avoid_max_range | 100 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for avoid max. generated |
| z_avoid_min_range | 30 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for avoid min. generated |
| z_avoid_power | 10 | srv, FCVAR_CHEAT | Director/Infected tuning - controls avoid power. generated |
| z_avoidforce | 2500 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls avoidforce. generated |
| z_avoidteammates | 1 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls avoidteammates. generated |
| z_award_debug | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Get debugging info on all award calcs to the console. (0\|1\|2\|3 for none\|yes-no thoughts\|every thought\|every spammy calc) |
| z_background_limit | 20 | srv, FCVAR_CHEAT | How many common infected are on the background map at once. |
| z_backspeed | 450 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls backspeed. generated |
| z_bbq_min | 0.0 | srv, FCVAR_NONE | Min amount for the bbq effect |
| z_bbq_rate | 0.005 | srv, FCVAR_NONE | How fast the bbq effect grows on burning players |
| z_boomer_gibs | 1 | cl, FCVAR_CHEAT | Director/Infected tuning - controls boomer gibs. generated |
| z_boomer_limit | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - the limit for boomer. generated |
| z_boomer_near_dist | 180 | srv, FCVAR_CHEAT | Director/Infected tuning - controls boomer near dist. generated |
| z_boss_crouch | 0 | srv, FCVAR_CHEAT | Forces boss zombie bots to crouch |
| z_boundary_clear_type | 1 | srv, FCVAR_CHEAT | 0 = floodfill, 1 = new creep |
| z_boundary_max_range | 5000 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for boundary max. generated |
| z_boundary_spread_speed | 200 | srv, FCVAR_CHEAT | Director/Infected tuning - movement speed for boundary spread. generated |
| z_brawl_chance | 2 | srv, FCVAR_CHEAT | Director/Infected tuning - the probability (0-1) for brawl. generated |
| z_breakable_damage | 4 | srv, FCVAR_CHEAT | Director/Infected tuning - damage dealt for breakable. generated |
| z_burn_decay_rate | 0.0 | cl, FCVAR_NONE | How fast the burn effect dies on burning ragdolls |
| z_burn_effect_duration | 10.0f | cl, FCVAR_CHEAT | Director/Infected tuning - how long it lasts for burn effect. generated |
| z_burn_effect_strength | 0.6f | cl, FCVAR_CHEAT | Director/Infected tuning - controls burn effect strength. generated |
| z_burn_max | 0.85 | srv, FCVAR_NONE | Max amount for the burn effect |
| z_burn_rate | 0.01 | srv, FCVAR_NONE | How fast the burn effect grows on burning players |
| z_burning_lifetime | 30 | srv, FCVAR_CHEAT | Number of seconds a burning zombie takes to crisp |
| z_camo_decay_rate | 0.001 | cl, FCVAR_CHEAT | How fast the camouflage effect dies on ragdolls |
| z_carry_max_mass | 250 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls carry max mass. generated |
| z_chance | 60 | srv, FCVAR_CHEAT | Director/Infected tuning - the probability (0-1). generated |
| z_charge_duration | 2.5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - how long it lasts for charge. generated |
| z_charge_impact_angle | .7 | srv, FCVAR_CHEAT | Director/Infected tuning - controls charge impact angle. generated |
| z_charge_impact_radius | 120 | srv, FCVAR_CHEAT | Director/Infected tuning - the effect radius for charge impact. generated |
| z_charge_interval | 12 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for charge. generated |
| z_charge_max_damage | 10 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - damage dealt for charge max. generated |
| z_charge_max_force | 800 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - the applied force for charge max. generated |
| z_charge_max_speed | 500 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - movement speed for charge max. generated |
| z_charge_min_force | 550 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - the applied force for charge min. generated |
| z_charge_prop_damage | 20 | srv, FCVAR_CHEAT | Director/Infected tuning - damage dealt for charge prop. generated |
| z_charge_start_speed | 250 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - movement speed for charge start. generated |
| z_charge_tooshort | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls charge tooshort. generated |
| z_charge_warmup | 0.5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls charge warmup. generated |
| z_charger_allow_shove | 0 | srv, FCVAR_CHEAT | 0 = Cannot be shoved, 1 = Can be shoved |
| z_charger_health | 600 | srv, FCVAR_CHEAT | Charger max health |
| z_charger_impact_epsilon | 8 | srv, FCVAR_CHEAT | Director/Infected tuning - controls charger impact epsilon. generated |
| z_charger_limit | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - the limit for charger. generated |
| z_charger_max_prop_force | 3000 | srv, FCVAR_CHEAT | Director/Infected tuning - the applied force for charger max prop. generated |
| z_charger_pound_dmg | 15 | srv, FCVAR_CHEAT | Director/Infected tuning - controls charger pound dmg. generated |
| z_charger_probe_alone | 6 | srv, FCVAR_CHEAT | Director/Infected tuning - controls charger probe alone. generated |
| z_charger_probe_attack | 24 | srv, FCVAR_CHEAT | Director/Infected tuning - controls charger probe attack. generated |
| z_checkpoint_debug | 0 | srv, FCVAR_NONE | Director/Infected tuning - toggles checkpoint (1 = on, 0 = off). generated |
| z_claw_hit_pitch_max | 20 | srv, FCVAR_CHEAT | Director/Infected tuning - the maximum value for claw hit pitch. generated |
| z_claw_hit_pitch_min | -20 | srv, FCVAR_CHEAT | Director/Infected tuning - the minimum value for claw hit pitch. generated |
| z_claw_hit_yaw_max | 20 | srv, FCVAR_CHEAT | Director/Infected tuning - the maximum value for claw hit yaw. generated |
| z_claw_hit_yaw_min | -20 | srv, FCVAR_CHEAT | Director/Infected tuning - the minimum value for claw hit yaw. generated |
| z_clear_area_range | 300 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for clear area. generated |
| z_clear_max_time | 5 | srv, FCVAR_CHEAT | Director/Infected tuning - the time for clear max. generated |
| z_clear_min_time | 0.2 | srv, FCVAR_CHEAT | Director/Infected tuning - the time for clear min. generated |
| z_clear_min_time_range | 300 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for clear min time. generated |
| z_clear_range | 750 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for clear. generated |
| z_close_target_notice_distance | 60 | srv, FCVAR_CHEAT | How far an attacking zombie will look for a nearby target on their way to their chosen victim. |
| z_common_limit | 30 | srv, FCVAR_CHEAT | How many common infecteds we can have at once. |
| z_cooldown_spawn_safety_range | 1000 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for cooldown spawn safety. generated |
| z_cough_cloud_expire | 14 | srv, FCVAR_CHEAT | You don't cough after a smoke cloud has existed this long. |
| z_cough_cloud_initial_cough_delay | 0 | srv, FCVAR_CHEAT | You don't cough until smoke cloud exists for this long. |
| z_cough_cloud_radius | 175 | srv, FCVAR_CHEAT | How far from center of smoke cloud makes you cough. |
| z_credits_interval | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for credits. generated |
| z_crouch_speed | 75 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - movement speed for crouch. generated |
| z_cull_timeout | 5 | srv, FCVAR_CHEAT | Grace period before player zombie is culled for being too far away |
| z_damage_screen_fade_alpha | 30 | srv, FCVAR_NONE | Director/Infected tuning - controls damage screen fade alpha. generated |
| z_damage_screen_fade_duration | 0.5 | srv, FCVAR_NONE | Director/Infected tuning - how long it lasts for damage screen fade. generated |
| z_deafen_radius_one | 100 | srv, FCVAR_CHEAT | Director/Infected tuning - controls deafen radius one. generated |
| z_deafen_radius_three | 200 | srv, FCVAR_CHEAT | Director/Infected tuning - controls deafen radius three. generated |
| z_deafen_radius_two | 150 | srv, FCVAR_CHEAT | Director/Infected tuning - controls deafen radius two. generated |
| z_debug | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles this behavior (1 = on, 0 = off). generated |
| z_debug_avoid | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles avoid (1 = on, 0 = off). generated |
| z_debug_breakables | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles breakables (1 = on, 0 = off). generated |
| z_debug_climb | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles climb (1 = on, 0 = off). generated |
| z_debug_cull | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles cull (1 = on, 0 = off). generated |
| z_debug_escape_route | 0 | srv, FCVAR_CHEAT | If nonzero, display information when escape route fails |
| z_debug_escape_scan | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles escape scan (1 = on, 0 = off). generated |
| z_debug_falling_damage | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - damage dealt for debug falling. generated |
| z_debug_fog | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles fog (1 = on, 0 = off). generated |
| z_debug_infected_anim | 0 | cl, FCVAR_NONE | Director/Infected tuning - toggles anim (1 = on, 0 = off). generated |
| z_debug_infected_anim_report | Command | srv, FCVAR_CHEAT | Prints the server's layer info for the specified infected |
| z_debug_infected_server_anim | 0 | srv, FCVAR_NONE | Director/Infected tuning - toggles server anim (1 = on, 0 = off). generated |
| z_debug_ledges | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles ledges (1 = on, 0 = off). generated |
| z_debug_mob_spawn | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles mob (1 = on, 0 = off). generated |
| z_debug_neighbors | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles neighbors (1 = on, 0 = off). generated |
| z_debug_path_stress_test | Command | srv, FCVAR_CHEAT | Stress-tests Path::Compute() on an Infected. Optional argument is number of times to invoke Compute() |
| z_debug_population | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles population (1 = on, 0 = off). generated |
| z_debug_shared_random | 0 | srv, cl, FCVAR_REPLICATED | Director/Infected tuning - toggles shared random (1 = on, 0 = off). generated |
| z_debug_spawn_ahead | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles ahead (1 = on, 0 = off). generated |
| z_debug_spawn_set | -1 | srv, FCVAR_CHEAT | 0=Anywhere, 1=Behind, 2=IT, 3=Specials in front, 4=Specials anywhere, 5=Far Away, 6=Above |
| z_debug_spawnable_areas | 0 | srv, FCVAR_CHEAT | Draws areas mobs can spawn from in green (normal) or blue (marked as OBSCURED in the nav) |
| z_debug_stuck | 0 | srv, FCVAR_DEVELOPMENTONLY | Director/Infected tuning - toggles stuck (1 = on, 0 = off). generated |
| z_debug_tank_spawn | 1 | srv, FCVAR_CHEAT | When console spawning a tank automatically give it to a player. |
| z_decals | Command | srv, FCVAR_CHEAT | Splat decals on all infected |
| z_density_region_length | 1500 | srv, FCVAR_CHEAT | Director/Infected tuning - controls density region length. generated |
| z_destroy_on_attack | 0 | srv, FCVAR_CHEAT | When an infected starts punching its victim, destroy it. Useful for demos. |
| z_difficulty | Normal | srv, cl, FCVAR_REPLICATED, FCVAR_RELEASE | Difficulty of the current game (Easy, Normal, Hard, Impossible) |
| z_director_special_spawn_delay | 10 | srv, FCVAR_CHEAT | Director/Infected tuning - the delay before it happens for director special spawn. generated |
| z_discard_min_range | 1000 | srv, FCVAR_CHEAT | Don't relocate PZs closer than this regardless of flow distance |
| z_discard_range | 2500 | srv, FCVAR_CHEAT | Discard Zombies farther away than this |
| z_do_tracers | 1 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Do we want tracers at all? |
| z_dont_clear | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - controls dont clear. generated |
| z_door_pound_damage | 60 | srv, FCVAR_REPLICATED | Director/Infected tuning - damage dealt for door pound. generated |
| z_door_reopen_interval | 0.5 | srv, FCVAR_CHEAT | Closed doors can be re-opened after this amount of time |
| z_door_retry_interval | 1 | srv, FCVAR_CHEAT | Interval at which blocked doors will try to reopen |
| z_escape_route_alpha | 25 | cl, FCVAR_CHEAT | Director/Infected tuning - controls escape route alpha. generated |
| z_escape_route_far | 500 | cl, FCVAR_NONE | Escape route draws segments that are this close to the local player |
| z_escape_route_force_visible | 0 | cl, FCVAR_CHEAT | Director/Infected tuning - toggles escape route visible (1 = on, 0 = off). generated |
| z_escape_route_near | 200 | cl, FCVAR_NONE | Escape route draws segments that are this far from the local player |
| z_escape_route_segment_fade_in_rate | 150 | cl, FCVAR_NONE | Director/Infected tuning - the rate for escape route segment fade in. generated |
| z_escape_route_segment_fade_out_rate | 150 | cl, FCVAR_NONE | Director/Infected tuning - the rate for escape route segment fade out. generated |
| z_experimental_blast_damage_probability | 100 | srv, FCVAR_CHEAT | Damage to zombie from explosion will use new cutouts - probability, % |
| z_exploding_force | 5000 | srv, FCVAR_NONE | Director/Infected tuning - the applied force for exploding. generated |
| z_exploding_health | 50 | srv, FCVAR_CHEAT | Exploding Zombie max health |
| z_exploding_inner_radius | 130 | srv, FCVAR_NONE | Director/Infected tuning - the effect radius for exploding inner. generated |
| z_exploding_outer_radius | 200 | srv, FCVAR_NONE | Director/Infected tuning - the effect radius for exploding outer. generated |
| z_exploding_shove_interval | 10 | srv, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for exploding shove. generated |
| z_exploding_shove_max | 5 | srv, FCVAR_CHEAT | Director/Infected tuning - the maximum value for exploding shove. generated |
| z_exploding_shove_min | 4 | srv, FCVAR_CHEAT | Director/Infected tuning - the minimum value for exploding shove. generated |
| z_exploding_speed | 175 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - movement speed for exploding. generated |
| z_exploding_splat | 50 | srv, FCVAR_CHEAT | Boomers splat instead of making a thud when taking this much falling damage |
| z_exploding_splat_radius | 200 | srv, FCVAR_CHEAT | Boomers splattering on the ground make survivors inside this radius it |
| z_expressions | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - controls expressions. generated |
| z_fallen_kill_suppress_time | 300 | srv, FCVAR_CHEAT | Director/Infected tuning - the time for fallen kill suppress. generated |
| z_fallen_max_count | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - the count for fallen max. generated |
| z_falling_land_forward_speed | 200 | srv, FCVAR_CHEAT | Minimum falling speed to cause a stumbling forward landing animation to occur |
| z_falling_land_hard_speed | 200 | srv, FCVAR_CHEAT | Minimum falling speed to cause a 'hard' landing animation to occur |
| z_falling_land_speed | 200 | srv, FCVAR_CHEAT | Minimum falling speed to cause a landing animation to occur |
| z_fatal_blast_incineration_probability | 0 | srv, FCVAR_NONE | Director/Infected tuning - controls fatal blast incineration probability. generated |
| z_fatal_blast_max_ragdolls | 16 | srv, FCVAR_NONE | Director/Infected tuning - controls fatal blast max ragdolls. generated |
| z_fatal_blast_min_ragdolls | 2 | srv, FCVAR_NONE | Director/Infected tuning - controls fatal blast min ragdolls. generated |
| z_female_boomer_spawn_chance | 25 | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Director/Infected tuning - the probability (0-1) for female boomer spawn. generated |
| z_finale_chance | 100 | srv, FCVAR_CHEAT | Director/Infected tuning - the probability (0-1) for finale. generated |
| z_finale_ghost_player_spawn_on_survivor | 1 | srv, FCVAR_CHEAT | If set to zero, ghost spawn warping in finale's put the ghost out of the world instead of cycling through survivors. |
| z_finale_spawn_mob_safety_range | 600 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for finale spawn mob safety. generated |
| z_finale_spawn_safety_range | 300 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for finale spawn safety. generated |
| z_finale_spawn_safety_range_override | 0.0 | srv, FCVAR_NONE | Director/Infected tuning - controls finale spawn safety range override. generated |
| z_finale_spawn_tank_safety_range | 600 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for finale spawn tank safety. generated |
| z_fog_spawn | 0 | srv, FCVAR_CHEAT | Set to 1 to use fogged areas as valid spawn areas |
| z_force_attack_from_sound_range | 750 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for force attack from sound. generated |
| z_forcezombiemodel | 0 | srv, FCVAR_CHEAT | remove variability in infected models and instead use the specified model from z_zombieforcemodelname |
| z_forcezombiemodelname | common_male01 | srv, FCVAR_CHEAT | base name for the model from the models/infected directory to use for all infected if z_forcezombiemodel is set. |
| z_forwardspeed | 450 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls forwardspeed. generated |
| z_friendly_fire_forgiveness | 1 | srv, FCVAR_CHEAT | Ignore friendly fire that appears to be unintentional. |
| z_frustration | 1 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls frustration. generated |
| z_frustration_blink_percent | 0.75 | cl, FCVAR_CHEAT | Director/Infected tuning - the percentage for frustration blink. generated |
| z_frustration_blink_rate | 10 | cl, FCVAR_CHEAT | Director/Infected tuning - the rate for frustration blink. generated |
| z_frustration_lifetime | 20 | srv, FCVAR_CHEAT | Frustration will accumulate for this many seconds before forcing an AI tank takeover |
| z_frustration_los_delay | 2 | srv, FCVAR_CHEAT | Director/Infected tuning - the delay before it happens for frustration line of sight. generated |
| z_frustration_spawn_delay | 10 | srv, FCVAR_CHEAT | Director/Infected tuning - the delay before it happens for frustration spawn. generated |
| z_gas_health | 250 | srv, FCVAR_CHEAT | Gas Zombie max health |
| z_gas_speed | 210 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - movement speed for gas. generated |
| z_ghost_ahead_flow | 500 | srv, cl, FCVAR_REPLICATED | Ghosts must be this far ahead of the survivors to materialize |
| z_ghost_checkpoint_spawn_interval | 30 | srv, FCVAR_CHEAT | Interval for spawning special zombies while survivors are in the checkpoint |
| z_ghost_cooldown | 0 | srv, FCVAR_NONE | Director/Infected tuning - the cooldown for ghost. generated |
| z_ghost_delay_max | 30 | srv, FCVAR_CHEAT | Director/Infected tuning - the maximum value for ghost delay. generated |
| z_ghost_delay_min | 20 | srv, FCVAR_CHEAT | Director/Infected tuning - the minimum value for ghost delay. generated |
| z_ghost_delay_minspawn | 3 | srv, FCVAR_REPLICATED | Director/Infected tuning - controls ghost delay minspawn. generated |
| z_ghost_duration | 1 | srv, FCVAR_NONE | dead PZs will become ghosts when they are this close to being able to spawn |
| z_ghost_finale_spawn_interval | 20 | srv, FCVAR_CHEAT | Interval for spawning special zombies during the finale |
| z_ghost_friction | 1.5 | srv, cl, FCVAR_REPLICATED | Director/Infected tuning - controls ghost friction. generated |
| z_ghost_group_spawn | 1 | srv, FCVAR_NONE | Should ghosts all spawn at once instead of a set time after death? |
| z_ghost_line_of_scrimmage_far | 2000 | srv, FCVAR_NONE | Director/Infected tuning - controls ghost line of scrimmage far. generated |
| z_ghost_line_of_scrimmage_near | 1000 | srv, FCVAR_NONE | Director/Infected tuning - controls ghost line of scrimmage near. generated |
| z_ghost_line_of_scrimmage_safety | 10 | srv, FCVAR_NONE | If the survivors are this close to the checkpoint, allow ghosts based on time |
| z_ghost_line_of_scrimmage_threat_bonus | 1000 | srv, FCVAR_NONE | Director/Infected tuning - the bonus amount for ghost line of scrimmage threat. generated |
| z_ghost_los_expected_progress | 1500 | srv, FCVAR_NONE | Director/Infected tuning - controls ghost line of sight expected progress. generated |
| z_ghost_offer_acceptance_time | 0 | srv, FCVAR_NONE | Ghosts who accept offers extend their timers to this much |
| z_ghost_offer_spawn_safety_time | 20 | srv, FCVAR_NONE | Ghost offers don't go to ghosts who spawn sooner than this |
| z_ghost_runner_spawn_multiplier | 0.5 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Director/Infected tuning - a scaling multiplier for ghost runner spawn. generated |
| z_ghost_runner_spawn_multiplier_dist | 3000 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Director/Infected tuning - controls ghost runner spawn multiplier dist. generated |
| z_ghost_spawn_distance | 300 | srv, FCVAR_NONE | ghosts will be placed this far ahead of survivors when they cross the line of scrimmage |
| z_ghost_spawn_in_start | 0 | srv, FCVAR_CHEAT | Allow ghosts to materialize while players are in the start area |
| z_ghost_spawn_interval | 60 | srv, FCVAR_CHEAT | Interval for spawning special zombies |
| z_ghost_speed | 450 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - movement speed for ghost. generated |
| z_ghost_travel_distance | 1000 | srv, FCVAR_CHEAT | Ghosts this far away from survivors in travel distance can materialize regardless of linear distance from survivors |
| z_gib_despawn_time | 10.0f | cl, FCVAR_CHEAT | Director/Infected tuning - the time for gib despawn. generated |
| z_gib_explosion_force_factor | 0.1 | srv, FCVAR_CHEAT | Director/Infected tuning - a scaling factor for gib explosion force. generated |
| z_gib_force_factor | 10.0 | srv, FCVAR_CHEAT | Director/Infected tuning - a scaling factor for gib force. generated |
| z_gib_limb_distance | 400 | cl, FCVAR_CHEAT | Rifles and sniper rifles can dismember at this range |
| z_gib_limb_distance_zoomed | 800 | cl, FCVAR_CHEAT | Sniper rifles can dismember at this range when zoomed |
| z_gib_spread_force | 10000 | cl, FCVAR_NONE | Director/Infected tuning - the applied force for gib spread. generated |
| z_gib_spread_randomize | 0.1 | cl, FCVAR_NONE | Director/Infected tuning - controls gib spread randomize. generated |
| z_gib_spread_torque | 150 | cl, FCVAR_NONE | Director/Infected tuning - controls gib spread torque. generated |
| z_gibs_per_frame | 2 | cl, FCVAR_CHEAT | Director/Infected tuning - controls gibs per frame. generated |
| z_grab_force | 0 | srv, FCVAR_CHEAT | For testing - always grab ledges regardless of estimated falling damage |
| z_grab_ledges_solo | 0 | srv, FCVAR_CHEAT | For testing - grab ledges even if you're the last survivor |
| z_gun_damage | 10 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - damage dealt for gun. generated |
| z_gun_debug_player_index | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - toggles gun player index (1 = on, 0 = off). generated |
| z_gun_debug_spread | 0 | srv, cl, FCVAR_GAMEDLL, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - toggles gun spread (1 = on, 0 = off). generated |
| z_gun_force | 300 | srv, FCVAR_CHEAT | Director/Infected tuning - the applied force for gun. generated |
| z_gun_horiz_punch | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Toggles horizontal punchangles for guns |
| z_gun_kick | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Firing a gun can knock the player's view this amount of the current spread |
| z_gun_physics_force | 25 | srv, FCVAR_CHEAT | How hard we push things that aren't players or doors. |
| z_gun_range | 75 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - the effective range for gun. generated |
| z_gun_stun_duration | 1.25 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - how long it lasts for gun stun. generated |
| z_gun_survivor_force | 200 | srv, FCVAR_CHEAT | Director/Infected tuning - the applied force for gun survivor. generated |
| z_gun_survivor_friend_push | 1 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Allow survivors to push survivors with a right click. |
| z_gun_survivor_shove_dot | 0.95 | srv, FCVAR_CHEAT | Max dot of a shove swing that can push a fellow survivor |
| z_gun_swing_coop_max_penalty | 8 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Director/Infected tuning - the penalty amount for gun swing coop max. generated |
| z_gun_swing_coop_min_penalty | 5 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Director/Infected tuning - the penalty amount for gun swing coop min. generated |
| z_gun_swing_duration | 0.2 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - how long it lasts for gun swing. generated |
| z_gun_swing_interval | 0.7 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for gun swing. generated |
| z_gun_swing_vs_amt_penalty | 1.0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Director/Infected tuning - the penalty amount for gun swing vs amt. generated |
| z_gun_swing_vs_cooldown | 1.0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Director/Infected tuning - the cooldown for gun swing vs. generated |
| z_gun_swing_vs_max_penalty | 6 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Director/Infected tuning - the penalty amount for gun swing vs max. generated |
| z_gun_swing_vs_min_penalty | 3 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Director/Infected tuning - the penalty amount for gun swing vs min. generated |
| z_gun_swing_vs_restore_time | 4.0 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED | Director/Infected tuning - the time for gun swing vs restore. generated |
| z_gun_vertical_punch | 1 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Toggles vertical punchangles for guns |
| z_head_damage_causes_wounds | 0 | srv, FCVAR_NONE | Head damage with any weapon can cause wounds. Used in realism mode. |
| z_health | 50 | srv, FCVAR_CHEAT | Zombie max health |
| z_hear_gunfire_range | 200 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for hear gunfire. generated |
| z_hear_runner_far_range | 750 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for hear runner far. generated |
| z_hear_runner_near_range | 500 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for hear runner near. generated |
| z_hit_chainsawer_factor | 0.5 | srv, FCVAR_CHEAT | Damage multiplier if zombie hits someone using a chainsaw |
| z_hit_from_behind_cosine | 0.0 | srv, FCVAR_CHEAT | Director/Infected tuning - controls hit from behind cosine. generated |
| z_hit_from_behind_factor | 0.5 | srv, FCVAR_CHEAT | Damage multiplier if zombie hits Survivor from behind |
| z_hit_incap_factor_easy | 0.1 | srv, FCVAR_CHEAT | Damage multiplier if zombie hits incapacitated Survivor |
| z_hit_incap_factor_expert | 1.0 | srv, FCVAR_CHEAT | Damage multiplier if zombie hits incapacitated Survivor |
| z_hit_incap_factor_hard | 1.0 | srv, FCVAR_CHEAT | Damage multiplier if zombie hits incapacitated Survivor |
| z_hit_incap_factor_normal | 1.0 | srv, FCVAR_CHEAT | Damage multiplier if zombie hits incapacitated Survivor |
| z_holiday_gift_drop_chance | 0.3 | srv, FCVAR_GAMEDLL, FCVAR_CHEAT | Director/Infected tuning - the probability (0-1) for holiday gift drop. generated |
| z_hunter_ground_normal | 0.2 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls hunter ground normal. generated |
| z_hunter_health | 250 | srv, FCVAR_CHEAT | Zombie max health |
| z_hunter_limit | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - the limit for hunter. generated |
| z_hunter_lunge_distance | 750 | srv, FCVAR_NONE | Distance at which bot hunters will try to lunge |
| z_hunter_lunge_pitch | 25 | srv, FCVAR_NONE | Extra pitch bot hunters will lunge with at their max range (goes to 0 when bots are lunging up close) |
| z_hunter_lunge_stagger_time | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - the time for hunter lunge stagger. generated |
| z_hunter_max_pounce_bonus_damage | 24 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Director/Infected tuning - damage dealt for hunter max pounce bonus. generated |
| z_hunter_speed | 300 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - movement speed for hunter. generated |
| z_increment_head | Command | srv, FCVAR_CHEAT | Switch to next head bodygroup |
| z_increment_lower | Command | srv, FCVAR_CHEAT | Switch to next lower body bodygroup |
| z_increment_skin | Command | srv, FCVAR_CHEAT | Switch to next skin |
| z_increment_upper | Command | srv, FCVAR_CHEAT | Switch to next upper body bodygroup |
| z_infected_burn_strength | 0.9 | cl, FCVAR_CHEAT | Director/Infected tuning - controls infected burn strength. generated |
| z_infected_damage_cutouts | 1 | srv, cl, FCVAR_REPLICATED | Director/Infected tuning - controls infected damage cutouts. generated |
| z_Infected_debug | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles this behavior (1 = on, 0 = off). generated |
| z_infected_decals | 0 | cl, FCVAR_NONE | Director/Infected tuning - controls infected decals. generated |
| z_infected_flashlight | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - controls infected flashlight. generated |
| z_infected_gib_count | 1 | cl, FCVAR_NONE | Director/Infected tuning - the count for infected gib. generated |
| z_infected_gib_max_speed | 500 | cl, FCVAR_NONE | Director/Infected tuning - movement speed for infected gib max. generated |
| z_infected_gib_min_speed | 300 | cl, FCVAR_NONE | Director/Infected tuning - movement speed for infected gib min. generated |
| z_infected_invuln | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - controls infected invuln. generated |
| z_infected_move | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - controls infected move. generated |
| z_infected_shadows | 1 | cl, FCVAR_NONE | Director/Infected tuning - controls infected shadows. generated |
| z_infected_tinting | 1 | srv, cl, FCVAR_REPLICATED | Director/Infected tuning - controls infected tinting. generated |
| z_it_decay_rate | 0.001 | cl, FCVAR_NONE | How fast the IT effect dies |
| z_jockey_area_current_factor | 1.0 | srv, FCVAR_CHEAT | Director/Infected tuning - a scaling factor for jockey area current. generated |
| z_jockey_area_hazard_bonus | 3000.0 | srv, FCVAR_CHEAT | Director/Infected tuning - the bonus amount for jockey area hazard. generated |
| z_jockey_area_range_factor | 2.0 | srv, FCVAR_CHEAT | Director/Infected tuning - a scaling factor for jockey area range. generated |
| z_jockey_area_visibility_factor | 500.0 | srv, FCVAR_CHEAT | Director/Infected tuning - a scaling factor for jockey area visibility. generated |
| z_jockey_attach_delay | 0.2 | cl, FCVAR_CHEAT | Time between hitting a player and visually attaching |
| z_jockey_blend_rate | 1.0 | srv, FCVAR_CHEAT | Director/Infected tuning - the rate for jockey blend. generated |
| z_jockey_control_max | 0.8 | srv, FCVAR_CHEAT | Director/Infected tuning - the maximum value for jockey control. generated |
| z_jockey_control_min | 0.8 | srv, FCVAR_CHEAT | Director/Infected tuning - the minimum value for jockey control. generated |
| z_jockey_control_variance | 0.7 | srv, FCVAR_CHEAT | Director/Infected tuning - controls jockey control variance. generated |
| z_jockey_debug | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles this behavior (1 = on, 0 = off). generated |
| z_jockey_health | 325 | srv, FCVAR_CHEAT | Zombie max health |
| z_jockey_leap_again_timer | 5.0 | srv, FCVAR_CHEAT | How long after a dismount before the jockey can leap again. |
| z_jockey_leap_range | 200 | srv, FCVAR_CHEAT | If victim is this close, leap at them |
| z_jockey_leap_time | 1.0 | srv, FCVAR_CHEAT | Time allowed between jockey bot leaps. |
| z_jockey_limit | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - the limit for jockey. generated |
| z_jockey_lookahead | 400.0 | srv, FCVAR_CHEAT | Director/Infected tuning - controls jockey lookahead. generated |
| z_jockey_min_ledge_distance | 200.0f | srv, FCVAR_CHEAT | z-delta required for the jockey to try to run you off a ledge |
| z_jockey_min_mounted_speed | 0.6 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - movement speed for jockey min mounted. generated |
| z_jockey_pounced_surv_bark | 1 | srv, FCVAR_CHEAT | Select between behaviors for survivor shouts when pounced by jockey. 0 dispatches a SurvivorJockeyed concept to all players via THEN_ANY, 1 dispatches SurvivorJockeyed only to the pounced player and SurvivorJockeyedOther to all other players. |
| z_jockey_ride_damage | 4 | srv, FCVAR_CHEAT | Director/Infected tuning - damage dealt for jockey ride. generated |
| z_jockey_ride_damage_delay | 1.0 | srv, FCVAR_CHEAT | Director/Infected tuning - the delay before it happens for jockey ride damage. generated |
| z_jockey_ride_damage_interval | 1.0 | srv, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for jockey ride damage. generated |
| z_jockey_ride_hazard_scan_distance | 500.0 | srv, FCVAR_CHEAT | Director/Infected tuning - the distance for jockey ride hazard scan. generated |
| z_jockey_ride_scan_distance | 800.0 | srv, FCVAR_CHEAT | Director/Infected tuning - the distance for jockey ride scan. generated |
| z_jockey_ride_scan_interval | 3.0 | srv, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for jockey ride scan. generated |
| z_jockey_speed | 250.0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - movement speed for jockey. generated |
| z_jockey_speed_blend | 2.0 | srv, FCVAR_CHEAT | Director/Infected tuning - controls jockey speed blend. generated |
| z_jockey_stagger_amount | 0.0 | srv, FCVAR_CHEAT | Director/Infected tuning - controls jockey stagger amount. generated |
| z_jockey_stagger_speed | 2.0 | srv, FCVAR_CHEAT | Director/Infected tuning - movement speed for jockey stagger. generated |
| z_kill | Command | srv, FCVAR_CHEAT | Kill the pointed-at common infected |
| z_large_volume_mob_too_far_xy | 1600 | srv, FCVAR_CHEAT | Director/Infected tuning - controls large volume mob too far xy. generated |
| z_large_volume_mob_too_far_z | 128 | srv, FCVAR_CHEAT | Director/Infected tuning - controls large volume mob too far z. generated |
| z_last_area_update_tolerance | 4.0 | srv, FCVAR_CHEAT | Distance a character needs to travel in order to invalidate cached area |
| z_last_man_run_interval | 3 | srv, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for last man run. generated |
| z_lean_wall_align_speed | 300 | srv, FCVAR_CHEAT | Director/Infected tuning - movement speed for lean wall align. generated |
| z_leap_attach_distance | 60.0 | srv, FCVAR_CHEAT | Director/Infected tuning - the distance for leap attach. generated |
| z_leap_cooldown | 0.0 | srv, cl, FCVAR_REPLICATED | Cooldown after leap where zombies can't attack |
| z_leap_far_attach_delay | 0.4 | srv, FCVAR_CHEAT | Director/Infected tuning - the delay before it happens for leap far attach. generated |
| z_leap_force_attach_distance | 40.0 | srv, FCVAR_CHEAT | Director/Infected tuning - the distance for leap force attach. generated |
| z_leap_interval | 0.5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for leap. generated |
| z_leap_interval_post_incap | 30.0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls leap interval post incap. generated |
| z_leap_interval_post_ride | 6.0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls leap interval post ride. generated |
| z_leap_max_distance | 200.0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - the distance for leap max. generated |
| z_leap_power | 400 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls leap power. generated |
| z_look_at_local_player | 0 | srv, FCVAR_CHEAT | For demo purposes |
| z_lunge_cooldown | 0.1 | srv, cl, FCVAR_REPLICATED | Cooldown after lunge where zombies can't attack |
| z_lunge_interval | 0.1 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for lunge. generated |
| z_lunge_power | 600 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls lunge power. generated |
| z_lunge_reflect | 0 | srv, cl, FCVAR_REPLICATED | Reflects wall-kick lunges |
| z_lunge_up | 200 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls lunge up. generated |
| z_max_blood_scale | 3 | cl, FCVAR_CHEAT | The biggest starting scale a blood puff can be. |
| z_max_hunter_pounce_stagger_duration | 0.5 | srv, FCVAR_CHEAT | Max time a PZ staggers when bashed by a survivor that was pounced by said hunter. |
| z_max_neighbor_range | 200 | srv, FCVAR_CHEAT | Max range for neighbor collection for avoidance |
| z_max_path_length | 5000 | srv, FCVAR_CHEAT | Director/Infected tuning - controls max path length. generated |
| z_max_player_zombies | 4 | srv, cl, FCVAR_REPLICATED | Max number of humans that can be controlling zombies at one time. |
| z_max_stagger_duration | 6 | srv, FCVAR_CHEAT | Max time a PZ staggers when bashed by a survivor. |
| z_max_survivor_damage | 300 | srv, FCVAR_NONE | Director/Infected tuning - damage dealt for max survivor. generated |
| z_mega_mob_size | 50 | srv, FCVAR_CHEAT | Director/Infected tuning - the size for mega mob. generated |
| z_mega_mob_spawn_max_interval | 900 | srv, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for mega mob spawn max. generated |
| z_mega_mob_spawn_min_interval | 420 | srv, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for mega mob spawn min. generated |
| z_min_ladder_mount_dot | 0.5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Minimum 2D dot product from player's view to a ladder to be able to grab it |
| z_minigun_atomize | 0 | srv, FCVAR_NONE | minigun should atomize zombies |
| z_minigun_cooldown_time | 3 | srv, FCVAR_CHEAT | Minigun cooldown time |
| z_minigun_damage_rate | 48000 | srv, FCVAR_CHEAT | Minigun damage rate, in health/minute |
| z_minigun_debug | 0 | srv, cl, FCVAR_REPLICATED | Director/Infected tuning - toggles minigun (1 = on, 0 = off). generated |
| z_minigun_fire_anim_speed | 1 | srv, cl, FCVAR_REPLICATED | cycle rate for main sequence when firing miniguns |
| z_minigun_fire_think_interval | 0.2 | srv, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for minigun fire think. generated |
| z_minigun_firing_speed | 15 | srv, cl, FCVAR_REPLICATED | Director/Infected tuning - movement speed for minigun firing. generated |
| z_minigun_overheat_time | 20 | srv, FCVAR_CHEAT | Minigun overheat time |
| z_minigun_particles | 1 | cl, FCVAR_NONE | 1=attachment, 2=control points (like smoker_tongue drip) |
| z_minigun_rate_of_fire | 1500 | srv, FCVAR_CHEAT | Minigun rate of fire, in bullets/minute |
| z_minigun_spin_down_speed | 4 | srv, cl, FCVAR_REPLICATED | Director/Infected tuning - movement speed for minigun spin down. generated |
| z_minigun_spin_up_speed | 15 | srv, cl, FCVAR_REPLICATED | Director/Infected tuning - movement speed for minigun spin up. generated |
| z_minigun_spread | 7 | srv, cl, FCVAR_REPLICATED | Minigun spray in degrees from forward |
| z_minigun_stand_distance | 36 | srv, cl, FCVAR_REPLICATED | Director/Infected tuning - the distance for minigun stand. generated |
| z_minion_aim_tolerance | 0.05 | srv, FCVAR_CHEAT | Director/Infected tuning - controls minion aim tolerance. generated |
| z_minion_limit | 3 | srv, FCVAR_CHEAT | Director/Infected tuning - the limit for minion. generated |
| z_mob_min_notify_count | 10 | srv, FCVAR_CHEAT | Mobs at least this large trigger 'mob' events |
| z_mob_music_size | 2 | srv, FCVAR_CHEAT | Spotting a mob this large plays music |
| z_mob_population_density | 0.0064 | srv, FCVAR_CHEAT | Density of mob spawns, per square inch (0.0064 = 4 per 1x1 nav area) |
| z_mob_recharge_rate | 0.0025 | srv, FCVAR_CHEAT | Director/Infected tuning - the rate for mob recharge. generated |
| z_mob_sacrifice_timeout | 5 | srv, FCVAR_CHEAT | Director/Infected tuning - controls mob sacrifice timeout. generated |
| z_mob_simple_shadows | 0 | cl, FCVAR_NONE | Control shadow quality on mobs: 0 - full shadows, 1 - blobby, 2 - no shadows |
| z_mob_spawn_finale_size | 20 | srv, FCVAR_CHEAT | Director/Infected tuning - the size for mob spawn finale. generated |
| z_mob_spawn_max_interval_easy | 240 | srv, FCVAR_CHEAT | Director/Infected tuning - controls mob spawn max interval easy. generated |
| z_mob_spawn_max_interval_expert | 180 | srv, FCVAR_CHEAT | Director/Infected tuning - controls mob spawn max interval expert. generated |
| z_mob_spawn_max_interval_hard | 180 | srv, FCVAR_CHEAT | Director/Infected tuning - controls mob spawn max interval hard. generated |
| z_mob_spawn_max_interval_normal | 180 | srv, FCVAR_CHEAT | Director/Infected tuning - controls mob spawn max interval normal. generated |
| z_mob_spawn_max_size | 30 | srv, FCVAR_CHEAT | Director/Infected tuning - the size for mob spawn max. generated |
| z_mob_spawn_min_interval_easy | 120 | srv, FCVAR_CHEAT | Director/Infected tuning - controls mob spawn min interval easy. generated |
| z_mob_spawn_min_interval_expert | 90 | srv, FCVAR_CHEAT | Director/Infected tuning - controls mob spawn min interval expert. generated |
| z_mob_spawn_min_interval_hard | 90 | srv, FCVAR_CHEAT | Director/Infected tuning - controls mob spawn min interval hard. generated |
| z_mob_spawn_min_interval_normal | 90 | srv, FCVAR_CHEAT | Director/Infected tuning - controls mob spawn min interval normal. generated |
| z_mob_spawn_min_size | 10 | srv, FCVAR_CHEAT | Director/Infected tuning - the size for mob spawn min. generated |
| z_mounted_gun_fire_think_interval | 0.05 | srv, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for mounted gun fire think. generated |
| z_must_wander | 0 | srv, FCVAR_CHEAT | For testing. 0: default. 1: wandering zombies don't sit/lie down. -1: wandering zombies always sit/lie down. |
| z_mute_infected | 0 | srv, FCVAR_CHEAT | If nonzero, common infected will not growl, yell, etc |
| z_nav_debug | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles this behavior (1 = on, 0 = off). generated |
| z_network_compression | 1 | eng, FCVAR_NONE | Enables bz2 compression |
| z_nightvision_b | 128 | cl, FCVAR_ARCHIVE | Director/Infected tuning - controls nightvision b. generated |
| z_nightvision_g | 192 | cl, FCVAR_ARCHIVE | Director/Infected tuning - controls nightvision g. generated |
| z_nightvision_r | 255 | cl, FCVAR_ARCHIVE | Director/Infected tuning - controls nightvision r. generated |
| z_no_cull | 0 | srv, FCVAR_CHEAT | If nonzero, the Director will not cull common infected |
| z_noise_level_display | 0 | srv, FCVAR_CHEAT | Show noise levels on players? |
| z_noise_level_fade_rate | 40 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | How much noise we lose each tick, after hold_time expires. |
| z_noise_level_footstep | 135 | srv, FCVAR_CHEAT | How much noise we make with a footstep. |
| z_noise_level_hold_time | 0.5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | How long we hold a given noise level before it starts to fade. |
| z_noise_level_max | 135 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | The highest the noise level can go. |
| z_noise_level_vocalize | 135 | srv, FCVAR_CHEAT | How much noise we make when we say things. |
| z_non_head_damage_factor_easy | 2 | srv, FCVAR_CHEAT | Damage to zombie from non-headshots is multiplied by this factor |
| z_non_head_damage_factor_expert | 0.5 | srv, FCVAR_CHEAT | Damage to zombie from non-headshots is multiplied by this factor |
| z_non_head_damage_factor_hard | 0.75 | srv, FCVAR_CHEAT | Damage to zombie from non-headshots is multiplied by this factor |
| z_non_head_damage_factor_multiplier | 1.0 | srv, FCVAR_NONE | Damage to zombie from non-headshots is multiplied by this factor. Used in realism mode. |
| z_non_head_damage_factor_normal | 1.0 | srv, FCVAR_CHEAT | Damage to zombie from non-headshots is multiplied by this factor |
| z_notice_it_range | 1500 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for notice it. generated |
| z_notice_near_range | 100 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for notice near. generated |
| z_play_activity | Command | srv, FCVAR_CHEAT | Play a specific activity on the pointed-at common infected |
| z_player_lunge_up | 150 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls player lunge up. generated |
| z_player_zombie_debug | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles player (1 = on, 0 = off). generated |
| z_player_zombie_land_delay | 0.5 | srv, FCVAR_CHEAT | Director/Infected tuning - the delay before it happens for player zombie land. generated |
| z_population | default | srv, FCVAR_NONE | Default population on the current map (saved/loaded in the nav mesh) |
| z_pounce_allow_partial_hidden | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles pounce partial hidden (1 = on, 0 = off). generated |
| z_pounce_crouch_delay | 1 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - the delay before it happens for pounce crouch. generated |
| z_pounce_damage | 5 | srv, FCVAR_CHEAT | Director/Infected tuning - damage dealt for pounce. generated |
| z_pounce_damage_delay | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - the delay before it happens for pounce damage. generated |
| z_pounce_damage_interrupt | 50 | srv, FCVAR_CHEAT | Taking this much damage interrupts a pounce attempt |
| z_pounce_damage_interval | 0.5 | srv, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for pounce damage. generated |
| z_pounce_delay | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - the delay before it happens for pounce. generated |
| z_pounce_door_damage | 500 | srv, FCVAR_CHEAT | Director/Infected tuning - damage dealt for pounce door. generated |
| z_pounce_shake_amplitude | 4 | srv, FCVAR_NONE | Director/Infected tuning - controls pounce shake amplitude. generated |
| z_pounce_shake_duration | 1.5 | srv, FCVAR_NONE | Director/Infected tuning - how long it lasts for pounce shake. generated |
| z_pounce_shake_radius | 250 | srv, FCVAR_NONE | Director/Infected tuning - the effect radius for pounce shake. generated |
| z_pounce_silence_range | 500 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for pounce silence. generated |
| z_pounce_stumble_force | 5 | srv, FCVAR_CHEAT | Force of the stumble effect when a hunter pounces on someone |
| z_pounce_stumble_radius | 0 | srv, FCVAR_NONE | Radius of the stumble effect when a hunter pounces on someone |
| z_prevent_burrowing | 1 | srv, FCVAR_CHEAT | Use extra tracelines to prevent burrowing zombies |
| z_puking_eye_height | 44 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - the height for puking eye. generated |
| z_push_force | 2000 | srv, FCVAR_CHEAT | Director/Infected tuning - the applied force for push. generated |
| z_push_mass_max | 200 | srv, FCVAR_CHEAT | Director/Infected tuning - the maximum value for push mass. generated |
| z_pushaway_force | 100 | srv, FCVAR_CHEAT | How hard the infected shove non-IT Survivors out of their way to reach the IT victim |
| z_ragdoll_discard_range | 2000 | srv, FCVAR_NONE | Discard ragdolls farther away than this |
| z_ragdoll_impact_strength | 500 | cl, FCVAR_NONE | Director/Infected tuning - controls ragdoll impact strength. generated |
| z_randombodygroups | 1 | srv, FCVAR_CHEAT | Set to zero to disable random body groups on infected |
| z_randomskins | 1 | srv, FCVAR_CHEAT | Set to zero to disable random skins on infected |
| z_reload_chatter_debug | 0 | srv, FCVAR_CHEAT | Should we give devtext explanations of why we didn't say "Reloading"? |
| z_reload_chatter_intensity | 0.25 | srv, FCVAR_CHEAT | Intensity level at which players start saying "Reloading" |
| z_reload_chatter_nearby_friend_range | 600 | srv, FCVAR_CHEAT | A friend needs to be this close to say"Reloading" |
| z_reload_chatter_recent_enemy | 1.5 | srv, FCVAR_CHEAT | An enemy needs to have been seen this recently to say "Reloading" |
| z_reload_chatter_shotgun_ammo_threshold | 6 | srv, FCVAR_CHEAT | Players don't say "Reloading" when reloading a shotgun that has this many shells already |
| z_reload_chatter_shotgun_interval | 10 | srv, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for reload chatter shotgun. generated |
| z_removeitems | Command | srv, FCVAR_CHEAT | Removes all items from survivors |
| z_reserved_wanderers | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - controls reserved wanderers. generated |
| z_reset_population_counter | Command | srv, FCVAR_CHEAT | For debugging |
| z_respawn_distance | 100 | srv, FCVAR_CHEAT | Infected can try a respawn within this far of their original spawn |
| z_respawn_interval | 10 | srv, FCVAR_CHEAT | Infected can try a respawn within this many seconds of spawning |
| z_restrict_team_change | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - controls restrict team change. generated |
| z_round_start_attack_prevention | 1 | srv, cl, FCVAR_REPLICATED | How many seconds after round start until a player is allowed to use a weapon. |
| z_round_start_replacement_time | 30 | srv, FCVAR_CHEAT | Director/Infected tuning - the time for round start replacement. generated |
| z_run_exertion_interval | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for run exertion. generated |
| z_safe_spawn_range | 250 | srv, FCVAR_CHEAT | Minimum range for spawning special zombies |
| z_scout_mob_spawn_range | 3000 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for scout mob spawn. generated |
| z_scrimmage_a_far | 255 | cl, FCVAR_NONE | Director/Infected tuning - controls scrimmage a far. generated |
| z_scrimmage_a_near | 10 | cl, FCVAR_NONE | Director/Infected tuning - controls scrimmage a near. generated |
| z_scrimmage_b | 0 | cl, FCVAR_NONE | Director/Infected tuning - controls scrimmage b. generated |
| z_scrimmage_creep_delay | 30 | srv, cl, FCVAR_REPLICATED | Director/Infected tuning - the delay before it happens for scrimmage creep. generated |
| z_scrimmage_creep_rate | 50 | srv, cl, FCVAR_REPLICATED | Director/Infected tuning - the rate for scrimmage creep. generated |
| z_scrimmage_debug | 0 | cl, FCVAR_NONE | Director/Infected tuning - toggles scrimmage (1 = on, 0 = off). generated |
| z_scrimmage_far | 3000 | cl, FCVAR_NONE | Director/Infected tuning - controls scrimmage far. generated |
| z_scrimmage_g | 255 | cl, FCVAR_NONE | Director/Infected tuning - controls scrimmage g. generated |
| z_scrimmage_height | 50 | cl, FCVAR_NONE | Director/Infected tuning - the height for scrimmage. generated |
| z_scrimmage_r | 0 | cl, FCVAR_NONE | Director/Infected tuning - controls scrimmage r. generated |
| z_scrimmage_reset | 0 | cl, FCVAR_NONE | Director/Infected tuning - controls scrimmage reset. generated |
| z_scrimmage_sphere | 1 | srv, FCVAR_NONE | Director/Infected tuning - controls scrimmage sphere. generated |
| z_scrimmage_yardline_a_far | 25 | cl, FCVAR_NONE | Director/Infected tuning - controls scrimmage yardline a far. generated |
| z_scrimmage_yardline_a_near | 15 | cl, FCVAR_NONE | Director/Infected tuning - controls scrimmage yardline a near. generated |
| z_scrimmage_yardline_b | 0 | cl, FCVAR_NONE | Director/Infected tuning - controls scrimmage yardline b. generated |
| z_scrimmage_yardline_far | 500 | cl, FCVAR_NONE | Director/Infected tuning - controls scrimmage yardline far. generated |
| z_scrimmage_yardline_g | 255 | cl, FCVAR_NONE | Director/Infected tuning - controls scrimmage yardline g. generated |
| z_scrimmage_yardline_height | 6 | cl, FCVAR_NONE | Director/Infected tuning - the height for scrimmage yardline. generated |
| z_scrimmage_yardline_r | 0 | cl, FCVAR_NONE | Director/Infected tuning - controls scrimmage yardline r. generated |
| z_scrimmage_yardline_width | 12 | cl, FCVAR_NONE | Director/Infected tuning - the width for scrimmage yardline. generated |
| z_shotgun_bonus_damage_multiplier | 5 | srv, FCVAR_CHEAT | The multiplier to damage from a shotgun pellet within z_shotgun_bonus_damage_range range. |
| z_shotgun_bonus_damage_range | 100 | srv, FCVAR_CHEAT | A shotgun pellet hitting a common infected within this distance will get the z_shotgun_bonus_damage_multiplier bonus. |
| z_shove_friend_speed | 130 | srv, FCVAR_CHEAT | Director/Infected tuning - movement speed for shove friend. generated |
| z_show_bottlenecks | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles bottlenecks (1 = on, 0 = off). generated |
| z_show_clear | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles clear (1 = on, 0 = off). generated |
| z_show_completely_visible_to_survivor_team | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles completely visible to (1 = on, 0 = off). generated |
| z_show_damaging | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles damaging (1 = on, 0 = off). generated |
| z_show_escape_route | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles escape route (1 = on, 0 = off). generated |
| z_show_flow_delta | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles flow delta (1 = on, 0 = off). generated |
| z_show_flow_distance | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - the distance for show flow. generated |
| z_show_infected | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles this behavior (1 = on, 0 = off). generated |
| z_show_last_area | 0 | srv, FCVAR_CHEAT | Draws a line from each player to the center of their last known nav area |
| z_show_mutually_visible_set | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles mutually visible set (1 = on, 0 = off). generated |
| z_show_population_density | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles population density (1 = on, 0 = off). generated |
| z_show_potentially_visible | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles potentially visible (1 = on, 0 = off). generated |
| z_show_potentially_visible_to_survivor_team | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles potentially visible to (1 = on, 0 = off). generated |
| z_show_swings | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - toggles swings (1 = on, 0 = off). generated |
| z_show_traffic | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles traffic (1 = on, 0 = off). generated |
| z_sidespeed | 450 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls sidespeed. generated |
| z_skip_wounds | 0 | srv, FCVAR_RELEASE | Director/Infected tuning - controls skip wounds. generated |
| z_skirmish_spawn_max_interval | 90 | srv, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for skirmish spawn max. generated |
| z_skirmish_spawn_max_size | 4 | srv, FCVAR_CHEAT | Director/Infected tuning - the size for skirmish spawn max. generated |
| z_skirmish_spawn_min_interval | 45 | srv, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for skirmish spawn min. generated |
| z_skirmish_spawn_min_size | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - the size for skirmish spawn min. generated |
| z_smoker_limit | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - the limit for smoker. generated |
| z_spawn | Command | srv, FCVAR_CHEAT | <tank\|boomer\|smoker\|witch\|hunter\|spitter\|jockey\|charger\|mob\|common> <auto> <ragdoll> <area>. Spawns the specified zombie(s) under your cursor, or out in the world/in the targetted nav area if auto or area is specified. |
| z_spawn_const_ang | Command | srv, FCVAR_CHEAT | z_spawn will spawn new zombies at the yaw angle specified. Pass no arguments to disable. |
| z_spawn_const_distance | -1 | srv, FCVAR_CHEAT | If positive, it's the distance from the player where z_spawn spawns a character (as opposed to raycasting to the nearest obstacle) |
| z_spawn_const_pos | Command | srv, FCVAR_CHEAT | z_spawn will spawn new zombies at the x y z coordinates specified. Pass no arguments to disable. |
| z_spawn_flow_limit | 1500 | srv, FCVAR_CHEAT | Closest map-flow distance, in Infected ahead of the Survivors, at which the Director may spawn them. generated |
| z_spawn_health | 0 | srv, FCVAR_CHEAT | If non-0, health given to a zombie spawned with z_spawn |
| z_spawn_height | 12 | srv, FCVAR_CHEAT | Height above ground z_spawn places new infected |
| z_spawn_mobs_behind_chance | 75 | srv, FCVAR_CHEAT | Percentage chance that a mob will spawn behind the Survivor team |
| z_spawn_mobs_from_selected_set | 0 | srv, FCVAR_CHEAT | Spawn subsequent mobs from the currently selected set via the nav mesh editor |
| z_spawn_old | Command | srv, FCVAR_CHEAT | [OLD VERSION] <tank\|boomer\|smoker\|witch\|hunter\|spitter\|jockey\|charger\|mob\|common> <auto> <ragdoll> <area>. Spawns the specified zombie(s) under your cursor, or out in the world/in the targetted nav area if auto or area is specified. |
| z_spawn_range | 1500 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for spawn. generated |
| z_spawn_safety_range | 550 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for spawn safety. generated |
| z_spawn_speed | 450 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - movement speed for spawn. generated |
| z_spec_nightvision | 1 | srv, cl, FCVAR_REPLICATED | In-eye spectators will see 0=no glow, 1=normal glow, 2=weak glow |
| z_special_burn_dmg_scale | 3 | srv, FCVAR_CHEAT | Director/Infected tuning - a scaling multiplier for special burn dmg. generated |
| z_special_spawn_interval | 45 | srv, FCVAR_CHEAT | Interval for spawning special zombies |
| z_speed | 250 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - movement speed. generated |
| z_spew_areas | 0 | srv, FCVAR_CHEAT | Director/Infected tuning - controls spew areas. generated |
| z_spit_detonate_delay | 0.1 | srv, FCVAR_CHEAT | Director/Infected tuning - the delay before it happens for spit detonate. generated |
| z_spit_interval | 20 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for spit. generated |
| z_spit_latency | 0.3 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls spit latency. generated |
| z_spit_range | 900 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - the effective range for spit. generated |
| z_spit_spread_delay | 0.2 | srv, FCVAR_CHEAT | Director/Infected tuning - the delay before it happens for spit spread. generated |
| z_spit_velocity | 900 | srv, FCVAR_CHEAT | Director/Infected tuning - controls spit velocity. generated |
| z_spitter_health | 100 | srv, FCVAR_CHEAT | Spitter zombie max health |
| z_spitter_high_chance | 10 | srv, FCVAR_CHEAT | Director/Infected tuning - the probability (0-1) for spitter high. generated |
| z_spitter_limit | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - the limit for spitter. generated |
| z_spitter_max_wait_time | 30 | srv, FCVAR_CHEAT | Director/Infected tuning - the time for spitter max wait. generated |
| z_spitter_range | 850 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for spitter. generated |
| z_spitter_speed | 210 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - movement speed for spitter. generated |
| z_splat_survivor_pitch_max | 25 | srv, FCVAR_CHEAT | Director/Infected tuning - the maximum value for splat survivor pitch. generated |
| z_splat_survivor_pitch_min | 15 | srv, FCVAR_CHEAT | Director/Infected tuning - the minimum value for splat survivor pitch. generated |
| z_splat_survivor_shake_amplitude | 50 | srv, FCVAR_CHEAT | Director/Infected tuning - controls splat survivor shake amplitude. generated |
| z_splat_survivor_shake_duration | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - how long it lasts for splat survivor shake. generated |
| z_splat_survivor_shake_frequency | 150 | srv, FCVAR_CHEAT | Director/Infected tuning - controls splat survivor shake frequency. generated |
| z_splat_survivor_shake_radius | 10 | srv, FCVAR_CHEAT | Director/Infected tuning - the effect radius for splat survivor shake. generated |
| z_splat_survivor_yaw_max | 10 | srv, FCVAR_CHEAT | Director/Infected tuning - the maximum value for splat survivor yaw. generated |
| z_splat_survivor_yaw_min | -10 | srv, FCVAR_CHEAT | Director/Infected tuning - the minimum value for splat survivor yaw. generated |
| z_splatter_delay | 0.25 | cl, FCVAR_NONE | Director/Infected tuning - the delay before it happens for splatter. generated |
| z_splatter_delay_melee | 0.1 | cl, FCVAR_NONE | Director/Infected tuning - controls splatter delay melee. generated |
| z_splatterdistance | 100 | srv, cl, FCVAR_REPLICATED | Director/Infected tuning - controls splatterdistance. generated |
| z_stand_still | 0 | srv, FCVAR_CHEAT | For testing. 0: default. 1: unalerted common infected will stand still instead of wandering, turning, sitting, etc. |
| z_state_debug | 0 | srv, FCVAR_CHEAT | Gives feedback on current zombie state. |
| z_stomp_always | 0 | srv, FCVAR_CHEAT | Force melee attacks on single infected to always be stomps. |
| z_stumble_max_curve_accel | 5 | srv, FCVAR_CHEAT | Rate of turn increase per second |
| z_stumble_max_curve_rate | 10 | srv, FCVAR_CHEAT | Maximum degrees/sec turning while stumbling forward |
| z_survivor_respawn_health | 50 | srv, FCVAR_NONE | How much health does a respawned survivor get? |
| z_tank_attack_interval | 1.5 | srv, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for tank attack. generated |
| z_tank_autoshotgun_dmg_scale | 0.85 | srv, FCVAR_CHEAT | percent damage taken by the tank from the autoshotgun |
| z_tank_damage_slow_max_range | 400 | srv, FCVAR_CHEAT | Range at which Tank is slowed by gunfire |
| z_tank_damage_slow_min_range | 200 | srv, FCVAR_CHEAT | Range at which Tank is slowed by gunfire |
| z_tank_footstep_shake_amplitude | 5 | srv, FCVAR_NONE | Director/Infected tuning - controls tank footstep shake amplitude. generated |
| z_tank_footstep_shake_duration | 2 | srv, FCVAR_NONE | Director/Infected tuning - how long it lasts for tank footstep shake. generated |
| z_tank_footstep_shake_interval | 0.4 | srv, FCVAR_NONE | Director/Infected tuning - the interval between occurrences for tank footstep shake. generated |
| z_tank_footstep_shake_radius | 750 | srv, FCVAR_NONE | Director/Infected tuning - the effect radius for tank footstep shake. generated |
| z_tank_grenade_damage | 750 | srv, FCVAR_CHEAT | How much damage a Tank takes from a grenade. |
| z_tank_grenade_launcher_dmg_scale | 3.0 | srv, FCVAR_CHEAT | percent increase in damage done to the tank by grenade launcher |
| z_tank_grenade_roll | -10 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls tank grenade roll. generated |
| z_tank_grenade_slowdown | 0 | srv, FCVAR_CHEAT | The speed setting put on a Tank when hit by a grenade. |
| z_tank_has_special_blood | 0 | srv, FCVAR_CHEAT | Does the Tank get his own blood effect instead of the normal infected one? |
| z_tank_health | 4000 | srv, FCVAR_CHEAT | Tank Zombie max health |
| z_tank_incapacitated_decay_rate | 1 | srv, FCVAR_CHEAT | How much health a dying Tank loses each update. |
| z_tank_incapacitated_health | 5000 | srv, FCVAR_CHEAT | Health Tank starts with in death throes. |
| z_tank_max_stagger_distance | 400 | srv, FCVAR_CHEAT | Max distance a Tank staggers when hurt by a grenade. |
| z_tank_max_stagger_duration | 6 | srv, FCVAR_CHEAT | Max time a Tank staggers when hit by a grenade. |
| z_tank_max_stagger_fade_duration | 6 | srv, FCVAR_CHEAT | Fade in time when a Tank is staggered by a grenade. |
| z_tank_rock_debug | 0 | srv, FCVAR_CHEAT | Show debug for the rock thinking about detonating on people. |
| z_tank_rock_radius | 100 | srv, FCVAR_CHEAT | Director/Infected tuning - the effect radius for tank rock. generated |
| z_tank_speed | 210 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - movement speed for tank. generated |
| z_tank_speed_vs | 210 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls tank speed vs. generated |
| z_tank_stagger_fade_alpha | 192 | srv, FCVAR_CHEAT | How opaque the screen fade is when a Tank is hit by a grenade. |
| z_tank_stagger_fade_duration | 3 | srv, FCVAR_CHEAT | How long the screen fade lasts when a Tank is hit by a grenade. |
| z_tank_throw_fail_interval | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | How soon a tank can try again after failing to throw. |
| z_tank_throw_force | 800 | srv, FCVAR_CHEAT | Director/Infected tuning - the applied force for tank throw. generated |
| z_tank_throw_health | 50 | srv, FCVAR_CHEAT | Health of the tank projectile (0 disables) |
| z_tank_throw_interval | 5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | How often a tank can throw. |
| z_tank_walk_speed | 100 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - movement speed for tank walk. generated |
| z_tanks_block_molotovs | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - controls tanks block molotovs. generated |
| z_throttle_hit_interval_easy | 0.5 | srv, FCVAR_CHEAT | Minimum time between damaging a Survivor from a mob |
| z_throttle_hit_interval_expert | 1 | srv, FCVAR_CHEAT | Minimum time between damaging a Survivor from a mob |
| z_throttle_hit_interval_hard | 0.5 | srv, FCVAR_CHEAT | Minimum time between damaging a Survivor from a mob |
| z_throttle_hit_interval_normal | 0.33 | srv, FCVAR_CHEAT | Minimum time between damaging a Survivor from a mob |
| z_tracer_particles | 1 | srv, cl, FCVAR_REPLICATED | Director/Infected tuning - controls tracer particles. generated |
| z_tracer_spacing | 1 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | One in how many bullets is a tracer in automatic weapons. |
| z_transitioning_player_addon_rebuild | 1 | cl, FCVAR_NONE | Director/Infected tuning - controls transitioning player addon rebuild. generated |
| z_transitioning_players_remove | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - controls transitioning players remove. generated |
| z_unwound_all | Command | srv, FCVAR_CHEAT | Clears all wounds from all infected |
| z_use_belt_item_tolerance | 0.98 | srv, cl, FCVAR_DEVELOPMENTONLY, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls use belt item tolerance. generated |
| z_use_next_difficulty_damage_factor | 0 | srv, FCVAR_NONE | If set, uses the next higher difficulty mode for the purposes of damage factoring. |
| z_use_tolerance | 0.82 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls use tolerance. generated |
| z_versus_boomer_limit | 1 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Director/Infected tuning - the limit for versus boomer. generated |
| z_versus_charger_limit | 1 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Director/Infected tuning - the limit for versus charger. generated |
| z_versus_hunter_limit | 1 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Director/Infected tuning - the limit for versus hunter. generated |
| z_versus_jockey_limit | 1 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Director/Infected tuning - the limit for versus jockey. generated |
| z_versus_smoker_limit | 1 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Director/Infected tuning - the limit for versus smoker. generated |
| z_versus_spitter_limit | 1 | srv, FCVAR_DEVELOPMENTONLY, FCVAR_CHEAT | Director/Infected tuning - the limit for versus spitter. generated |
| z_view_distance | 0 | cl, FCVAR_CHEAT | Default camera distance when in-eye (non-zero is pulled back like staggering, hanging, etc) |
| z_vision_range | 500 | srv, FCVAR_CHEAT | How far a Zombie can see. |
| z_vision_range_alert | 1500 | srv, FCVAR_CHEAT | How far a Zombie can see when alert. |
| z_vision_range_daylight | 2400 | srv, FCVAR_CHEAT | How far a Zombie can see in daylight |
| z_vision_range_obscured | 500 | srv, FCVAR_CHEAT | How far a Zombie can see in OBSCURED areas. |
| z_vision_range_obscured_alert | 750 | srv, FCVAR_CHEAT | How far a Zombie can see in OBSCURED areas when alert. |
| z_vocalize_burn_max_interval | 3 | srv, FCVAR_CHEAT | The maximum time between vocalizing being burned |
| z_vocalize_burn_min_interval | 2 | srv, FCVAR_CHEAT | The minimum time between vocalizing being burned |
| z_vocalize_shot_interval | .5 | srv, FCVAR_CHEAT | The minimum time between vocalizing being shot |
| z_vomit | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - controls vomit. generated |
| z_vomit_boxsize | 1.0 | srv, FCVAR_CHEAT | Size of vomit damage entities. |
| z_vomit_debug | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Visualize the vomit damage. |
| z_vomit_drag | 0.89 | srv, FCVAR_CHEAT | Air drag of vomit damage entities. |
| z_vomit_duration | 1.5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | How long a puker continuously pukes for. |
| z_vomit_fade_duration | 5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | How long the fade takes |
| z_vomit_fade_start | 5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | When the vomit starts to fade away |
| z_vomit_fatigue | 3000 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Stamina impact of puking. High number will pin in place for a long time, lower will just slow. |
| z_vomit_float | -130.0 | srv, FCVAR_CHEAT | Upward float velocity of vomit damage entities. |
| z_vomit_hit_pitch_max | 15 | srv, FCVAR_CHEAT | Director/Infected tuning - the maximum value for vomit hit pitch. generated |
| z_vomit_hit_pitch_min | -15 | srv, FCVAR_CHEAT | Director/Infected tuning - the minimum value for vomit hit pitch. generated |
| z_vomit_hit_yaw_max | 10 | srv, FCVAR_CHEAT | Director/Infected tuning - the maximum value for vomit hit yaw. generated |
| z_vomit_hit_yaw_min | -10 | srv, FCVAR_CHEAT | Director/Infected tuning - the minimum value for vomit hit yaw. generated |
| z_vomit_interval | 30 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | How often a puker can puke. |
| z_vomit_lifetime | 0.5 | srv, FCVAR_CHEAT | Time to live of vomit damage entities. |
| z_vomit_maxdamagedist | 350.0 | srv, FCVAR_CHEAT | Maximum damage distance for vomit. |
| z_vomit_range | 300 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - the effective range for vomit. generated |
| z_vomit_slide_mult | 0.5 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Multiplier for second texture slide rate |
| z_vomit_slide_rate | 0.1 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Percentage of screen height per second |
| z_vomit_target_dot | 0.6 | cl, FCVAR_CHEAT | Director/Infected tuning - controls vomit target dot. generated |
| z_vomit_target_range | 280 | cl, FCVAR_CHEAT | Director/Infected tuning - the effective range for vomit target. generated |
| z_vomit_vecrand | 0.05 | srv, FCVAR_CHEAT | Random vector added to initial velocity of vomit damage entities. |
| z_vomit_velocity | 1700.0 | srv, FCVAR_CHEAT | Initial velocity of vomit damage entities. |
| z_vomit_velocityfadeend | .5 | srv, FCVAR_CHEAT | Time at which attacker's velocity contribution finishes fading. |
| z_vomit_velocityfadestart | .3 | srv, FCVAR_CHEAT | Time at which attacker's velocity contribution starts to fade. |
| z_walk_speed | 85 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - movement speed for walk. generated |
| z_wandering_density | 0.03 | srv, FCVAR_CHEAT | Director/Infected tuning - controls wandering density. generated |
| z_wind_dir | Command | cl, FCVAR_NONE | sets wind direction and strength |
| z_witch_allow_change_victim | 1 | srv, FCVAR_CHEAT | Director/Infected tuning - toggles change victim (1 = on, 0 = off). generated |
| z_witch_always_kills | 0 | srv, FCVAR_NONE | Director/Infected tuning - controls witch always kills. generated |
| z_witch_anger_rate | 0.2 | srv, FCVAR_CHEAT | Director/Infected tuning - the rate for witch anger. generated |
| z_witch_attack_range | 60 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for witch attack. generated |
| z_witch_berserk_range | 200 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for witch berserk. generated |
| z_witch_burn_time | 15 | srv, FCVAR_CHEAT | Director/Infected tuning - the time for witch burn. generated |
| z_witch_damage | 100 | srv, FCVAR_CHEAT | Director/Infected tuning - damage dealt for witch. generated |
| z_witch_damage_per_kill_hit | 30 | srv, FCVAR_CHEAT | Director/Infected tuning - controls witch damage per kill hit. generated |
| z_witch_discard_range | 2000 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for witch discard. generated |
| z_witch_flashlight_range | 400 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for witch flashlight. generated |
| z_witch_health | 1000 | srv, FCVAR_CHEAT | Witch max health |
| z_witch_hostile_at_me_anger | 2 | srv, FCVAR_CHEAT | Director/Infected tuning - controls witch hostile at me anger. generated |
| z_witch_max_retreat_range | 2000 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for witch max retreat. generated |
| z_witch_max_threat_time | 7 | srv, FCVAR_CHEAT | Director/Infected tuning - the time for witch max threat. generated |
| z_witch_min_retreat_range | 750 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for witch min retreat. generated |
| z_witch_min_threat_time | 5 | srv, FCVAR_CHEAT | Director/Infected tuning - the time for witch min threat. generated |
| z_witch_personal_space | 100 | srv, FCVAR_CHEAT | Director/Infected tuning - controls witch personal space. generated |
| z_witch_rage_smoothing | 0.9 | cl, FCVAR_NONE | Director/Infected tuning - controls witch rage smoothing. generated |
| z_witch_relax_rate | 0.05 | srv, FCVAR_CHEAT | Director/Infected tuning - the rate for witch relax. generated |
| z_witch_retreat_exit_hidden_duration | 10 | srv, FCVAR_CHEAT | Director/Infected tuning - how long it lasts for witch retreat exit hidden. generated |
| z_witch_retreat_exit_range | 1000 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for witch retreat exit. generated |
| z_witch_retreat_min_duration | 10 | srv, FCVAR_CHEAT | Director/Infected tuning - how long it lasts for witch retreat min. generated |
| z_witch_speed | 300 | srv, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - movement speed for witch. generated |
| z_witch_speed_inured | 200 | srv, FCVAR_REPLICATED, FCVAR_CHEAT | Director/Infected tuning - controls witch speed inured. generated |
| z_witch_threat_hostile_range | 600 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for witch threat hostile. generated |
| z_witch_threat_normal_range | 300 | srv, FCVAR_CHEAT | Director/Infected tuning - the effective range for witch threat normal. generated |
| z_witch_tongue_range | 100 | srv, FCVAR_NONE | If a tongue passes this close to a witch's head, she will snap it |
| z_witch_wander_hear_radius | 72 | srv, FCVAR_CHEAT | Director/Infected tuning - the effect radius for witch wander hear. generated |
| z_witch_wander_music_max_dist | 2000000 | srv, FCVAR_CHEAT | Director/Infected tuning - controls witch wander music max dist. generated |
| z_witch_wander_music_max_interval | 20.0 | srv, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for witch wander music max. generated |
| z_witch_wander_music_min_dist | 90000 | srv, FCVAR_CHEAT | Director/Infected tuning - controls witch wander music min dist. generated |
| z_witch_wander_music_min_interval | 3.0 | srv, FCVAR_CHEAT | Director/Infected tuning - the interval between occurrences for witch wander music min. generated |
| z_witch_wander_personal_space | 240 | srv, FCVAR_CHEAT | Director/Infected tuning - controls witch wander personal space. generated |
| z_witch_wander_personal_time | 10 | srv, FCVAR_CHEAT | Director/Infected tuning - the time for witch wander personal. generated |
| z_wound | Command | srv, FCVAR_CHEAT | Cause a specified wound on the pointed-at common infected |
| z_wound_all | Command | srv, FCVAR_CHEAT | Cause a random wound on every common infected |
| z_wound_client_disabled | 0 | cl, FCVAR_ARCHIVE | Director/Infected tuning - toggles whether wound client is disabled (1 = disabled, 0 = active). generated |
| z_wound_offset_enabled | 0 | cl, FCVAR_CHEAT | Director/Infected tuning - toggles wound offset (1 = on, 0 = off). generated |
| z_wound_particles | 1 | cl, FCVAR_CHEAT | Director/Infected tuning - controls wound particles. generated |
| z_zombie_knockoff_death | 0 | srv, cl, FCVAR_REPLICATED, FCVAR_CHEAT | Knocking off a pouncing zombie instantly kills them. |
| z_zombie_lunge_push | 0 | srv, FCVAR_CHEAT | Does the zombie lunge push players? |
| zoom_sensitivity_ratio | 1.0 | cl, FCVAR_NONE | Additional mouse sensitivity scale factor applied when FOV is zoomed in. |
