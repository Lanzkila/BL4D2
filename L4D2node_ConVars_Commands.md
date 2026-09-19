# L4D2node — Left 4 Dead 2 ConVars & Commands

- Source: https://convars.l4d2node.org/
- Exported: 2026-09-19T15:59:11.653Z
- Entries: 4193

| # | ConVar / Command | Type / Default | Parameters | Description |
|---:|---|---|---|---|
| 1 | _fov cl FCVAR_NONE | 0 | none | Automates fov command to server. |
| 2 | _resetgamestats srv FCVAR_NONE | Command | none | Erases current game stats and writes out a blank stats file |
| 3 | _restart eng FCVAR_NONE | Command | none | Shutdown and restart the engine. |
| 4 | +alt1 cl FCVAR_NONE | Command | none | none |
| 5 | +alt2 cl FCVAR_NONE | Command | none | none |
| 6 | +attack cl FCVAR_NONE | Command | none | none |
| 7 | +attack2 cl FCVAR_NONE | Command | none | none |
| 8 | -alt1 cl FCVAR_NONE | Command | none | none |
| 9 | -alt2 cl FCVAR_NONE | Command | none | none |
| 10 | -attack cl FCVAR_NONE | Command | none | none |
| 11 | -attack2 cl FCVAR_NONE | Command | none | none |
| 12 | ability_throw cl FCVAR_PROTECTED FCVAR_SPONLY FCVAR_USERINFO FCVAR_PRINTABLEONLY | CThrow | none | none |
| 13 | ability_vomit cl FCVAR_PROTECTED FCVAR_SPONLY FCVAR_USERINFO FCVAR_PRINTABLEONLY | CVomit | none | none |
| 14 | achievement_debug srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | Turn on achievement debug msgs. |
| 15 | achievement_disable srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | Turn off achievements. |
| 16 | achievement_evaluate cl FCVAR_DEVELOPMENTONLY | Command | none | <internal name> Causes failable achievement to be evaluated |
| 17 | achievement_mark_dirty cl FCVAR_DEVELOPMENTONLY | Command | none | Mark achievement data as dirty |
| 18 | achievement_notification_test cl FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | Command | none | Test the hud notification UI |
| 19 | achievement_reset cl FCVAR_DEVELOPMENTONLY | Command | none | <internal name> Clears specified achievement |
| 20 | achievement_reset_all cl FCVAR_DEVELOPMENTONLY | Command | none | Clears all achievements |
| 21 | achievement_status cl FCVAR_DEVELOPMENTONLY | Command | none | Shows status of all achievement |
| 22 | achievement_test_clan_count cl FCVAR_DEVELOPMENTONLY | Command | none | Determines if specified # of teammates belong to same clan w/local player |
| 23 | achievement_test_friend_count cl FCVAR_DEVELOPMENTONLY | Command | none | Counts the # of teammates on local player's friends list |
| 24 | achievement_unlock cl FCVAR_DEVELOPMENTONLY | Command | none | <internal name> Unlocks achievement |
| 25 | achievement_unlock_all cl FCVAR_DEVELOPMENTONLY | Command | none | Unlocks all achievements |
| 26 | action_progress_reset_interval srv FCVAR_CHEAT | 1.0 | number (float) | the interval between occurrences for progress reset. generated |
| 27 | addip eng FCVAR_NONE | Command | none | Add an IP address to the ban list. |
| 28 | adrenaline_backpack_speedup srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.5 | min 0.01, max 1 | Percent of normal backpack item use duration to use when affected by Adrenaline |
| 29 | adrenaline_duration srv cl FCVAR_REPLICATED FCVAR_CHEAT | 15.0f | number (float) | Adrenaline - how long it lasts. generated |
| 30 | adrenaline_health_buffer srv cl FCVAR_REPLICATED FCVAR_CHEAT | 25 | integer | Adrenaline - controls health buffer. generated |
| 31 | adrenaline_revive_speedup srv FCVAR_GAMEDLL FCVAR_CHEAT | 0.5 | min 0.01, max 1 | Percent of normal revive duration to use when affected by Adrenaline |
| 32 | adrenaline_run_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 260 | integer | Adrenaline - movement speed for run. generated |
| 33 | ai_debug_los srv FCVAR_CHEAT | 0 | none | NPC Line-Of-Sight debug mode. If 1, solid entities that block NPC LOC will be highlighted with white bounding boxes. If 2, it'll show non-solid entities that would do it if they were solid. |
| 34 | ai_debug_ragdoll_magnets srv FCVAR_NONE | 0 | 0 or 1 | toggles ai ragdoll magnets (1 = on, 0 = off). generated |
| 35 | ai_debug_shoot_positions srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | 0 or 1 | toggles ai shoot positions (1 = on, 0 = off). generated |
| 36 | ai_debug_speech srv FCVAR_NONE | 0 | 0 or 1 | toggles ai speech (1 = on, 0 = off). generated |
| 37 | ai_expression_frametime srv FCVAR_NONE | 0.05 | none | Maximum frametime to still play background expressions. |
| 38 | ai_expression_optimization srv FCVAR_NONE | 0 | none | Disable npc background expressions when you can't see them. |
| 39 | ai_force_serverside_ragdoll srv FCVAR_NONE | 0 | 0 or 1 | toggles ai serverside ragdoll (1 = on, 0 = off). generated |
| 40 | ai_LOS_mode srv FCVAR_REPLICATED | 0 | none | none |
| 41 | ai_post_frame_navigation srv FCVAR_NONE | 0 | none | none |
| 42 | ai_sequence_debug srv FCVAR_NONE | 0 | 0 or 1 | toggles ai sequence (1 = on, 0 = off). generated |
| 43 | ai_setupbones_debug srv FCVAR_NONE | 0 | none | Shows that bones that are setup every think |
| 44 | ai_shot_bias_max srv cl FCVAR_REPLICATED | 1.0 | number (float) | the maximum value for shot bias. generated |
| 45 | ai_shot_bias_min srv cl FCVAR_REPLICATED | -1.0 | number (float) | the minimum value for shot bias. generated |
| 46 | ai_show_hull_attacks srv FCVAR_NONE | 0 | 0 or 1 | toggles ai hull attacks (1 = on, 0 = off). generated |
| 47 | ai_talk_idle_enabled srv FCVAR_CHEAT | 1 | none | Set to 0 to disable TLK_IDLEs on survivors |
| 48 | ai_use_visibility_cache srv FCVAR_NONE | 1 | 0 or 1 | toggles ai visibility cache (1 = on, 0 = off). generated |
| 49 | air_density srv FCVAR_CHEAT | Command | none | Changes the density of air for drag computations. |
| 50 | alias eng FCVAR_NONE | Command | none | Alias a command. |
| 51 | allow_all_bot_survivor_team srv FCVAR_NONE | 0 | none | Allow a survivor team of nothing but bots. Human players are still required for the game to be active. |
| 52 | allow_weapon_fire_to_use srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | 0 or 1 | toggles to (1 = on, 0 = off). generated |
| 53 | ammo_adrenaline_max srv cl FCVAR_REPLICATED | 1 | integer | Ammo - the maximum value for adrenaline. generated |
| 54 | ammo_ammo_pack_max srv cl FCVAR_REPLICATED | 1 | integer | Ammo - the maximum value for ammo pack. generated |
| 55 | ammo_assaultrifle_max srv cl FCVAR_REPLICATED | 360 | integer | Ammo - the maximum value for assault rifle. generated |
| 56 | ammo_autoshotgun_max srv cl FCVAR_REPLICATED | 90 | integer | Ammo - the maximum value for auto shotgun. generated |
| 57 | ammo_chainsaw_max srv cl FCVAR_REPLICATED | 20 | integer | Ammo - the maximum value for chainsaw. generated |
| 58 | ammo_firstaid_max srv cl FCVAR_REPLICATED | -1 | integer | Ammo - the maximum value for first aid kit. generated |
| 59 | ammo_grenadelauncher_max srv cl FCVAR_REPLICATED | 30 | integer | Ammo - the maximum value for grenade launcher. generated |
| 60 | ammo_huntingrifle_max srv cl FCVAR_REPLICATED | 150 | integer | Ammo - the maximum value for hunting rifle. generated |
| 61 | ammo_m60_max srv cl FCVAR_REPLICATED | 0 | integer | Ammo - the maximum value for m60. generated |
| 62 | ammo_minigun_max srv cl FCVAR_REPLICATED | 800 | integer | Ammo - the maximum value for minigun. generated |
| 63 | ammo_molotov_max srv cl FCVAR_REPLICATED | 1 | integer | Ammo - the maximum value for molotov. generated |
| 64 | ammo_pack_use_duration srv cl FCVAR_REPLICATED FCVAR_CHEAT | 3 | integer | Ammo - how long it lasts for pack use. generated |
| 65 | ammo_painpills_max srv cl FCVAR_REPLICATED | 1 | integer | Ammo - the maximum value for pain pills. generated |
| 66 | ammo_pipebomb_max srv cl FCVAR_REPLICATED | 1 | integer | Ammo - the maximum value for pipebomb. generated |
| 67 | ammo_pistol_max srv cl FCVAR_REPLICATED | -2 | integer | Ammo - the maximum value for pistol. generated |
| 68 | ammo_shotgun_max srv cl FCVAR_REPLICATED | 72 | integer | Ammo - the maximum value for shotgun. generated |
| 69 | ammo_smg_max srv cl FCVAR_REPLICATED | 650 | integer | Ammo - the maximum value for SMG. generated |
| 70 | ammo_sniperrifle_max srv cl FCVAR_REPLICATED | 180 | integer | Ammo - the maximum value for sniper rifle. generated |
| 71 | ammo_turret_infected_damage srv cl FCVAR_REPLICATED | 15 | none | Turret damage per shot against the horde (turret fires at 10Hz) |
| 72 | ammo_turret_max srv cl FCVAR_REPLICATED | 300 | integer | Ammo - the maximum value for turret. generated |
| 73 | ammo_turret_pz_damage srv cl FCVAR_REPLICATED | 8 | none | Turret damage per shot against player zombies (turret fires at 10Hz) |
| 74 | ammo_turret_survivor_damage srv cl FCVAR_REPLICATED | 1 | none | Turret damage per shot against survivors (turret fires at 10Hz) |
| 75 | ammo_turret_tank_damage srv cl FCVAR_REPLICATED | 40 | none | Turret damage per shot against tanks (turret fires at 10Hz) |
| 76 | ammo_turret_witch_damage srv cl FCVAR_REPLICATED | 16 | none | Turret damage per shot against witches (turret fires at 10Hz) |
| 77 | ammo_vomitjar_max srv cl FCVAR_REPLICATED | 1 | integer | Ammo - the maximum value for vomitjar. generated |
| 78 | anim_3wayblend srv cl FCVAR_REPLICATED | 1 | none | Toggle the 3-way animation blending code. |
| 79 | anim_dumpstate cl FCVAR_DEVELOPMENTONLY FCVAR_CLIENTDLL FCVAR_CHEAT | Command | none | Dump the animation state for all the player classes. |
| 80 | anim_showmainactivity cl FCVAR_CHEAT | 0 | none | Show the idle, walk, run, and/or sprint activities. |
| 81 | anim_showstate srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED FCVAR_CHEAT | -1 | none | Show the (client) animation state for the specified entity (-1 for none). |
| 82 | anim_showstatelog srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | 1 to output anim_showstate to Msg(). 2 to store in AnimState.log. 3 for both. |
| 83 | async_serialize eng FCVAR_NONE | 0 | none | Force async reads to serialize for profiling |
| 84 | autoaim_max_deflect srv FCVAR_NONE | 0.99 | none | none |
| 85 | autoaim_max_dist srv FCVAR_NONE | 2160 | none | none |
| 86 | autoaim_viewing_client srv FCVAR_DEVELOPMENTONLY | 1 | none | none |
| 87 | +back cl FCVAR_NONE | Command | none | none |
| 88 | +break cl FCVAR_NONE | Command | none | none |
| 89 | -back cl FCVAR_NONE | Command | none | none |
| 90 | -break cl FCVAR_NONE | Command | none | none |
| 91 | banid eng FCVAR_NONE | Command | none | Add a user ID to the ban list. |
| 92 | banip eng FCVAR_NONE | Command | none | Add an IP address to the ban list. |
| 93 | bench_end eng FCVAR_CHEAT | Command | none | Ends gathering of info. |
| 94 | bench_start eng FCVAR_CHEAT | Command | none | Starts gathering of info. Arguments: filename to write results into |
| 95 | bind eng FCVAR_NONE | Command | none | Bind a key. |
| 96 | BindToggle eng FCVAR_NONE | Command | none | Performs a bind <key> "increment var <cvar> 0 1 1" |
| 97 | blackbox eng FCVAR_DEVELOPMENTONLY | 0 | none | none |
| 98 | blackbox_dump eng FCVAR_DONTRECORD | Command | none | Dump the contents of the blackbox |
| 99 | blackbox_record eng FCVAR_DONTRECORD | Command | none | Record an entry into the blackbox |
| 100 | BlendBonesMode srv cl FCVAR_REPLICATED | 2 | none | none |
| 101 | blink_duration cl FCVAR_NONE | 0.2 | none | How many seconds an eye blink will last. |
| 102 | boomer_exposed_time_tolerance srv FCVAR_CHEAT | 1.0 | none | How long an out-of-range Boomer will tolerate being visible before fleeing |
| 103 | boomer_leaker_chance srv FCVAR_CHEAT | 0 | integer | Boomer - the probability (0-1) for leaker. generated |
| 104 | boomer_pz_claw_dmg srv cl FCVAR_REPLICATED FCVAR_CHEAT | 4 | none | Amount of damage done by a PZ boomer's regular melee attack |
| 105 | boomer_vomit_delay srv FCVAR_CHEAT | 1 | none | How long the Boomer waits before he vomits on his target on Normal difficulty |
| 106 | bot_crouch srv FCVAR_CHEAT | 0 | none | none |
| 107 | bot_freeze srv FCVAR_CHEAT | 0 | none | none |
| 108 | bot_mimic srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | none |
| 109 | bot_mimic_spec_buttons cl FCVAR_CHEAT | 1 | none | +attack, +jump etc are used for spectator control instead of being passed on to spectated bot |
| 110 | bot_mimic_yaw_offset srv FCVAR_CHEAT | 180 | integer | the offset for mimic yaw. generated |
| 111 | breakable_disable_gib_limit srv FCVAR_NONE | 0 | integer | the limit for disable gib. generated |
| 112 | breakable_multiplayer srv FCVAR_NONE | 1 | none | none |
| 113 | buddha srv FCVAR_NOTIFY FCVAR_CHEAT | 0 | none | Survivors take damage but won't die |
| 114 | budget_toggle_group eng FCVAR_NONE | Command | none | Turn a budget group on/off |
| 115 | bug_swap srv FCVAR_CHEAT | Command | none | Automatically swaps the current weapon for the bug bait and back again. |
| 116 | building_cubemaps cl FCVAR_NONE | 0 | none | none |
| 117 | bullet_ff_through_walls srv cl FCVAR_REPLICATED | 0 | none | none |
| 118 | +camdistance cl FCVAR_NONE | Command | none | none |
| 119 | +camin cl FCVAR_NONE | Command | none | none |
| 120 | +cammousemove cl FCVAR_NONE | Command | none | none |
| 121 | +camout cl FCVAR_NONE | Command | none | none |
| 122 | +campitchdown cl FCVAR_NONE | Command | none | none |
| 123 | +campitchup cl FCVAR_NONE | Command | none | none |
| 124 | +camyawleft cl FCVAR_NONE | Command | none | none |
| 125 | +camyawright cl FCVAR_NONE | Command | none | none |
| 126 | +commandermousemove cl FCVAR_NONE | Command | none | none |
| 127 | -camdistance cl FCVAR_NONE | Command | none | none |
| 128 | -camin cl FCVAR_NONE | Command | none | none |
| 129 | -cammousemove cl FCVAR_NONE | Command | none | none |
| 130 | -camout cl FCVAR_NONE | Command | none | none |
| 131 | -campitchdown cl FCVAR_NONE | Command | none | none |
| 132 | -campitchup cl FCVAR_NONE | Command | none | none |
| 133 | -camyawleft cl FCVAR_NONE | Command | none | none |
| 134 | -camyawright cl FCVAR_NONE | Command | none | none |
| 135 | -commandermousemove cl FCVAR_NONE | Command | none | none |
| 136 | c_maxdistance cl FCVAR_ARCHIVE | 200 | none | none |
| 137 | c_maxpitch cl FCVAR_ARCHIVE | 90 | none | none |
| 138 | c_maxyaw cl FCVAR_ARCHIVE | 135 | none | none |
| 139 | c_mindistance cl FCVAR_ARCHIVE | 30 | none | none |
| 140 | c_minpitch cl FCVAR_ARCHIVE | 0 | none | none |
| 141 | c_minyaw cl FCVAR_ARCHIVE | -135 | none | none |
| 142 | c_orthoheight cl FCVAR_ARCHIVE | 100 | none | none |
| 143 | c_orthowidth cl FCVAR_ARCHIVE | 100 | none | none |
| 144 | c_thirdpersonshoulder cl FCVAR_ARCHIVE | false | none | none |
| 145 | c_thirdpersonshoulderaimdist cl FCVAR_ARCHIVE | 120.0 | none | none |
| 146 | c_thirdpersonshoulderdist cl FCVAR_ARCHIVE | 40.0 | none | none |
| 147 | c_thirdpersonshoulderheight cl FCVAR_ARCHIVE | 5.0 | none | none |
| 148 | c_thirdpersonshoulderoffset cl FCVAR_ARCHIVE | 20.0 | none | none |
| 149 | cache_print eng FCVAR_NONE | Command | none | cache_print [section] Print out contents of cache memory. |
| 150 | cache_print_lru eng FCVAR_NONE | Command | none | cache_print_lru [section] Print out contents of cache memory. |
| 151 | cache_print_summary eng FCVAR_NONE | Command | none | cache_print_summary [section] Print out a summary contents of cache memory. |
| 152 | callvote srv FCVAR_NONE | Command | none | Start a vote on an issue. |
| 153 | cam_collision cl FCVAR_ARCHIVE | 1 | none | When in thirdperson and cam_collision is set to 1, an attempt is made to keep the camera from passing though walls. |
| 154 | cam_command cl FCVAR_CHEAT | Command | none | Tells camera to change modes |
| 155 | cam_idealdelta cl FCVAR_ARCHIVE | 4.0 | none | Controls the speed when matching offset to ideal angles in thirdperson view |
| 156 | cam_idealdist cl FCVAR_ARCHIVE | 150 | integer | Camera - controls idealdist. generated |
| 157 | cam_ideallag cl FCVAR_ARCHIVE | 4.0 | none | Amount of lag used when matching offset to ideal angles in thirdperson view |
| 158 | cam_idealpitch cl FCVAR_ARCHIVE | 0 | integer | Camera - controls idealpitch. generated |
| 159 | cam_idealyaw cl FCVAR_ARCHIVE | 0 | integer | Camera - controls idealyaw. generated |
| 160 | cam_showangles cl FCVAR_CHEAT | 0 | none | When in thirdperson, print viewangles/idealangles/cameraoffsets to the console. |
| 161 | cam_snapto cl FCVAR_ARCHIVE | 0 | integer | Camera - controls snapto. generated |
| 162 | camortho cl FCVAR_CHEAT | Command | none | Switch to orthographic camera. |
| 163 | cancelselect cl FCVAR_SERVER_CAN_EXECUTE | Command | No arguments. | Cancels the current weapon-selection menu by calling the cancel method on CHudWeaponSelection. generated |
| 164 | car_alarm_chirp_distance srv FCVAR_NONE | 350 | integer | the distance for alarm chirp. generated |
| 165 | car_alarm_chirp_duration srv FCVAR_NONE | 1 | integer | how long it lasts for alarm chirp. generated |
| 166 | car_alarm_chirp_interval srv FCVAR_NONE | 3 | integer | the interval between occurrences for alarm chirp. generated |
| 167 | car_alarm_distance srv FCVAR_NONE | 750 | integer | the distance for alarm. generated |
| 168 | car_alarm_duration srv FCVAR_NONE | 15 | integer | how long it lasts for alarm. generated |
| 169 | cast_hull srv FCVAR_CHEAT | Command | none | Tests hull collision detection |
| 170 | cast_ray srv FCVAR_CHEAT | Command | none | Tests collision detection |
| 171 | cc_captiontrace cl FCVAR_NONE | 1 | none | Show missing closecaptions (0 = no, 1 = devconsole, 2 = show in hud) |
| 172 | cc_emit cl FCVAR_NONE | Command | none | Emits a closed caption |
| 173 | cc_findsound cl FCVAR_NONE | Command | none | Searches for soundname which emits specified text. |
| 174 | cc_flush cl FCVAR_NONE | Command | none | Flushes async'd captions. |
| 175 | cc_lang cl FCVAR_ARCHIVE | 12196122 | none | Current close caption language (emtpy = use game UI language) |
| 176 | cc_linger_time cl FCVAR_ARCHIVE | 1.0 | none | Close caption linger time. |
| 177 | cc_minvisibleitems cl FCVAR_NONE | 1 | none | Minimum number of caption items to show. |
| 178 | cc_norepeat srv FCVAR_NONE | 5 | none | In multiplayer games, don't repeat captions more often than this many seconds. |
| 179 | cc_predisplay_time cl FCVAR_ARCHIVE | 0.25 | none | Close caption delay before showing caption. |
| 180 | cc_random cl FCVAR_NONE | Command | none | Emits a random caption |
| 181 | cc_sentencecaptionnorepeat cl FCVAR_NONE | 4 | none | How often a sentence can repeat. |
| 182 | cc_showblocks cl FCVAR_NONE | Command | none | Toggles showing which blocks are pending/loaded async. |
| 183 | cc_showmissing srv cl FCVAR_REPLICATED | 0 | none | Show missing closecaption entries. |
| 184 | cc_subtitles cl FCVAR_ARCHIVE | 0 | none | If set, don't show sound effect captions, just voice overs (i.e., won't help hearing impaired players). |
| 185 | ccs_write_convars eng FCVAR_CHEAT | Command | none | Write all convars to file. |
| 186 | centerview cl FCVAR_NONE | Command | No arguments. | Centers the local player's view by invoking the view reset method on the engine's view angles interface. generated |
| 187 | ch_createairboat srv FCVAR_CHEAT | Command | none | Spawn airboat in front of the player. |
| 188 | ch_createjeep srv FCVAR_CHEAT | Command | none | Spawn jeep in front of the player. |
| 189 | chainsaw_attack_cone srv FCVAR_CHEAT | 30.0 | none | none |
| 190 | chainsaw_attack_distance srv FCVAR_CHEAT | 50.0 | number (float) | the distance for attack. generated |
| 191 | chainsaw_attack_force srv FCVAR_CHEAT | 400.0 | number (float) | the applied force for attack. generated |
| 192 | chainsaw_attract_distance srv FCVAR_CHEAT | 500.0 | number (float) | the distance for attract. generated |
| 193 | chainsaw_damage srv FCVAR_CHEAT | 100.0 | number (float) | Chainsaw - damage dealt. generated |
| 194 | chainsaw_debug srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | 0 or 1 | toggles chainsaw (1 = on, 0 = off). generated |
| 195 | chainsaw_hit_interval srv FCVAR_CHEAT | 0.1 | number (float) | the interval between occurrences for hit. generated |
| 196 | chainsaw_startup_fadeout_time srv FCVAR_CHEAT | 0.1 | number (float) | the time for startup fadeout. generated |
| 197 | changelevel eng FCVAR_DONTRECORD | Command | none | Change server to the specified map |
| 198 | changelevel2 eng FCVAR_DONTRECORD | Command | none | Transition to the specified map in single player |
| 199 | changelevel_inhibit srv FCVAR_CHEAT | 0 | none | none |
| 200 | changelevel_pause_interval srv FCVAR_CHEAT | 8 | integer | the interval between occurrences for pause. generated |
| 201 | charger_pz_claw_dmg srv cl FCVAR_REPLICATED FCVAR_CHEAT | 10 | none | Amount of damage done by a PZ charger's regular melee attack |
| 202 | chet_debug_idle srv FCVAR_DEVELOPMENTONLY FCVAR_ARCHIVE FCVAR_CHEAT | 0 | none | If set one, many debug prints to help track down the TLK_IDLE issue. Set two for super verbose info |
| 203 | chooseteam cl FCVAR_NONE | Command | none | Choose a new team |
| 204 | cl__ragdoll_max_remove_per_frame cl FCVAR_NONE | 1 | integer | Client - controls ragdoll max remove per frame. generated |
| 205 | cl_addon_debug cl FCVAR_NONE | 0 | 0 or 1 | Client - toggles addon (1 = on, 0 = off). generated |
| 206 | cl_addon_fade_max cl FCVAR_NONE | 1000 | integer | Client - the maximum value for addon fade. generated |
| 207 | cl_addon_fade_min cl FCVAR_NONE | 800 | integer | Client - the minimum value for addon fade. generated |
| 208 | cl_aggregate_particles cl FCVAR_NONE | 1 | integer | Client - controls aggregate particles. generated |
| 209 | cl_anglespeedkey cl FCVAR_NONE | 0.67 | number (float) | Client - controls anglespeedkey. generated |
| 210 | cl_animationinfo cl FCVAR_NONE | Command | none | Hud element to examine. |
| 211 | cl_autoaim cl FCVAR_ARCHIVE FCVAR_USERINFO FCVAR_SS | 1 | none | Set to 1 to use autoaim on joysticks, 0 to disable |
| 212 | cl_autohelp cl FCVAR_ARCHIVE FCVAR_USERINFO | 1 | none | Auto-help |
| 213 | cl_benchmark_particle_system cl FCVAR_NONE | Command | none | Measure simulation time for a named particle system |
| 214 | cl_blurClearAlpha cl FCVAR_NONE | 0 | none | 0-255, but 0 has errors at the moment |
| 215 | cl_blurDebug cl FCVAR_NONE | 0 | integer | Client - controls blurdebug. generated |
| 216 | cl_blurPasses cl FCVAR_NONE | 1 | integer | Client - controls blurpasses. generated |
| 217 | cl_blurTapSize cl FCVAR_NONE | 0.5 | number (float) | Client - controls blurtapsize. generated |
| 218 | cl_bob cl FCVAR_CHEAT | 0.002 | number (float) | Client - controls bob. generated |
| 219 | cl_bobcycle cl FCVAR_CHEAT | 0.8 | number (float) | Client - controls bobcycle. generated |
| 220 | cl_bobup cl FCVAR_CHEAT | 0.5 | number (float) | Client - controls bobup. generated |
| 221 | cl_burninggibs cl FCVAR_NONE | 0 | none | A burning player that gibs has burning gibs. |
| 222 | cl_buy_favorite cl FCVAR_CLIENTCMD_CAN_EXECUTE | Command | none | Purchase a favorite weapon/equipment loadout |
| 223 | cl_buy_favorite_nowarn cl FCVAR_ARCHIVE FCVAR_CLIENTCMD_CAN_EXECUTE | 0 | none | Skips the error prompt when saving an invalid buy favorite |
| 224 | cl_buy_favorite_quiet cl FCVAR_ARCHIVE FCVAR_CLIENTCMD_CAN_EXECUTE | 0 | none | Skips the prompt when saving a buy favorite in the buy menu |
| 225 | cl_buy_favorite_reset cl FCVAR_CLIENTCMD_CAN_EXECUTE | Command | none | Reset favorite loadouts to the default |
| 226 | cl_buy_favorite_set cl FCVAR_CLIENTCMD_CAN_EXECUTE | Command | none | Saves the current loadout as a favorite |
| 227 | cl_c4dynamiclight cl FCVAR_NONE | 0 | none | Draw dynamic light when planted c4 flashes |
| 228 | cl_camera_follow_bone_index cl FCVAR_CHEAT | -2 | none | Index of the bone to follow. -2 == disabled. -1 == root bone. 0+ is bone index. |
| 229 | cl_chat_active cl FCVAR_NONE | 0 | integer | Client - controls chat active. generated |
| 230 | cl_chat_wipehistory cl FCVAR_CLIENTDLL FCVAR_ARCHIVE | 0 | none | Wipes chat history after all chat text faded out |
| 231 | cl_chatfilters cl FCVAR_CLIENTDLL FCVAR_ARCHIVE | 31 | none | Stores the chat filter settings |
| 232 | cl_cinematiclight_b cl FCVAR_CHEAT | 0.05 | number (float) | Client - controls cinematiclight b. generated |
| 233 | cl_cinematiclight_g cl FCVAR_CHEAT | 0.3 | number (float) | Client - controls cinematiclight g. generated |
| 234 | cl_cinematiclight_r cl FCVAR_CHEAT | 3.0 | number (float) | Client - controls cinematiclight r. generated |
| 235 | cl_cinematiclight_scale cl FCVAR_CHEAT | 7.0 | number (float) | Client - a scaling multiplier for cinematiclight. generated |
| 236 | cl_cinematiclight_tonemap cl FCVAR_CHEAT | 0.4 | number (float) | Client - controls cinematiclight tonemap. generated |
| 237 | cl_clearhinthistory cl FCVAR_NONE | Command | none | Clear memory of client side hints displayed to the player. |
| 238 | cl_clientmenudistancecap cl FCVAR_CLIENTDLL | 10 | none | Furthest the client menu will think the mouse has gone. |
| 239 | cl_clientmenuscalefactor cl FCVAR_CLIENTDLL | 0.05 | none | Multiplier to the mouse's units to get the client menu's units. |
| 240 | cl_clock_correction eng FCVAR_CHEAT | 1 | none | Enable/disable clock correction on the client. |
| 241 | cl_clock_correction_adjustment_max_amount eng FCVAR_CHEAT | 200 | none | Sets the maximum number of milliseconds per second it is allowed to correct the client clock. It will only correct this amount if the difference between the client and server clock is equal to or larger than cl_clock_correction_adjustment_max_offset. |
| 242 | cl_clock_correction_adjustment_max_offset eng FCVAR_CHEAT | 90 | none | As the clock offset goes from cl_clock_correction_adjustment_min_offset to this value (in milliseconds), it moves towards applying cl_clock_correction_adjustment_max_amount of adjustment. That way, the response is small when the offset is small. |
| 243 | cl_clock_correction_adjustment_min_offset eng FCVAR_CHEAT | 10 | none | If the clock offset is less than this amount (in milliseconds), then no clock correction is applied. |
| 244 | cl_clock_correction_force_server_tick eng FCVAR_CHEAT | 999 | none | Force clock correction to match the server tick + this offset (-999 disables it). |
| 245 | cl_clock_showdebuginfo eng FCVAR_CHEAT | 0 | none | Show debugging info about the clock drift. |
| 246 | cl_clockdrift_max_ms eng FCVAR_CHEAT | 150 | none | Maximum number of milliseconds the clock is allowed to drift before the client snaps its clock to the server's. |
| 247 | cl_clockdrift_max_ms_threadmode eng FCVAR_CHEAT | 0 | none | Maximum number of milliseconds the clock is allowed to drift before the client snaps its clock to the server's. |
| 248 | cl_color_survivor cl FCVAR_NONE | 138 182 220 | string | Client - controls color survivor. generated |
| 249 | cl_color_zombie cl FCVAR_NONE | 209 199 151 | string | Client - controls color zombie. generated |
| 250 | cl_colorblind cl FCVAR_ARCHIVE | 0 | none | Set to 1 for high contrast crosshairs. Set to 2 for specific color changes intended to help common types of color blindness. |
| 251 | cl_colorfastpath cl FCVAR_NONE | 0 | integer | Client - controls colorfastpath. generated |
| 252 | cl_crash cl FCVAR_CHEAT | Command | none | Causes a client crash for testing |
| 253 | cl_create_server cl FCVAR_NONE | Command | No arguments. | Creates or reuses a local server object and activates it through the engine's server management interface. generated |
| 254 | cl_crosshair_alpha cl FCVAR_ARCHIVE | 255 | min 0, max 255 | Crosshair alpha |
| 255 | cl_crosshair_blue cl FCVAR_ARCHIVE | 220 | min 0, max 255 | Crosshair blue component |
| 256 | cl_crosshair_circle_alpha cl FCVAR_NONE | 0 | none | Crosshair circle alpha |
| 257 | cl_crosshair_circle_mode cl FCVAR_NONE | 0 | none | Crosshair circle mode (0=actual aim error + pellet scatter, 1=green is aim error, red is pellet scatter, 2=inside of crosshair lines |
| 258 | cl_crosshair_dynamic cl FCVAR_ARCHIVE | 1 | none | Crosshair scales based on accuracy |
| 259 | cl_crosshair_green cl FCVAR_ARCHIVE | 182 | min 0, max 255 | Crosshair green component |
| 260 | cl_crosshair_red cl FCVAR_ARCHIVE | 138 | min 0, max 255 | Crosshair red component |
| 261 | cl_crosshair_thickness cl FCVAR_ARCHIVE | 2 | min 1, max 5 | Crosshair thickness in pixels |
| 262 | cl_customsounds cl FCVAR_NONE | 0 | none | Enable customized player sound playback |
| 263 | cl_cycle_latch_tolerance cl FCVAR_CLIENTDLL | 0.125 | none | How close an incoming Cycle reminder can be for us to ignore the input and trust the value we have. |
| 264 | cl_debug_entity cl FCVAR_NONE | 12196122 | integer | Client - controls debug entity. generated |
| 265 | cl_debug_player_use cl FCVAR_NONE | 0 | none | Visualizes +use logic for the given range. Green cross=trace success, Red cross=trace too far, Green box=radius success |
| 266 | cl_debugrumble cl FCVAR_RELEASE | 0 | none | Turn on rumble debugging spew |
| 267 | cl_demoviewoverride cl FCVAR_NONE | 0 | none | Override view during demo playback |
| 268 | cl_destroy_ragdolls cl FCVAR_NONE | Command | none | Destroys all client-side ragdolls |
| 269 | cl_detail_avoid_force cl FCVAR_ARCHIVE | 0 | none | force with which to avoid players ( in units, percentage of the width of the detail sprite ) |
| 270 | cl_detail_avoid_radius cl FCVAR_ARCHIVE | 0 | none | radius around detail sprite to avoid players |
| 271 | cl_detail_avoid_recover_speed cl FCVAR_ARCHIVE | 0 | none | how fast to recover position after avoiding players |
| 272 | cl_detail_max_sway cl FCVAR_ARCHIVE | 0 | none | Amplitude of the detail prop sway |
| 273 | cl_detail_multiplier cl FCVAR_CHEAT | 1 | none | extra details to create |
| 274 | cl_detaildist cl FCVAR_NONE | 1200 | none | Distance at which detail props are no longer visible |
| 275 | cl_detailfade cl FCVAR_NONE | 400 | none | Distance across which detail props fade in |
| 276 | cl_disable_ragdolls cl FCVAR_CHEAT | 0 | 0 or 1 | Client - toggles whether ragdolls is disabled (1 = disabled, 0 = active). generated |
| 277 | cl_drawescaperoute cl FCVAR_NONE | 0 | integer | Client - controls drawescaperoute. generated |
| 278 | cl_drawhud cl FCVAR_CHEAT | 1 | none | Enable the rendering of the hud |
| 279 | cl_drawleaf cl FCVAR_CHEAT | -1 | integer | Client - controls drawleaf. generated |
| 280 | cl_drawmaterial cl FCVAR_CHEAT | 12196122 | none | Draw a particular material over the frame |
| 281 | cl_drawmonitors cl FCVAR_NONE | 1 | integer | Client - controls drawmonitors. generated |
| 282 | cl_drawprogressbar cl FCVAR_NONE | 1 | none | Draw progress bar when healing |
| 283 | cl_drawshadowtexture cl FCVAR_CHEAT | 0 | integer | Client - controls drawshadowtexture. generated |
| 284 | cl_dump_particle_stats cl FCVAR_NONE | Command | none | dump particle profiling info to particle_profile.csv |
| 285 | cl_dumpplayer cl FCVAR_CHEAT | Command | none | Dumps info about a player |
| 286 | cl_dumpsplithacks cl FCVAR_NONE | Command | none | Dump split screen workarounds. |
| 287 | cl_ejectbrass cl FCVAR_NONE | 1 | integer | Client - controls ejectbrass. generated |
| 288 | cl_elevator_physics cl FCVAR_NONE | 1 | integer | Client - controls elevator physics. generated |
| 289 | cl_engine_reload_rosetta cl FCVAR_NONE | Command | No arguments. | Reloads the client radial menu by destroying the existing ClientMenu panel and rebuilding it from scripts/RadialMenu.txt. generated |
| 290 | cl_ent_absbox cl FCVAR_CHEAT | Command | none | Displays the client's absbox for the entity under the crosshair. |
| 291 | cl_ent_bbox cl FCVAR_CHEAT | Command | none | Displays the client's bounding box for the entity under the crosshair. |
| 292 | cl_ent_rbox cl FCVAR_CHEAT | Command | none | Displays the client's render box for the entity under the crosshair. |
| 293 | cl_extrapolate cl FCVAR_CHEAT | 1 | none | Enable/disable extrapolation if interpolation history runs out. |
| 294 | cl_extrapolate_amount cl FCVAR_CHEAT | 0.25 | none | Set how many seconds the client will extrapolate entities for. |
| 295 | cl_failremoteconnections eng FCVAR_DEVELOPMENTONLY | 0 | none | Force connection attempts to time out |
| 296 | cl_fastdetailsprites cl FCVAR_CHEAT | 1 | none | whether to use new detail sprite system |
| 297 | cl_fastradial cl FCVAR_DEVELOPMENTONLY | 1 | none | If 1, releasing the button on a radial menu executes the highlighted button |
| 298 | cl_fasttempentcollision cl FCVAR_NONE | 5 | integer | Client - controls fasttempentcollision. generated |
| 299 | cl_find_ent cl FCVAR_CHEAT | Command | none | Find and list all client entities with classnames that contain the specified substring. Format: cl_find_ent <substring> |
| 300 | cl_find_ent_index cl FCVAR_CHEAT | Command | none | Display data for clientside entity matching specified index. Format: cl_find_ent_index <index> |
| 301 | cl_flesh_sound_frequency cl FCVAR_NONE | 0.120 | number (float) | Client - controls flesh sound frequency. generated |
| 302 | cl_footstep_fx cl FCVAR_DEVELOPMENTONLY | 0 | integer | Client - controls footstep fx. generated |
| 303 | cl_force_3rd_strike cl FCVAR_CHEAT | 0 | 0 or 1 | Client - toggles 3rd strike (1 = on, 0 = off). generated |
| 304 | cl_foundry_ShowEntityHighlights cl FCVAR_NONE | 1 | integer | Client - controls foundry showentityhighlights. generated |
| 305 | cl_fov cl FCVAR_DEVELOPMENTONLY | 90 | none | Client-side fov control that is global for all splitscreen players on this machine. This gets overriden via splitscreen_config.txt for splitscreen. |
| 306 | cl_glow_ability_b cl FCVAR_RELEASE | 0.0 | none | Color of ability glow |
| 307 | cl_glow_ability_colorblind_b cl FCVAR_RELEASE | 1.0 | none | Color of ability glow |
| 308 | cl_glow_ability_colorblind_g cl FCVAR_RELEASE | 1.0 | none | Color of ability glow |
| 309 | cl_glow_ability_colorblind_r cl FCVAR_RELEASE | 0.3 | none | Color of ability glow |
| 310 | cl_glow_ability_g cl FCVAR_RELEASE | 0.0 | none | Color of ability glow |
| 311 | cl_glow_ability_r cl FCVAR_RELEASE | 1.0 | none | Color of ability glow |
| 312 | cl_glow_blur_scale cl FCVAR_CHEAT | 3 | none | Controls the size of the halo shown around players and usable items |
| 313 | cl_glow_brightness cl FCVAR_CHEAT | 1 | none | Brightness of player halos |
| 314 | cl_glow_debug cl FCVAR_NONE | 0 | 0 or 1 | Client - toggles glow (1 = on, 0 = off). generated |
| 315 | cl_glow_force cl FCVAR_CHEAT | 255 | none | Forces glows on |
| 316 | cl_glow_ghost_infected_b cl FCVAR_RELEASE | 1.0 | none | Color of infected ghost glow |
| 317 | cl_glow_ghost_infected_g cl FCVAR_RELEASE | 0.4 | none | Color of infected ghost glow |
| 318 | cl_glow_ghost_infected_r cl FCVAR_RELEASE | 0.3 | none | Color of infected ghost glow |
| 319 | cl_glow_infected_b cl FCVAR_RELEASE | 1.0 | none | Color of infected glow |
| 320 | cl_glow_infected_g cl FCVAR_RELEASE | 0.4 | none | Color of infected glow |
| 321 | cl_glow_infected_r cl FCVAR_RELEASE | 0.3 | none | Color of infected glow |
| 322 | cl_glow_infected_vomit_b cl FCVAR_RELEASE | 0.72 | none | Color the PZs see the IT victim glow |
| 323 | cl_glow_infected_vomit_g cl FCVAR_RELEASE | 0.07 | none | Color the PZs see the IT victim glow |
| 324 | cl_glow_infected_vomit_r cl FCVAR_RELEASE | 0.79 | none | Color the PZs see the IT victim glow |
| 325 | cl_glow_it_timer_ratio_reduction cl FCVAR_CHEAT | 0.08 | none | Shortens the IT time remaining ratio that's applied to glow visibility by this amount. |
| 326 | cl_glow_item_b cl FCVAR_RELEASE | 1.0 | number (float) | Client - controls glow item b. generated |
| 327 | cl_glow_item_far_b cl FCVAR_RELEASE | 1.0 | number (float) | Client - controls glow item far b. generated |
| 328 | cl_glow_item_far_g cl FCVAR_RELEASE | 0.4 | number (float) | Client - controls glow item far g. generated |
| 329 | cl_glow_item_far_r cl FCVAR_RELEASE | 0.3 | number (float) | Client - controls glow item far r. generated |
| 330 | cl_glow_item_g cl FCVAR_RELEASE | 0.7 | number (float) | Client - controls glow item g. generated |
| 331 | cl_glow_item_r cl FCVAR_RELEASE | 0.7 | number (float) | Client - controls glow item r. generated |
| 332 | cl_glow_los_delay cl FCVAR_REPLICATED FCVAR_CHEAT | 0.0 | none | Time out of sight before a survivor friend shows up through a wall to a survivor. |
| 333 | cl_glow_los_fade_in_time cl FCVAR_REPLICATED FCVAR_CHEAT | 0.5 | none | Time after cl_glow_los_delay before a survivor friend shows up fully through wall. |
| 334 | cl_glow_los_fade_out_time cl FCVAR_REPLICATED FCVAR_CHEAT | 0.5 | none | Time after cl_glow_los_delay before a survivor friend goes away |
| 335 | cl_glow_physics_props cl FCVAR_NONE | 0 | integer | Client - controls glow physics props. generated |
| 336 | cl_glow_range_end cl FCVAR_NONE | 1500 | integer | Client - controls glow range end. generated |
| 337 | cl_glow_range_exp cl FCVAR_NONE | 1.0 | number (float) | Client - controls glow range exp. generated |
| 338 | cl_glow_range_start cl FCVAR_NONE | 100 | integer | Client - controls glow range start. generated |
| 339 | cl_glow_survivor_b cl FCVAR_RELEASE | 1.0 | none | Color of survivor team mate glow |
| 340 | cl_glow_survivor_g cl FCVAR_RELEASE | 0.4 | none | Color of survivor team mate glow |
| 341 | cl_glow_survivor_health_bleed_pulse cl FCVAR_RELEASE | 1 | min 0, max 1 | Controls the survivors glow pulse when they are bleeding out a health buffer |
| 342 | cl_glow_survivor_health_bleed_pulse_amount cl FCVAR_RELEASE | 0.3 | min 0, max 1 | Controls the survivors glow pulse when they are bleeding out a health buffer |
| 343 | cl_glow_survivor_health_bleed_pulse_speed cl FCVAR_RELEASE | 10 | min 0, max 100 | Controls the survivors glow pulse when they are bleeding out a health buffer |
| 344 | cl_glow_survivor_health_crit_b cl FCVAR_RELEASE | 0.098 | none | Color the Infected see Survivors when their health is critical |
| 345 | cl_glow_survivor_health_crit_colorblind_b cl FCVAR_RELEASE | 0.807 | none | Color the Infected see Survivors when their health is critical |
| 346 | cl_glow_survivor_health_crit_colorblind_g cl FCVAR_RELEASE | 0.807 | none | Color the Infected see Survivors when their health is critical |
| 347 | cl_glow_survivor_health_crit_colorblind_r cl FCVAR_RELEASE | 0.047 | none | Color the Infected see Survivors when their health is critical |
| 348 | cl_glow_survivor_health_crit_g cl FCVAR_RELEASE | 0.098 | none | Color the Infected see Survivors when their health is critical |
| 349 | cl_glow_survivor_health_crit_r cl FCVAR_RELEASE | 0.63 | none | Color the Infected see Survivors when their health is critical |
| 350 | cl_glow_survivor_health_high_b cl FCVAR_RELEASE | 0.196 | none | Color the Infected see Survivors when their health is high |
| 351 | cl_glow_survivor_health_high_colorblind_b cl FCVAR_RELEASE | 0.392 | none | Color the Infected see Survivors when their health is high |
| 352 | cl_glow_survivor_health_high_colorblind_g cl FCVAR_RELEASE | 0.694 | none | Color the Infected see Survivors when their health is high |
| 353 | cl_glow_survivor_health_high_colorblind_r cl FCVAR_RELEASE | 0.047 | none | Color the Infected see Survivors when their health is high |
| 354 | cl_glow_survivor_health_high_g cl FCVAR_RELEASE | 0.69 | none | Color the Infected see Survivors when their health is high |
| 355 | cl_glow_survivor_health_high_r cl FCVAR_RELEASE | 0.039 | none | Color the Infected see Survivors when their health is high |
| 356 | cl_glow_survivor_health_include_buffer cl FCVAR_RELEASE | 1 | min 0, max 1 | Include temp health buffer when displaying survivor health |
| 357 | cl_glow_survivor_health_low_b cl FCVAR_RELEASE | 0.0 | none | Color the Infected see Survivors when their health is low |
| 358 | cl_glow_survivor_health_low_colorblind_b cl FCVAR_RELEASE | 0.807 | none | Color the Infected see Survivors when their health is low |
| 359 | cl_glow_survivor_health_low_colorblind_g cl FCVAR_RELEASE | 0.807 | none | Color the Infected see Survivors when their health is low |
| 360 | cl_glow_survivor_health_low_colorblind_r cl FCVAR_RELEASE | 0.047 | none | Color the Infected see Survivors when their health is low |
| 361 | cl_glow_survivor_health_low_g cl FCVAR_RELEASE | 0.25 | none | Color the Infected see Survivors when their health is low |
| 362 | cl_glow_survivor_health_low_r cl FCVAR_RELEASE | 0.70 | none | Color the Infected see Survivors when their health is low |
| 363 | cl_glow_survivor_health_med_b cl FCVAR_RELEASE | 0.032 | none | Color the Infected see Survivors when their health is medium |
| 364 | cl_glow_survivor_health_med_colorblind_b cl FCVAR_RELEASE | 0.098 | none | Color the Infected see Survivors when their health is medium |
| 365 | cl_glow_survivor_health_med_colorblind_g cl FCVAR_RELEASE | 0.573 | none | Color the Infected see Survivors when their health is medium |
| 366 | cl_glow_survivor_health_med_colorblind_r cl FCVAR_RELEASE | 0.694 | none | Color the Infected see Survivors when their health is medium |
| 367 | cl_glow_survivor_health_med_g cl FCVAR_RELEASE | 0.48 | none | Color the Infected see Survivors when their health is medium |
| 368 | cl_glow_survivor_health_med_r cl FCVAR_RELEASE | 0.59 | none | Color the Infected see Survivors when their health is medium |
| 369 | cl_glow_survivor_hurt_b cl FCVAR_RELEASE | 0.0 | none | Color of survivor team mate glow when incapacitated |
| 370 | cl_glow_survivor_hurt_g cl FCVAR_RELEASE | 0.4 | none | Color of survivor team mate glow when incapacitated |
| 371 | cl_glow_survivor_hurt_r cl FCVAR_RELEASE | 1.0 | none | Color of survivor team mate glow when incapacitated |
| 372 | cl_glow_survivor_r cl FCVAR_RELEASE | 0.3 | none | Color of survivor team mate glow |
| 373 | cl_glow_survivor_vomit_b cl FCVAR_RELEASE | 0.0 | none | Color the Survivors see the IT victim glow |
| 374 | cl_glow_survivor_vomit_g cl FCVAR_RELEASE | 0.4 | none | Color the Survivors see the IT victim glow |
| 375 | cl_glow_survivor_vomit_r cl FCVAR_RELEASE | 1.0 | none | Color the Survivors see the IT victim glow |
| 376 | cl_glow_thirdstrike_item_b cl FCVAR_RELEASE | 0.0 | number (float) | Client - controls glow thirdstrike item b. generated |
| 377 | cl_glow_thirdstrike_item_colorblind_b cl FCVAR_RELEASE | 1.0 | number (float) | Client - controls glow thirdstrike item colorblind b. generated |
| 378 | cl_glow_thirdstrike_item_colorblind_g cl FCVAR_RELEASE | 1.0 | number (float) | Client - controls glow thirdstrike item colorblind g. generated |
| 379 | cl_glow_thirdstrike_item_colorblind_r cl FCVAR_RELEASE | 0.3 | number (float) | Client - controls glow thirdstrike item colorblind r. generated |
| 380 | cl_glow_thirdstrike_item_g cl FCVAR_RELEASE | 0.0 | number (float) | Client - controls glow thirdstrike item g. generated |
| 381 | cl_glow_thirdstrike_item_r cl FCVAR_RELEASE | 1.0 | number (float) | Client - controls glow thirdstrike item r. generated |
| 382 | cl_ideal_spec_mode cl FCVAR_USERINFO FCVAR_SERVER_CAN_EXECUTE | 5 | min 4, max 6 | desired spectator mode (4 = in-eye, 5 = chase, 6 = roaming) |
| 383 | cl_idealpitchscale cl FCVAR_ARCHIVE | 0.8 | number (float) | Client - controls idealpitchscale. generated |
| 384 | cl_impacteffects cl FCVAR_NONE | 1 | integer | Client - controls impacteffects. generated |
| 385 | cl_impacteffects_limit_exit cl FCVAR_NONE | 3 | none | Limits the number of exit impact effects per frame |
| 386 | cl_impacteffects_limit_general cl FCVAR_NONE | 10 | none | Limits the number of impact effects per frame |
| 387 | cl_impacteffects_limit_water cl FCVAR_NONE | 2 | none | Limits the number of water impact effects per frame |
| 388 | cl_infected_animinsim cl FCVAR_NONE | 0 | integer | Client - controls infected animinsim. generated |
| 389 | cl_inputmode cl FCVAR_HIDDEN FCVAR_USERINFO FCVAR_SS | 0 | integer | Client - controls inputmode. generated |
| 390 | cl_interp cl FCVAR_USERINFO | 0.1 | min 0, max 0.5 | Sets the interpolation amount (bounded on low side by server interp ratio settings). |
| 391 | cl_interp_all cl FCVAR_NONE | 0 | none | Disable interpolation list optimizations. |
| 392 | cl_interp_npcs cl FCVAR_NONE | 0.0 | none | Interpolate NPC positions starting this many seconds in past (or cl_interp, if greater) |
| 393 | cl_interp_ratio cl FCVAR_USERINFO | 2.0 | none | Sets the interpolation amount (final amount is cl_interp_ratio / cl_updaterate). |
| 394 | cl_interp_threadmodeticks cl FCVAR_NONE | 0 | none | Additional interpolation ticks to use when interpolating with threaded engine mode set. |
| 395 | cl_interpolate eng cl FCVAR_DEVELOPMENTONLY FCVAR_USERINFO | 1.0 | number (float) | Interpolate entities on the client. |
| 396 | cl_jiggle_bone_debug cl FCVAR_CHEAT | 0 | none | Display physics-based 'jiggle bone' debugging information |
| 397 | cl_jiggle_bone_debug_pitch_constraints cl FCVAR_CHEAT | 0 | none | Display physics-based 'jiggle bone' debugging information |
| 398 | cl_jiggle_bone_debug_yaw_constraints cl FCVAR_CHEAT | 0 | none | Display physics-based 'jiggle bone' debugging information |
| 399 | cl_jiggle_bone_invert cl FCVAR_CHEAT | 0 | integer | Client - controls jiggle bone invert. generated |
| 400 | cl_jiggle_bone_sanity cl FCVAR_NONE | 1 | none | Prevent jiggle bones from pointing directly away from their target in case of numerical instability. |
| 401 | cl_lagcomp_errorcheck cl FCVAR_NONE | 0 | none | Player index of other player to check for position errors. |
| 402 | cl_lagcompensation cl FCVAR_USERINFO | 1 | none | Perform server side lag compensation of weapon firing events. |
| 403 | cl_leafsystemvis cl FCVAR_CHEAT | 0 | integer | Client - controls leafsystemvis. generated |
| 404 | cl_left_hand_ik cl FCVAR_NONE | 0 | none | Attach player's left hand to rifle with IK. |
| 405 | cl_leveloverview cl FCVAR_CHEAT | 0 | integer | Client - controls leveloverview. generated |
| 406 | cl_leveloverviewmarker cl FCVAR_CHEAT | 0 | integer | Client - controls leveloverviewmarker. generated |
| 407 | cl_max_shadow_renderable_dist cl FCVAR_CHEAT | 3000 | none | Max distance from the camera at which things will be rendered for shadows |
| 408 | cl_menuduration cl FCVAR_ARCHIVE | 10 | none | Client menus will hide after this many seconds (-1 disables) |
| 409 | cl_modelfastpath cl FCVAR_NONE | 1 | integer | Client - controls modelfastpath. generated |
| 410 | cl_mouseenable cl FCVAR_RELEASE | 1 | integer | Client - controls mouseenable. generated |
| 411 | cl_mouselook cl FCVAR_ARCHIVE FCVAR_USERINFO FCVAR_SS FCVAR_NOT_CONNECTED | 1 | none | Set to 1 to use mouse for look, 0 for keyboard look. Cannot be set while connected to a server. |
| 412 | cl_music_debug cl FCVAR_NONE | 0 | 0 or 1 | Client - toggles music (1 = on, 0 = off). generated |
| 413 | cl_names_debug mm FCVAR_DEVELOPMENTONLY | 0 | 0 or 1 | Client - toggles names (1 = on, 0 = off). generated |
| 414 | cl_new_impact_effects cl FCVAR_NONE | 1 | integer | Client - controls new impact effects. generated |
| 415 | cl_observercrosshair cl FCVAR_ARCHIVE | 1 | integer | Client - controls observercrosshair. generated |
| 416 | cl_overdraw_test cl FCVAR_NEVER_AS_STRING FCVAR_CHEAT | 0 | integer | Client - controls overdraw test. generated |
| 417 | cl_panelanimation cl FCVAR_NONE | Command | none | Shows panel animation variables: <panelname \| blank for all panels>. |
| 418 | cl_particle_batch_mode cl FCVAR_NONE | 1 | integer | Client - controls particle batch mode. generated |
| 419 | cl_particle_fallback_base cl FCVAR_NONE | 0 | none | Base for falling back to cheaper effects under load. |
| 420 | cl_particle_fallback_multiplier cl FCVAR_NONE | 1 | none | Multiplier for falling back to cheaper effects under load. |
| 421 | cl_particle_max_count cl FCVAR_NONE | 0 | integer | Client - the count for particle max. generated |
| 422 | cl_particle_retire_cost cl FCVAR_CHEAT | 0 | integer | Client - controls particle retire cost. generated |
| 423 | cl_particle_sim_fallback_base_multiplier cl FCVAR_NONE | 5 | none | How aggressive the switch to fallbacks will be depending on how far over the cl_particle_sim_fallback_threshold_ms the sim time is. Higher numbers are more aggressive. |
| 424 | cl_particle_sim_fallback_threshold_ms cl FCVAR_NONE | 6.0 | none | Amount of simulation time that can elapse before new systems start falling back to cheaper versions |
| 425 | cl_particles_dump_effects cl FCVAR_NONE | Command | No arguments. | Dumps a list of all currently active particle effects to the console via the particle system manager. generated |
| 426 | cl_particles_dumplist cl FCVAR_NONE | Command | none | Dump all new particles, optional name substring. |
| 427 | cl_particles_show_bbox cl FCVAR_CHEAT | 0 | 0 or 1 | Client - toggles particles bbox (1 = on, 0 = off). generated |
| 428 | cl_pclass cl FCVAR_CHEAT | 12196122 | none | Dump entity by prediction classname. |
| 429 | cl_pdump cl FCVAR_CHEAT | -1 | none | Dump info about this entity to screen. |
| 430 | cl_perf_wizard_enable cl FCVAR_ARCHIVE | 1 | none | Enables a performance-tuning wizard |
| 431 | cl_phys2_stats cl FCVAR_CHEAT | Command | none | Dumps client physics stats |
| 432 | cl_phys_block_dist cl FCVAR_NONE | 1.0 | number (float) | Client - controls phys block dist. generated |
| 433 | cl_phys_block_fraction cl FCVAR_NONE | 0.1 | number (float) | Client - controls phys block fraction. generated |
| 434 | cl_phys_maxticks cl FCVAR_NONE | 0 | none | Sets the max number of physics ticks allowed for client-side physics (ragdolls) |
| 435 | cl_phys_timescale cl FCVAR_CHEAT | 1.0 | none | Sets the scale of time for client-side physics (ragdolls) |
| 436 | cl_pitchdown cl FCVAR_CHEAT | 89 | integer | Client - controls pitchdown. generated |
| 437 | cl_pitchspeed cl FCVAR_NONE | 225 | integer | Client - controls pitchspeed. generated |
| 438 | cl_pitchup cl FCVAR_CHEAT | 89 | integer | Client - controls pitchup. generated |
| 439 | cl_player_max_decal_count cl FCVAR_DEVELOPMENTONLY | 2 | integer | Client - the count for player max decal. generated |
| 440 | cl_player_max_separation_force cl FCVAR_DEVELOPMENTONLY | 500 | integer | Client - the applied force for player max separation. generated |
| 441 | cl_player_shadow_dist cl FCVAR_NONE | 1000 | integer | Client - controls player shadow dist. generated |
| 442 | cl_playerspraydisable cl FCVAR_CLIENTDLL FCVAR_ARCHIVE | 1 | none | Disable player sprays. |
| 443 | cl_pred_checkstuck cl FCVAR_DEVELOPMENTONLY | 0 | none | Perform the additional 'stuck' traces on the client side during prediction. |
| 444 | cl_pred_doresetlatch cl FCVAR_NONE | 1 | integer | Client - controls pred doresetlatch. generated |
| 445 | cl_pred_error_verbose cl FCVAR_NONE | 0 | none | Show more field info when spewing prediction errors. |
| 446 | cl_pred_optimize cl FCVAR_NONE | 2 | none | Optimize for not copying data if didn't receive a network update (1), and also for not repredicting if there were no errors (2). |
| 447 | cl_pred_track cl FCVAR_NONE | Command | none | <entindex> <fieldname>: Track changes to entity index entindex, for field fieldname. |
| 448 | cl_predict cl FCVAR_USERINFO FCVAR_CHEAT | 1.0 | none | Perform client side prediction. |
| 449 | cl_predictioncopy_describe cl FCVAR_NONE | Command | none | Describe datamap_t for entindex |
| 450 | cl_predictionlist cl FCVAR_CHEAT | 0 | none | Show which entities are predicting |
| 451 | cl_predictweapons cl FCVAR_USERINFO | 1 | none | Perform client side prediction of weapon effects. |
| 452 | cl_querycache_stats cl FCVAR_CHEAT | Command | none | Display status of the query cache (client only) |
| 453 | cl_ragdoll_default_scale cl FCVAR_NONE | 1.0 | number (float) | Client - a scaling multiplier for ragdoll default. generated |
| 454 | cl_ragdoll_force_multiplier cl FCVAR_CLIENTDLL | 8 | none | Multiplies the damage force applied to new ragdolls |
| 455 | cl_ragdoll_gravity cl FCVAR_CHEAT | 386 | none | Sets the gravity client-side ragdolls |
| 456 | cl_ragdoll_limit cl FCVAR_ARCHIVE | 20 | none | Maximum number of ragdolls to show (-1 disables limit) |
| 457 | cl_ragdoll_maxcount cl FCVAR_DEVELOPMENTONLY | 75 | none | Clients will only show this many ragdolls overall |
| 458 | cl_ragdoll_maxcount_boss cl FCVAR_DEVELOPMENTONLY | 3 | none | Clients will only show this many boss ragdolls |
| 459 | cl_ragdoll_maxcount_generic cl FCVAR_DEVELOPMENTONLY | 45 | none | Clients will only show this many generic infected ragdolls |
| 460 | cl_ragdoll_maxcount_gib cl FCVAR_DEVELOPMENTONLY | 30 | none | Clients will only show this many gib ragdolls |
| 461 | cl_ragdoll_maxcount_special cl FCVAR_DEVELOPMENTONLY | 9 | none | Clients will only show this many special ragdolls |
| 462 | cl_ragdoll_maxcount_survivor cl FCVAR_DEVELOPMENTONLY | 3 | none | Clients will only show this many survivor ragdolls |
| 463 | cl_ragdoll_physics_enable cl FCVAR_NONE | 1 | none | Enable/disable ragdoll physics. |
| 464 | cl_ragdoll_reload cl FCVAR_NONE | 0 | integer | Client - controls ragdoll reload. generated |
| 465 | cl_ragdoll_version cl FCVAR_NONE | 1 | integer | Client - controls ragdoll version. generated |
| 466 | cl_reloadpostprocessparams cl FCVAR_CHEAT | Command | Optional: <param_index> (integer post-process parameter set to reload). | Reloads post-processing parameters for the local player's split-screen slot; with an argument reloads from a specified parameter set index. generated |
| 467 | cl_rematch_vote_in_progress cl FCVAR_NONE | 0 | integer | Client - controls rematch vote in progress. generated |
| 468 | cl_removedecals cl FCVAR_CHEAT | Command | none | Remove the decals from the entity under the crosshair. |
| 469 | cl_report_soundpatch cl FCVAR_NONE | Command | none | reports client-side sound patch count |
| 470 | cl_resend eng FCVAR_NONE | 6 | min 1.5, max 20 | Delay in seconds before the client will resend the 'connect' attempt |
| 471 | cl_ricochet_percent cl FCVAR_NONE | 3 | none | Percent chance a bullet will create a ricochet tracer (0..10) |
| 472 | cl_ricochet_percent_shotgun cl FCVAR_NONE | 0 | none | Percent chance a shotgun pellet will create a ricochet tracer (0..10) |
| 473 | cl_rosetta_debug cl FCVAR_NONE | 0 | 0 or 1 | Client - toggles rosetta (1 = on, 0 = off). generated |
| 474 | cl_rosetta_line_inner_radius cl FCVAR_NONE | 25 | integer | Client - the effect radius for rosetta line inner. generated |
| 475 | cl_rosetta_line_outer_radius cl FCVAR_NONE | 45 | integer | Client - the effect radius for rosetta line outer. generated |
| 476 | cl_rumblescale cl FCVAR_ARCHIVE FCVAR_SS FCVAR_RELEASE | 1.0 | none | Scale sensitivity of rumble effects (0 to 1.0) |
| 477 | cl_sceneentity_debug cl FCVAR_NONE | 0 | none | Display all thinking scene entities and its data. |
| 478 | cl_session mm FCVAR_DEVELOPMENTONLY FCVAR_HIDDEN FCVAR_USERINFO FCVAR_SERVER_CAN_EXECUTE | none | value | Client - controls session. generated |
| 479 | cl_SetupAllBones cl FCVAR_NONE | 0 | integer | Client - controls setupallbones. generated |
| 480 | cl_shadowtextureoverlaysize cl FCVAR_CHEAT | 256 | integer | Client - controls shadowtextureoverlaysize. generated |
| 481 | cl_show_bounds_errors cl FCVAR_NONE | 0 | 0 or 1 | Client - toggles bounds errors (1 = on, 0 = off). generated |
| 482 | cl_show_path cl FCVAR_ARCHIVE | 1 | 0 or 1 | Client - toggles path (1 = on, 0 = off). generated |
| 483 | cl_show_splashes cl FCVAR_NONE | 1 | 0 or 1 | Client - toggles splashes (1 = on, 0 = off). generated |
| 484 | cl_show_tickets cl FCVAR_NONE | 0 | 0 or 1 | Client - toggles tickets (1 = on, 0 = off). generated |
| 485 | cl_showanimstate cl FCVAR_CHEAT | -1 | none | Show the (client) animation state for the specified entity (-1 for none). |
| 486 | cl_showanimstate_activities cl FCVAR_CHEAT | 1 | none | Show activities in the (client) animation state display. |
| 487 | cl_showanimstate_log cl FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 0 | none | 1 to output cl_showanimstate to Msg(). 2 to store in AnimStateClient.log. 3 for both. |
| 488 | cl_ShowBoneSetupEnts cl FCVAR_NONE | 0 | none | Show which entities are having their bones setup each frame. |
| 489 | cl_showerror cl FCVAR_NONE | 0 | none | Show prediction errors, 2 for above plus detailed field deltas. |
| 490 | cl_showfps cl FCVAR_RELEASE | 0 | none | Draw fps meter at top of screen (1 = fps, 2 = smooth fps, 3 = server MS, 4 = Show FPS and Log to file ) |
| 491 | cl_showhelp cl FCVAR_ARCHIVE | 1 | none | Set to 0 to not show on-screen help |
| 492 | cl_showpausedimage cl FCVAR_NONE | 1 | none | Show the 'Paused' image when game is paused. |
| 493 | cl_showpos cl FCVAR_RELEASE | 0 | none | Draw current position at top of screen |
| 494 | cl_ShowSunVectors cl FCVAR_NONE | 0 | integer | Client - controls showsunvectors. generated |
| 495 | cl_showtextmsg cl FCVAR_NONE | 1 | none | Enable/disable text messages printing on the screen. |
| 496 | cl_simdbones srv cl FCVAR_REPLICATED | 0 | none | Use SIMD bone setup. |
| 497 | cl_skipfastpath cl FCVAR_CHEAT | 0 | none | Set to 1 to stop all models that go through the model fast path from rendering |
| 498 | cl_skipslowpath eng cl FCVAR_CHEAT | 0 | none | Set to 1 to skip any models that don't go through the model fast path |
| 499 | cl_smoke_alpha cl FCVAR_NONE | 0.4 | number (float) | Client - controls smoke alpha. generated |
| 500 | cl_smoke_color_percent cl FCVAR_CHEAT | 0.5 | min 0, max 1 | Client - the percentage for smoke color. generated |
| 501 | cl_smoke_far cl FCVAR_NONE | 150 | integer | Client - controls smoke far. generated |
| 502 | cl_smoke_fog_percent cl FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 0 | integer | Client - the percentage for smoke fog. generated |
| 503 | cl_smoke_near cl FCVAR_NONE | 0 | integer | Client - controls smoke near. generated |
| 504 | cl_smooth cl FCVAR_NONE | 1 | none | Smooth view/eye origin after prediction errors |
| 505 | cl_smoothtime cl FCVAR_NONE | 0.1 | min 0.01, max 2 | Smooth client's view after prediction error over this many seconds |
| 506 | cl_soundemitter_reload cl FCVAR_NONE | Command | none | Flushes the sounds.txt system |
| 507 | cl_soundscape_flush cl FCVAR_CHEAT FCVAR_SERVER_CAN_EXECUTE | Command | none | Flushes the client side soundscapes |
| 508 | cl_soundscape_printdebuginfo cl FCVAR_NONE | Command | none | print soundscapes |
| 509 | cl_sporeclipdistance cl FCVAR_CLIENTDLL FCVAR_CHEAT | 512 | integer | Client - controls sporeclipdistance. generated |
| 510 | cl_ss_origin cl FCVAR_NONE | Command | none | print origin in script format |
| 511 | cl_sun_decay_rate cl FCVAR_CHEAT | 0.05 | number (float) | Client - the rate for sun decay. generated |
| 512 | cl_survivor_light_brightness cl FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 4 | integer | Client - controls survivor light brightness. generated |
| 513 | cl_survivor_light_cone cl FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 0 | integer | Client - controls survivor light cone. generated |
| 514 | cl_survivor_light_debug cl FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 0 | 0 or 1 | Client - toggles light (1 = on, 0 = off). generated |
| 515 | cl_survivor_light_enable cl FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 1 | 0 or 1 | Client - toggles light (1 = on, 0 = off). generated |
| 516 | cl_survivor_light_offset_x cl FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 5 | integer | Client - controls survivor light offset x. generated |
| 517 | cl_survivor_light_offset_y cl FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 2 | integer | Client - controls survivor light offset y. generated |
| 518 | cl_survivor_light_offset_z cl FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 5 | integer | Client - controls survivor light offset z. generated |
| 519 | cl_survivor_light_radius cl FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 12 | integer | Client - the effect radius for survivor light. generated |
| 520 | cl_survivor_light_rot cl FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 0 | integer | Client - controls survivor light rot. generated |
| 521 | cl_temp_health_fade cl FCVAR_NONE | 0 | none | temp health fades top to bottom |
| 522 | cl_temp_health_pulse_incap cl FCVAR_NONE | 0 | none | incap health pulses in the same fashion as temp health |
| 523 | cl_temp_health_pulse_rate cl FCVAR_NONE | 2.5 | none | temp health pulses this many times per second |
| 524 | cl_threaded_bone_setup cl FCVAR_NONE | 0 | none | Enable parallel processing of C_BaseAnimating::SetupBones() |
| 525 | cl_threaded_init cl FCVAR_NONE | 0 | integer | Client - controls threaded init. generated |
| 526 | cl_tlucfastpath cl FCVAR_NONE | 1 | integer | Client - controls tlucfastpath. generated |
| 527 | cl_tracer_whiz_distance cl FCVAR_NONE | 72 | integer | Client - the distance for tracer whiz. generated |
| 528 | cl_tracers cl FCVAR_NONE | 1 | integer | Client - controls tracers. generated |
| 529 | cl_transition_blur_fade_time cl FCVAR_NONE | 2.0 | number (float) | Client - the time for transition blur fade. generated |
| 530 | cl_updatevisibility cl FCVAR_NONE | Command | none | Updates visibility bits. |
| 531 | cl_upspeed cl FCVAR_CHEAT | 320 | integer | Client - controls upspeed. generated |
| 532 | cl_use_simd_bones srv cl FCVAR_REPLICATED | 1 | none | 1 use SIMD bones 0 use scalar bones. |
| 533 | cl_use_update_interval cl FCVAR_CHEAT | .2 | none | Time between use target updates |
| 534 | cl_viewbob cl FCVAR_NONE | 1 | none | enables view bob |
| 535 | cl_viewbob_cyclerate_duck cl FCVAR_NONE | 0.6 | none | Speed of view bob while ducked |
| 536 | cl_viewbob_cyclerate_run cl FCVAR_NONE | 0.4 | none | Speed of view bob while running |
| 537 | cl_viewbob_cyclerate_walk cl FCVAR_NONE | 0.8 | none | Speed of view bob while walking |
| 538 | cl_viewbob_scale cl FCVAR_NONE | 0.01 | none | Size of view bob |
| 539 | cl_viewbob_scale_duck cl FCVAR_NONE | 0.02 | none | Size of view bob while ducked |
| 540 | cl_viewbob_up cl FCVAR_NONE | 0.5 | none | Percent of view bob that is above the eye pos |
| 541 | cl_viewmodelfovboomer cl FCVAR_DEVELOPMENTONLY | 50 | integer | Client - controls viewmodelfovboomer. generated |
| 542 | cl_viewmodelfovhunter cl FCVAR_DEVELOPMENTONLY | 50 | integer | Client - controls viewmodelfovhunter. generated |
| 543 | cl_viewmodelfovsmoker cl FCVAR_DEVELOPMENTONLY | 50 | integer | Client - controls viewmodelfovsmoker. generated |
| 544 | cl_viewmodelfovsurvivor cl FCVAR_ARCHIVE FCVAR_RELEASE | 51 | integer | Client - controls viewmodelfovsurvivor. generated |
| 545 | cl_viewmodelfovtank cl FCVAR_DEVELOPMENTONLY | 50 | integer | Client - controls viewmodelfovtank. generated |
| 546 | cl_viewmodelsclonedasworld cl FCVAR_NONE | 1 | integer | Client - controls viewmodelsclonedasworld. generated |
| 547 | cl_viewtarget_clamp cl FCVAR_NONE | 1 | integer | Client - controls viewtarget clamp. generated |
| 548 | cl_viewtarget_debug cl FCVAR_CHEAT | 0 | 0 or 1 | Client - toggles viewtarget (1 = on, 0 = off). generated |
| 549 | cl_viewtarget_offset cl FCVAR_CHEAT | 0 | integer | Client - the offset for viewtarget. generated |
| 550 | cl_viewtarget_player cl FCVAR_CHEAT | 0 | none | Lock 3rd person spec looking into target's eyes |
| 551 | cl_vote_active cl FCVAR_NONE | 0 | integer | Client - controls vote active. generated |
| 552 | cl_winddir cl FCVAR_CHEAT | 0 | none | Weather effects wind direction angle |
| 553 | cl_windspeed cl FCVAR_CHEAT | 0 | none | Weather effects wind speed scalar |
| 554 | cl_witch_glow_angry_b cl FCVAR_RELEASE | 0 | none | Color of angry witch glow |
| 555 | cl_witch_glow_angry_g cl FCVAR_RELEASE | 0 | none | Color of angry witch glow |
| 556 | cl_witch_glow_angry_r cl FCVAR_RELEASE | 1.0 | none | Color of angry witch glow |
| 557 | cl_witch_glow_idle_b cl FCVAR_RELEASE | 0.2 | none | Color of idle witch glow |
| 558 | cl_witch_glow_idle_g cl FCVAR_RELEASE | 0.4 | none | Color of idle witch glow |
| 559 | cl_witch_glow_idle_r cl FCVAR_RELEASE | 0.2 | none | Color of idle witch glow |
| 560 | cl_witch_glow_range cl FCVAR_RELEASE | 1500 | none | Distance at which the witch stops glowing |
| 561 | cl_witch_light_brightness cl FCVAR_CHEAT | 5 | integer | Client - controls witch light brightness. generated |
| 562 | cl_witch_light_color_b cl FCVAR_CHEAT | 0 | integer | Client - controls witch light color b. generated |
| 563 | cl_witch_light_color_g cl FCVAR_CHEAT | 0 | integer | Client - controls witch light color g. generated |
| 564 | cl_witch_light_color_r cl FCVAR_CHEAT | 255 | integer | Client - controls witch light color r. generated |
| 565 | cl_witch_light_cone cl FCVAR_CHEAT | 45 | integer | Client - controls witch light cone. generated |
| 566 | cl_witch_light_debug cl FCVAR_CHEAT | 0 | 0 or 1 | Client - toggles light (1 = on, 0 = off). generated |
| 567 | cl_witch_light_enable cl FCVAR_CHEAT | 1 | 0 or 1 | Client - toggles light (1 = on, 0 = off). generated |
| 568 | cl_witch_light_offset_x cl FCVAR_CHEAT | 10 | integer | Client - controls witch light offset x. generated |
| 569 | cl_witch_light_offset_y cl FCVAR_CHEAT | 0 | integer | Client - controls witch light offset y. generated |
| 570 | cl_witch_light_offset_z cl FCVAR_CHEAT | 35 | integer | Client - controls witch light offset z. generated |
| 571 | cl_witch_light_offset_z_max cl FCVAR_CHEAT | 30 | integer | Client - the maximum value for witch light offset z. generated |
| 572 | cl_witch_light_radius cl FCVAR_CHEAT | 60 | integer | Client - the effect radius for witch light. generated |
| 573 | cl_wpn_sway_interp cl FCVAR_CLIENTDLL | 0.1 | number (float) | Client - controls wpn sway interp. generated |
| 574 | cl_wpn_sway_scale cl FCVAR_CLIENTDLL FCVAR_CHEAT | 1.0 | number (float) | Client - a scaling multiplier for wpn sway. generated |
| 575 | cl_yawspeed cl FCVAR_NONE | 210 | integer | Client - controls yawspeed. generated |
| 576 | claw_force srv cl FCVAR_REPLICATED FCVAR_CHEAT | 240 | none | Force with witch the claw shoves other zombies away |
| 577 | claw_range srv cl FCVAR_REPLICATED FCVAR_CHEAT | 52 | none | Range of the Claw weapon |
| 578 | claw_range_down srv cl FCVAR_REPLICATED FCVAR_CHEAT | 70 | none | Range of the Claw weapon when looking straight down, so it can reach your feet from your eyes. |
| 579 | claw_swing_duration srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.2 | number (float) | how long it lasts for swing. generated |
| 580 | claw_swing_interval srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1 | integer | the interval between occurrences for swing. generated |
| 581 | claw_swing_miss_interval srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.5 | number (float) | the interval between occurrences for swing miss. generated |
| 582 | clear_attribute srv FCVAR_CHEAT | Command | none | Remove given attribute from all areas in the selected set. |
| 583 | clear_debug_overlays srv FCVAR_NONE | Command | none | clears debug overlays |
| 584 | cleared_wanderer_respawn_chance srv FCVAR_CHEAT | 0 | none | Chance to replenish wanderers in cleared nav areas |
| 585 | client_ragdoll cl FCVAR_CLIENTDLL FCVAR_USERINFO FCVAR_UNLOGGED | C_ClientRagdoll | none | none |
| 586 | client_ragdoll2 cl FCVAR_CLIENTDLL FCVAR_USERINFO FCVAR_UNLOGGED | C_ClientRagdoll2 | none | none |
| 587 | clientport eng FCVAR_NONE | 27005 | none | Host game client port |
| 588 | closecaption eng cl FCVAR_ARCHIVE FCVAR_USERINFO | 0 | none | Enable close captioning. |
| 589 | cmd eng FCVAR_NONE | Command | none | Forward command to server. |
| 590 | cmd1 eng FCVAR_NONE | Command | none | sets userinfo string for split screen player in slot 1 |
| 591 | cmd2 eng FCVAR_NONE | Command | none | sets userinfo string for split screen player in slot 2 |
| 592 | cmd3 eng FCVAR_NONE | Command | none | sets userinfo string for split screen player in slot 3 |
| 593 | cmd4 eng FCVAR_NONE | Command | none | sets userinfo string for split screen player in slot 4 |
| 594 | cola_bottles_use_duration srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1.95 | number (float) | how long it lasts for bottles use. generated |
| 595 | cola_bottles_use_range srv cl FCVAR_REPLICATED FCVAR_CHEAT | 75 | integer | the effective range for bottles use. generated |
| 596 | cola_bottles_use_tolerance srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.1 | none | none |
| 597 | collect_entity_model_name srv FCVAR_CHEAT | Command | none | Collect model names of the entities you're pointing at |
| 598 | collision_shake_amp srv FCVAR_NONE | 0.2 | none | none |
| 599 | collision_shake_freq srv FCVAR_NONE | 0.5 | none | none |
| 600 | collision_shake_time srv FCVAR_NONE | 0.5 | number (float) | the time for shake. generated |
| 601 | collision_test srv FCVAR_CHEAT | Command | none | Tests collision system |
| 602 | commentary_available srv FCVAR_NONE | 0 | none | Automatically set by the game when a commentary file is available for the current map. |
| 603 | commentary_cvarsnotchanging srv FCVAR_NONE | Command | No arguments. | Signals to the commentary system that cvars are not being changed, clearing the pending-change flag in g_CommentarySystem. generated |
| 604 | commentary_finishnode srv FCVAR_NONE | Command | No arguments. | Forcibly finishes the currently active commentary node by calling FinishCommentary on the active CPointCommentaryNode. generated |
| 605 | commentary_showmodelviewer cl FCVAR_NONE | Command | none | Display the commentary model viewer. Usage: commentary_showmodelviewer <model name> <optional attached model name> |
| 606 | common_dps_spew srv FCVAR_DEVELOPMENTONLY | 0 | none | none |
| 607 | common_dps_window srv FCVAR_DEVELOPMENTONLY | 2.0f | none | none |
| 608 | con_logfile eng FCVAR_NONE | 2914772 | none | Console output gets written to this file |
| 609 | con_timestamp eng FCVAR_NONE | 0 | none | Prefix console.log entries with timestamps |
| 610 | coop eng FCVAR_NOTIFY | 0 | none | Cooperative play. |
| 611 | cpu_level cl FCVAR_NONE | 3 | none | CPU Level - Default: High |
| 612 | crash eng FCVAR_CHEAT | Command | none | Cause the engine to crash (Debug!!) |
| 613 | create_flashlight srv FCVAR_CHEAT | Command | Optional: <targetname> (string name to assign to the created flashlight entity). | Creates an env_projectedtexture entity at the command client's eye position and angles, optionally naming it. generated |
| 614 | CreateHairball cl FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | Command | none | none |
| 615 | CreatePredictionError srv FCVAR_CHEAT | Command | none | Create a prediction error |
| 616 | crosshair cl FCVAR_ARCHIVE | 1 | none | none |
| 617 | cs_make_vip srv FCVAR_NONE | Command | none | Marks a player as the VIP |
| 618 | cs_ShowStateTransitions srv FCVAR_CHEAT | -2 | none | cs_ShowStateTransitions <ent index or -1 for all>. Show player state transitions. |
| 619 | current_flow_distance srv FCVAR_CHEAT | Command | none | Reports the flow distance for the local player |
| 620 | cvarlist eng FCVAR_NONE | Command | none | Show the list of convars/concommands. |
| 621 | cycler_weapon cl FCVAR_HIDDEN FCVAR_PROTECTED FCVAR_SPONLY FCVAR_ARCHIVE FCVAR_NOTIFY FCVAR_UNLOGGED | C_WeaponCycler | none | none |
| 622 | +duck cl FCVAR_NONE | Command | none | none |
| 623 | -duck cl FCVAR_NONE | Command | none | none |
| 624 | dbghist_addline srv FCVAR_NONE | Command | none | Add a line to the debug history. Format: <category id> <line> |
| 625 | dbghist_dump srv FCVAR_NONE | Command | none | Dump the debug history to the console. Format: <category id> Categories: 0: Entity I/O 1: AI Decisions 2: Scene Print 3: Alyx Blind 4: Log of damage done to player |
| 626 | deathmatch eng FCVAR_NOTIFY | 0 | none | Running a deathmatch server. |
| 627 | debug_l4dverbose srv FCVAR_NONE | 1 | none | Add more l4d specific data to the bug report. |
| 628 | debug_materialmodifycontrol srv FCVAR_NONE | 0 | 0 or 1 | toggles materialmodifycontrol (1 = on, 0 = off). generated |
| 629 | debug_materialmodifycontrol_client cl FCVAR_NONE | 0 | 0 or 1 | toggles materialmodifycontrol client (1 = on, 0 = off). generated |
| 630 | debug_overlay_fullposition srv FCVAR_NONE | 0 | 0 or 1 | toggles overlay fullposition (1 = on, 0 = off). generated |
| 631 | debug_physimpact srv FCVAR_NONE | 0 | 0 or 1 | toggles physimpact (1 = on, 0 = off). generated |
| 632 | debug_touchlinks srv FCVAR_NONE | 0 | none | Spew touch link activity |
| 633 | debug_visibility_monitor srv FCVAR_CHEAT | 0 | 0 or 1 | toggles visibility monitor (1 = on, 0 = off). generated |
| 634 | debug_zombie_panel cl FCVAR_CHEAT | 0 | none | -1 = Too Far 1 = Tank 2 = Someone else tank |
| 635 | decalfrequency srv FCVAR_NOTIFY | 10 | none | none |
| 636 | default_fov cl FCVAR_CHEAT | 90 | none | none |
| 637 | defibrillator_return_to_life_time srv FCVAR_CHEAT | 3.0 | number (float) | the time for return to life. generated |
| 638 | defibrillator_use_duration srv cl FCVAR_REPLICATED FCVAR_CHEAT | 3 | integer | how long it lasts for use. generated |
| 639 | developer srv eng cl FCVAR_RELEASE | 0 | none | Set developer message level |
| 640 | devshots_nextmap eng FCVAR_NONE | Command | none | Used by the devshots system to go to the next map in the devshots maplist. |
| 641 | differences eng FCVAR_NONE | Command | none | Show all convars which are not at their default values. |
| 642 | director_adrenaline_density srv FCVAR_CHEAT | 6.48 | none | Items per 100 yards square |
| 643 | director_afk_timeout srv FCVAR_NOTIFY | 45 | none | Humans idle longer than this many seconds will be forced to spectator mode |
| 644 | director_ai_tanks srv FCVAR_CHEAT | 0 | integer | AI Director - controls ai tanks. generated |
| 645 | director_allow_infected_bots srv FCVAR_NONE | 1 | none | Allow bots to fill empty slots on the infected team |
| 646 | director_always_allow_wanderers srv FCVAR_CHEAT | 0 | 0 or 1 | AI Director - toggles always wanderers (1 = on, 0 = off). generated |
| 647 | director_ammo_density srv FCVAR_CHEAT | 6.48 | none | Items per 100 yards square |
| 648 | director_begin_script srv FCVAR_CHEAT | Command | none | Begin a director script |
| 649 | director_build_up_min_interval srv FCVAR_CHEAT | 15 | integer | AI Director - the interval between occurrences for build up min. generated |
| 650 | director_clear_count srv FCVAR_CHEAT | 2.0 | number (float) | AI Director - the count for clear. generated |
| 651 | director_clear_timeout srv FCVAR_CHEAT | 10.0 | number (float) | AI Director - controls clear timeout. generated |
| 652 | director_configurable_weapon_spawn_density srv FCVAR_CHEAT | -1.0 | none | Items per 100 yards square (-1 to spawn all) |
| 653 | director_convert_pills srv FCVAR_CHEAT | 1 | integer | AI Director - controls convert pills. generated |
| 654 | director_convert_pills_critical_health srv FCVAR_CHEAT | 50 | integer | AI Director - health for convert pills critical. generated |
| 655 | director_convert_pills_to_defib_health srv FCVAR_CHEAT | 25 | integer | AI Director - health for convert pills to defib. generated |
| 656 | director_cs_weapon_spawn_chance srv FCVAR_CHEAT | 0.25 | number (float) | AI Director - the probability (0-1) for cs weapon spawn. generated |
| 657 | director_custom_finale_tank_spacing srv FCVAR_CHEAT | 10.0 | number (float) | AI Director - controls custom finale tank spacing. generated |
| 658 | director_debug srv FCVAR_CHEAT | 0 | 0 or 1 | AI Director - toggles this behavior (1 = on, 0 = off). generated |
| 659 | director_debug_revisit srv FCVAR_CHEAT | 0 | 0 or 1 | AI Director - toggles revisit (1 = on, 0 = off). generated |
| 660 | director_debug_scavenge_items srv FCVAR_CHEAT | 0 | 0 or 1 | AI Director - toggles items (1 = on, 0 = off). generated |
| 661 | director_debug_threat_placement srv FCVAR_CHEAT | 0 | 0 or 1 | AI Director - toggles threat placement (1 = on, 0 = off). generated |
| 662 | director_defibrillator_density srv FCVAR_CHEAT | 6.48 | none | Items per 100 yards square |
| 663 | director_end_script srv FCVAR_CHEAT | Command | none | End a director script |
| 664 | director_finale_item_cluster_count srv FCVAR_CHEAT | 3 | none | How many clusters of items will be populated in the finale |
| 665 | director_finale_panic_waves srv FCVAR_CHEAT | 2 | integer | AI Director - controls finale panic waves. generated |
| 666 | director_finale_stage_delay srv FCVAR_CHEAT | 5 | integer | AI Director - the delay before it happens for finale stage. generated |
| 667 | director_force_background srv FCVAR_CHEAT | 0 | none | Forces background map population logic for testing |
| 668 | director_force_panic_event srv FCVAR_CHEAT | Command | none | Forces a 'PanicEvent' to occur |
| 669 | director_force_scripted_panic_event srv FCVAR_CHEAT | Command | none | Force the specified scripted panic event to happen |
| 670 | director_force_tank srv FCVAR_CHEAT | 0 | 0 or 1 | AI Director - toggles this behavior (1 = on, 0 = off). generated |
| 671 | director_force_versus_start srv FCVAR_CHEAT | Command | none | Force start the versus game, so PZs can spawn even if survivors are still in the safe room |
| 672 | director_force_witch srv FCVAR_CHEAT | 0 | 0 or 1 | AI Director - toggles this behavior (1 = on, 0 = off). generated |
| 673 | director_gas_can_density srv FCVAR_CHEAT | 6.48 | none | Items per 100 yards square |
| 674 | director_gauntlet_movement_bonus srv FCVAR_CHEAT | 5.0 | none | If you don't cross the movement threshold in DirectorGauntletMovementTimer seconds, you will get this much bonus time added between mobs. |
| 675 | director_gauntlet_movement_bonus_max srv FCVAR_CHEAT | 30.0 | none | Maximum amount of bonus time you can accumulate from not moving. |
| 676 | director_gauntlet_movement_threshold srv FCVAR_CHEAT | 500.0 | none | If you move less than this in DirectorGauntletMovementTimer seconds, you will get an increasing break between mobs. |
| 677 | director_gauntlet_movement_timer_length srv FCVAR_CHEAT | 10.0 | none | If you don't cross the movement threshold in this amount of time, you get increasing break time added between mobs. |
| 678 | director_gauntlet_tank_kite_distance srv FCVAR_CHEAT | 3000.0 | none | How far you have to progress after a gauntlet tank spawn before the horde fires up again. |
| 679 | director_ingress_range srv FCVAR_CHEAT | 3000 | integer | AI Director - the effective range for ingress. generated |
| 680 | director_intensity_relax_allow_wanderers_threshold srv FCVAR_CHEAT | 0.3 | none | All survivors must be below this intensity during RELAX for wandering zombies to be spawned |
| 681 | director_intensity_relax_allow_wanderers_threshold_expert srv FCVAR_CHEAT | 0.8 | none | All survivors must be below this intensity during RELAX for wandering zombies to be spawned |
| 682 | director_intensity_relax_allow_wanderers_threshold_hard srv FCVAR_CHEAT | 0.5 | none | All survivors must be below this intensity during RELAX for wandering zombies to be spawned |
| 683 | director_intensity_relax_threshold srv FCVAR_CHEAT | 0.9 | none | All survivors must be below this intensity before a Peak is allowed to switch to Relax (in addition to the normal peak timer) |
| 684 | director_intensity_threshold srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.9 | number (float) | AI Director - the threshold for intensity. generated |
| 685 | director_item_cluster_range srv FCVAR_CHEAT | 50 | none | Scavenge items of the same kind that are this close to each other are considered a single 'cluster' for population purposes |
| 686 | director_item_placement_method srv FCVAR_CHEAT | 1 | none | Which scavenge item placement method to use (0 = old, 1 = new) |
| 687 | director_item_placement_spew srv FCVAR_CHEAT | 0 | none | Whether director item placement should spew a bunch of stats about what it did. |
| 688 | director_log_scavenge_items srv FCVAR_DEVELOPMENTONLY | Command | none | Writes out a log of the scavenge items on this map (for debugging) |
| 689 | director_magnum_spawn_density srv FCVAR_CHEAT | -1.0 | none | Items per 100 yards square (-1 to spawn all) |
| 690 | director_max_threat_areas srv FCVAR_CHEAT | 4 | integer | AI Director - controls max threat areas. generated |
| 691 | director_melee_weapon_density srv FCVAR_CHEAT | 6.48 | none | Items per 100 yards square |
| 692 | director_min_start_players srv FCVAR_NONE | 1 | none | Freezes players until this # of players have joined, then starts mission |
| 693 | director_molotov_density srv FCVAR_CHEAT | 6.48 | none | Items per 100 yards square |
| 694 | director_music_dynamic_mob_size srv FCVAR_CHEAT | 25 | none | Spawning a mob this large can play music |
| 695 | director_music_dynamic_mobstop_size srv FCVAR_CHEAT | 8 | none | When a mob gets to this size we think about stopping the music |
| 696 | director_music_dynamic_scanmobstop_size srv FCVAR_CHEAT | 3 | none | When see less than this many of a mob, music stops |
| 697 | director_must_create_all_scavenge_items srv FCVAR_CHEAT | 0 | integer | AI Director - controls must create all scavenge items. generated |
| 698 | director_no_bosses srv FCVAR_CHEAT | 0 | none | Disable boss spawns |
| 699 | director_no_death_check srv FCVAR_CHEAT | 0 | none | Disable survivor team death ending scenario |
| 700 | director_no_mobs srv FCVAR_CHEAT | 0 | none | Disable mob rushes |
| 701 | director_no_specials srv FCVAR_CHEAT | 0 | none | Disable PZ spawns |
| 702 | director_no_survivor_bots srv FCVAR_CHEAT | 0 | none | Disable filling out the survivor team with bots |
| 703 | director_num_reserved_wanderers srv FCVAR_CHEAT | 0 | integer | AI Director - controls num reserved wanderers. generated |
| 704 | director_output_population_visit srv FCVAR_CHEAT | 0 | integer | AI Director - controls output population visit. generated |
| 705 | director_oxygen_tank_density srv FCVAR_CHEAT | 6.48 | none | Items per 100 yards square |
| 706 | director_pain_pill_density srv FCVAR_CHEAT | 6.48 | none | Items per 100 yards square |
| 707 | director_panic_forever srv FCVAR_CHEAT | 0 | none | Panic events never end |
| 708 | director_panic_wave_pause_max srv FCVAR_CHEAT | 7 | integer | AI Director - the maximum value for panic wave pause. generated |
| 709 | director_panic_wave_pause_min srv FCVAR_CHEAT | 5 | integer | AI Director - the minimum value for panic wave pause. generated |
| 710 | director_per_map_weapon_upgrade_chance srv FCVAR_CHEAT | 0.25 | number (float) | AI Director - the probability (0-1) for per map weapon upgrade. generated |
| 711 | director_pipe_bomb_density srv FCVAR_CHEAT | 6.48 | none | Items per 100 yards square |
| 712 | director_pistol_density srv FCVAR_CHEAT | 4 | none | Items per 100 yards square |
| 713 | director_print_player_counts srv FCVAR_NONE | Command | none | Prints out counts of connected players and transitioning players (for debugging) |
| 714 | director_propane_tank_density srv FCVAR_CHEAT | 6.48 | none | Items per 100 yards square |
| 715 | director_ready_duration srv FCVAR_CHEAT | 60 | none | If nonzero, survivor team has this amount of time to get ready before starting out |
| 716 | director_ready_radius srv FCVAR_CHEAT | 300 | none | The distance survivors can move from the starting weapons during the ready period |
| 717 | director_relax_max_flow_travel srv FCVAR_CHEAT | 3000 | integer | AI Director - controls relax max flow travel. generated |
| 718 | director_relax_max_interval srv FCVAR_CHEAT | 45 | integer | AI Director - the interval between occurrences for relax max. generated |
| 719 | director_relax_min_interval srv FCVAR_CHEAT | 30 | integer | AI Director - the interval between occurrences for relax min. generated |
| 720 | director_report srv FCVAR_CHEAT | Command | none | Prints a snapshot of the director's state |
| 721 | director_report_scavenge_items srv FCVAR_CHEAT | Command | none | Dump to the log all the scavengable items |
| 722 | director_report_screen_delay srv FCVAR_NONE | 10 | integer | AI Director - the delay before it happens for report screen. generated |
| 723 | director_scavenge_item_override srv FCVAR_CHEAT | 0 | none | Override map-specified item densities with cvar values for tuning |
| 724 | director_short_finale srv FCVAR_CHEAT | 0 | none | Short finale for testing escape vehicles |
| 725 | director_show_intensity cl FCVAR_CHEAT | 0 | 0 or 1 | AI Director - toggles intensity (1 = on, 0 = off). generated |
| 726 | director_solve_item_density srv FCVAR_CHEAT | Command | none | Pass the number of items you'd want in this map and this spits out the map density value |
| 727 | director_special_battlefield_respawn_interval srv FCVAR_CHEAT | 10 | integer | AI Director - the interval between occurrences for special battlefield respawn. generated |
| 728 | director_special_finale_offer_length srv FCVAR_CHEAT | 10 | none | How long is given to a player to accept the offer of a special zombie during the finale. |
| 729 | director_special_initial_spawn_delay_max srv FCVAR_CHEAT | 60 | integer | AI Director - the maximum value for special initial spawn delay. generated |
| 730 | director_special_initial_spawn_delay_max_extra srv FCVAR_CHEAT | 180 | integer | AI Director - controls special initial spawn delay max extra. generated |
| 731 | director_special_initial_spawn_delay_min srv FCVAR_CHEAT | 30 | integer | AI Director - the minimum value for special initial spawn delay. generated |
| 732 | director_special_original_offer_length srv FCVAR_CHEAT | 30 | none | How long is given to the first player to accept the offer of a special zombie. |
| 733 | director_special_respawn_interval srv FCVAR_CHEAT | 45 | integer | AI Director - the interval between occurrences for special respawn. generated |
| 734 | director_spectate_specials srv FCVAR_CHEAT | 0 | none | Allow spectating zombies |
| 735 | director_start srv FCVAR_CHEAT | Command | none | Restores spawning of all wanderers, mobs, specials, and bosses |
| 736 | director_stop srv FCVAR_CHEAT | Command | none | Shuts off all wanderers, mobs, specials, and bosses |
| 737 | director_super_weapon_density srv FCVAR_CHEAT | 6.48 | none | Items per 100 yards square |
| 738 | director_survival_setup_time srv FCVAR_NONE | 0 | none | Time limit to set up before the round auto-starts. |
| 739 | director_survivor_movement_window srv FCVAR_CHEAT | 10.0 | number (float) | AI Director - controls survivor movement window. generated |
| 740 | director_sustain_peak_max_time srv FCVAR_CHEAT | 5 | integer | AI Director - the time for sustain peak max. generated |
| 741 | director_sustain_peak_min_time srv FCVAR_CHEAT | 3 | integer | AI Director - the time for sustain peak min. generated |
| 742 | director_tank_bypass_max_flow_travel srv FCVAR_CHEAT | 1500 | integer | AI Director - controls tank bypass max flow travel. generated |
| 743 | director_tank_checkpoint_interval srv FCVAR_CHEAT | 15 | none | Min time after leaving a checkpoint that a tank can spawn |
| 744 | director_tank_force_offer srv FCVAR_CHEAT | 0 | none | Forces the director to offer a tank |
| 745 | director_tank_lottery_entry_time srv FCVAR_CHEAT | 0.1 | none | Time it takes for entry into the tank lottery |
| 746 | director_tank_lottery_selection_time srv FCVAR_CHEAT | 4 | none | Time it takes for selection in the tank lottery |
| 747 | director_tank_max_interval srv FCVAR_CHEAT | 500 | integer | AI Director - the interval between occurrences for tank max. generated |
| 748 | director_tank_min_interval srv FCVAR_CHEAT | 350 | integer | AI Director - the interval between occurrences for tank min. generated |
| 749 | director_tank_offer_debug srv FCVAR_CHEAT | 0 | 0 or 1 | AI Director - toggles offer (1 = on, 0 = off). generated |
| 750 | director_test_loop srv FCVAR_CHEAT | 0 | none | Allow a team of nothing but bots, advance through maps and loop back to start |
| 751 | director_test_loop_restarts_before_rotate srv FCVAR_CHEAT | 4 | none | When looping and rotating, how many times to restart before moving to next campaign |
| 752 | director_test_loop_rotate_maps srv FCVAR_CHEAT | 1 | none | When looping, advance to the next map when reach end of campaign |
| 753 | director_test_loop_time srv FCVAR_CHEAT | 3 | none | When looping, stay in each map for at most the amount of time, in minutes, specified |
| 754 | director_threat_clear_radius srv FCVAR_CHEAT | 500 | none | Prevent wandering zombies within this radius of threats |
| 755 | director_threat_max_separation srv FCVAR_CHEAT | 5000 | integer | AI Director - controls threat max separation. generated |
| 756 | director_threat_min_separation srv FCVAR_CHEAT | 5000 | integer | AI Director - controls threat min separation. generated |
| 757 | director_threat_radius srv FCVAR_CHEAT | 1000 | integer | AI Director - the effect radius for threat. generated |
| 758 | director_transition_timeout srv FCVAR_CHEAT | 120 | none | Duration (in seconds) to wait for survivors to transition across changelevels |
| 759 | director_unfreeze_time srv FCVAR_CHEAT | 55 | none | Duration (in seconds) to wait to unfreeze a team after the first player has connected |
| 760 | director_upgradepack_density srv FCVAR_CHEAT | 6.48 | none | Items per 100 yards square |
| 761 | director_vomitjar_density srv FCVAR_CHEAT | 6.48 | none | Items per 100 yards square |
| 762 | director_vs_convert_pills srv FCVAR_NONE | 0.5 | none | What fraction of pain pills should be converted to health kits in vs mode |
| 763 | director_weapon_cluster_range srv FCVAR_CHEAT | 100 | none | Scavenge weapons within this range are selected to be of the same tier, and not contain duplicate types |
| 764 | disable_dynamic_prop_loading srv FCVAR_CHEAT | 0 | none | If non-zero when a map loads, dynamic props won't be loaded |
| 765 | disable_static_prop_loading eng FCVAR_CHEAT | 0 | none | If non-zero when a map loads, static props won't be loaded |
| 766 | disconnect eng FCVAR_NONE | Command | none | Disconnect game from server. |
| 767 | dismount srv FCVAR_CHEAT | Command | none | Dismounts a survivor as a jockey |
| 768 | disp_dynamic eng FCVAR_NONE | 0 | none | none |
| 769 | dispcoll_drawplane srv FCVAR_NONE | 0 | none | none |
| 770 | display_elapsedtime eng FCVAR_CHEAT | Command | none | Displays how much time has elapsed since the game started |
| 771 | display_game_events eng FCVAR_CHEAT | 0 | none | none |
| 772 | displaysoundlist srv FCVAR_NONE | 0 | none | none |
| 773 | dlight_debug cl FCVAR_CHEAT | Command | none | Creates a dlight in front of the player |
| 774 | drawcross srv FCVAR_CHEAT | Command | none | Draws a cross at the given location Arguments: x y z |
| 775 | drawline srv FCVAR_CHEAT | Command | none | Draws line between two 3D Points. Green if no collision Red is collides with something Arguments: x1 y1 z1 x2 y2 z2 |
| 776 | dt_ShowPartialChangeEnts eng FCVAR_NONE | 0 | none | (SP only) - show entities that were copied using small optimized lists (FL_EDICT_PARTIAL_CHANGE). |
| 777 | dt_UsePartialChangeEnts eng FCVAR_NONE | 1 | none | (SP only) - enable FL_EDICT_PARTIAL_CHANGE optimization. |
| 778 | dti_flush eng FCVAR_NONE | Command | none | Write out the datatable instrumentation files (you must run with -dti for this to work). |
| 779 | dtwarning eng FCVAR_NONE | 0 | none | Print data table warnings? |
| 780 | dtwatchclass eng FCVAR_NONE | 2914772 | none | Watch all fields encoded with this table. |
| 781 | dtwatchent eng FCVAR_NONE | -1 | none | Watch this entities data table encoding. |
| 782 | dtwatchvar eng FCVAR_NONE | 2914772 | none | Watch the named variable. |
| 783 | dump_avatar_info srv FCVAR_NONE | Command | none | Print out avatar info of each plaeyr |
| 784 | dump_entity_sizes srv FCVAR_CHEAT | Command | none | Print sizeof(entclass) |
| 785 | dump_globals srv FCVAR_NONE | Command | none | Dump all global entities/states |
| 786 | dump_pz_data srv FCVAR_NONE | Command | none | Dump PZ data |
| 787 | dump_server_demo srv FCVAR_NONE | Command | none | dump_sever_demo <filename> |
| 788 | dumpentityfactories srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Lists all entity factory names. |
| 789 | dumpeventqueue srv FCVAR_NONE | Command | none | Dump the contents of the Entity I/O event queue to the console. |
| 790 | dumpgamestringtable srv FCVAR_CHEAT | Command | none | Dump the contents of the game string table to the console. |
| 791 | dumpstringtables eng FCVAR_NONE | Command | none | Print string tables to console. |
| 792 | echo eng FCVAR_SERVER_CAN_EXECUTE | Command | none | Echo text to console. |
| 793 | elevator_movedelay srv FCVAR_DEVELOPMENTONLY | 0.75 | none | Time delay for elevator movement start. |
| 794 | enable_skeleton_draw cl FCVAR_CHEAT | 0 | none | Render skeletons in wireframe |
| 795 | endround srv FCVAR_CHEAT | Command | none | End the current round. |
| 796 | engine_no_focus_sleep eng FCVAR_ARCHIVE | 50 | none | none |
| 797 | english cl FCVAR_USERINFO | 1 | none | If set to 1, running the english language set of assets. |
| 798 | ent_absbox srv FCVAR_CHEAT | Command | none | Displays the total bounding box for the given entity(s) in green. Some entites will also display entity specific overlays. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| 799 | ent_attachments srv FCVAR_CHEAT | Command | none | Displays the attachment points on an entity. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| 800 | ent_autoaim srv FCVAR_CHEAT | Command | none | Displays the entity's autoaim radius. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| 801 | ent_bbox srv FCVAR_CHEAT | Command | none | Displays the movement bounding box for the given entity(ies) in orange. Some entites will also display entity specific overlays. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| 802 | ent_call srv FCVAR_CHEAT | Command | none | ent_call <funcname> <option:entname> calls function on current look target or filtername, checks on ent, then root, then mode, then map scope |
| 803 | ent_cancelpendingentfires srv FCVAR_NONE | Command | none | Cancels all ent_fire created outputs that are currently waiting for their delay to expire. |
| 804 | ent_create srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Creates an entity of the given type where the player is looking. |
| 805 | ent_debugkeys srv FCVAR_NONE | 13973954 | none | none |
| 806 | ent_dump srv FCVAR_CHEAT | Command | none | Usage: ent_dump <entity name> |
| 807 | ent_fire srv FCVAR_CHEAT | Command | none | Usage: ent_fire <target> [action] [value] [delay] |
| 808 | ent_info srv FCVAR_CHEAT | Command | none | Usage: ent_info <class name> |
| 809 | ent_keyvalue srv FCVAR_CHEAT | Command | none | Applies the comma delimited key=value pairs to the entity with the given Hammer ID. Format: ent_keyvalue <entity id> <key1>=<value1>,<key2>=<value2>,...,<keyN>=<valueN> |
| 810 | ent_messages srv FCVAR_CHEAT | Command | none | Toggles input/output message display for the selected entity(ies). The name of the entity will be displayed as well as any messages that it sends or receives. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| 811 | ent_messages_draw srv FCVAR_CHEAT | 0 | none | Visualizes all entity input/output activity. |
| 812 | ent_name srv FCVAR_CHEAT | Command | Optional: <entity_name> (targetname or classname pattern to match; empty shows all). | Sets entity name debug bits on all entities matching the given name, causing them to display their targetname in the debug overlay. generated |
| 813 | ent_orient srv FCVAR_CHEAT | Command | none | Orient the specified entity to match the player's angles. By default, only orients target entity's YAW. Use the 'allangles' option to orient on all axis. Format: ent_orient <entity name> <optional: allangles> |
| 814 | ent_pause srv FCVAR_CHEAT | Command | none | Toggles pausing of input/output message processing for entities. When turned on processing of all message will stop. Any messages displayed with 'ent_messages' will stop fading and be displayed indefinitely. To step through the messages one by one use 'ent_step'. |
| 815 | ent_pivot srv FCVAR_CHEAT | Command | none | Displays the pivot for the given entity(ies). (y=up=green, z=forward=blue, x=left=red). Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| 816 | ent_rbox srv FCVAR_CHEAT | Command | none | Displays the total bounding box for the given entity(s) in green. Some entites will also display entity specific overlays. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| 817 | ent_remove srv FCVAR_CHEAT | Command | none | Removes the given entity(s) Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| 818 | ent_remove_all srv FCVAR_CHEAT | Command | none | Removes all entities of the specified type Arguments: {entity_name} / {class_name} |
| 819 | ent_rotate srv FCVAR_CHEAT | Command | none | Rotates an entity by a specified # of degrees |
| 820 | ent_script_dump srv FCVAR_CHEAT | Command | none | Dumps the names and values of this entity's script scope to the console Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| 821 | ent_setang srv FCVAR_CHEAT | Command | none | Set entity angles |
| 822 | ent_setname srv FCVAR_CHEAT | Command | none | Sets the targetname of the given entity(s) Arguments: {new entity name} {entity_name} / {class_name} / no argument picks what player is looking at |
| 823 | ent_setpos srv FCVAR_CHEAT | Command | none | Move entity to position |
| 824 | ent_show_contexts srv FCVAR_NONE | 0 | none | Show entity contexts in ent_text display |
| 825 | ent_show_response_criteria srv FCVAR_CHEAT | Command | none | Print, to the console, an entity's current criteria set used to select responses. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| 826 | ent_steadystate_batchsize srv FCVAR_NONE | 20 | none | Max number of entities to transmit to player |
| 827 | ent_steadystate_cooldown srv FCVAR_NONE | 5.0 | none | Time in seconds after player state changes before steady state changes can occur. |
| 828 | ent_steadystate_delay srv FCVAR_NONE | 5 | none | Time in seconds without network state changes until an entity is considered for trickle updates |
| 829 | ent_steadystate_enable srv FCVAR_NONE | 1 | 0 or 1 | toggles ent steadystate (1 = on, 0 = off). generated |
| 830 | ent_steadystate_interval srv FCVAR_NONE | 0.1 | none | Rate at which entities can be trickled to players |
| 831 | ent_step srv FCVAR_CHEAT | Command | none | When 'ent_pause' is set this will step through one waiting input / output message at a time. |
| 832 | ent_teleport srv FCVAR_CHEAT | Command | none | Teleport the specified entity to where the player is looking. Format: ent_teleport <entity name> |
| 833 | ent_text srv FCVAR_CHEAT | Command | none | Displays text debugging information about the given entity(ies) on top of the entity (See Overlay Text) Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| 834 | ent_text_allow_script srv FCVAR_CHEAT | 0 | 0 or 1 | toggles ent text script (1 = on, 0 = off). generated |
| 835 | ent_viewoffset srv FCVAR_CHEAT | Command | none | Displays the eye position for the given entity(ies) in red. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| 836 | env_sprite cl FCVAR_CLIENTDLL FCVAR_ARCHIVE FCVAR_USERINFO FCVAR_PRINTABLEONLY | CSprite | none | none |
| 837 | env_sprite_oriented cl FCVAR_CLIENTDLL FCVAR_ARCHIVE FCVAR_USERINFO FCVAR_PRINTABLEONLY | CSpriteOriented | none | none |
| 838 | exec eng FCVAR_NONE | Command | none | Execute script file. |
| 839 | exit eng FCVAR_NONE | Command | none | Exit the engine. |
| 840 | explode srv FCVAR_CHEAT | Command | none | Kills the player with explosive damage |
| 841 | explodevector srv FCVAR_CHEAT | Command | none | Kills a player applying an explosive force. Usage: explodevector <player> <x value> <y value> <z value> |
| 842 | +forward cl FCVAR_NONE | Command | none | none |
| 843 | -forward cl FCVAR_NONE | Command | none | none |
| 844 | fade_crosshair srv FCVAR_CHEAT | Command | none | Fades the prop being looked at |
| 845 | fade_immediately srv FCVAR_CHEAT | 0 | none | none |
| 846 | fadein srv FCVAR_CHEAT | Command | none | fadein {time r g b}: Fades the screen in from black or from the specified color over the given number of seconds. |
| 847 | fadeout srv FCVAR_CHEAT | Command | none | fadeout {time r g b}: Fades the screen to black or to the specified color over the given number of seconds. |
| 848 | fall_speed_fatal srv FCVAR_NONE | 720 | none | none |
| 849 | fall_speed_safe srv FCVAR_NONE | 560 | none | none |
| 850 | fidget_max_interval srv FCVAR_NONE | 20 | integer | the interval between occurrences for max. generated |
| 851 | fidget_min_interval srv FCVAR_NONE | 10 | integer | the interval between occurrences for min. generated |
| 852 | find_ent srv FCVAR_CHEAT | Command | none | Find and list all entities with classnames or targetnames that contain the specified substring. Format: find_ent <substring> |
| 853 | find_ent_index srv FCVAR_CHEAT | Command | none | Display data for entity matching specified index. Format: find_ent_index <index> |
| 854 | findflags eng FCVAR_NONE | Command | none | Find concommands by flags. |
| 855 | fire_absorbrate srv FCVAR_NONE | 3 | integer | Fire/burn - controls absorbrate. generated |
| 856 | fire_dmgbase srv FCVAR_NONE | 3 | integer | Fire/burn - controls dmgbase. generated |
| 857 | fire_dmginterval srv FCVAR_NONE | 1.0 | number (float) | Fire/burn - controls dmginterval. generated |
| 858 | fire_dmgscale srv FCVAR_NONE | 0.1 | number (float) | Fire/burn - controls dmgscale. generated |
| 859 | fire_extabsorb srv FCVAR_NONE | 5 | integer | Fire/burn - controls extabsorb. generated |
| 860 | fire_extscale srv FCVAR_NONE | 12 | integer | Fire/burn - controls extscale. generated |
| 861 | fire_growthrate srv FCVAR_NONE | 1.0 | number (float) | Fire/burn - controls growthrate. generated |
| 862 | fire_heatscale srv FCVAR_NONE | 1.0 | number (float) | Fire/burn - controls heatscale. generated |
| 863 | fire_incomingheatscale srv FCVAR_NONE | 0.1 | number (float) | Fire/burn - controls incomingheatscale. generated |
| 864 | fire_maxabsorb srv FCVAR_NONE | 50 | integer | Fire/burn - controls maxabsorb. generated |
| 865 | firetarget srv FCVAR_CHEAT | Command | Optional: <target_name> (targetname of entities to fire; empty string fires nothing). | Fires the console target, triggering the OnUser/Use input on entities matching the given name from the command client. generated |
| 866 | first_aid_heal_percent srv FCVAR_CHEAT | 0.8 | min 0, max 1 | Percent of injuries to heal |
| 867 | first_aid_kit_max_heal srv cl FCVAR_REPLICATED FCVAR_CHEAT | 100 | none | none |
| 868 | first_aid_kit_use_duration srv cl FCVAR_REPLICATED FCVAR_CHEAT | 5 | integer | how long it lasts for aid kit use. generated |
| 869 | first_aid_kit_view_duration cl FCVAR_NONE | 0.5 | min 0.1, max 2 | time it takes to rotate the view when healing others |
| 870 | firstperson cl FCVAR_NONE | Command | none | Switch to firstperson camera. |
| 871 | fish_debug cl FCVAR_CHEAT | 0 | none | Show debug info for fish |
| 872 | fish_dormant srv FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | Turns off interactive fish behavior. Fish become immobile and unresponsive. |
| 873 | flex_expression srv FCVAR_NONE | - | none | none |
| 874 | flex_rules cl FCVAR_NONE | 1 | none | Allow flex animation rules to run. |
| 875 | flex_smooth cl FCVAR_NONE | 1 | none | Applies smoothing/decay curve to flex animation controller changes. |
| 876 | flex_talk srv FCVAR_NONE | 0 | none | none |
| 877 | flush eng FCVAR_CHEAT | Command | none | Flush unlocked cache memory. |
| 878 | flush_locked eng FCVAR_CHEAT | Command | none | Flush unlocked and locked cache memory. |
| 879 | fly_add_keyframe cl FCVAR_NONE | Command | No arguments. | Adds a keyframe at the local player's current position and eye angles to the fly-path recorder, using a default time step. generated |
| 880 | fly_clear_all_keyframes cl FCVAR_NONE | Command | No arguments. | Clears all recorded fly-path keyframes by resetting the keyframe count to zero. generated |
| 881 | fly_show_path cl FCVAR_NONE | Command | No arguments. | Draws the recorded fly-path as debug lines connecting each consecutive pair of keyframe positions. generated |
| 882 | fly_speed cl FCVAR_NONE | 200 | integer | Fly - movement speed. generated |
| 883 | fly_start cl FCVAR_NONE | Command | No arguments. | Starts playback of the recorded fly-path camera animation from the first keyframe. generated |
| 884 | fog_2dskyboxfogfactor cl FCVAR_CHEAT | -1 | none | none |
| 885 | fog_color cl FCVAR_CHEAT | -1 -1 -1 | string | Fog - the color. generated |
| 886 | fog_colorskybox cl FCVAR_CHEAT | -1 -1 -1 | none | none |
| 887 | fog_enable cl FCVAR_CHEAT | 1 | 0 or 1 | toggles fog (1 = on, 0 = off). generated |
| 888 | fog_enable_water_fog eng FCVAR_CHEAT | 1 | 0 or 1 | toggles fog water fog (1 = on, 0 = off). generated |
| 889 | fog_enableskybox cl FCVAR_CHEAT | 1 | none | none |
| 890 | fog_end cl FCVAR_CHEAT | -1 | none | none |
| 891 | fog_endskybox cl FCVAR_CHEAT | -1 | none | none |
| 892 | fog_hdrcolorscale cl FCVAR_CHEAT | -1 | none | none |
| 893 | fog_hdrcolorscaleskybox cl FCVAR_CHEAT | -1 | none | none |
| 894 | fog_maxdensity cl FCVAR_CHEAT | -1 | none | none |
| 895 | fog_maxdensityskybox cl FCVAR_CHEAT | -1 | none | none |
| 896 | fog_override cl FCVAR_CHEAT | 0 | none | Overrides the map's fog settings (-1 populates fog_ vars with map's values) |
| 897 | fog_start cl FCVAR_CHEAT | -1 | none | none |
| 898 | fog_startskybox cl FCVAR_CHEAT | -1 | none | none |
| 899 | force_centerview cl FCVAR_NONE | Command | No arguments. | Forces the local player's view pitch and yaw to zero, bypassing observer checks, if not in a third-person view. generated |
| 900 | force_disablex360 srv eng cl FCVAR_CHEAT | 0 | 0 or 1 | toggles disablex360 (1 = on, 0 = off). generated |
| 901 | forcebind eng FCVAR_NONE | Command | none | Bind a command to an available key. (forcebind command opt:suggestedKey) |
| 902 | foundry_engine_get_mouse_control srv FCVAR_NONE | Command | none | Give the engine control of the mouse. |
| 903 | foundry_engine_release_mouse_control srv FCVAR_NONE | Command | none | Give the control of the mouse back to Hammer. |
| 904 | foundry_select_entity srv FCVAR_NONE | Command | none | Select the entity under the crosshair or select entities with the specified name. |
| 905 | foundry_sync_hammer_view srv FCVAR_NONE | Command | none | Move Hammer's 3D view to the same position as the engine's 3D view. |
| 906 | foundry_update_entity srv FCVAR_NONE | Command | none | Updates the entity's position/angles when in edit mode |
| 907 | fov_desired cl FCVAR_ARCHIVE FCVAR_USERINFO | 90 | min 75, max 120 | Sets the base field-of-view for non-splitscreen. |
| 908 | fps_max eng FCVAR_NONE | 300 | none | Frame rate limiter |
| 909 | fps_max_splitscreen eng FCVAR_NONE | 300 | none | Frame rate limiter, splitscreen |
| 910 | fs_printopenfiles eng FCVAR_NONE | Command | none | Show all files currently opened by the engine. |
| 911 | fs_syncdvddevcache eng FCVAR_NONE | Command | none | Force the 360 to get updated files that are in your p4 changelist(s) from the host PC when running with -dvddev. |
| 912 | fs_warning_level eng FCVAR_NONE | Command | none | Set the filesystem warning level. |
| 913 | fuel_barrel_damage_amount srv FCVAR_CHEAT | 25 | none | none |
| 914 | fuel_barrel_damage_radius srv FCVAR_CHEAT | 400 | integer | the effect radius for barrel damage. generated |
| 915 | fuel_barrel_debug srv FCVAR_CHEAT | 0 | 0 or 1 | toggles fuel barrel (1 = on, 0 = off). generated |
| 916 | fuel_barrel_flame_instances srv FCVAR_CHEAT | 8 | none | none |
| 917 | fuel_barrel_health srv FCVAR_CHEAT | 20 | integer | health for barrel. generated |
| 918 | fuel_barrel_screen_shake_amplitude srv FCVAR_CHEAT | 20 | none | none |
| 919 | fuel_barrel_screen_shake_duration srv FCVAR_CHEAT | 1.5 | number (float) | how long it lasts for barrel screen shake. generated |
| 920 | fuel_barrel_screen_shake_frequency srv FCVAR_CHEAT | 2.5 | none | none |
| 921 | fuel_barrel_screen_shake_radius srv FCVAR_CHEAT | 1000 | integer | the effect radius for barrel screen shake. generated |
| 922 | func_break_max_pieces srv cl FCVAR_ARCHIVE FCVAR_REPLICATED | 15 | none | none |
| 923 | func_break_reduction_factor srv FCVAR_NONE | .5 | number (float) | a scaling factor for break reduction. generated |
| 924 | func_breakdmg_bullet srv FCVAR_NONE | 0.5 | none | none |
| 925 | func_breakdmg_club srv FCVAR_NONE | 1.5 | none | none |
| 926 | func_breakdmg_explosive srv FCVAR_NONE | 1.25 | none | none |
| 927 | func_ragdoll_fader cl FCVAR_CLIENTDLL FCVAR_PROTECTED FCVAR_USERINFO FCVAR_PRINTABLEONLY | CFuncRagdollFader | none | none |
| 928 | fx_drawimpactdebris cl FCVAR_DEVELOPMENTONLY | 1 | none | Draw impact debris effects. |
| 929 | fx_drawimpactdust cl FCVAR_DEVELOPMENTONLY | 1 | none | Draw impact dust effects. |
| 930 | fx_drawmetalspark cl FCVAR_DEVELOPMENTONLY | 1 | none | Draw metal spark effects. |
| 931 | fx_glass_velocity_cap cl FCVAR_NONE | 0 | none | Maximum downwards speed of shattered glass particles |
| 932 | +graph cl FCVAR_NONE | Command | none | none |
| 933 | +grenade1 cl FCVAR_NONE | Command | none | none |
| 934 | +grenade2 cl FCVAR_NONE | Command | none | none |
| 935 | -graph cl FCVAR_NONE | Command | none | none |
| 936 | -grenade1 cl FCVAR_NONE | Command | none | none |
| 937 | -grenade2 cl FCVAR_NONE | Command | none | none |
| 938 | g15_dumpplayer cl FCVAR_NONE | Command | none | Spew player data. |
| 939 | g15_reload cl FCVAR_NONE | Command | none | Reloads the Logitech G-15 Keyboard configs. |
| 940 | g15_update_msec cl FCVAR_ARCHIVE | 250 | none | Logitech G-15 Keyboard update interval. |
| 941 | g_cv_phys2_freeze_ragdolls srv cl FCVAR_REPLICATED | 0 | none | none |
| 942 | g_debug_constraint_sounds srv FCVAR_CHEAT | 0 | none | Enable debug printing about constraint sounds. |
| 943 | g_debug_doors srv FCVAR_NONE | 0 | 0 or 1 | toggles g doors (1 = on, 0 = off). generated |
| 944 | g_debug_npc_vehicle_roles srv FCVAR_NONE | 0 | 0 or 1 | toggles g npc vehicle roles (1 = on, 0 = off). generated |
| 945 | g_debug_physcannon srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | 0 or 1 | toggles g physcannon (1 = on, 0 = off). generated |
| 946 | g_debug_ragdoll_removal srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | 0 or 1 | toggles g ragdoll removal (1 = on, 0 = off). generated |
| 947 | g_debug_ragdoll_visualize cl FCVAR_CHEAT | 0 | 0 or 1 | toggles g ragdoll visualize (1 = on, 0 = off). generated |
| 948 | g_debug_transitions srv FCVAR_NONE | 0 | none | Set to 1 and restart the map to be warned if the map has no trigger_transition volumes. Set to 2 to see a dump of all entities & associated results during a transition. |
| 949 | g_debug_vehiclebase srv FCVAR_CHEAT | 0 | 0 or 1 | toggles g vehiclebase (1 = on, 0 = off). generated |
| 950 | g_debug_vehicleexit srv FCVAR_CHEAT | 0 | 0 or 1 | toggles g vehicleexit (1 = on, 0 = off). generated |
| 951 | g_debug_vehiclesound srv FCVAR_CHEAT | 0 | 0 or 1 | toggles g vehiclesound (1 = on, 0 = off). generated |
| 952 | g_Language srv cl FCVAR_REPLICATED | 0 | none | none |
| 953 | g_ragdoll_fadespeed cl FCVAR_NONE | 600 | none | none |
| 954 | g_ragdoll_lvfadespeed cl FCVAR_NONE | 100 | none | none |
| 955 | g_ragdoll_max_fps srv cl FCVAR_REPLICATED | 30 | none | Clients with framerates less than this will reduce the ideal number of ragdolls to display |
| 956 | g_ragdoll_min_fps srv cl FCVAR_REPLICATED | 10 | none | Clients with framerates less than this will only show 1 ragdoll of each type |
| 957 | gameinstructor_dump_open_lessons cl FCVAR_CHEAT | Command | none | Gives a list of all currently open lessons. |
| 958 | gameinstructor_enable cl FCVAR_CLIENTDLL FCVAR_ARCHIVE | 1 | none | Display in game lessons that teach new players. |
| 959 | gameinstructor_find_errors cl FCVAR_CHEAT | 0 | none | Set to 1 and the game instructor will run EVERY scripted command to uncover errors. |
| 960 | gameinstructor_reload_lessons cl FCVAR_NONE | Command | none | Shuts down all open lessons and reloads them from the script file. |
| 961 | gameinstructor_reset_counts cl FCVAR_NONE | Command | none | Resets all display and success counts to zero. |
| 962 | gameinstructor_start_sound_cooldown cl FCVAR_NONE | 4.0 | none | Number of seconds forced between similar lesson start sounds. |
| 963 | gameinstructor_verbose cl FCVAR_CHEAT | 0 | none | Set to 1 for standard debugging or 2 (in combo with gameinstructor_verbose_lesson) to show update actions. |
| 964 | gameinstructor_verbose_lesson cl FCVAR_CHEAT | 12196122 | none | Display more verbose information for lessons have this name. |
| 965 | gameui_ingame_menu_active cl FCVAR_NONE | 0 | none | Holds the state of the in game menu. Do not set this manually. |
| 966 | gas_can_use_duration srv cl FCVAR_REPLICATED FCVAR_CHEAT | 2 | integer | Gas can - how long it lasts for can use. generated |
| 967 | gascan_spit_time srv cl FCVAR_REPLICATED FCVAR_CHEAT | 2.9 | none | Gascans can survive this long in spit before they ignite. |
| 968 | gascan_throw_force srv FCVAR_CHEAT | 32 | integer | the applied force for throw. generated |
| 969 | gascan_use_range srv cl FCVAR_REPLICATED FCVAR_CHEAT | 65 | integer | the effective range for use. generated |
| 970 | gascan_use_tolerance srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.1 | none | none |
| 971 | getpos cl FCVAR_NONE | Command | none | dump position and angles to the console |
| 972 | getpos_exact cl FCVAR_NONE | Command | none | dump origin and angles to the console |
| 973 | give srv FCVAR_CHEAT | Command | none | Give item to player. Arguments: <item_name> |
| 974 | givecurrentammo srv FCVAR_CHEAT | Command | none | Give a supply of ammo for current weapon.. |
| 975 | gl_clear cl FCVAR_NONE | 0 | none | none |
| 976 | gl_clear_gray cl FCVAR_CHEAT | 0 | none | Clear the back buffer to gray every frame. |
| 977 | gl_clear_randomcolor cl FCVAR_CHEAT | 0 | none | Clear the back buffer to random colors every frame. Helps spot open seams in geometry. |
| 978 | global_set srv FCVAR_CHEAT | Command | none | global_set <globalname> <state>: Sets the state of the given env_global (0 = OFF, 1 = ON, 2 = DEAD). |
| 979 | glow_use_tolerance cl FCVAR_REPLICATED FCVAR_CHEAT | 0.85 | none | none |
| 980 | go_away_from_keyboard srv FCVAR_NONE | Command | none | Go away from the keyboard so a bot will take over. |
| 981 | god srv FCVAR_NOTIFY FCVAR_CHEAT | 0 | none | Survivors don't take damage |
| 982 | gpu_level cl FCVAR_NONE | 3 | none | GPU Level - Default: High |
| 983 | gpu_mem_level cl FCVAR_NONE | 3 | none | Memory Level - Default: High |
| 984 | grenadelauncher_damage srv FCVAR_CHEAT | 400 | integer | Grenadelauncher - damage dealt. generated |
| 985 | grenadelauncher_ff_scale srv FCVAR_CHEAT | 0.12 | none | ff scale for grenade launcher damage to other players |
| 986 | grenadelauncher_ff_scale_self srv FCVAR_CHEAT | 0.12 | none | ff scale for grenade launcher damage to other players |
| 987 | grenadelauncher_force_kill srv FCVAR_CHEAT | 2000.0 | none | none |
| 988 | grenadelauncher_radius_kill srv FCVAR_CHEAT | 180 | none | none |
| 989 | grenadelauncher_radius_stumble srv FCVAR_CHEAT | 250 | none | none |
| 990 | grenadelauncher_show_radius srv FCVAR_CHEAT | 0 | integer | the effect radius for show. generated |
| 991 | grenadelauncher_startpos_forward srv FCVAR_NONE | 16.0 | none | none |
| 992 | grenadelauncher_startpos_right srv FCVAR_NONE | 4.0 | none | none |
| 993 | grenadelauncher_startpos_up srv FCVAR_NONE | 0.0 | none | none |
| 994 | grenadelauncher_vel_up srv FCVAR_NONE | 100.0f | none | none |
| 995 | grenadelauncher_vel_variance srv FCVAR_NONE | 10.0 | none | none |
| 996 | grenadelauncher_velocity srv FCVAR_CHEAT | 1200 | none | none |
| 997 | groundlist srv FCVAR_CHEAT | Command | none | Display ground entity list <index> |
| 998 | hack_elevator_z_offset srv FCVAR_CHEAT | 10 | integer | the offset for elevator z. generated |
| 999 | hammer_update_entity srv FCVAR_NONE | Command | none | Updates the entity's position/angles when in edit mode |
| 1000 | hammer_update_safe_entities srv FCVAR_NONE | Command | none | Updates entities in the map that can safely be updated (don't have parents or are affected by constraints). Also excludes entities mentioned in any hammer_updateignorelist objects in this map. |
| 1001 | heartbeat eng FCVAR_NONE | Command | none | Force heartbeat of master servers |
| 1002 | help eng FCVAR_NONE | Command | none | Find help about a convar/concommand. |
| 1003 | helping_hand_debug srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 0 | 0 or 1 | toggles helping hand (1 = on, 0 = off). generated |
| 1004 | hide_message_panel cl FCVAR_NONE | Command | none | Hides the message panel |
| 1005 | hidehud cl FCVAR_CHEAT | 0 | none | bitmask: 1=weapon selection, 2=flashlight, 4=all, 8=health, 16=player dead, 32=needssuit, 64=misc, 128=chat, 256=crosshair, 512=vehicle crosshair, 1024=in vehicle |
| 1006 | hidepanel cl FCVAR_NONE | Command | none | Hides a viewport panel <name> |
| 1007 | hl2_episodic srv cl FCVAR_REPLICATED | 0 | none | none |
| 1008 | host_flush_threshold eng FCVAR_NONE | 14 | none | Memory threshold below which the host should flush caches between server instances |
| 1009 | host_framerate eng FCVAR_NONE | 0 | none | Set to lock per-frame time elapse. |
| 1010 | host_limitlocal eng FCVAR_NONE | 0 | none | Apply cl_cmdrate and cl_updaterate to loopback connection |
| 1011 | host_map eng FCVAR_NONE | 2914772 | none | Current map name. |
| 1012 | host_profile eng FCVAR_NONE | 0 | integer | Host - controls profile. generated |
| 1013 | host_runofftime eng FCVAR_NONE | Command | none | Run off some time without rendering/updating sounds |
| 1014 | host_showcachemiss eng FCVAR_NONE | 0 | none | Print a debug message when the client or server cache is missed. |
| 1015 | host_ShowIPCCallCount eng FCVAR_NONE | 0 | none | Print # of IPC calls this number of times per second. If set to -1, the # of IPC calls is shown every frame. |
| 1016 | host_sleep eng FCVAR_CHEAT | 0 | none | Force the host to sleep a certain number of milliseconds each frame. |
| 1017 | host_speeds eng FCVAR_NONE | 0 | none | Show general system running times. |
| 1018 | host_thread_mode eng FCVAR_DEVELOPMENTONLY | 0 | none | Run the host in threaded mode, (0 == off, 1 == if multicore, 2 == force) |
| 1019 | host_threaded_sound eng FCVAR_NONE | 0 | none | Run the sound on a thread (independent of mix) |
| 1020 | host_timescale eng FCVAR_REPLICATED FCVAR_CHEAT | 1.0 | none | Prescale the clock by this amount. |
| 1021 | host_xbox_e3_restart eng FCVAR_NONE | 15 | none | E3 Demo Restart interval (in minutes). |
| 1022 | hostfile srv FCVAR_RELEASE | host.txt | none | The HOST file to load. |
| 1023 | hostip eng FCVAR_NONE | 2914772 | none | Host game server ip |
| 1024 | hostname eng FCVAR_NONE | 2914772 | none | Hostname for server. |
| 1025 | hostport eng FCVAR_NONE | 27015 | none | Host game server port |
| 1026 | hud_autoreloadscript cl FCVAR_NONE | 0 | none | Automatically reloads the animation script each time one is ran |
| 1027 | hud_backswap cl FCVAR_UNREGISTERED | 0 | integer | HUD - controls backswap. generated |
| 1028 | hud_classautokill cl FCVAR_CLIENTDLL FCVAR_ARCHIVE | 1 | none | Automatically kill player after choosing a new playerclass. |
| 1029 | hud_deathnotice_bots cl FCVAR_NONE | 1 | none | Show death notices for bots |
| 1030 | hud_deathnotice_threats cl FCVAR_NONE | 0 | none | Show death notices for Tanks and Threats |
| 1031 | hud_dmgrecord_persisttime_deaths cl FCVAR_NONE | 4.0 | none | Time to show death related lines in the damage record. |
| 1032 | hud_dmgrecord_persisttime_other cl FCVAR_NONE | 2.0 | none | Time to show non-death related lines in the damage record. |
| 1033 | hud_drawhistory_time cl FCVAR_NONE | 5 | integer | HUD - the time for drawhistory. generated |
| 1034 | hud_fastswitch cl FCVAR_UNREGISTERED | 1 | integer | HUD - controls fastswitch. generated |
| 1035 | hud_reloadscheme cl FCVAR_NONE | Command | none | Reloads hud layout and animation scripts. |
| 1036 | hud_saytext_time cl FCVAR_NONE | 12 | integer | HUD - the time for saytext. generated |
| 1037 | hud_scavenge_timer_warning_range cl FCVAR_NONE | 10 | integer | HUD - the effective range for scavenge timer warning. generated |
| 1038 | hud_showtargetid cl FCVAR_NONE | 1 | integer | HUD - controls showtargetid. generated |
| 1039 | hud_survival_target_time_range cl FCVAR_NONE | 5 | integer | HUD - the effective range for survival target time. generated |
| 1040 | hud_takesshots cl FCVAR_CLIENTDLL FCVAR_ARCHIVE | 0 | none | Auto-save a scoreboard screenshot at the end of a map. |
| 1041 | hud_targetid_health cl FCVAR_NONE | 0 | integer | HUD - health for targetid. generated |
| 1042 | hud_targetid_name_height cl FCVAR_NONE | 12 | none | Player names are this many inches over player eye positions |
| 1043 | hud_targetid_name_height_boomer cl FCVAR_NONE | 12 | none | Player names are this many inches over player eye positions |
| 1044 | hud_targetid_name_height_hunter cl FCVAR_NONE | 10 | none | Player names are this many inches over player eye positions |
| 1045 | hud_targetid_name_height_smoker cl FCVAR_NONE | 25 | none | Player names are this many inches over player eye positions |
| 1046 | hud_targetid_name_height_tank cl FCVAR_NONE | 12 | none | Player names are this many inches over player eye positions |
| 1047 | hud_targetid_player_view_cone cl FCVAR_NONE | 0.92 | none | View cone for survivors seeing names of other survivors |
| 1048 | hud_targetid_pz_ss_view_cone cl FCVAR_NONE | 0.98 | none | View cone for seeing player names as a PZ in splitscreen |
| 1049 | hud_targetid_rangefinder cl FCVAR_CHEAT | 12196122 | none | shows range for different masks |
| 1050 | hud_targetid_skill cl FCVAR_NONE | 0 | integer | HUD - controls targetid skill. generated |
| 1051 | hud_targetid_upgrades cl FCVAR_NONE | 0 | integer | HUD - controls targetid upgrades. generated |
| 1052 | hud_winpanel_scoreanim_chingdelay cl FCVAR_NONE | 0.2 | number (float) | HUD - controls winpanel scoreanim chingdelay. generated |
| 1053 | hud_winpanel_scoreanim_effectdelay cl FCVAR_NONE | 1.0 | number (float) | HUD - controls winpanel scoreanim effectdelay. generated |
| 1054 | hud_winpanel_scoreanim_effectdelay_mult cl FCVAR_NONE | 0.7 | number (float) | HUD - controls winpanel scoreanim effectdelay mult. generated |
| 1055 | hud_winpanel_scoreanim_scoredelay cl FCVAR_NONE | 1.8 | number (float) | HUD - controls winpanel scoreanim scoredelay. generated |
| 1056 | hud_winpanel_tiebreak_anim cl FCVAR_NONE | 2.5 | number (float) | HUD - controls winpanel tiebreak anim. generated |
| 1057 | hud_winpanel_tiebreak_intro cl FCVAR_NONE | 0.5 | number (float) | HUD - controls winpanel tiebreak intro. generated |
| 1058 | hud_winpanel_tiebreak_outro cl FCVAR_NONE | 1.5 | number (float) | HUD - controls winpanel tiebreak outro. generated |
| 1059 | hud_zombieteam cl FCVAR_RELEASE | 1 | none | Show infected team status on the HUD |
| 1060 | hud_zombieteam_showself cl FCVAR_RELEASE | 0 | none | Show your own status in the zombie team display |
| 1061 | hunk_print_allocations eng FCVAR_CHEAT | Command | No arguments. | Prints a formatted table of all hunk memory allocations and their sizes to the console, sorted by name. generated |
| 1062 | hunk_track_allocation_types eng FCVAR_CHEAT | 0 | none | none |
| 1063 | hunter_committed_attack_range srv FCVAR_CHEAT | 75 | integer | Hunter - the effective range for committed attack. generated |
| 1064 | hunter_leap_away_give_up_range srv FCVAR_CHEAT | 1000 | integer | Hunter - the effective range for leap away give up. generated |
| 1065 | hunter_pounce_air_speed srv FCVAR_CHEAT | 700 | integer | Hunter - movement speed for pounce air. generated |
| 1066 | hunter_pounce_loft_rate srv FCVAR_CHEAT | .035 | none | Hunter adds this angle/distance when pouncing |
| 1067 | hunter_pounce_max_loft_angle srv FCVAR_CHEAT | 45 | none | Maximum loft angle for Hunter Pounce angle adjustment |
| 1068 | hunter_pounce_ready_range srv FCVAR_CHEAT | 500 | none | If victim is this close, crouch and get ready |
| 1069 | hunter_pz_claw_dmg srv cl FCVAR_REPLICATED FCVAR_CHEAT | 6 | none | Amount of damage done by a PZ hunter's regular melee attack |
| 1070 | hurtme srv FCVAR_CHEAT | Command | none | Hurts the player. Arguments: <health to lose> |
| 1071 | +invaction cl FCVAR_NONE | Command | none | none |
| 1072 | -invaction cl FCVAR_NONE | Command | none | none |
| 1073 | IgnoreReflectGlassFrustumCheck cl FCVAR_NONE | 0 | none | none |
| 1074 | impulse cl FCVAR_NONE | Command | <impulse_number> (integer impulse code). | Sends an impulse number to the local player's input system for the current split-screen slot. generated |
| 1075 | in_forceuser eng cl FCVAR_CHEAT | 0 | none | Force user input to this split screen player. |
| 1076 | in_usekeyboardsampletime cl FCVAR_NONE | 1 | none | Use keyboard sample time smoothing. |
| 1077 | incendiary_ammo_burn_time srv FCVAR_GAMEDLL FCVAR_CHEAT | 4.0 | none | Time to burn when hit by incendiary ammo |
| 1078 | incrementvar eng FCVAR_DONTRECORD | Command | none | Increment specified convar value. |
| 1079 | inferno_acid_spawn_angle srv FCVAR_CHEAT | 120 | none | Angular change from parent |
| 1080 | inferno_child_spawn_interval_multiplier srv FCVAR_CHEAT | 1 | none | Amount spawn interval increases for each child |
| 1081 | inferno_child_spawn_max_depth srv FCVAR_CHEAT | 4 | none | none |
| 1082 | inferno_damage srv FCVAR_CHEAT | 40 | none | Damage per second |
| 1083 | inferno_debug srv FCVAR_CHEAT | 0 | 0 or 1 | toggles inferno (1 = on, 0 = off). generated |
| 1084 | inferno_dlight_spacing cl FCVAR_CHEAT | 200 | none | Inferno dlights are at least this far apart |
| 1085 | inferno_dlights cl FCVAR_NONE | 30 | none | Min FPS at which molotov dlights will be created |
| 1086 | inferno_entity_flame_scale cl FCVAR_NONE | 0 | integer | a scaling multiplier for entity flame. generated |
| 1087 | inferno_fire cl FCVAR_NONE | 2 | none | none |
| 1088 | inferno_flame_lifetime srv FCVAR_CHEAT | 15 | none | Average lifetime of each flame in seconds |
| 1089 | inferno_flame_spacing srv FCVAR_CHEAT | 50 | none | Minimum distance between separate flame spawns |
| 1090 | inferno_forward_reduction_factor srv FCVAR_CHEAT | 0.9 | number (float) | a scaling factor for forward reduction. generated |
| 1091 | inferno_friendly_fire_duration srv FCVAR_CHEAT | 6 | none | For this long, FF is credited back to the thrower. |
| 1092 | inferno_initial_spawn_interval srv FCVAR_CHEAT | 0.05 | none | Time between spawning flames for first fire |
| 1093 | inferno_max_child_spawn_interval srv FCVAR_CHEAT | 1 | none | Largest time interval for child flame spawning |
| 1094 | inferno_max_flames srv FCVAR_CHEAT | 32 | none | Maximum number of flames that can be created |
| 1095 | inferno_max_range srv FCVAR_CHEAT | 500 | none | Maximum distance flames can spread from their initial ignition point |
| 1096 | inferno_max_trace_per_tick srv FCVAR_NONE | 16 | none | none |
| 1097 | inferno_per_flame_spawn_duration srv FCVAR_CHEAT | 5 | none | Duration each new flame will attempt to spawn new flames |
| 1098 | inferno_scorch_decals srv FCVAR_CHEAT | 0 | none | none |
| 1099 | inferno_spawn_angle srv FCVAR_CHEAT | 45 | none | Angular change from parent |
| 1100 | inferno_surface_offset srv FCVAR_CHEAT | 20 | integer | the offset for surface. generated |
| 1101 | inferno_velocity_decay_factor srv FCVAR_CHEAT | 0.2 | number (float) | a scaling factor for velocity decay. generated |
| 1102 | inferno_velocity_factor srv FCVAR_CHEAT | 0.003 | number (float) | a scaling factor for velocity. generated |
| 1103 | inferno_velocity_normal_factor srv FCVAR_CHEAT | 0 | integer | a scaling factor for velocity normal. generated |
| 1104 | intensity_averaged_following_decay srv FCVAR_CHEAT | 20 | none | Seconds for the 'time averaged intensity' to meet the baseline intensity |
| 1105 | intensity_decay_time srv FCVAR_CHEAT | 30 | none | Seconds to decay full intensity to zero |
| 1106 | intensity_enemy_death_far_range srv FCVAR_CHEAT | 500 | integer | the effective range for enemy death far. generated |
| 1107 | intensity_enemy_death_near_range srv FCVAR_CHEAT | 150 | integer | the effective range for enemy death near. generated |
| 1108 | intensity_factor srv FCVAR_CHEAT | 0.25 | none | How quickly intensity increases |
| 1109 | intensity_lock srv FCVAR_CHEAT | -1 | none | Lock players' intensities at this value |
| 1110 | invnext cl FCVAR_SERVER_CAN_EXECUTE | Command | No arguments. | Selects the next weapon in the CHudWeaponSelection inventory cycle. generated |
| 1111 | invprev cl FCVAR_SERVER_CAN_EXECUTE | Command | No arguments. | Selects the previous weapon in the CHudWeaponSelection inventory cycle. generated |
| 1112 | ip eng FCVAR_NONE | localhost | none | Overrides IP for multihomed hosts |
| 1113 | +jlook cl FCVAR_NONE | Command | none | none |
| 1114 | +jump cl FCVAR_NONE | Command | none | none |
| 1115 | -jlook cl FCVAR_NONE | Command | none | none |
| 1116 | -jump cl FCVAR_NONE | Command | none | none |
| 1117 | jockey srv FCVAR_CHEAT | Command | none | Giddyup. |
| 1118 | jockey_pounce_air_speed srv FCVAR_CHEAT | 700 | integer | Jockey - movement speed for pounce air. generated |
| 1119 | jockey_pounce_loft_rate srv FCVAR_CHEAT | .035 | none | Jockey adds this angle/distance when pouncing |
| 1120 | jockey_pounce_max_loft_angle srv FCVAR_CHEAT | 45 | none | Maximum loft angle for Jockey Pounce angle adjustment |
| 1121 | jockey_pz_claw_dmg srv cl FCVAR_REPLICATED FCVAR_CHEAT | 4 | none | Amount of damage done by a PZ jockey's regular melee attack |
| 1122 | jockeyme srv FCVAR_CHEAT | Command | none | Giddyup. |
| 1123 | joy_accel_filter cl FCVAR_NONE | 0.2 | none | none |
| 1124 | joy_accelmax cl FCVAR_ARCHIVE | 1.0 | none | none |
| 1125 | joy_accelscale cl FCVAR_ARCHIVE | 0.6 | none | none |
| 1126 | joy_advanced cl FCVAR_ARCHIVE | 0 | none | none |
| 1127 | joy_advaxisr cl FCVAR_ARCHIVE | 0 | none | none |
| 1128 | joy_advaxisu cl FCVAR_ARCHIVE | 0 | none | none |
| 1129 | joy_advaxisv cl FCVAR_ARCHIVE | 0 | none | none |
| 1130 | joy_advaxisx cl FCVAR_ARCHIVE | 0 | none | none |
| 1131 | joy_advaxisy cl FCVAR_ARCHIVE | 0 | none | none |
| 1132 | joy_advaxisz cl FCVAR_ARCHIVE | 0 | none | none |
| 1133 | joy_autoaimdampen cl FCVAR_ARCHIVE FCVAR_USERINFO | 0 | none | How much to scale user stick input when the gun is pointing at a valid target. |
| 1134 | joy_autoaimdampenrange cl FCVAR_ARCHIVE | 0 | none | The stick range where autoaim dampening is applied. 0 = off |
| 1135 | joy_autosprint cl FCVAR_NONE | 0 | none | Automatically sprint when moving with an analog joystick |
| 1136 | joy_cfg_preset cl FCVAR_SS | 0 | none | none |
| 1137 | joy_circle_correct cl FCVAR_ARCHIVE | 1 | none | none |
| 1138 | joy_diagonalpov cl FCVAR_ARCHIVE | 0 | none | POV manipulator operates on diagonal axes, too. |
| 1139 | joy_display_input cl FCVAR_ARCHIVE | 0 | none | none |
| 1140 | joy_forwardsensitivity cl FCVAR_ARCHIVE | -1 | none | none |
| 1141 | joy_forwardthreshold cl FCVAR_ARCHIVE | 0.15 | none | none |
| 1142 | joy_inverty cl FCVAR_ARCHIVE FCVAR_SS | 0 | none | Whether to invert the Y axis of the joystick for looking. |
| 1143 | joy_legacy cl FCVAR_ARCHIVE FCVAR_SS | 0 | none | Turn on/off 'Legacy' mapping for control sticks. |
| 1144 | joy_lookspin_default cl FCVAR_NONE | 0.35 | none | none |
| 1145 | joy_lowend cl FCVAR_ARCHIVE | 1 | none | none |
| 1146 | joy_lowmap cl FCVAR_ARCHIVE | 1 | none | none |
| 1147 | joy_movement_stick cl FCVAR_ARCHIVE FCVAR_SS | 0 | none | Which stick controls movement (0 is left stick) |
| 1148 | joy_name cl FCVAR_ARCHIVE | joystick | none | none |
| 1149 | joy_pegged cl FCVAR_NONE | 0.75 | none | none |
| 1150 | joy_pitchsensitivity cl FCVAR_ARCHIVE FCVAR_SS | 1 | none | none |
| 1151 | joy_pitchsensitivity_default cl FCVAR_NONE | -1.5 | none | none |
| 1152 | joy_pitchthreshold cl FCVAR_ARCHIVE | 0.15 | none | none |
| 1153 | joy_response_look cl FCVAR_ARCHIVE | 0 | none | 'Look' stick response mode: 0=Default, 1=Acceleration Promotion |
| 1154 | joy_response_move cl FCVAR_ARCHIVE | 1 | none | 'Movement' stick response mode: 0=Linear, 1=quadratic, 2=cubic, 3=quadratic extreme, 4=power function(i.e., pow(x,1/sensitivity)), 5=two-stage |
| 1155 | joy_response_move_vehicle cl FCVAR_NONE | 6 | none | none |
| 1156 | joy_sensitive_step0 cl FCVAR_ARCHIVE | 0.1 | none | none |
| 1157 | joy_sensitive_step1 cl FCVAR_ARCHIVE | 0.4 | none | none |
| 1158 | joy_sensitive_step2 cl FCVAR_ARCHIVE | 0.90 | none | none |
| 1159 | joy_sidesensitivity cl FCVAR_ARCHIVE | 1 | none | none |
| 1160 | joy_sidethreshold cl FCVAR_ARCHIVE | 0.15 | none | none |
| 1161 | joy_variable_frametime cl FCVAR_NONE | 1 | none | none |
| 1162 | joy_vehicle_turn_lowend cl FCVAR_NONE | 0.7 | none | none |
| 1163 | joy_vehicle_turn_lowmap cl FCVAR_NONE | 0.4 | none | none |
| 1164 | joy_vibration cl FCVAR_ARCHIVE FCVAR_SS FCVAR_RELEASE | 1 | none | Controller vibration. |
| 1165 | joy_virtual_peg cl FCVAR_NONE | 0 | none | none |
| 1166 | joy_wingmanwarrior_turnhack cl FCVAR_ARCHIVE | 0 | none | Wingman warrior hack related to turn axes. |
| 1167 | joy_xcontroller_cfg_loaded cl FCVAR_NONE | 0 | none | If 0, the 360controller.cfg file will be executed on startup & option changes. |
| 1168 | joy_yawsensitivity cl FCVAR_ARCHIVE FCVAR_SS | -1 | none | none |
| 1169 | joy_yawsensitivity_default cl FCVAR_NONE | -1.5 | none | none |
| 1170 | joy_yawthreshold cl FCVAR_ARCHIVE | 0.15 | none | none |
| 1171 | joyadvancedupdate cl FCVAR_CLIENTCMD_CAN_EXECUTE | Command | No arguments (presence of any arg triggers the refresh flag). | Triggers an advanced joystick parameter update, passing whether the command was issued with an argument as the refresh flag. generated |
| 1172 | joystick cl FCVAR_ARCHIVE | 0 | none | none |
| 1173 | +klook cl FCVAR_NONE | Command | none | none |
| 1174 | -klook cl FCVAR_NONE | Command | none | none |
| 1175 | kdtree_test srv FCVAR_CHEAT | Command | none | Tests spatial partition for entities queries. |
| 1176 | key_findbinding eng FCVAR_NONE | Command | none | Find key bound to specified command string. |
| 1177 | key_listboundkeys eng FCVAR_NONE | Command | none | List bound keys with bindings. |
| 1178 | kick eng FCVAR_NONE | Command | none | Kick a player by name. |
| 1179 | kick_transitioning srv FCVAR_NONE | Command | none | Kick a transitioning player by userID |
| 1180 | kickid eng FCVAR_NONE | Command | none | Kick a player by userid or uniqueid, with a message. |
| 1181 | kill srv FCVAR_CHEAT | Command | none | Kills the player with generic damage |
| 1182 | killserver eng FCVAR_NONE | Command | none | Shutdown the server. |
| 1183 | killvector srv FCVAR_CHEAT | Command | none | Kills a player applying force. Usage: killvector <player> <x value> <y value> <z value> |
| 1184 | +left cl FCVAR_NONE | Command | none | none |
| 1185 | +lookdown cl FCVAR_NONE | Command | none | none |
| 1186 | +lookspin cl FCVAR_NONE | Command | none | none |
| 1187 | +lookup cl FCVAR_NONE | Command | none | none |
| 1188 | -left cl FCVAR_NONE | Command | none | none |
| 1189 | -lookdown cl FCVAR_NONE | Command | none | none |
| 1190 | -lookspin cl FCVAR_NONE | Command | none | none |
| 1191 | -lookup cl FCVAR_NONE | Command | none | none |
| 1192 | l4d1_survivor_give_item srv FCVAR_DEVELOPMENTONLY | 0 | none | none |
| 1193 | l4d2_snd_adrenaline srv FCVAR_CHEAT | Command | Optional: <0\|1> (0 for default adrenaline sound, 1 for alternate sound). | Triggers the adrenaline sound effect on the command client; with no argument uses the default adrenaline sound, with an argument uses the alternate sound path. generated |
| 1194 | l4d_delete_temp_files cl FCVAR_CLIENTDLL FCVAR_ARCHIVE FCVAR_RELEASE | 1 | none | Delete custom player sprays and other temp files during shutdown |
| 1195 | l4d_show_incapupdate srv FCVAR_NONE | 0 | 0 or 1 | toggles l4d incapupdate (1 = on, 0 = off). generated |
| 1196 | l4d_show_weaponequip srv FCVAR_NONE | 0 | 0 or 1 | toggles l4d weaponequip (1 = on, 0 = off). generated |
| 1197 | l4d_stats_nogameplaycheck srv FCVAR_REPLICATED | 0 | none | Disable normal check for valid gameplay, send stats regardless. |
| 1198 | l4d_stats_track srv FCVAR_HIDDEN | 1 | none | Turn on//off L4D stats tracking. |
| 1199 | ladder_autocenter srv cl FCVAR_REPLICATED | 1 | none | Auto-center players on ladders. |
| 1200 | ladder_console_controls srv cl FCVAR_REPLICATED | 0 | none | Use absolute (up is always up and down always down) ladder controls. |
| 1201 | ladder_horizon srv cl FCVAR_REPLICATED | -0.3 | none | none |
| 1202 | lastinv cl FCVAR_SERVER_CAN_EXECUTE | Command | No arguments. | Switches back to the previously held weapon via CHudWeaponSelection. generated |
| 1203 | listid eng FCVAR_NONE | Command | none | Lists banned users. |
| 1204 | listip eng FCVAR_NONE | Command | none | List IP addresses on the ban list. |
| 1205 | listissues srv FCVAR_NONE | Command | none | List all the issues that can be voted on. |
| 1206 | listmodels eng FCVAR_NONE | Command | none | List loaded models. |
| 1207 | listRecentNPCSpeech srv FCVAR_GAMEDLL FCVAR_DONTRECORD | Command | none | Displays a list of the last 5 lines of speech from NPCs. |
| 1208 | locator_fade_time cl FCVAR_NONE | 0.3 | none | Number of seconds it takes for a lesson to fully fade in/out. |
| 1209 | locator_lerp_rest cl FCVAR_NONE | 2.25f | none | Number of seconds before moving from the center. |
| 1210 | locator_lerp_speed cl FCVAR_NONE | 5.0f | none | Speed that static lessons move along the Y axis. |
| 1211 | locator_lerp_time cl FCVAR_NONE | 1.75f | none | Number of seconds to lerp before reaching final destination |
| 1212 | locator_pulse_time cl FCVAR_NONE | 1.0f | none | Number of seconds to pulse after changing icon or position |
| 1213 | locator_split_len cl FCVAR_CHEAT | 0.5f | none | none |
| 1214 | locator_split_maxwide_percent cl FCVAR_CHEAT | 0.80f | number (float) | the percentage for split maxwide. generated |
| 1215 | log eng FCVAR_NONE | Command | none | Enables logging to file, console, and udp < on \| off >. |
| 1216 | logaddress_add eng FCVAR_NONE | Command | none | Set address and port for remote host <ip:port>. |
| 1217 | logaddress_del eng FCVAR_NONE | Command | none | Remove address and port for remote host <ip:port>. |
| 1218 | logaddress_delall eng FCVAR_NONE | Command | none | Remove all udp addresses being logged to |
| 1219 | logaddress_list eng FCVAR_NONE | Command | none | List all addresses currently being used by logaddress. |
| 1220 | lookspring cl FCVAR_ARCHIVE | 0 | none | none |
| 1221 | lookstrafe cl FCVAR_ARCHIVE | 0 | none | none |
| 1222 | lower_body cl FCVAR_NONE | 1 | none | none |
| 1223 | lower_body_debug cl FCVAR_CHEAT | 0 | 0 or 1 | toggles lower body (1 = on, 0 = off). generated |
| 1224 | lower_body_hulk_layers cl FCVAR_NONE | 0 | none | none |
| 1225 | lservercfgfile srv FCVAR_NONE | listenserver.cfg | none | none |
| 1226 | +menuAccept cl FCVAR_NONE | Command | none | none |
| 1227 | +menuDown cl FCVAR_NONE | Command | none | none |
| 1228 | +menuUp cl FCVAR_NONE | Command | none | none |
| 1229 | +mouse_menu cl FCVAR_NONE | Command | none | Opens a menu while held |
| 1230 | +movedown cl FCVAR_NONE | Command | none | none |
| 1231 | +moveleft cl FCVAR_NONE | Command | none | none |
| 1232 | +moveright cl FCVAR_NONE | Command | none | none |
| 1233 | +moveup cl FCVAR_NONE | Command | none | none |
| 1234 | -menuAccept cl FCVAR_NONE | Command | none | none |
| 1235 | -menuDown cl FCVAR_NONE | Command | none | none |
| 1236 | -menuUp cl FCVAR_NONE | Command | none | none |
| 1237 | -mouse_menu cl FCVAR_NONE | Command | none | Executes the highlighted button on the radial menu (if cl_fastradial is 1) |
| 1238 | -movedown cl FCVAR_NONE | Command | none | none |
| 1239 | -moveleft cl FCVAR_NONE | Command | none | none |
| 1240 | -moveright cl FCVAR_NONE | Command | none | none |
| 1241 | -moveup cl FCVAR_NONE | Command | none | none |
| 1242 | m_customaccel cl FCVAR_ARCHIVE | 0 | none | Custom mouse acceleration: 0: custom accelaration disabled 1: mouse_acceleration = min(m_customaccel_max, pow(raw_mouse_delta, m_customaccel_exponent) * m_customaccel_scale + sensitivity) 2: Same as 1, with but x and y sensitivity are scaled by m_pitch and m_yaw respectively. 3: mouse_acceleration = pow(raw_mouse_delta, m_customaccel_exponent - 1) * sensitivity |
| 1243 | m_customaccel_exponent cl FCVAR_ARCHIVE | 1 | min 1 | Mouse move is raised to this power before being scaled by scale factor. |
| 1244 | m_customaccel_max cl FCVAR_ARCHIVE | 0 | none | Max mouse move scale factor, 0 for no limit |
| 1245 | m_customaccel_scale cl FCVAR_ARCHIVE | 0.04 | min 0 | Custom mouse acceleration value. |
| 1246 | m_filter cl FCVAR_ARCHIVE FCVAR_SS | 0 | none | Mouse filtering (set this to 1 to average the mouse over 2 frames). |
| 1247 | m_forward cl FCVAR_ARCHIVE | 1 | none | Mouse forward factor. |
| 1248 | m_mouseaccel1 cl FCVAR_ARCHIVE | 0 | min 0 | Windows mouse acceleration initial threshold (2x movement). |
| 1249 | m_mouseaccel2 cl FCVAR_ARCHIVE | 0 | min 0 | Windows mouse acceleration secondary threshold (4x movement). |
| 1250 | m_mousespeed cl FCVAR_ARCHIVE | 1 | min 0, max 2 | Windows mouse acceleration (0 to disable, 1 to enable [Windows 2000: enable initial threshold], 2 to enable secondary threshold [Windows 2000 only]). |
| 1251 | m_pitch cl FCVAR_ARCHIVE FCVAR_SS | 0.022 | none | Mouse pitch factor. |
| 1252 | m_rawinput cl FCVAR_ARCHIVE | 0 | none | Use Raw Input for mouse input. |
| 1253 | m_side cl FCVAR_ARCHIVE | 0.8 | none | Mouse side factor. |
| 1254 | m_yaw cl FCVAR_ARCHIVE | 0.022 | none | Mouse yaw factor. |
| 1255 | map eng FCVAR_DONTRECORD | Command | none | Start playing on specified map. |
| 1256 | map_background eng FCVAR_DONTRECORD | Command | none | Runs a map as the background to the main menu. |
| 1257 | map_commentary eng FCVAR_DONTRECORD | Command | none | Start playing, with commentary, on a specified map. |
| 1258 | map_noareas eng FCVAR_NONE | 0 | none | Disable area to area connection testing. |
| 1259 | map_showspawnpoints srv FCVAR_NONE | Command | none | Shows player spawn points (red=invalid) |
| 1260 | mapcyclefile srv FCVAR_NONE | mapcycle.txt | none | Name of the .txt file used to cycle the maps on multiplayer servers |
| 1261 | maps eng FCVAR_NONE | Command | none | Displays list of maps. |
| 1262 | mark srv FCVAR_CHEAT | Command | none | Set attribute of selected area. |
| 1263 | mat_360_aa_override eng FCVAR_NONE | 0.0 | number (float) | Materials - controls 360 aa override. generated |
| 1264 | mat_accelerate_adjust_exposure_down cl FCVAR_CHEAT | 3.0 | number (float) | Materials - controls accelerate adjust exposure down. generated |
| 1265 | mat_autoexposure_max cl FCVAR_NONE | 8 | integer | Materials - the maximum value for autoexposure. generated |
| 1266 | mat_autoexposure_min cl FCVAR_NONE | 0.1 | number (float) | Materials - the minimum value for autoexposure. generated |
| 1267 | mat_bloom_scalefactor_scalar cl FCVAR_RELEASE | 1.0 | number (float) | Materials - controls bloom scalefactor scalar. generated |
| 1268 | mat_bloomamount_rate cl FCVAR_CHEAT | 0.05f | number (float) | Materials - the rate for bloomamount. generated |
| 1269 | mat_bloomscale cl FCVAR_NONE | 1 | integer | Materials - controls bloomscale. generated |
| 1270 | mat_bumpbasis eng FCVAR_CHEAT | 0 | integer | Materials - controls bumpbasis. generated |
| 1271 | mat_camerarendertargetoverlaysize cl FCVAR_CHEAT | 128 | integer | Materials - controls camerarendertargetoverlaysize. generated |
| 1272 | mat_clipz cl FCVAR_NONE | 1 | integer | Materials - controls clipz. generated |
| 1273 | mat_colcorrection_disableentities cl FCVAR_NONE | 0 | none | Disable map color-correction entities |
| 1274 | mat_colcorrection_editor cl FCVAR_NONE | 0 | integer | Materials - controls colcorrection editor. generated |
| 1275 | mat_colcorrection_forceentitiesclientside cl FCVAR_CHEAT | 0 | none | Forces color correction entities to be updated on the client |
| 1276 | mat_colorcorrection cl FCVAR_DEVELOPMENTONLY | 1 | integer | Materials - controls colorcorrection. generated |
| 1277 | mat_configcurrent eng FCVAR_NONE | Command | none | show the current video control panel config for the material system |
| 1278 | mat_debug eng FCVAR_CHEAT | Command | none | Activates debugging spew for a specific material. |
| 1279 | mat_debug_bloom cl FCVAR_CHEAT | 0 | 0 or 1 | Materials - toggles bloom (1 = on, 0 = off). generated |
| 1280 | mat_debug_postprocessing_effects cl FCVAR_NONE | 0 | none | 0 = off, 1 = show post-processing passes in quadrants of the screen, 2 = only apply post-processing to the centre of the screen |
| 1281 | mat_debugalttab eng FCVAR_CHEAT | 0 | integer | Materials - controls debugalttab. generated |
| 1282 | mat_depthbias_normal eng FCVAR_CHEAT | 0.0f | number (float) | Materials - controls depthbias normal. generated |
| 1283 | mat_disable_bloom cl FCVAR_NONE | 0 | 0 or 1 | Materials - toggles whether bloom is disabled (1 = disabled, 0 = active). generated |
| 1284 | mat_dof_enabled cl FCVAR_NONE | 1 | 0 or 1 | Materials - toggles dof (1 = on, 0 = off). generated |
| 1285 | mat_dof_far_blur_depth cl FCVAR_NONE | 1000.0 | number (float) | Materials - controls dof far blur depth. generated |
| 1286 | mat_dof_far_blur_radius cl FCVAR_NONE | 5.0 | number (float) | Materials - the effect radius for dof far blur. generated |
| 1287 | mat_dof_far_focus_depth cl FCVAR_NONE | 250.0 | number (float) | Materials - controls dof far focus depth. generated |
| 1288 | mat_dof_near_blur_depth cl FCVAR_NONE | 20.0 | number (float) | Materials - controls dof near blur depth. generated |
| 1289 | mat_dof_near_blur_radius cl FCVAR_NONE | 10.0 | number (float) | Materials - the effect radius for dof near blur. generated |
| 1290 | mat_dof_near_focus_depth cl FCVAR_NONE | 100.0 | number (float) | Materials - controls dof near focus depth. generated |
| 1291 | mat_dof_override cl FCVAR_NONE | 0 | integer | Materials - controls dof override. generated |
| 1292 | mat_dof_quality cl FCVAR_NONE | 0 | integer | Materials - controls dof quality. generated |
| 1293 | mat_drawTexture cl FCVAR_NONE | 12196122 | none | Enable debug view texture |
| 1294 | mat_drawTextureScale cl FCVAR_NONE | 1.0 | none | Debug view texture scale |
| 1295 | mat_drawwater cl FCVAR_CHEAT | 1 | integer | Materials - controls drawwater. generated |
| 1296 | mat_dump_rts cl FCVAR_DEVELOPMENTONLY | 0 | integer | Materials - controls dump rts. generated |
| 1297 | mat_dynamic_tonemapping cl FCVAR_CHEAT | 1 | integer | Materials - controls dynamic tonemapping. generated |
| 1298 | mat_envmapsize eng FCVAR_NONE | 128 | integer | Materials - controls envmapsize. generated |
| 1299 | mat_envmaptgasize eng FCVAR_NONE | 32.0 | number (float) | Materials - controls envmaptgasize. generated |
| 1300 | mat_excludetextures eng FCVAR_NONE | 0 | integer | Materials - controls excludetextures. generated |
| 1301 | mat_exposure_center_region_x cl FCVAR_CHEAT | 0.9 | number (float) | Materials - controls exposure center region x. generated |
| 1302 | mat_exposure_center_region_y cl FCVAR_CHEAT | 0.85 | number (float) | Materials - controls exposure center region y. generated |
| 1303 | mat_fastspecular eng FCVAR_NONE | 1 | none | Enable/Disable specularity for visual testing. Will not reload materials and will not affect perf. |
| 1304 | mat_force_bloom cl FCVAR_CHEAT | 0 | 0 or 1 | Materials - toggles bloom (1 = on, 0 = off). generated |
| 1305 | mat_force_tonemap_min_avglum cl FCVAR_CHEAT | -1 | none | Override. Old default was 3.0 |
| 1306 | mat_force_tonemap_percent_bright_pixels cl FCVAR_CHEAT | -1 | none | Override. Old value was 1.0 |
| 1307 | mat_force_tonemap_percent_target cl FCVAR_CHEAT | -1 | none | Override. Old default was 45. |
| 1308 | mat_force_tonemap_scale cl FCVAR_CHEAT | 0.0 | number (float) | Materials - a scaling multiplier for force tonemap. generated |
| 1309 | mat_forcedynamic eng FCVAR_CHEAT | 0 | integer | Materials - controls forcedynamic. generated |
| 1310 | mat_framebuffercopyoverlaysize cl FCVAR_NONE | 128 | integer | Materials - controls framebuffercopyoverlaysize. generated |
| 1311 | mat_fullbright eng cl FCVAR_CHEAT | 0 | integer | Materials - controls fullbright. generated |
| 1312 | mat_grain_enable cl FCVAR_NONE | 1 | 0 or 1 | Materials - toggles grain (1 = on, 0 = off). generated |
| 1313 | mat_hdr_level eng cl FCVAR_NONE | 2 | integer | Set to 0 for no HDR, 1 for LDR+bloom on HDR maps, and 2 for full HDR on HDR maps. |
| 1314 | mat_hdr_manual_tonemap_rate cl FCVAR_NONE | 1.0 | number (float) | Materials - the rate for hdr manual tonemap. generated |
| 1315 | mat_hdr_tonemapscale srv FCVAR_CHEAT | 1.0 | none | The HDR tonemap scale. 1 = Use autoexposure, 0 = eyes fully closed, 16 = eyes wide open. |
| 1316 | mat_hdr_uncapexposure cl FCVAR_CHEAT | 0 | integer | Materials - controls hdr uncapexposure. generated |
| 1317 | mat_hsv cl FCVAR_CHEAT | 0 | integer | Materials - controls hsv. generated |
| 1318 | mat_info eng FCVAR_NONE | Command | none | Shows material system info |
| 1319 | mat_levelflush eng FCVAR_NONE | 1 | integer | Materials - controls levelflush. generated |
| 1320 | mat_loadtextures eng FCVAR_CHEAT | 1 | integer | Materials - controls loadtextures. generated |
| 1321 | mat_local_contrast_enable cl FCVAR_NONE | 1 | 0 or 1 | Materials - toggles local contrast (1 = on, 0 = off). generated |
| 1322 | mat_lpreview_mode cl FCVAR_CHEAT | -1 | integer | Materials - controls lpreview mode. generated |
| 1323 | mat_luxels eng FCVAR_CHEAT | 0 | integer | Materials - controls luxels. generated |
| 1324 | mat_maxframelatency eng FCVAR_NONE | 1 | integer | Materials - controls maxframelatency. generated |
| 1325 | mat_monitorgamma eng FCVAR_ARCHIVE | 2.2 | min 1.6, max 2.6 | monitor gamma (typically 2.2 for CRT and 1.7 for LCD) |
| 1326 | mat_monitorgamma_tv_enabled eng FCVAR_ARCHIVE | 0 | 0 or 1 | Materials - toggles monitorgamma tv (1 = on, 0 = off). generated |
| 1327 | mat_monitorgamma_tv_exp eng FCVAR_NONE | 2.5 | min 1, max 4 | Materials - controls monitorgamma tv exp. generated |
| 1328 | mat_monitorgamma_tv_range_max eng FCVAR_NONE | 255 | integer | Materials - the maximum value for monitorgamma tv range. generated |
| 1329 | mat_monitorgamma_tv_range_min eng FCVAR_NONE | 16 | integer | Materials - the minimum value for monitorgamma tv range. generated |
| 1330 | mat_motion_blur_enabled eng cl FCVAR_NONE | 1 | 0 or 1 | Materials - toggles motion blur (1 = on, 0 = off). generated |
| 1331 | mat_motion_blur_falling_intensity cl FCVAR_NONE | 1.0 | number (float) | Materials - controls motion blur falling intensity. generated |
| 1332 | mat_motion_blur_falling_max cl FCVAR_NONE | 20.0 | number (float) | Materials - the maximum value for motion blur falling. generated |
| 1333 | mat_motion_blur_falling_min cl FCVAR_NONE | 10.0 | number (float) | Materials - the minimum value for motion blur falling. generated |
| 1334 | mat_motion_blur_forward_enabled cl FCVAR_NONE | 0 | 0 or 1 | Materials - toggles motion blur forward (1 = on, 0 = off). generated |
| 1335 | mat_motion_blur_rotation_intensity cl FCVAR_NONE | 1.0 | number (float) | Materials - controls motion blur rotation intensity. generated |
| 1336 | mat_motion_blur_strength cl FCVAR_NONE | 1.0 | number (float) | Materials - controls motion blur strength. generated |
| 1337 | mat_non_hdr_bloom_scalefactor cl FCVAR_NONE | .3 | number (float) | Materials - controls non hdr bloom scalefactor. generated |
| 1338 | mat_norendering eng FCVAR_CHEAT | 0 | integer | Materials - controls norendering. generated |
| 1339 | mat_normals eng FCVAR_CHEAT | 0 | integer | Materials - controls normals. generated |
| 1340 | mat_postprocess_enable cl FCVAR_CHEAT | 1 | 0 or 1 | Materials - toggles postprocess (1 = on, 0 = off). generated |
| 1341 | mat_postprocess_x cl FCVAR_NONE | 4 | integer | Materials - controls postprocess x. generated |
| 1342 | mat_postprocess_y cl FCVAR_NONE | 1 | integer | Materials - controls postprocess y. generated |
| 1343 | mat_savechanges eng FCVAR_NONE | Command | none | saves current video configuration to the registry |
| 1344 | mat_shadowstate eng FCVAR_NONE | 1 | integer | Materials - controls shadowstate. generated |
| 1345 | mat_show_ab_hdr_hudelement cl FCVAR_NONE | 0 | none | HDR Demo HUD Element toggle. |
| 1346 | mat_show_histogram cl FCVAR_NONE | 0 | 0 or 1 | Materials - toggles histogram (1 = on, 0 = off). generated |
| 1347 | mat_showcamerarendertarget cl FCVAR_CHEAT | 0 | integer | Materials - controls showcamerarendertarget. generated |
| 1348 | mat_showframebuffertexture cl FCVAR_CHEAT | 0 | integer | Materials - controls showframebuffertexture. generated |
| 1349 | mat_showlightmappage cl FCVAR_NONE | -1 | integer | Materials - controls showlightmappage. generated |
| 1350 | mat_showwatertextures cl FCVAR_CHEAT | 0 | integer | Materials - controls showwatertextures. generated |
| 1351 | mat_skybox_reflection_clip cl FCVAR_NONE | 0 | integer | Materials - controls skybox reflection clip. generated |
| 1352 | mat_skybox_water_reflection cl FCVAR_NONE | 1 | integer | Materials - controls skybox water reflection. generated |
| 1353 | mat_software_aa_blur_one_pixel_lines cl FCVAR_NONE | 0.5 | none | How much software AA should blur one-pixel thick lines: (0.0 - none), (1.0 - lots) |
| 1354 | mat_software_aa_debug cl FCVAR_NONE | 0 | none | Software AA debug mode: (0 - off), (1 - show number of 'unlike' samples: 0->black, 1->red, 2->green, 3->blue), (2 - show anti-alias blend strength), (3 - show averaged 'unlike' colour) |
| 1355 | mat_software_aa_edge_threshold cl FCVAR_NONE | 1.0 | none | Software AA - adjusts the sensitivity of the software AA shader's edge detection (default 1.0 - a lower value will soften more edges, a higher value will soften fewer) |
| 1356 | mat_software_aa_quality cl FCVAR_NONE | 0 | none | Software AA quality mode: (0 - 5-tap filter), (1 - 9-tap filter) |
| 1357 | mat_software_aa_strength cl FCVAR_NONE | -1.0 | none | Software AA - perform a software anti-aliasing post-process (an alternative/supplement to MSAA). This value sets the strength of the effect: (0.0 - off), (1.0 - full) |
| 1358 | mat_software_aa_strength_vgui cl FCVAR_NONE | -1.0 | none | Same as mat_software_aa_strength, but forced to this value when called by the post vgui AA pass. |
| 1359 | mat_software_aa_tap_offset cl FCVAR_NONE | 1.0 | none | Software AA - adjusts the displacement of the taps used by the software AA shader (default 1.0 - a lower value will make the image sharper, higher will make it blurrier) |
| 1360 | mat_softwareskin eng FCVAR_CHEAT | 0 | integer | Materials - controls softwareskin. generated |
| 1361 | mat_stub cl FCVAR_CHEAT | 0 | integer | Materials - controls stub. generated |
| 1362 | mat_suppress eng FCVAR_CHEAT | Command | none | Supress a material from drawing |
| 1363 | mat_tonemap_algorithm cl FCVAR_CHEAT | 1 | none | 0 = Original Algorithm 1 = New Algorithm |
| 1364 | mat_tonemapping_occlusion_use_stencil cl FCVAR_NONE | 0 | 0 or 1 | Materials - toggles tonemapping occlusion stencil (1 = on, 0 = off). generated |
| 1365 | mat_viewportscale cl FCVAR_CHEAT | 1.0 | min 0.0015625, max 1 | Scale down the main viewport (to reduce GPU impact on CPU profiling) |
| 1366 | mat_viewportupscale cl FCVAR_CHEAT | 1 | none | Scale the viewport back up |
| 1367 | mat_vignette_enable cl FCVAR_NONE | 1 | 0 or 1 | Materials - toggles vignette (1 = on, 0 = off). generated |
| 1368 | mat_wateroverlaysize cl FCVAR_NONE | 128 | integer | Materials - controls wateroverlaysize. generated |
| 1369 | mat_wireframe eng cl FCVAR_CHEAT | 0 | integer | Materials - controls wireframe. generated |
| 1370 | mat_yuv cl FCVAR_CHEAT | 0 | integer | Materials - controls yuv. generated |
| 1371 | maxplayers eng FCVAR_NONE | Command | none | Change the maximum number of players allowed on this server. |
| 1372 | melee_collateral_shove_count srv FCVAR_CHEAT | 16 | integer | Melee - the count for collateral shove. generated |
| 1373 | melee_combo_reset_time srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1.2 | none | Seconds after a swing until we reset the combo activities |
| 1374 | melee_dump_weapons cl FCVAR_CHEAT | Command | none | Spew the melee weapon infos that are currently loaded |
| 1375 | melee_dump_weapons_server srv FCVAR_CHEAT | Command | none | Spew the melee weapon infos that are currently loaded |
| 1376 | melee_force_scalar srv FCVAR_REPLICATED FCVAR_CHEAT | 20 | integer | Melee - controls force scalar. generated |
| 1377 | melee_force_scalar_combat_character srv FCVAR_REPLICATED FCVAR_CHEAT | 5 | integer | Melee - controls force scalar combat character. generated |
| 1378 | melee_range srv cl FCVAR_REPLICATED FCVAR_CHEAT | 70 | integer | Melee - the effective range. generated |
| 1379 | melee_reload_info cl FCVAR_CHEAT | Command | none | Reloads Melee weapon scripts to the MeleeWeaponInfoStore |
| 1380 | melee_reload_info_server srv FCVAR_CHEAT | Command | none | Reloads Melee weapon scripts to the MeleeWeaponInfoStore |
| 1381 | melee_show_swing srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | 0 or 1 | Melee - toggles swing (1 = on, 0 = off). generated |
| 1382 | mem_compact eng FCVAR_NONE | Command | No arguments. | Requests a heap compaction pass; compiled as a no-op stub in this Linux server build. generated |
| 1383 | mem_dump eng FCVAR_NONE | Command | none | Dump memory stats to text file. |
| 1384 | mem_dumpstats eng FCVAR_NONE | 0 | none | Dump current and max heap usage info to console at end of frame ( set to 2 for continuous output ) |
| 1385 | mem_eat eng FCVAR_NONE | Command | No arguments. | Debug command intended to consume heap memory; compiled as a no-op stub in this Linux server build. generated |
| 1386 | mem_incremental_compact eng FCVAR_NONE | Command | No arguments. | Requests an incremental heap compaction pass; compiled as a no-op stub in this Linux server build. generated |
| 1387 | mem_incremental_compact_rate eng FCVAR_CHEAT | .5 | none | Rate at which to attempt internal heap compation |
| 1388 | mem_level cl FCVAR_NONE | 3 | none | Memory Level - Default: High |
| 1389 | mem_max_heapsize eng FCVAR_NONE | 256 | none | Maximum amount of memory to dedicate to engine hunk and datacache (in mb) |
| 1390 | mem_max_heapsize_dedicated eng FCVAR_NONE | 64 | none | Maximum amount of memory to dedicate to engine hunk and datacache, for dedicated server (in mb) |
| 1391 | mem_min_heapsize eng FCVAR_NONE | 48 | none | Minimum amount of memory to dedicate to engine hunk and datacache (in mb) |
| 1392 | mem_periodicdumps eng FCVAR_NONE | 0 | none | Write periodic memstats dumps every n seconds. |
| 1393 | mem_test eng FCVAR_NONE | Command | No arguments. | Runs the engine memory allocator test suite (MemTest), checking heap integrity. generated |
| 1394 | mem_test_each_frame eng FCVAR_NONE | 0 | none | Run heap check at end of every frame |
| 1395 | mem_test_every_n_seconds eng FCVAR_NONE | 0 | none | Run heap check at a specified interval |
| 1396 | mem_test_quiet eng FCVAR_NONE | 0 | none | Don't print stats when memtesting |
| 1397 | mem_vcollide eng FCVAR_NONE | Command | none | Dumps the memory used by vcollides |
| 1398 | memory eng FCVAR_NONE | Command | none | Print memory stats. |
| 1399 | memory_diff eng FCVAR_CHEAT | Command | none | show memory stats relative to snapshot |
| 1400 | memory_list eng FCVAR_CHEAT | Command | none | dump memory list (linux only) |
| 1401 | memory_mark eng FCVAR_CHEAT | Command | none | snapshot current allocation status |
| 1402 | memory_status eng FCVAR_CHEAT | Command | none | show memory stats (linux only) |
| 1403 | menuselect cl FCVAR_CLIENTCMD_CAN_EXECUTE | Command | none | menuselect |
| 1404 | mission_debug_print mmds mm FCVAR_DEVELOPMENTONLY | Command | none | Print all mission metadata |
| 1405 | mission_reload mmds mm FCVAR_NONE | Command | none | Reload mission metadata |
| 1406 | mix_dynamic_cull_max_CI_emitters srv FCVAR_CHEAT | 0 | none | none |
| 1407 | mix_dynamic_debug_CI srv FCVAR_CHEAT | 0 | 0 or 1 | toggles mix dynamic ci (1 = on, 0 = off). generated |
| 1408 | mix_dynamic_max_CI_emitters srv FCVAR_CHEAT | 30 | none | none |
| 1409 | mix_dynamic_num_attack_vox_CI srv FCVAR_CHEAT | 2 | none | none |
| 1410 | mm_datacenter_debugprint mmds mm FCVAR_NONE | Command | none | Shows information retrieved from data center |
| 1411 | mm_datacenter_delay_mount_frames mmds mm FCVAR_DEVELOPMENTONLY | 6 | none | How many frames to delay before attempting to mount the xlsp patch. |
| 1412 | mm_datacenter_query_delay mmds mm FCVAR_DEVELOPMENTONLY | 5 | none | Delay after datacenter update is enabled before data is actually queried. |
| 1413 | mm_datacenter_report_version mmds mm FCVAR_DEVELOPMENTONLY | 5 | none | Data version to report to DC. |
| 1414 | mm_datacenter_retry_infochunks_attempts mmds mm FCVAR_DEVELOPMENTONLY | 3 | none | How many times can we retry retrieving each info chunk before failing. |
| 1415 | mm_datacenter_retry_interval mmds mm FCVAR_DEVELOPMENTONLY | 75 | none | Interval between datacenter stats retries. |
| 1416 | mm_datacenter_update_interval mmds mm FCVAR_DEVELOPMENTONLY | 3600 | none | Interval between datacenter stats updates. |
| 1417 | mm_debugprint mm FCVAR_NONE | Command | none | Show debug information about current matchmaking session |
| 1418 | mm_dedicated_allow mm FCVAR_DEVELOPMENTONLY | 1 | none | 1 = allow searches for dedicated servers |
| 1419 | mm_dedicated_fake mm FCVAR_DEVELOPMENTONLY | 0 | none | 1 = pretend like search is going, but abort after some time |
| 1420 | mm_dedicated_force_official_servers mm FCVAR_RELEASE | none | none | Comma delimited list of server IPs used to search for official dedicated servers. Use syntax `publicip1,publicip2`. |
| 1421 | mm_dedicated_force_servers mm FCVAR_RELEASE | none | none | Comma delimited list of ip:port of servers used to search for public dedicated servers. Use syntax `publicip1:port\|privateip1:port,publicip2:port\|privateip2:port` if your server is behind NAT. If the server is behind NAT, you can specify `0.0.0.0\|privateip:port` and if server port is in the list of `mm_server_search_lan_ports` its public address should be automatically detected. |
| 1422 | mm_dedicated_ip mm FCVAR_DEVELOPMENTONLY | none | none | IP address of dedicated servers to consider available |
| 1423 | mm_dedicated_min_request_time mm FCVAR_DEVELOPMENTONLY | 4 | integer | the time for dedicated min request. generated |
| 1424 | mm_dedicated_search_maxping mm FCVAR_RELEASE | 150 | min 50, max 350 | Longest preferred ping to dedicated servers for games |
| 1425 | mm_dedicated_search_maxresults mm FCVAR_DEVELOPMENTONLY | 75 | none | none |
| 1426 | mm_dedicated_timeout_request mm FCVAR_DEVELOPMENTONLY | 20 | none | none |
| 1427 | mm_dlcs_mask_extras mm FCVAR_NONE | none | none | none |
| 1428 | mm_dlcs_mask_fake mm FCVAR_NONE | none | none | none |
| 1429 | mm_events_listeners_validation mmds mm FCVAR_DEVELOPMENTONLY | 0 | none | none |
| 1430 | mm_heartbeat_seconds eng FCVAR_NONE | 300 | none | none |
| 1431 | mm_heartbeat_seconds_xlsp eng FCVAR_NONE | 60 | none | none |
| 1432 | mm_heartbeat_timeout eng FCVAR_NONE | 10 | none | none |
| 1433 | mm_heartbeat_timeout_legacy eng FCVAR_NONE | 15 | none | none |
| 1434 | mm_ignored_sessions_forget_pass mm FCVAR_DEVELOPMENTONLY | 2 | none | none |
| 1435 | mm_ignored_sessions_forget_time mm FCVAR_DEVELOPMENTONLY | 120 | integer | the time for ignored sessions forget. generated |
| 1436 | mm_match_search_update_interval mm FCVAR_DEVELOPMENTONLY | 10 | none | Interval between matchsearcher updates. |
| 1437 | mm_matchmaking_dlcsquery mmds mm FCVAR_NONE | 2 | none | none |
| 1438 | mm_matchmaking_version mmds mm FCVAR_NONE | 10 | none | none |
| 1439 | mm_player_search_count mm FCVAR_DEVELOPMENTONLY | 5 | integer | the count for player search. generated |
| 1440 | mm_player_search_lan_ping_duration mm FCVAR_DEVELOPMENTONLY | 3.5 | none | Duration of LAN discovery ping phase. |
| 1441 | mm_player_search_lan_ping_interval mm FCVAR_DEVELOPMENTONLY | 0.5 | none | Interval between LAN discovery pings. |
| 1442 | mm_player_search_update_interval mm FCVAR_DEVELOPMENTONLY | 10 | none | Interval between players searches. |
| 1443 | mm_server_search_inet_ping_interval mmds mm FCVAR_DEVELOPMENTONLY | 1.0 | none | How long to wait between pinging internet server details. |
| 1444 | mm_server_search_inet_ping_refresh mmds mm FCVAR_DEVELOPMENTONLY | 15 | none | How often to refresh a listed server. |
| 1445 | mm_server_search_inet_ping_timeout mmds mm FCVAR_DEVELOPMENTONLY | 3.0 | none | How long to wait for internet server details. |
| 1446 | mm_server_search_inet_ping_window mmds mm FCVAR_DEVELOPMENTONLY | 10 | none | How many servers can be pinged for server details in a batch. |
| 1447 | mm_server_search_lan_ping_duration mmds mm FCVAR_DEVELOPMENTONLY | 1.0 | none | Duration of LAN discovery ping phase. |
| 1448 | mm_server_search_lan_ping_interval mmds mm FCVAR_DEVELOPMENTONLY | 0.4 | none | Interval between LAN discovery pings. |
| 1449 | mm_server_search_lan_ports mmds mm FCVAR_ARCHIVE FCVAR_RELEASE | 27015,27016,27017,27018,27019,27020 | none | Ports to scan during LAN games discovery. Also used to discover and correctly connect to dedicated LAN servers behind NATs. |
| 1450 | mm_server_search_server_lifetime mmds mm FCVAR_DEVELOPMENTONLY | 180 | none | How long until a server is no longer returned by the master till we remove it. |
| 1451 | mm_server_search_update_interval mmds mm FCVAR_DEVELOPMENTONLY | 60 | none | Interval between servers updates. |
| 1452 | mm_session_search_num_results mm FCVAR_DEVELOPMENTONLY | 50 | none | none |
| 1453 | mm_session_search_ping_limit mm FCVAR_DEVELOPMENTONLY | 200 | integer | the limit for session search ping. generated |
| 1454 | mm_session_search_qos_timeout mm FCVAR_DEVELOPMENTONLY | 8.0 | none | none |
| 1455 | mm_session_sys_delay_create mm FCVAR_DEVELOPMENTONLY | 0 | none | none |
| 1456 | mm_session_sys_timeout mm FCVAR_DEVELOPMENTONLY | 3 | none | none |
| 1457 | mm_teamsearch_errortime mm FCVAR_DEVELOPMENTONLY | 3.0 | none | Time team search is in error state until it self-cancels |
| 1458 | mm_teamsearch_nostart mm FCVAR_DEVELOPMENTONLY | 0 | none | Team search will fake cancel before searching for server |
| 1459 | mm_tu_string mm FCVAR_NONE | 00000000 | none | none |
| 1460 | mod_forcetouchdata eng FCVAR_NONE | 1 | none | Forces all model file data into cache on model load. |
| 1461 | mod_load_showstall srv eng cl FCVAR_NONE | 0 | none | 1 - show hitches , 2 - show stalls |
| 1462 | mod_touchalldata eng FCVAR_NONE | 1 | none | Touch model data during level startup |
| 1463 | motd_enabled srv FCVAR_RELEASE | 1 | none | Toggles whether or not to show the MOTD to clients when they connect. |
| 1464 | motd_intros cl FCVAR_ARCHIVE | 0 | none | none |
| 1465 | motdfile srv FCVAR_RELEASE | motd.txt | none | The MOTD file to load. |
| 1466 | mounted_gun_cooldown_time srv cl FCVAR_REPLICATED FCVAR_CHEAT | 60 | min 0.1, max 100 | Mounted gun cooldown time |
| 1467 | mounted_gun_mount_cooldown_time srv FCVAR_CHEAT | 0.5 | number (float) | the time for gun mount cooldown. generated |
| 1468 | mounted_gun_overheat_penalty_time srv FCVAR_CHEAT | 60 | integer | the time for gun overheat penalty. generated |
| 1469 | mounted_gun_overheat_time srv cl FCVAR_REPLICATED FCVAR_CHEAT | 15 | min 0.1, max 100 | Mouted gun overheat time |
| 1470 | mounted_gun_rate_of_fire srv FCVAR_CHEAT | 8 | none | none |
| 1471 | mp_allowNPCs srv FCVAR_NOTIFY | 1 | integer | Multiplayer - controls allownpcs. generated |
| 1472 | mp_allowspectators srv cl FCVAR_REPLICATED | 1.0 | none | toggles whether the server allows spectator mode or not |
| 1473 | mp_autocrosshair srv FCVAR_NOTIFY | 1 | integer | Multiplayer - controls autocrosshair. generated |
| 1474 | mp_autokick srv FCVAR_REPLICATED | 0 | none | Kick idle/team-killing players |
| 1475 | mp_autoteambalance srv FCVAR_NOTIFY | 1 | integer | Multiplayer - controls autoteambalance. generated |
| 1476 | mp_blockstyle srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 1 | none | Sets the style of capture point blocking used. 0 = Blocks break captures completely. 1 = Blocks only pause captures. |
| 1477 | mp_bonusroundtime srv cl FCVAR_REPLICATED | 15 | min 5, max 15 | Time after round win until round restarts |
| 1478 | mp_buytime srv cl FCVAR_REPLICATED | 1.5 | min 0.25 | How many minutes after round start players can buy items for. |
| 1479 | mp_c4timer srv FCVAR_NOTIFY FCVAR_REPLICATED | 45 | min 10, max 90 | how long from when the C4 is armed until it blows |
| 1480 | mp_capdeteriorate_time srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 90.0 | none | Time it takes for a full capture point to deteriorate. |
| 1481 | mp_capstyle srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 1 | none | Sets the style of capture points used. 0 = Fixed players required to cap. 1 = More players cap faster, but longer cap times. |
| 1482 | mp_chattime srv cl FCVAR_REPLICATED | 10 | min 1, max 120 | amount of time players can chat after the game is over |
| 1483 | mp_clan_ready_signal srv FCVAR_GAMEDLL | ready | none | Text that team leader from each team must speak for the match to begin |
| 1484 | mp_clan_readyrestart srv FCVAR_GAMEDLL | 0 | none | If non-zero, game will restart once someone from each team gives the ready signal |
| 1485 | mp_defaultteam srv FCVAR_NONE | 0 | integer | Multiplayer - controls defaultteam. generated |
| 1486 | mp_disable_autokick srv FCVAR_NONE | Command | none | Prevents a userid from being auto-kicked |
| 1487 | mp_disable_respawn_times srv cl FCVAR_NOTIFY FCVAR_REPLICATED | 0 | 0 or 1 | Multiplayer - toggles whether respawn times is disabled (1 = disabled, 0 = active). generated |
| 1488 | mp_enableroundwaittime srv FCVAR_REPLICATED | 1 | none | Enable timers to wait between rounds. |
| 1489 | mp_facefronttime srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 2 | none | After this amount of time of standing in place but aiming to one side, go ahead and move feet to face upper body. |
| 1490 | mp_fadetoblack srv cl FCVAR_NOTIFY FCVAR_REPLICATED | 0 | none | fade a player's screen to black when he dies |
| 1491 | mp_falldamage srv FCVAR_NOTIFY | 0 | integer | Multiplayer - controls falldamage. generated |
| 1492 | mp_feetmaxyawrate srv cl FCVAR_REPLICATED FCVAR_CHEAT | 100.0 | number (float) | Multiplayer - controls feetmaxyawrate. generated |
| 1493 | mp_feetyawrate srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 180 | none | How many degrees per second that we can turn our feet or upper body. |
| 1494 | mp_feetyawrate_max srv cl FCVAR_REPLICATED | 360 | none | How many degrees per second that we can turn our feet or upper body when we're outside the max body yaw. |
| 1495 | mp_flashlight srv FCVAR_NOTIFY | 1 | integer | Multiplayer - controls flashlight. generated |
| 1496 | mp_footsteps srv FCVAR_NOTIFY | 1 | integer | Multiplayer - controls footsteps. generated |
| 1497 | mp_forcecamera srv cl FCVAR_REPLICATED | 0 | none | Restricts spectator modes for dead players |
| 1498 | mp_forcerespawn srv FCVAR_NOTIFY | 1 | integer | Multiplayer - controls forcerespawn. generated |
| 1499 | mp_forcerespawnplayers srv FCVAR_CHEAT | Command | none | Force all players to respawn. |
| 1500 | mp_forcewin srv FCVAR_CHEAT | Command | none | Forces team to win |
| 1501 | mp_fraglimit srv FCVAR_NOTIFY | 0 | integer | Multiplayer - controls fraglimit. generated |
| 1502 | mp_freezetime srv FCVAR_NOTIFY FCVAR_REPLICATED | 6 | min 0, max 60 | how many seconds to keep players frozen when the round starts |
| 1503 | mp_friendlyfire srv cl FCVAR_DEVELOPMENTONLY FCVAR_NOTIFY FCVAR_REPLICATED | 1 | min 1, max 1 | Allows team members to injure other members of their team |
| 1504 | mp_gamemode srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | coop | none | Current game mode, acceptable values are coop, realism, versus, survival, scavenge and holdout; changed using map command, eg: map mapname versus |
| 1505 | mp_humanteam srv FCVAR_REPLICATED | any | none | Restricts human players to a single team {any, CT, T} |
| 1506 | mp_ik srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 1 | none | Use IK on in-place turns. |
| 1507 | mp_limitteams srv FCVAR_NOTIFY FCVAR_REPLICATED | 2 | min 0, max 30 | Max # of players 1 team can have over another (0 disables check) |
| 1508 | mp_logdetail srv FCVAR_NONE | 0 | min 0, max 3 | Logs attacks. Values are: 0=off, 1=enemy, 2=teammate, 3=both) |
| 1509 | mp_maxrounds srv cl FCVAR_NOTIFY FCVAR_REPLICATED | 0 | min 0 | max number of rounds to play before server changes maps |
| 1510 | mp_playerid srv cl FCVAR_REPLICATED | 1 | min 1, max 1 | Controls what information player see in the status bar: 0 all names; 1 team names; 2 no names |
| 1511 | mp_playerid_delay srv cl FCVAR_REPLICATED | 0 | min 0, max 1 | Number of seconds to delay showing information in the status bar |
| 1512 | mp_playerid_hold srv cl FCVAR_REPLICATED | 0.25 | min 0, max 1 | Number of seconds to keep showing old information in the status bar |
| 1513 | mp_respawnwavetime srv cl FCVAR_UNREGISTERED FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED FCVAR_CHEAT | 10.0 | none | Time between respawn waves. |
| 1514 | mp_restartgame srv FCVAR_GAMEDLL | 0 | none | If non-zero, game will restart in the specified number of seconds |
| 1515 | mp_restartround srv FCVAR_UNREGISTERED FCVAR_GAMEDLL | 0 | none | If non-zero, the current round will restart in the specified number of seconds |
| 1516 | mp_roundlimit srv FCVAR_RELEASE | 3 | none | Maximum number of rounds |
| 1517 | mp_roundtime srv FCVAR_NOTIFY FCVAR_REPLICATED | 5 | min 1, max 9 | How many minutes each round takes. |
| 1518 | mp_scrambleteams srv FCVAR_NONE | Command | none | Scramble the teams and restart the game |
| 1519 | mp_showcleanedupents srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 0 | none | Show entities that are removed on round respawn. |
| 1520 | mp_showgestureslots srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | Show multiplayer client/server gesture slot information for the specified player index (-1 for no one). |
| 1521 | mp_showroundtransitions srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 0 | none | Show gamestate round transitions. |
| 1522 | mp_slammoveyaw srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 0 | none | Force movement yaw along an animation path. |
| 1523 | mp_spawnprotectiontime srv FCVAR_REPLICATED | 5 | none | Kick players who team-kill within this many seconds of a round restart. |
| 1524 | mp_stalemate_at_timelimit srv FCVAR_NOTIFY | 0 | none | Allow the match to end when mp_timelimit hits instead of waiting for the end of the current round. |
| 1525 | mp_stalemate_enable srv FCVAR_NOTIFY | 0 | none | Enable/Disable stalemate mode. |
| 1526 | mp_stalemate_timelimit srv FCVAR_REPLICATED | 240 | none | Timelimit (in seconds) of the stalemate round. |
| 1527 | mp_startmoney srv FCVAR_REPLICATED | 800 | min 800, max 16000 | amount of money each player gets when they reset |
| 1528 | mp_switchteams srv FCVAR_NONE | Command | none | Switch teams and restart the game |
| 1529 | mp_teamlist srv FCVAR_NOTIFY | hgrunt;scientist | string | Multiplayer - controls teamlist. generated |
| 1530 | mp_teamoverride srv FCVAR_NONE | 1 | integer | Multiplayer - controls teamoverride. generated |
| 1531 | mp_teamplay srv FCVAR_NOTIFY | 0 | integer | Multiplayer - controls teamplay. generated |
| 1532 | mp_teams_unbalance_limit srv cl FCVAR_NOTIFY FCVAR_REPLICATED | 1 | min 0, max 30 | Teams are unbalanced when one team has this many more players than the other team. (0 disables check) |
| 1533 | mp_timelimit srv cl FCVAR_NOTIFY FCVAR_REPLICATED | 0 | none | game time per map in minutes |
| 1534 | mp_tkpunish srv FCVAR_REPLICATED | 0 | none | Will a TK'er be punished in the next round? {0=no, 1=yes} |
| 1535 | mp_tournament srv cl FCVAR_NOTIFY FCVAR_REPLICATED | 0 | integer | Multiplayer - controls tournament. generated |
| 1536 | mp_tournament_restart srv FCVAR_NONE | Command | none | Restart Tournament Mode on the current level. |
| 1537 | mp_usehwmmodels cl FCVAR_NONE | 0 | none | Enable the use of the hw morph models. (-1 = never, 1 = always, 0 = based upon GPU) |
| 1538 | mp_usehwmvcds cl FCVAR_NONE | 0 | none | Enable the use of the hw morph vcd(s). (-1 = never, 1 = always, 0 = based upon GPU) |
| 1539 | mp_waitingforplayers_cancel srv FCVAR_GAMEDLL | 0 | none | Set to 1 to end the WaitingForPlayers period. |
| 1540 | mp_waitingforplayers_restart srv FCVAR_GAMEDLL | 0 | none | Set to 1 to start or restart the WaitingForPlayers period. |
| 1541 | mp_waitingforplayers_time srv FCVAR_GAMEDLL | 0 | none | WaitingForPlayers time length in seconds |
| 1542 | mp_weapon_ak47_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 2500 | integer | Multiplayer - controls weapon ak47 price. generated |
| 1543 | mp_weapon_aug_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 3500 | integer | Multiplayer - controls weapon aug price. generated |
| 1544 | mp_weapon_awp_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 4750 | integer | Multiplayer - controls weapon awp price. generated |
| 1545 | mp_weapon_deagle_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 650 | integer | Multiplayer - controls weapon deagle price. generated |
| 1546 | mp_weapon_elite_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 800 | integer | Multiplayer - controls weapon elite price. generated |
| 1547 | mp_weapon_famas_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 2250 | integer | Multiplayer - controls weapon famas price. generated |
| 1548 | mp_weapon_fiveseven_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 750 | integer | Multiplayer - controls weapon fiveseven price. generated |
| 1549 | mp_weapon_g3sg1_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 5000 | integer | Multiplayer - controls weapon g3sg1 price. generated |
| 1550 | mp_weapon_galil_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 2000 | integer | Multiplayer - controls weapon galil price. generated |
| 1551 | mp_weapon_glock_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 400 | integer | Multiplayer - controls weapon glock price. generated |
| 1552 | mp_weapon_m249_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 5750 | integer | Multiplayer - controls weapon m249 price. generated |
| 1553 | mp_weapon_m3_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 1700 | integer | Multiplayer - controls weapon m3 price. generated |
| 1554 | mp_weapon_m4a1_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 3100 | integer | Multiplayer - controls weapon m4a1 price. generated |
| 1555 | mp_weapon_mac10_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 1400 | integer | Multiplayer - controls weapon mac10 price. generated |
| 1556 | mp_weapon_mp5navy_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 1500 | integer | Multiplayer - controls weapon mp5navy price. generated |
| 1557 | mp_weapon_p228_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 600 | integer | Multiplayer - controls weapon p228 price. generated |
| 1558 | mp_weapon_p90_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 2350 | integer | Multiplayer - controls weapon p90 price. generated |
| 1559 | mp_weapon_scout_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 2750 | integer | Multiplayer - controls weapon scout price. generated |
| 1560 | mp_weapon_sg550_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 4200 | integer | Multiplayer - controls weapon sg550 price. generated |
| 1561 | mp_weapon_sg552_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 3500 | integer | Multiplayer - controls weapon sg552 price. generated |
| 1562 | mp_weapon_tmp_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 1250 | integer | Multiplayer - controls weapon tmp price. generated |
| 1563 | mp_weapon_ump45_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 1700 | integer | Multiplayer - controls weapon ump45 price. generated |
| 1564 | mp_weapon_usp_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 500 | integer | Multiplayer - controls weapon usp price. generated |
| 1565 | mp_weapon_xm1014_price srv cl FCVAR_PRINTABLEONLY FCVAR_UNLOGGED FCVAR_REPLICATED | 3000 | integer | Multiplayer - controls weapon xm1014 price. generated |
| 1566 | mp_weaponstay srv FCVAR_NOTIFY | 0 | integer | Multiplayer - controls weaponstay. generated |
| 1567 | mp_winlimit srv cl FCVAR_NOTIFY FCVAR_REPLICATED | 0 | min 0 | Max score one team can reach before server changes maps |
| 1568 | multiplayerendgame srv FCVAR_CHEAT | Command | none | Take all of the connected clients and take them to the end game state. |
| 1569 | multvar eng FCVAR_DONTRECORD | Command | none | Multiply specified convar value. |
| 1570 | music_bank_max_duration srv FCVAR_NONE | 900 | integer | how long it lasts for bank max. generated |
| 1571 | music_bank_min_duration srv FCVAR_NONE | 900 | integer | how long it lasts for bank min. generated |
| 1572 | music_calm_min_interval srv FCVAR_CHEAT | 45 | none | Minimum time between DisturbingAtmosphere performances |
| 1573 | music_dynamic_action_decay srv FCVAR_CHEAT | 10 | none | none |
| 1574 | music_dynamic_ambient_decay srv FCVAR_CHEAT | 7 | none | none |
| 1575 | music_dynamic_ambient_in_max srv FCVAR_CHEAT | .8 | number (float) | the maximum value for dynamic ambient in. generated |
| 1576 | music_dynamic_ambient_in_min srv FCVAR_CHEAT | .5 | number (float) | the minimum value for dynamic ambient in. generated |
| 1577 | music_dynamic_ambient_out_max srv FCVAR_CHEAT | 1.0 | number (float) | the maximum value for dynamic ambient out. generated |
| 1578 | music_dynamic_ambient_out_min srv FCVAR_CHEAT | 0.0 | number (float) | the minimum value for dynamic ambient out. generated |
| 1579 | music_dynamic_ambient_vol_min_alert srv FCVAR_CHEAT | 0.4 | none | none |
| 1580 | music_dynamic_attack_CI_close_decay srv FCVAR_CHEAT | .2 | none | none |
| 1581 | music_dynamic_attack_CI_close_distmax srv FCVAR_CHEAT | 600 | none | none |
| 1582 | music_dynamic_attack_CI_distmax srv FCVAR_CHEAT | 2400 | none | none |
| 1583 | music_dynamic_attack_CI_near_decay srv FCVAR_CHEAT | .2 | none | none |
| 1584 | music_dynamic_attack_CI_near_distmax srv FCVAR_CHEAT | 300 | none | none |
| 1585 | music_dynamic_attack_CI_num srv FCVAR_CHEAT | 30 | none | none |
| 1586 | music_dynamic_attack_CI_veryclose_decay srv FCVAR_CHEAT | .2 | none | none |
| 1587 | music_dynamic_attack_CI_veryclose_distmax srv FCVAR_CHEAT | 94 | none | none |
| 1588 | music_dynamic_calm_decay srv FCVAR_CHEAT | 15 | none | none |
| 1589 | music_dynamic_CI_sight_decay srv FCVAR_CHEAT | 8 | none | none |
| 1590 | music_dynamic_damage_decay srv FCVAR_CHEAT | 10.0 | none | none |
| 1591 | music_dynamic_damage_duck_damage_max srv FCVAR_CHEAT | 1.0 | number (float) | the maximum value for dynamic damage duck damage. generated |
| 1592 | music_dynamic_damage_duck_damage_min srv FCVAR_CHEAT | 0.5 | number (float) | the minimum value for dynamic damage duck damage. generated |
| 1593 | music_dynamic_damage_duck_max srv FCVAR_CHEAT | 0.37 | number (float) | the maximum value for dynamic damage duck. generated |
| 1594 | music_dynamic_damage_duck_min srv FCVAR_CHEAT | 0.0 | number (float) | the minimum value for dynamic damage duck. generated |
| 1595 | music_dynamic_damage_increment srv FCVAR_CHEAT | .1 | none | none |
| 1596 | music_dynamic_debug srv FCVAR_CHEAT | 0 | none | Draw parameter meters |
| 1597 | music_dynamic_dodamage_decay srv FCVAR_CHEAT | 4 | none | none |
| 1598 | music_dynamic_dodamage_increment srv FCVAR_CHEAT | .02 | none | none |
| 1599 | music_dynamic_gunfire_decay srv FCVAR_CHEAT | 1 | none | none |
| 1600 | music_dynamic_gunfire_increment srv FCVAR_CHEAT | .4 | none | none |
| 1601 | music_dynamic_gunfireslow_decay srv FCVAR_CHEAT | 3 | none | none |
| 1602 | music_dynamic_gunfireslow_increment srv FCVAR_CHEAT | .3 | none | none |
| 1603 | music_dynamic_mob_action_close_max srv FCVAR_CHEAT | 0.42 | number (float) | the maximum value for dynamic mob action close. generated |
| 1604 | music_dynamic_mob_action_close_min srv FCVAR_CHEAT | 0.0 | number (float) | the minimum value for dynamic mob action close. generated |
| 1605 | music_dynamic_mob_action_decay srv FCVAR_CHEAT | 15 | none | none |
| 1606 | music_dynamic_mob_action_increment srv FCVAR_CHEAT | .1 | none | none |
| 1607 | music_dynamic_mob_action_max srv FCVAR_CHEAT | 1.0 | number (float) | the maximum value for dynamic mob action. generated |
| 1608 | music_dynamic_mob_action_min srv FCVAR_CHEAT | 0.0 | number (float) | the minimum value for dynamic mob action. generated |
| 1609 | music_dynamic_mob_choir_BPM srv FCVAR_CHEAT | 90 | none | none |
| 1610 | music_dynamic_mob_choir_interval_beats srv FCVAR_CHEAT | 16 | none | none |
| 1611 | music_dynamic_mob_choir_interval_randmultmax srv FCVAR_CHEAT | 3 | none | none |
| 1612 | music_dynamic_mob_damage_max srv FCVAR_CHEAT | 1.0 | number (float) | the maximum value for dynamic mob damage. generated |
| 1613 | music_dynamic_mob_damage_min srv FCVAR_CHEAT | 0.6 | number (float) | the minimum value for dynamic mob damage. generated |
| 1614 | music_dynamic_mob_decay srv FCVAR_CHEAT | 15 | none | none |
| 1615 | music_dynamic_mob_increment srv FCVAR_CHEAT | .1 | none | none |
| 1616 | music_dynamic_mob_large srv FCVAR_CHEAT | 49 | none | Spawning a large mob |
| 1617 | music_dynamic_mob_max srv FCVAR_CHEAT | 1.0 | number (float) | the maximum value for dynamic mob. generated |
| 1618 | music_dynamic_mob_med srv FCVAR_CHEAT | 29 | none | Spawning a med mob |
| 1619 | music_dynamic_mob_min srv FCVAR_CHEAT | 0.5 | number (float) | the minimum value for dynamic mob. generated |
| 1620 | music_dynamic_mob_small srv FCVAR_CHEAT | 20 | none | Spawning a small mob |
| 1621 | music_dynamic_on srv FCVAR_CHEAT | 1 | none | none |
| 1622 | music_dynamic_play cl FCVAR_NONE | Command | Optional: <cue_name> (name of the music cue to play; empty string plays silence). | Plays a dynamic music cue by name on the local player's music system at the default volume. generated |
| 1623 | music_dynamic_PZ_BPM srv FCVAR_CHEAT | 80 | none | none |
| 1624 | music_dynamic_PZ_interval_randmultmax srv FCVAR_CHEAT | 5 | none | none |
| 1625 | music_dynamic_scavenge_beat srv FCVAR_CHEAT | 1 | none | play beat music during scavenge mode |
| 1626 | music_dynamic_SI_close_distmax srv FCVAR_CHEAT | 1200 | none | none |
| 1627 | music_dynamic_SI_far_distmin srv FCVAR_CHEAT | 1800 | none | none |
| 1628 | music_dynamic_SI_inrange_distmax srv FCVAR_CHEAT | 2400 | none | none |
| 1629 | music_dynamic_solosuccess_damagemin srv FCVAR_CHEAT | .3 | none | none |
| 1630 | music_dynamic_solosuccess_decay srv FCVAR_CHEAT | 4 | none | none |
| 1631 | music_dynamic_solosuccess_increment srv FCVAR_CHEAT | 1.0 | none | none |
| 1632 | music_dynamic_specials_interval_beats srv FCVAR_CHEAT | 5 | none | none |
| 1633 | music_dynamic_stop_playing cl FCVAR_NONE | Command | Optional: <cue_name> (name of the cue to stop; empty string targets the default slot). | Stops a currently playing dynamic music cue by name on the local player's music system. generated |
| 1634 | music_dynamic_threat_decay srv FCVAR_CHEAT | 6 | none | none |
| 1635 | music_dynamic_update_interval srv FCVAR_CHEAT | .1 | none | interval between music status/action update |
| 1636 | music_dynamic_witch_alert_interval srv FCVAR_CHEAT | 37 | integer | the interval between occurrences for dynamic witch alert. generated |
| 1637 | music_dynamic_witch_near_max srv FCVAR_CHEAT | 1800 | integer | the maximum value for dynamic witch near. generated |
| 1638 | music_dynamic_witch_near_min srv FCVAR_CHEAT | 360 | integer | the minimum value for dynamic witch near. generated |
| 1639 | music_intensity_override srv cl FCVAR_REPLICATED FCVAR_CHEAT | -1 | none | Overrides the player's music intensity track for testing |
| 1640 | music_intensity_threshold srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.3 | number (float) | the threshold for intensity. generated |
| 1641 | music_large_area_reveal_repeat_threshold srv FCVAR_CHEAT | 60 | none | The minimum time in seconds between performances of this music |
| 1642 | music_large_area_reveal_threshold srv FCVAR_CHEAT | 500000 | none | How much new area must be revealed to trigger the reveal music |
| 1643 | music_manager srv FCVAR_CHEAT | 1 | none | Using the new music manager system. |
| 1644 | music_master_debug cl FCVAR_CHEAT | 0 | 0 or 1 | toggles music master (1 = on, 0 = off). generated |
| 1645 | music_master_latency_report cl FCVAR_NONE | 0 | none | none |
| 1646 | music_master_spew cl FCVAR_NONE | 0 | none | none |
| 1647 | music_master_tag_threshold cl FCVAR_CHEAT | 0.0 | number (float) | the threshold for master tag. generated |
| 1648 | music_min_pending_threat_time srv FCVAR_CHEAT | 10 | none | Minimum time until the next mob or boss. Used when deciding to play MomentOfSilence |
| 1649 | music_min_safe_time srv FCVAR_CHEAT | 3 | none | Minimum time that we haven't seen a threat or been injured. Used when deciding to play MomentOfSilence |
| 1650 | music_moment_of_silence_repeat_interval srv FCVAR_CHEAT | 600 | none | Minimum time between successive MomentOfSilence performances |
| 1651 | music_moment_of_silence_start_delay srv FCVAR_CHEAT | 60 | none | Minimum time before we can play a MomentOfSilence after leaving a Checkpoint |
| 1652 | music_print cl FCVAR_NONE | Command | none | client |
| 1653 | muzzleflash_light cl FCVAR_ARCHIVE | 1 | none | none |
| 1654 | name eng FCVAR_ARCHIVE FCVAR_USERINFO FCVAR_PRINTABLEONLY FCVAR_SS FCVAR_SERVER_CAN_EXECUTE | unnamed | none | Current user name |
| 1655 | nav_add_to_selected_set srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Add current area to the selected set. |
| 1656 | nav_add_to_selected_set_by_id srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Add specified area id to the selected set. |
| 1657 | nav_analyze srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Re-analyze the current Navigation Mesh and save it to disk. |
| 1658 | nav_analyze_scripted srv FCVAR_GAMEDLL FCVAR_HIDDEN FCVAR_CHEAT | Command | none | commandline hook to run a nav_analyze and then quit. |
| 1659 | nav_area_bgcolor srv FCVAR_CHEAT | 0 0 0 30 | none | RGBA color to draw as the background color for nav areas while editing. |
| 1660 | nav_area_max_size srv FCVAR_CHEAT | 50 | none | Max area size created in nav generation |
| 1661 | nav_auto_build_area srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Build out high-precision areas around the edit cursor and create them. |
| 1662 | nav_avoid srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Toggles the 'avoid this area when possible' flag used by the AI system. |
| 1663 | nav_begin_area srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Defines a corner of a new Area or Ladder. To complete the Area or Ladder, drag the opposite corner to the desired location and issue a 'nav_end_area' command. |
| 1664 | nav_begin_deselecting srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Start continuously removing from the selected set. |
| 1665 | nav_begin_drag_deselecting srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Start dragging a selection area. |
| 1666 | nav_begin_drag_selecting srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Start dragging a selection area. |
| 1667 | nav_begin_selecting srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Start continuously adding to the selected set. |
| 1668 | nav_begin_shift_xy srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Begin shifting the Selected Set. |
| 1669 | nav_blockers_can_affect_flow srv FCVAR_CHEAT | 1 | integer | Navigation mesh - controls blockers can affect flow. generated |
| 1670 | nav_build_ladder srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Attempts to build a nav ladder on the climbable surface under the cursor. |
| 1671 | nav_check_file_consistency srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Scans the maps directory and reports any missing/out-of-date navigation files. |
| 1672 | nav_check_floor srv FCVAR_GAMEDLL | Command | none | Updates the blocked/unblocked status for every nav area. |
| 1673 | nav_check_stairs srv FCVAR_NONE | Command | none | Update the nav mesh STAIRS attribute |
| 1674 | nav_chop_selected srv FCVAR_CHEAT | Command | none | Chops all selected areas into their component 1x1 areas |
| 1675 | nav_clear_attribute srv FCVAR_CHEAT | Command | none | Remove given nav attribute from all areas in the selected set. |
| 1676 | nav_clear_selected_set srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Clear the selected set. |
| 1677 | nav_clear_walkable_marks srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Erase any previously placed walkable positions. |
| 1678 | nav_compress_id srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Re-orders area and ladder ID's so they are continuous. |
| 1679 | nav_connect srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | To connect two Areas, mark the first Area, highlight the second Area, then invoke the connect command. Note that this creates a ONE-WAY connection from the first to the second Area. To make a two-way connection, also connect the second area to the first. |
| 1680 | nav_coplanar_slope_limit srv FCVAR_CHEAT | 0.99 | number (float) | Navigation mesh - the limit for coplanar slope. generated |
| 1681 | nav_coplanar_slope_limit_displacement srv FCVAR_CHEAT | 0.7 | number (float) | Navigation mesh - controls coplanar slope limit displacement. generated |
| 1682 | nav_corner_adjust_adjacent srv FCVAR_CHEAT | 18 | none | radius used to raise/lower corners in nearby areas when raising/lowering corners. |
| 1683 | nav_corner_lower srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Lower the selected corner of the currently marked Area. |
| 1684 | nav_corner_place_on_ground srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Places the selected corner of the currently marked Area on the ground. |
| 1685 | nav_corner_raise srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Raise the selected corner of the currently marked Area. |
| 1686 | nav_corner_select srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Select a corner of the currently marked Area. Use multiple times to access all four corners. |
| 1687 | nav_create_area_at_feet srv FCVAR_CHEAT | 0 | none | Anchor nav_begin_area Z to editing player's feet |
| 1688 | nav_create_place_on_ground srv FCVAR_CHEAT | 0 | none | If true, nav areas will be placed flush with the ground when created by hand. |
| 1689 | nav_crouch srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Toggles the 'must crouch in this area' flag used by the AI system. |
| 1690 | nav_debug_blocked srv FCVAR_CHEAT | 0 | 0 or 1 | Navigation mesh - toggles blocked (1 = on, 0 = off). generated |
| 1691 | nav_debug_finale_area srv FCVAR_CHEAT | 0 | none | Show extents of finale area and selected finale center |
| 1692 | nav_delete srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Deletes the currently highlighted Area. |
| 1693 | nav_delete_marked srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Deletes the currently marked Area (if any). |
| 1694 | nav_disconnect srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | To disconnect two Areas, mark an Area, highlight a second Area, then invoke the disconnect command. This will remove all connections between the two Areas. |
| 1695 | nav_displacement_test srv FCVAR_CHEAT | 10000 | none | Checks for nodes embedded in displacements (useful for in-development maps) |
| 1696 | nav_dont_hide srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Toggles the 'area is not suitable for hiding spots' flag used by the AI system. |
| 1697 | nav_drag_selection_volume_zmax_offset srv FCVAR_REPLICATED | 32 | none | The offset of the nav drag volume top from center |
| 1698 | nav_drag_selection_volume_zmin_offset srv FCVAR_REPLICATED | 32 | none | The offset of the nav drag volume bottom from center |
| 1699 | nav_draw_limit srv FCVAR_CHEAT | 500 | none | The maximum number of areas to draw in edit mode |
| 1700 | nav_edit srv FCVAR_GAMEDLL FCVAR_CHEAT | 0 | none | Set to one to interactively edit the Navigation Mesh. Set to zero to leave edit mode. |
| 1701 | nav_end_area srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Defines the second corner of a new Area or Ladder and creates it. |
| 1702 | nav_end_deselecting srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Stop continuously removing from the selected set. |
| 1703 | nav_end_drag_deselecting srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Stop dragging a selection area. |
| 1704 | nav_end_drag_selecting srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Stop dragging a selection area. |
| 1705 | nav_end_selecting srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Stop continuously adding to the selected set. |
| 1706 | nav_end_shift_xy srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Finish shifting the Selected Set. |
| 1707 | nav_fix_playerclips srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Fixup nodes marked with NAV_PLAYERCLIP. |
| 1708 | nav_flood_select srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Selects the current Area and all Areas connected to it, recursively. To clear a selection, use this command again. |
| 1709 | nav_flood_select_tolerance srv FCVAR_CHEAT | 0 | none | Allowable z distance of selectable areas from the start area. |
| 1710 | nav_flow_max_survivor_climb_height srv FCVAR_CHEAT | 66 | none | Maximum Survivor climb-up height used during flow computation |
| 1711 | nav_flow_max_survivor_drop_height srv FCVAR_CHEAT | 240 | none | Maximum Survivor drop-down height used during flow computation |
| 1712 | nav_fog_edit srv FCVAR_CHEAT | 0 | integer | Navigation mesh - controls fog edit. generated |
| 1713 | nav_fog_mark srv FCVAR_CHEAT | Command | none | Sets fog value for selected areas. |
| 1714 | nav_fog_pick srv FCVAR_CHEAT | Command | none | Sets fog value for selected areas. |
| 1715 | nav_fog_set srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | If used without arguments, all available Fog values will be listed. If a Fog argument is given, the current Fog is set. |
| 1716 | nav_gen_cliffs_approx srv FCVAR_CHEAT | Command | none | Mark cliff areas, post-processing approximation |
| 1717 | nav_generate srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Generate a Navigation Mesh for the current map and save it to disk. |
| 1718 | nav_generate_fencetops srv FCVAR_CHEAT | 1 | none | Autogenerate nav areas on fence and obstacle tops |
| 1719 | nav_generate_fixup_jump_areas srv FCVAR_CHEAT | 1 | none | Convert obsolete jump areas into 2-way connections |
| 1720 | nav_generate_incremental srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Generate a Navigation Mesh for the current map and save it to disk. |
| 1721 | nav_generate_incremental_range srv FCVAR_CHEAT | 2000 | integer | Navigation mesh - the effective range for generate incremental. generated |
| 1722 | nav_generate_incremental_tolerance srv FCVAR_CHEAT | 0 | none | Z tolerance for adding new nav areas. |
| 1723 | nav_jump srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Toggles the 'traverse this area by jumping' flag used by the AI system. |
| 1724 | nav_ladder_flip srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Flips the selected ladder's direction. |
| 1725 | nav_load srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Loads the Navigation Mesh for the current map. |
| 1726 | nav_lower_drag_volume_max srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Lower the top of the drag select volume. |
| 1727 | nav_lower_drag_volume_min srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Lower the bottom of the drag select volume. |
| 1728 | nav_lying_down_percent srv FCVAR_CHEAT | 50 | none | Chance that wandering infected will be lying down in a SPAWN_LYINGDOWN area. |
| 1729 | nav_make_sniper_spots srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Chops the marked area into disconnected sub-areas suitable for sniper spots. |
| 1730 | nav_mark srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Marks the Area or Ladder under the cursor for manipulation by subsequent editing commands. |
| 1731 | nav_mark_attribute srv FCVAR_CHEAT | Command | none | Set nav attribute for all areas in the selected set. |
| 1732 | nav_mark_unnamed srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Mark an Area with no Place name. Useful for finding stray areas missed when Place Painting. |
| 1733 | nav_mark_walkable srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Mark the current location as a walkable position. These positions are used as seed locations when sampling the map to generate a Navigation Mesh. |
| 1734 | nav_max_auto_area_size srv FCVAR_CHEAT | 16384 | none | Max size in x/y of any auto-generated nav area |
| 1735 | nav_max_view_distance srv FCVAR_CHEAT | 0 | none | Maximum range for precomputed nav mesh visibility (0 = default 1500 units) |
| 1736 | nav_max_vis_delta_list_length srv FCVAR_CHEAT | 64 | integer | Navigation mesh - controls max vis delta list length. generated |
| 1737 | nav_merge srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | To merge two Areas into one, mark the first Area, highlight the second by pointing your cursor at it, and invoke the merge command. |
| 1738 | nav_merge_mesh srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Merges a saved selected set into the current mesh. |
| 1739 | nav_no_hostages srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Toggles the 'hostages cannot use this area' flag used by the AI system. |
| 1740 | nav_no_jump srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Toggles the 'dont jump in this area' flag used by the AI system. |
| 1741 | nav_obscure_range srv FCVAR_CHEAT | 400 | integer | Navigation mesh - the effective range for obscure. generated |
| 1742 | nav_place_floodfill srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Sets the Place of the Area under the cursor to the curent Place, and 'flood-fills' the Place to all adjacent Areas. Flood-filling stops when it hits an Area with the same Place, or a different Place than that of the initial Area. |
| 1743 | nav_place_list srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Lists all place names used in the map. |
| 1744 | nav_place_pick srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Sets the current Place to the Place of the Area under the cursor. |
| 1745 | nav_place_replace srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Replaces all instances of the first place with the second place. |
| 1746 | nav_place_set srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Sets the Place of all selected areas to the current Place. |
| 1747 | nav_potentially_visible_dot_tolerance srv FCVAR_CHEAT | 0.98 | number (float) | Navigation mesh - controls potentially visible dot tolerance. generated |
| 1748 | nav_precise srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Toggles the 'dont avoid obstacles' flag used by the AI system. |
| 1749 | nav_print_visibility_info srv FCVAR_CHEAT | Command | none | Dumps some visibility-related data to the console. |
| 1750 | nav_print_visible_set_counts srv FCVAR_CHEAT | Command | none | Outputs the sizes of the visible sets |
| 1751 | nav_quicksave srv FCVAR_GAMEDLL FCVAR_CHEAT | 1 | none | Set to one to skip the time consuming phases of the analysis. Useful for data collection and testing. |
| 1752 | nav_raise_drag_volume_max srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Raise the top of the drag select volume. |
| 1753 | nav_raise_drag_volume_min srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Raise the bottom of the drag select volume. |
| 1754 | nav_recall_selected_set srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Re-selects the stored selected set. |
| 1755 | nav_recompute_flow srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Recomputes flow distance |
| 1756 | nav_recompute_flow_optimization srv FCVAR_CHEAT | 1 | integer | Navigation mesh - controls recompute flow optimization. generated |
| 1757 | nav_remove_from_selected_set srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Remove current area from the selected set. |
| 1758 | nav_remove_jump_areas srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Removes legacy jump areas, replacing them with connections. |
| 1759 | nav_run srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Toggles the 'traverse this area by running' flag used by the AI system. |
| 1760 | nav_save srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Saves the current Navigation Mesh to disk. |
| 1761 | nav_save_history srv FCVAR_NONE | 10 | none | Keep this many backup copies of nav files. |
| 1762 | nav_save_selected srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Writes the selected set to disk for merging into another mesh via nav_merge_mesh. |
| 1763 | nav_select_blocked_areas srv FCVAR_CHEAT | Command | none | Adds all blocked areas to the selected set |
| 1764 | nav_select_completely_visible srv FCVAR_CHEAT | Command | none | Selects all areas completely visible to the selected area. |
| 1765 | nav_select_damaging_areas srv FCVAR_CHEAT | Command | none | Adds all damaging areas to the selected set |
| 1766 | nav_select_half_space srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Selects any areas that intersect the given half-space. |
| 1767 | nav_select_invalid_areas srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Adds all invalid areas to the Selected Set. |
| 1768 | nav_select_obstructed_areas srv FCVAR_CHEAT | Command | none | Adds all obstructed areas to the selected set |
| 1769 | nav_select_overlapping srv FCVAR_GAMEDLL | Command | none | Selects nav areas that are overlapping others. |
| 1770 | nav_select_partially_visible srv FCVAR_CHEAT | Command | none | Selects all areas at least partially visible to the selected area. |
| 1771 | nav_select_radius srv FCVAR_CHEAT | Command | none | Adds all areas in a radius to the selection set |
| 1772 | nav_select_stairs srv FCVAR_CHEAT | Command | none | Adds all stairway areas to the selected set |
| 1773 | nav_select_threat srv FCVAR_CHEAT | Command | none | Selects all threat areas |
| 1774 | nav_select_view_distance srv FCVAR_CHEAT | Command | none | Selects all areas within nav_max_view_distance. |
| 1775 | nav_select_visible_set_size srv FCVAR_CHEAT | Command | none | Selects all areas with visible sets this size or greater. |
| 1776 | nav_selected_set_border_color srv FCVAR_CHEAT | 100 100 0 255 | none | Color used to draw the selected set borders while editing. |
| 1777 | nav_selected_set_color srv FCVAR_CHEAT | 255 255 200 96 | none | Color used to draw the selected set background while editing. |
| 1778 | nav_set_place_mode srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Sets the editor into or out of Place mode. Place mode allows labelling of Area with Place names. |
| 1779 | nav_shift srv FCVAR_CHEAT | Command | none | Shifts the selected areas by the specified amount |
| 1780 | nav_show_approach_points srv FCVAR_GAMEDLL FCVAR_CHEAT | 0 | none | Show Approach Points in the Navigation Mesh. |
| 1781 | nav_show_area_info srv FCVAR_ARCHIVE FCVAR_CHEAT | 0.5 | none | Duration in seconds to show nav area ID and attributes while editing. (-1 = never hide) |
| 1782 | nav_show_compass srv FCVAR_CHEAT | 0 | 0 or 1 | Navigation mesh - toggles compass (1 = on, 0 = off). generated |
| 1783 | nav_show_connectionblockers srv FCVAR_CHEAT | 0 | none | Debug: Show connection blocker models. |
| 1784 | nav_show_danger srv FCVAR_GAMEDLL FCVAR_CHEAT | 0 | none | Show current 'danger' levels. |
| 1785 | nav_show_ladder_bounds srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Draws the bounding boxes of all func_ladders in the map. |
| 1786 | nav_show_light_intensity srv FCVAR_CHEAT | 0 | 0 or 1 | Navigation mesh - toggles light intensity (1 = on, 0 = off). generated |
| 1787 | nav_show_node_grid srv FCVAR_CHEAT | 0 | 0 or 1 | Navigation mesh - toggles node grid (1 = on, 0 = off). generated |
| 1788 | nav_show_node_id srv FCVAR_CHEAT | 0 | 0 or 1 | Navigation mesh - toggles node id (1 = on, 0 = off). generated |
| 1789 | nav_show_nodes srv FCVAR_CHEAT | 0 | 0 or 1 | Navigation mesh - toggles nodes (1 = on, 0 = off). generated |
| 1790 | nav_show_player_area srv FCVAR_CHEAT | 0 | none | Draws the last known area for the given entindex |
| 1791 | nav_show_player_counts srv FCVAR_GAMEDLL FCVAR_CHEAT | 0 | none | Show current player counts in each area. |
| 1792 | nav_simplify_selected srv FCVAR_CHEAT | Command | none | Chops all selected areas into their component 1x1 areas and re-merges them together into larger areas |
| 1793 | nav_slope_limit srv FCVAR_CHEAT | 0.7 | none | The ground unit normal's Z component must be greater than this for nav areas to be generated. |
| 1794 | nav_slope_tolerance srv FCVAR_CHEAT | 0.1 | none | The ground unit normal's Z component must be this close to the nav area's Z component to be generated. |
| 1795 | nav_snap_to_grid srv FCVAR_CHEAT | 0 | none | Snap to the nav generation grid when creating new nav areas |
| 1796 | nav_solid_props srv FCVAR_CHEAT | 0 | none | Make props solid to nav generation/editing |
| 1797 | nav_splice srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | To splice, mark an area, highlight a second area, then invoke the splice command to create a new, connected area between them. |
| 1798 | nav_split srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | To split an Area into two, align the split line using your cursor and invoke the split command. |
| 1799 | nav_split_place_on_ground srv FCVAR_CHEAT | 0 | none | If true, nav areas will be placed flush with the ground when split. |
| 1800 | nav_stand srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Toggles the 'stand while hiding' flag used by the AI system. |
| 1801 | nav_stop srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Toggles the 'must stop when entering this area' flag used by the AI system. |
| 1802 | nav_store_selected_set srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Stores the current selected set for later retrieval. |
| 1803 | nav_strip srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Strips all Hiding Spots, Approach Points, and Encounter Spots from the current Area. |
| 1804 | nav_subdivide srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Subdivides all selected areas. |
| 1805 | nav_test_node srv FCVAR_CHEAT | 0 | integer | Navigation mesh - controls test node. generated |
| 1806 | nav_test_node_crouch srv FCVAR_CHEAT | 0 | integer | Navigation mesh - controls test node crouch. generated |
| 1807 | nav_test_node_crouch_dir srv FCVAR_CHEAT | 4 | integer | Navigation mesh - controls test node crouch dir. generated |
| 1808 | nav_test_stairs srv FCVAR_CHEAT | Command | none | Test the selected set for being on stairs |
| 1809 | nav_test_visibility srv FCVAR_CHEAT | Command | none | Tests visibility from the selected area to the one under the cursor. |
| 1810 | nav_toggle_deselecting srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Start or stop continuously removing from the selected set. |
| 1811 | nav_toggle_in_selected_set srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Remove current area from the selected set. |
| 1812 | nav_toggle_place_mode srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Toggle the editor into and out of Place mode. Place mode allows labelling of Area with Place names. |
| 1813 | nav_toggle_place_painting srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Toggles Place Painting mode. When Place Painting, pointing at an Area will 'paint' it with the current Place. |
| 1814 | nav_toggle_selected_set srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Toggles all areas into/out of the selected set. |
| 1815 | nav_toggle_selecting srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Start or stop continuously adding to the selected set. |
| 1816 | nav_transient srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Toggles the 'area is transient and may become blocked' flag used by the AI system. |
| 1817 | nav_trouble_report srv FCVAR_CHEAT | Command | none | Selects areas that may be breaking the map checklist for inspection |
| 1818 | nav_trouble_report_corner_to_corner srv FCVAR_CHEAT | Command | none | Selects areas that can break game mechanics |
| 1819 | nav_trouble_report_invalid srv FCVAR_CHEAT | Command | none | Selects areas that can break game mechanics |
| 1820 | nav_trouble_report_suggestions srv FCVAR_CHEAT | Command | none | Selects areas that do not have a population set, only if any area has a population |
| 1821 | nav_trouble_test_area srv FCVAR_CHEAT | 0 | none | If nonzero, tests will be run against this areaID only |
| 1822 | nav_trouble_test_debug_duration srv FCVAR_CHEAT | 10 | integer | Navigation mesh - how long it lasts for trouble test debug. generated |
| 1823 | nav_trouble_walkable_backtrace srv FCVAR_CHEAT | 0 | integer | Navigation mesh - controls trouble walkable backtrace. generated |
| 1824 | nav_unmark srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Clears the marked Area or Ladder. |
| 1825 | nav_update_blocked srv FCVAR_GAMEDLL | Command | none | Updates the blocked/unblocked status for every nav area. |
| 1826 | nav_update_lighting srv FCVAR_CHEAT | Command | none | Recomputes lighting values |
| 1827 | nav_update_visibility_on_edit srv FCVAR_CHEAT | 0 | none | If nonzero editing the mesh will incrementally recompue visibility |
| 1828 | nav_use_place srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | If used without arguments, all available Places will be listed. If a Place argument is given, the current Place is set. |
| 1829 | nav_walk srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Toggles the 'traverse this area by walking' flag used by the AI system. |
| 1830 | nav_warp_to_mark srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Warps the player to the marked area. |
| 1831 | nav_world_center srv FCVAR_CHEAT | Command | none | Centers the nav mesh in the world |
| 1832 | nb_acceleration srv FCVAR_CHEAT | 500 | integer | Navigation/AI bots - controls acceleration. generated |
| 1833 | nb_allow_avoiding srv FCVAR_CHEAT | 1 | 0 or 1 | Navigation/AI bots - toggles avoiding (1 = on, 0 = off). generated |
| 1834 | nb_allow_climbing srv FCVAR_CHEAT | 1 | 0 or 1 | Navigation/AI bots - toggles climbing (1 = on, 0 = off). generated |
| 1835 | nb_allow_gap_jumping srv FCVAR_CHEAT | 1 | 0 or 1 | Navigation/AI bots - toggles gap jumping (1 = on, 0 = off). generated |
| 1836 | nb_assault srv FCVAR_CHEAT | Command | none | Tell all NextBots to assault |
| 1837 | nb_avoid srv FCVAR_NONE | 2 | none | 0=no avoidance, 1=avoid nearest, 2=avoid all |
| 1838 | nb_avoid_interval srv FCVAR_NONE | 0.5 | none | Interval to update nearest for avoidance |
| 1839 | nb_blind srv FCVAR_CHEAT | 0 | none | Disable vision |
| 1840 | nb_chase_lead_time srv FCVAR_CHEAT | 2.0 | number (float) | Navigation/AI bots - the time for chase lead. generated |
| 1841 | nb_command srv FCVAR_CHEAT | Command | none | Sends a command string to all bots |
| 1842 | nb_debug srv FCVAR_CHEAT | Command | none | Debug NextBots. Categories are: BEHAVIOR, LOOK_AT, PATH, ANIMATION, LOCOMOTION, VISION, HEARING, EVENTS, ERRORS. |
| 1843 | nb_debug_climbing srv FCVAR_CHEAT | 0 | 0 or 1 | Navigation/AI bots - toggles climbing (1 = on, 0 = off). generated |
| 1844 | nb_debug_filter srv FCVAR_CHEAT | Command | none | Add items to the NextBot debug filter. Items can be entindexes or part of the indentifier of one or more bots. |
| 1845 | nb_debug_history srv FCVAR_RELEASE | 0 | none | If true, each bot keeps a history of debug output in memory |
| 1846 | nb_delete_all srv FCVAR_CHEAT | Command | none | Delete all non-player NextBot entities. |
| 1847 | nb_direct_chase_nav_check srv FCVAR_GAMEDLL FCVAR_CHEAT | 1 | none | Set to zero to stop bots that use the direct chase path follower from performing a 2D check through the nav to validate a direct chase. |
| 1848 | nb_dump_debug_history srv FCVAR_NONE | Command | none | Dumps debug history for the bot under the cursor to the blackbox |
| 1849 | nb_force_look_at srv FCVAR_CHEAT | Command | none | Force selected bot to look at the local player's position |
| 1850 | nb_friction_forward srv FCVAR_CHEAT | 0 | integer | Navigation/AI bots - controls friction forward. generated |
| 1851 | nb_friction_sideways srv FCVAR_CHEAT | 3 | integer | Navigation/AI bots - controls friction sideways. generated |
| 1852 | nb_goal_look_ahead_range srv FCVAR_CHEAT | 50 | integer | Navigation/AI bots - the effective range for goal look ahead. generated |
| 1853 | nb_gravity srv FCVAR_CHEAT | 1000 | integer | Navigation/AI bots - controls gravity. generated |
| 1854 | nb_head_aim_settle_duration srv FCVAR_CHEAT | 0.3 | number (float) | Navigation/AI bots - how long it lasts for head aim settle. generated |
| 1855 | nb_head_aim_steady_max_rate srv FCVAR_CHEAT | 100 | integer | Navigation/AI bots - the rate for head aim steady max. generated |
| 1856 | nb_ladder_align_range srv FCVAR_CHEAT | 50 | integer | Navigation/AI bots - the effective range for ladder align. generated |
| 1857 | nb_lean_forward_accel srv FCVAR_CHEAT | 100 | integer | Navigation/AI bots - controls lean forward accel. generated |
| 1858 | nb_lean_max_angle srv FCVAR_CHEAT | 30 | integer | Navigation/AI bots - controls lean max angle. generated |
| 1859 | nb_lean_rate srv FCVAR_CHEAT | 3 | integer | Navigation/AI bots - the rate for lean. generated |
| 1860 | nb_move_to_cursor srv FCVAR_CHEAT | Command | none | Tell all NextBots to move to the cursor position |
| 1861 | nb_move_to_position srv FCVAR_CHEAT | Command | none | Tell all NextBots to move to the specified absolute position |
| 1862 | nb_path_draw_inc srv FCVAR_CHEAT | 100 | integer | Navigation/AI bots - controls path draw inc. generated |
| 1863 | nb_path_segment_influence_radius srv FCVAR_CHEAT | 100 | integer | Navigation/AI bots - the effect radius for path segment influence. generated |
| 1864 | nb_player_crouch srv FCVAR_CHEAT | 0 | none | Force bots to crouch |
| 1865 | nb_player_move srv FCVAR_CHEAT | 1 | none | Prevents bots from moving |
| 1866 | nb_player_move_direct srv FCVAR_NONE | 0 | integer | Navigation/AI bots - controls player move direct. generated |
| 1867 | nb_player_stop srv FCVAR_CHEAT | 0 | none | Stop all NextBotPlayers from updating |
| 1868 | nb_player_walk srv FCVAR_CHEAT | 0 | none | Force bots to walk |
| 1869 | nb_rush srv FCVAR_CHEAT | Command | none | Causes all infected to rush the survivors. |
| 1870 | nb_saccade_speed srv FCVAR_CHEAT | 1000 | integer | Navigation/AI bots - movement speed for saccade. generated |
| 1871 | nb_saccade_time srv FCVAR_CHEAT | 0.1 | number (float) | Navigation/AI bots - the time for saccade. generated |
| 1872 | nb_select srv FCVAR_CHEAT | Command | none | Select the bot you are aiming at for further debug operations. |
| 1873 | nb_shadow_blobby_dist cl FCVAR_NONE | 400 | integer | Navigation/AI bots - controls shadow blobby dist. generated |
| 1874 | nb_shadow_cull_dist cl FCVAR_NONE | 1600 | integer | Navigation/AI bots - controls shadow cull dist. generated |
| 1875 | nb_speed_look_ahead_range srv FCVAR_CHEAT | 150 | integer | Navigation/AI bots - the effective range for speed look ahead. generated |
| 1876 | nb_stop srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | Stop all NextBots |
| 1877 | nb_stuck_dump_display srv FCVAR_CHEAT | Command | none | Given a bot stuck dump filename, display the stuck locations in the environment |
| 1878 | nb_stuck_dump_filter_entindex srv FCVAR_CHEAT | 0 | none | If nonzero, only display stuck data for entities with the given entindex |
| 1879 | nb_stuck_dump_filter_identifier srv FCVAR_CHEAT | 13973954 | none | Only display stuck data for entities whose identifier matches this substring |
| 1880 | nb_stuck_dump_filter_min_duration srv FCVAR_CHEAT | 0 | none | Only display stuck data for entities who were stuck longer than this duration |
| 1881 | nb_stuck_dump_filter_time_end srv FCVAR_CHEAT | 99999 | none | Do not display stuck data with a timestamp greater than this value |
| 1882 | nb_stuck_dump_filter_time_start srv FCVAR_CHEAT | 0 | none | Do not display stuck data with a timestamp less than this value |
| 1883 | nb_stuck_dump_show_details srv FCVAR_CHEAT | 0 | none | If nonzero, include more data in stuck display |
| 1884 | nb_stuck_dump_threshold srv FCVAR_RELEASE | -1 | none | If a bot is stuck equal to or longer than this value in seconds, dump debug data to console and logfile. -1 to disable |
| 1885 | nb_update_debug srv FCVAR_CHEAT | 0 | 0 or 1 | Navigation/AI bots - toggles update (1 = on, 0 = off). generated |
| 1886 | nb_update_framelimit srv FCVAR_CHEAT | 15 | integer | Navigation/AI bots - controls update framelimit. generated |
| 1887 | nb_update_frequency srv FCVAR_CHEAT | .1 | number (float) | Navigation/AI bots - controls update frequency. generated |
| 1888 | nb_update_maxslide srv FCVAR_CHEAT | 2 | integer | Navigation/AI bots - controls update maxslide. generated |
| 1889 | nb_vision_ignore_survivors srv FCVAR_CHEAT | 0 | integer | Navigation/AI bots - controls vision ignore survivors. generated |
| 1890 | nb_vision_notice_hidden_range srv FCVAR_CHEAT | 50 | integer | Navigation/AI bots - the effective range for vision notice hidden. generated |
| 1891 | nb_warp_selected_here srv FCVAR_CHEAT | Command | none | Teleport the selected bot to your cursor position |
| 1892 | nb_yaw_rate srv FCVAR_CHEAT | 250 | integer | Navigation/AI bots - the rate for yaw. generated |
| 1893 | net_allow_multicast mmds mm FCVAR_ARCHIVE FCVAR_RELEASE | 1 | 0 or 1 | Networking - toggles multicast (1 = on, 0 = off). generated |
| 1894 | net_allow_syslink mmds mm FCVAR_DEVELOPMENTONLY | 1 | 0 or 1 | Networking - toggles syslink (1 = on, 0 = off). generated |
| 1895 | net_blockmsg eng FCVAR_CHEAT | 0 | none | Discards incoming message: <0\|1\|name> |
| 1896 | net_chan_limit_disabled eng FCVAR_NONE | 0 | none | Disable netchannel processing limits |
| 1897 | net_chan_limit_in_debug_session eng FCVAR_NONE | 0 | none | Netchannel processing can be limited in debug session to test actual disconnects |
| 1898 | net_chan_limit_msec eng FCVAR_NONE | 0 | none | Netchannel processing is limited to so many milliseconds, abort connection if exceeding budget |
| 1899 | net_chan_stats_dump eng FCVAR_NONE | 0 | none | Netchannel statistics will dump in the logs upon request |
| 1900 | net_chan_stats_dump_top_msgs eng FCVAR_NONE | 5 | none | Netchannel statistics will dump so many top messages in each category |
| 1901 | net_chan_stats_lru eng FCVAR_NONE | 3 | none | Netchannel statistics LRU accumulation buffer size |
| 1902 | net_channels eng FCVAR_NONE | Command | none | Shows net channel info |
| 1903 | net_chokeloop eng FCVAR_DEVELOPMENTONLY | 0 | none | Apply bandwidth choke to loopback packets |
| 1904 | net_compresspackets eng FCVAR_DEVELOPMENTONLY | 1 | none | Use lz compression on game packets. |
| 1905 | net_compresspackets_minsize eng FCVAR_DEVELOPMENTONLY | 1000 | none | Don't bother compressing packets below this size. |
| 1906 | net_compressvoice eng FCVAR_NONE | 0 | none | Attempt to compress out of band voice payloads (360 only). |
| 1907 | net_drawslider eng FCVAR_NONE | 0 | none | Draw completion slider during signon |
| 1908 | net_droppackets eng FCVAR_CHEAT | 0 | none | Drops next n packets on client |
| 1909 | net_dumpeventstats eng FCVAR_NONE | Command | none | Dumps out a report of game event network usage |
| 1910 | net_dumptest eng FCVAR_NONE | 0 | integer | Networking - controls dumptest. generated |
| 1911 | net_fakejitter eng FCVAR_CHEAT | 0 | none | Jitter fakelag packet time |
| 1912 | net_fakelag eng FCVAR_CHEAT | 0 | none | Lag all incoming network data (including loopback) by this many milliseconds. |
| 1913 | net_fakeloss eng FCVAR_CHEAT | 0 | none | Simulate packet loss as a percentage (negative means drop 1/n packets) |
| 1914 | net_graph cl FCVAR_ARCHIVE | 0 | none | Draw the network usage graph, = 2 draws data on payload, = 3 draws payload legend. |
| 1915 | net_graphheight cl FCVAR_ARCHIVE | 64 | none | Height of netgraph panel |
| 1916 | net_graphmsecs cl FCVAR_ARCHIVE | 400 | none | The latency graph represents this many milliseconds. |
| 1917 | net_graphpos cl FCVAR_ARCHIVE | 1 | integer | Networking - controls graphpos. generated |
| 1918 | net_graphproportionalfont cl FCVAR_ARCHIVE | 1 | none | Determines whether netgraph font is proportional or not |
| 1919 | net_graphshowinterp cl FCVAR_ARCHIVE | 1 | none | Draw the interpolation graph. |
| 1920 | net_graphshowlatency cl FCVAR_ARCHIVE | 1 | none | Draw the ping/packet loss graph. |
| 1921 | net_graphsolid cl FCVAR_ARCHIVE | 1 | integer | Networking - controls graphsolid. generated |
| 1922 | net_graphtext cl FCVAR_ARCHIVE | 1 | none | Draw text fields |
| 1923 | net_maxcleartime eng FCVAR_NONE | 4.0 | none | Max # of seconds we can wait for next packets to be sent based on rate setting (0 == no limit). |
| 1924 | net_maxfilesize eng FCVAR_NONE | 16 | min 0, max 64 | Maximum allowed file size for uploading in MB |
| 1925 | net_maxfragments eng FCVAR_NONE | 1200 | min 256, max 1200 | Max fragment bytes per packet |
| 1926 | net_maxroutable eng FCVAR_ARCHIVE FCVAR_USERINFO | 1200 | min 576, max 1200 | Requested max packet size before packets are 'split'. |
| 1927 | net_megasnapshot eng FCVAR_NONE | 1 | integer | Networking - controls megasnapshot. generated |
| 1928 | net_minroutable eng FCVAR_DEVELOPMENTONLY | 16 | none | Forces larger payloads. |
| 1929 | net_paranoid eng FCVAR_NONE | 1 | integer | Networking - controls paranoid. generated |
| 1930 | net_public_adr eng FCVAR_NONE | 2914772 | none | For servers behind NAT/DHCP meant to be exposed to the public internet, this is the public facing ip address string: ("x.x.x.x" ) |
| 1931 | net_queue_trace eng FCVAR_ACCESSIBLE_FROM_THREADS | 0 | integer | Networking - controls queue trace. generated |
| 1932 | net_queued_packet_thread eng FCVAR_NONE | 1 | none | Use a high priority thread to send queued packets out instead of sending them each frame. |
| 1933 | net_reloadgameevents eng FCVAR_DEVELOPMENTONLY | Command | none | Reload the game events |
| 1934 | net_scale cl FCVAR_ARCHIVE | 5 | integer | Networking - a scaling multiplier. generated |
| 1935 | net_showdrop eng FCVAR_DEVELOPMENTONLY | 0 | none | Show dropped packets in console |
| 1936 | net_showeventlisteners eng FCVAR_NONE | 0 | none | Show listening addition/removals |
| 1937 | net_showevents eng FCVAR_NONE | 0 | none | Dump game events to console (1=client only, 2=all). |
| 1938 | net_showfragments eng FCVAR_NONE | 0 | none | Show netchannel fragments |
| 1939 | net_showmsg eng FCVAR_DEVELOPMENTONLY | 0 | none | Show incoming message: <0\|1\|name> |
| 1940 | net_showpeaks eng FCVAR_NONE | 0 | none | Show messages for large packets only: <size> |
| 1941 | net_showreliablesounds eng FCVAR_CHEAT | 0 | integer | Networking - controls showreliablesounds. generated |
| 1942 | net_showsplit_errors eng FCVAR_NONE | 1 | none | Show info about invalid packet split |
| 1943 | net_showsplits eng FCVAR_NONE | 0 | none | Show info about packet splits |
| 1944 | net_showtcp eng FCVAR_NONE | 0 | none | Dump TCP stream summary to console |
| 1945 | net_showudp eng FCVAR_NONE | 0 | none | Dump UDP packets summary to console |
| 1946 | net_showudp_remoteonly eng FCVAR_NONE | 0 | none | Dump non-loopback udp only |
| 1947 | net_showusercmd cl FCVAR_NONE | 0 | none | Show user command encoding |
| 1948 | net_showusermessages cl FCVAR_CHEAT | 0 | integer | Networking - controls showusermessages. generated |
| 1949 | net_splitpacket_maxrate eng FCVAR_NONE | 15000 | min 1000, max 30000 | Max bytes per second when queueing splitpacket chunks |
| 1950 | net_splitrate eng FCVAR_NONE | 1 | none | Number of fragments for a splitpacket that can be sent per frame |
| 1951 | net_start eng FCVAR_NONE | Command | none | Inits multiplayer network sockets |
| 1952 | net_status eng FCVAR_NONE | Command | none | Shows current network status |
| 1953 | net_steamcnx_status eng FCVAR_NONE | Command | none | Print status of steam connection sockets. |
| 1954 | net_usesocketsforloopback eng FCVAR_NONE | 0 | none | Use network sockets layer even for listen server local player's packets (multiplayer only). |
| 1955 | next eng FCVAR_CHEAT | 0 | none | Set to 1 to advance to next frame ( when singlestep == 1 ) |
| 1956 | next_scavenge_cluster srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | Command | none | spawn the next scavenge cluster |
| 1957 | next_weapon_timer cl FCVAR_ARCHIVE | 1.25 | min 0, max 5 | none |
| 1958 | nextlevel srv FCVAR_GAMEDLL FCVAR_NOTIFY | 13973954 | none | If set to a valid map name, will trigger a changelevel to the specified map at the end of the round |
| 1959 | noclip srv FCVAR_CHEAT | Command | none | Toggle. Player becomes non-solid and flies. Optional argument of 0 or 1 to force enable/disable |
| 1960 | noclip_fixup srv FCVAR_CHEAT | 1 | none | none |
| 1961 | notarget srv FCVAR_CHEAT | Command | none | Toggle. Player becomes hidden to NPCs. |
| 1962 | npc_height_adjust srv FCVAR_ARCHIVE | 1 | none | Enable test mode for ik height adjustment |
| 1963 | npc_vphysics srv FCVAR_NONE | 0 | none | none |
| 1964 | old_radiusdamage srv cl FCVAR_REPLICATED | 0.0 | none | none |
| 1965 | outtro_stats_done srv FCVAR_HIDDEN | Command | none | Fire an output when the outtro stats are finished |
| 1966 | overview_alpha cl FCVAR_ARCHIVE FCVAR_CLIENTCMD_CAN_EXECUTE | 1.0 | none | Overview map translucency. |
| 1967 | overview_health cl FCVAR_ARCHIVE FCVAR_CLIENTCMD_CAN_EXECUTE | 1 | none | Show player's health in map overview. |
| 1968 | overview_locked cl FCVAR_ARCHIVE FCVAR_CLIENTCMD_CAN_EXECUTE | 1 | none | Locks map angle, doesn't follow view angle. |
| 1969 | overview_mode cl FCVAR_NONE | Command | none | Sets overview map mode off,small,large: <0\|1\|2> |
| 1970 | overview_names cl FCVAR_ARCHIVE FCVAR_CLIENTCMD_CAN_EXECUTE | 1 | none | Show player's names in map overview. |
| 1971 | overview_tracks cl FCVAR_ARCHIVE FCVAR_CLIENTCMD_CAN_EXECUTE | 1 | none | Show player's tracks in map overview. |
| 1972 | overview_zoom cl FCVAR_NONE | Command | none | Sets overview map zoom: <zoom> [<time>] [rel] |
| 1973 | +posedebug cl FCVAR_CHEAT | Command | none | Turn on pose debugger or add ents to pose debugger UI |
| 1974 | -posedebug cl FCVAR_CHEAT | Command | none | Turn off pose debugger or hide ents from pose debugger UI |
| 1975 | pain_pills_decay_rate srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.27 | number (float) | the rate for pills decay. generated |
| 1976 | pain_pills_health_threshold srv cl FCVAR_REPLICATED FCVAR_CHEAT | 99 | none | Pills can't be used unless total health is less than this amount |
| 1977 | pain_pills_health_value srv cl FCVAR_REPLICATED FCVAR_CHEAT | 50 | none | none |
| 1978 | panel_test_title_safe cl FCVAR_CHEAT | 0 | none | Test vgui panel positioning with title safe indentation |
| 1979 | particle_sim_alt_cores cl FCVAR_NONE | 2 | none | none |
| 1980 | particle_simulateoverflow cl FCVAR_CHEAT | 0 | none | Used for stress-testing particle systems. Randomly denies creation of particles. |
| 1981 | particle_test_attach_attachment srv FCVAR_CHEAT | 0 | none | Attachment index for attachment mode |
| 1982 | particle_test_attach_mode srv FCVAR_CHEAT | follow_attachment | none | Possible Values: 'start_at_attachment', 'follow_attachment', 'start_at_origin', 'follow_origin' |
| 1983 | particle_test_file srv FCVAR_CHEAT | 13973954 | none | Name of the particle system to dynamically spawn |
| 1984 | particle_test_start srv FCVAR_CHEAT | Command | none | Dispatches the test particle system with the parameters specified in particle_test_file, particle_test_attach_mode and particle_test_attach_param on the entity the player is looking at. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| 1985 | particle_test_stop srv FCVAR_CHEAT | Command | none | Stops all particle systems on the selected entities. Arguments: {entity_name} / {class_name} / no argument picks what player is looking at |
| 1986 | password eng FCVAR_ARCHIVE FCVAR_DONTRECORD FCVAR_SERVER_CANNOT_QUERY | 2914772 | none | Current server access password |
| 1987 | path eng FCVAR_NONE | Command | none | Show the engine filesystem path. |
| 1988 | pause eng FCVAR_NONE | Command | none | Toggle the server pause state. |
| 1989 | perf_fire_bullet_firstpredictedonly srv cl FCVAR_REPLICATED | 1 | none | Only do effects tracing, etc., first time a CUserCmd is predicted. |
| 1990 | perf_fire_bullet_single srv cl FCVAR_REPLICATED | 0 | none | none |
| 1991 | perfvisualbenchmark cl FCVAR_NONE | Command | No arguments. | Starts a visual performance benchmark run using the benchmark state object. generated |
| 1992 | perfvisualbenchmark_abort cl FCVAR_NONE | Command | No arguments. | Aborts an in-progress visual performance benchmark run. generated |
| 1993 | peril_notice_timer cl FCVAR_NONE | 5.0 | none | none |
| 1994 | personalstats cl FCVAR_NONE | Command | none | Shows the player stats dialog |
| 1995 | phonemedelay cl FCVAR_NONE | 0 | none | Phoneme delay to account for sound system latency. |
| 1996 | phonemefilter cl FCVAR_NONE | 0.08 | none | Time duration of box filter to pass over phonemes. |
| 1997 | phonemesnap cl FCVAR_NONE | 2 | none | Lod at level at which visemes stops always considering two phonemes, regardless of duration. |
| 1998 | phys2_cmodels eng FCVAR_NONE | 1 | none | none |
| 1999 | phys2_debug_draw cl FCVAR_NONE | 0 | 0 or 1 | toggles phys2 (1 = on, 0 = off). generated |
| 2000 | phys2_debug_draw_scale cl FCVAR_NONE | 1.0 | number (float) | a scaling multiplier for debug draw. generated |
| 2001 | phys2_debug_dump_entities srv cl FCVAR_REPLICATED | 0 | 0 or 1 | toggles phys2 dump entities (1 = on, 0 = off). generated |
| 2002 | phys2_debug_traceray eng FCVAR_NONE | 0 | 0 or 1 | toggles phys2 traceray (1 = on, 0 = off). generated |
| 2003 | phys2_debug_wireframe cl FCVAR_CHEAT | 0 | none | Render Phys2 collision models in wireframe |
| 2004 | phys2_dump_exclude_list eng FCVAR_NONE | 0 | none | none |
| 2005 | phys2_dump_runtime_sizes eng FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | none |
| 2006 | phys2_load srv FCVAR_CHEAT | Command | none | Saves physics SDK state |
| 2007 | phys2_merge_static_props eng FCVAR_REPLICATED | 1 | none | none |
| 2008 | phys2_preload_models eng FCVAR_REPLICATED FCVAR_CHEAT | 1 | none | none |
| 2009 | phys2_ragdoll_clamp_angular_velocity srv cl FCVAR_REPLICATED | 30 | none | none |
| 2010 | phys2_ragdoll_clamp_linear_velocity srv cl FCVAR_REPLICATED | 600 | none | none |
| 2011 | phys2_ragdoll_create_constraints srv cl FCVAR_REPLICATED | 1 | none | none |
| 2012 | phys2_ragdoll_force_magnitude srv cl FCVAR_REPLICATED | 5 | none | none |
| 2013 | phys2_ragdoll_log srv cl FCVAR_REPLICATED | 0 | none | none |
| 2014 | phys2_ragdoll_torque_magnitude srv cl FCVAR_REPLICATED | 0.03 | none | none |
| 2015 | phys2_ragdoll_velocity srv cl FCVAR_REPLICATED | 1 | none | none |
| 2016 | phys2_save srv FCVAR_CHEAT | Command | none | Saves physics SDK state |
| 2017 | phys2_save_client cl FCVAR_CHEAT | Command | none | Saves client physics scene |
| 2018 | phys2_save_server srv FCVAR_CHEAT | Command | none | Saves server physics scene |
| 2019 | phys2_shoot srv FCVAR_CHEAT | Command | none | Shoots a phys2 object. |
| 2020 | phys2_shoot_speed srv FCVAR_NONE | 250 | integer | movement speed for shoot. generated |
| 2021 | phys2_stats cl FCVAR_CHEAT | Command | none | Dumps physics stats |
| 2022 | phys_debug_check_contacts cl FCVAR_NONE | 0 | 0 or 1 | Physics - toggles check contacts (1 = on, 0 = off). generated |
| 2023 | phys_explosion_force srv FCVAR_CHEAT | 7.0 | number (float) | Physics - the applied force for explosion. generated |
| 2024 | phys_impactforcescale srv FCVAR_NONE | 1.0 | number (float) | Physics - controls impactforcescale. generated |
| 2025 | phys_penetration_error_time srv FCVAR_NONE | 10 | none | Controls the duration of vphysics penetration error boxes. |
| 2026 | phys_pushscale srv cl FCVAR_REPLICATED | 1 | integer | Physics - controls pushscale. generated |
| 2027 | phys_ragdoll_force_magnitude srv cl FCVAR_REPLICATED | 0.3 | number (float) | Physics - controls ragdoll force magnitude. generated |
| 2028 | phys_shoot srv FCVAR_CHEAT | Command | none | Shoots a phys object. |
| 2029 | phys_shoot_torque srv FCVAR_NONE | 100000000 | integer | Physics - controls shoot torque. generated |
| 2030 | phys_speeds srv FCVAR_NONE | 0 | integer | Physics - controls speeds. generated |
| 2031 | phys_stressbodyweights srv FCVAR_NONE | 5.0 | number (float) | Physics - controls stressbodyweights. generated |
| 2032 | phys_timescale srv FCVAR_NONE | 1 | none | Scale time for physics |
| 2033 | phys_upimpactforcescale srv FCVAR_NONE | 0.375 | number (float) | Physics - controls upimpactforcescale. generated |
| 2034 | physics_budget srv FCVAR_NONE | Command | none | Times the cost of each active object |
| 2035 | physics_constraints srv FCVAR_NONE | Command | none | Highlights constraint system graph for an entity |
| 2036 | physics_debug_entity srv FCVAR_NONE | Command | none | Dumps debug info for an entity |
| 2037 | physics_highlight_active srv FCVAR_NONE | Command | none | Turns on the absbox for all active physics objects |
| 2038 | physics_report_active srv FCVAR_NONE | Command | none | Lists all active physics objects |
| 2039 | physics_select srv FCVAR_NONE | Command | none | Dumps debug info for an entity |
| 2040 | physicsshadowupdate_render srv FCVAR_NONE | 0 | none | none |
| 2041 | picker srv FCVAR_CHEAT | Command | none | Toggles 'picker' mode. When picker is on, the bounding box, pivot and debugging text is displayed for whatever entity the player is looking at. Arguments: full - enables all debug information |
| 2042 | ping eng FCVAR_NONE | Command | none | Display ping to server. |
| 2043 | pingserver eng FCVAR_NONE | Command | none | Ping a server for info |
| 2044 | pipe_bomb_beep_interval_delta srv FCVAR_NONE | 0.025 | number (float) | Pipe bomb - controls bomb beep interval delta. generated |
| 2045 | pipe_bomb_beep_min_interval srv FCVAR_NONE | 0.1 | number (float) | Pipe bomb - the interval between occurrences for bomb beep min. generated |
| 2046 | pipe_bomb_initial_beep_interval srv FCVAR_NONE | 0.5 | number (float) | Pipe bomb - the interval between occurrences for bomb initial beep. generated |
| 2047 | pipe_bomb_shake_amplitude srv FCVAR_NONE | 50 | integer | Pipe bomb - controls bomb shake amplitude. generated |
| 2048 | pipe_bomb_shake_radius srv FCVAR_NONE | 750 | integer | Pipe bomb - the effect radius for bomb shake. generated |
| 2049 | pipe_bomb_timer_duration srv FCVAR_NONE | 6 | integer | Pipe bomb - how long it lasts for bomb timer. generated |
| 2050 | pipeline_static_props eng FCVAR_NONE | 1 | none | none |
| 2051 | pixelvis_debug cl FCVAR_NONE | Command | none | Dump debug info |
| 2052 | player cl FCVAR_CLIENTDLL FCVAR_HIDDEN FCVAR_PROTECTED FCVAR_UNLOGGED FCVAR_NEVER_AS_STRING | C_BasePlayer | none | none |
| 2053 | player_debug_print_damage srv FCVAR_CHEAT | 0 | none | When true, print amount and type of all damage received by player to console. |
| 2054 | player_incap_use_radius srv cl FCVAR_REPLICATED FCVAR_CHEAT | 96 | integer | the effect radius for incap use. generated |
| 2055 | player_old_armor srv FCVAR_NONE | 0 | none | none |
| 2056 | player_pickup cl FCVAR_HIDDEN FCVAR_PROTECTED FCVAR_ARCHIVE FCVAR_USERINFO FCVAR_PRINTABLEONLY FCVAR_REPLICATED | CPlayerPickupController | none | none |
| 2057 | player_throwforce srv cl FCVAR_REPLICATED FCVAR_CHEAT | 2000 | none | none |
| 2058 | player_use_radius srv cl FCVAR_REPLICATED FCVAR_CHEAT | 96 | integer | the effect radius for use. generated |
| 2059 | playgamesound cl FCVAR_SERVER_CAN_EXECUTE FCVAR_CLIENTCMD_CAN_EXECUTE | Command | none | Play a sound from the game sounds txt file |
| 2060 | playsoundscape cl FCVAR_CHEAT | Command | none | Forces a soundscape to play |
| 2061 | playvideo cl FCVAR_NONE | Command | none | Plays a video: <filename> [width height] |
| 2062 | playvideo_exitcommand cl FCVAR_NONE | Command | none | Plays a video and fires and exit command when it is stopped or finishes: <filename> <exit command> |
| 2063 | plugin_load eng FCVAR_NONE | Command | none | plugin_load <filename> : loads a plugin |
| 2064 | plugin_notify_non_valid eng FCVAR_CLIENTCMD_CAN_EXECUTE | Command | none | Notify's the user if any invalid plug-ins are loaded |
| 2065 | plugin_pause eng FCVAR_NONE | Command | none | plugin_pause <index> : pauses a loaded plugin |
| 2066 | plugin_pause_all eng FCVAR_NONE | Command | none | pauses all loaded plugins |
| 2067 | plugin_print eng FCVAR_NONE | Command | none | Prints details about loaded plugins |
| 2068 | plugin_unload eng FCVAR_NONE | Command | none | plugin_unload <index> : unloads a plugin |
| 2069 | plugin_unpause eng FCVAR_NONE | Command | none | plugin_unpause <index> : unpauses a disabled plugin |
| 2070 | plugin_unpause_all eng FCVAR_NONE | Command | none | unpauses all disabled plugins |
| 2071 | precache_all_survivors srv FCVAR_CHEAT | 0 | none | none |
| 2072 | predicted_viewmodel cl FCVAR_GAMEDLL FCVAR_CLIENTDLL FCVAR_HIDDEN FCVAR_SPONLY FCVAR_ARCHIVE FCVAR_PRINTABLEONLY FCVAR_UNLOGGED | CTerrorViewModel | none | none |
| 2073 | Print_Steam_Stats cl FCVAR_DEVELOPMENTONLY | Command | none | Prints the current state of the steam stats to file. |
| 2074 | prop_active_gib_limit srv FCVAR_NONE | 999999 | integer | the limit for active gib. generated |
| 2075 | prop_active_gib_max_fade_time srv FCVAR_NONE | 999999 | integer | the time for active gib max fade. generated |
| 2076 | prop_crosshair eng FCVAR_CHEAT | Command | none | Shows name for prop looking at |
| 2077 | prop_debug srv FCVAR_CHEAT | Command | none | Toggle prop debug mode. If on, props will show colorcoded bounding boxes. Red means ignore all damage. White means respond physically to damage but never break. Green maps health in the range of 100 down to 1. |
| 2078 | prop_dynamic_create srv FCVAR_CHEAT | Command | none | Creates a dynamic prop with a specific .mdl aimed away from where the player is looking. Arguments: {.mdl name} |
| 2079 | prop_physics_create srv FCVAR_CHEAT | Command | none | Creates a physics prop with a specific .mdl aimed away from where the player is looking. Arguments: {.mdl name} |
| 2080 | prop_use srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 0 | 0 or 1 | toggles prop (1 = on, 0 = off). generated |
| 2081 | props_break_max_pieces srv cl FCVAR_REPLICATED | -1 | none | Maximum prop breakable piece count (-1 = model default) |
| 2082 | props_break_max_pieces_perframe srv cl FCVAR_REPLICATED | -1 | none | Maximum prop breakable piece count per frame (-1 = model default) |
| 2083 | punch_angle_decay_rate srv cl FCVAR_REPLICATED | 20 | integer | the rate for angle decay. generated |
| 2084 | pwatchent cl FCVAR_CHEAT | -1 | none | Entity to watch for prediction system changes. |
| 2085 | pwatchvar cl FCVAR_CHEAT | 12196122 | none | Entity variable to watch in prediction system for changes. |
| 2086 | pz_damages srv FCVAR_CHEAT | Command | none | List player zombie damages |
| 2087 | quit eng FCVAR_NONE | Command | none | Exit the engine. |
| 2088 | +reload cl FCVAR_NONE | Command | none | none |
| 2089 | +resetcamera cl FCVAR_NONE | Command | none | none |
| 2090 | +right cl FCVAR_NONE | Command | none | none |
| 2091 | -reload cl FCVAR_NONE | Command | none | none |
| 2092 | -resetcamera cl FCVAR_NONE | Command | none | none |
| 2093 | -right cl FCVAR_NONE | Command | none | none |
| 2094 | r_3dsky cl FCVAR_NONE | 1 | none | Enable the rendering of 3d sky boxes |
| 2095 | r_3dskyonly cl FCVAR_CHEAT | 0 | none | Only draw the 3d skybox. . skip the rest of the world. |
| 2096 | r_AirboatViewDampenDamp srv cl FCVAR_NOTIFY FCVAR_REPLICATED FCVAR_CHEAT | 1.0 | number (float) | Rendering - controls airboatviewdampendamp. generated |
| 2097 | r_AirboatViewDampenFreq srv cl FCVAR_NOTIFY FCVAR_REPLICATED FCVAR_CHEAT | 7.0 | number (float) | Rendering - controls airboatviewdampenfreq. generated |
| 2098 | r_AirboatViewZHeight srv cl FCVAR_NOTIFY FCVAR_REPLICATED FCVAR_CHEAT | 0.0 | number (float) | Rendering - controls airboatviewzheight. generated |
| 2099 | r_ambientboost eng FCVAR_NONE | 1 | none | Set to boost ambient term if it is totally swamped by local lights |
| 2100 | r_ambientfactor eng FCVAR_NONE | 5 | none | Boost ambient cube by no more than this factor |
| 2101 | r_ambientfraction eng FCVAR_CHEAT | 0.2 | none | Fraction of direct lighting used to boost lighting when model requests |
| 2102 | r_ambientmin eng FCVAR_NONE | 0.3 | none | Threshold above which ambient cube will not boost (i.e. it's already sufficiently bright |
| 2103 | r_bloomtintexponent cl FCVAR_NONE | 2.2 | number (float) | Rendering - controls bloomtintexponent. generated |
| 2104 | r_bloomtintexponent_ghost cl FCVAR_NONE | 0.1 | number (float) | Rendering - controls bloomtintexponent ghost. generated |
| 2105 | r_cheapwaterend cl FCVAR_NONE | Command | Optional: <distance> (float, far-clip distance for cheap water rendering). | Sets the cheap-water end distance threshold; with no argument prints the current value. generated |
| 2106 | r_cheapwaterstart cl FCVAR_NONE | Command | Optional: <distance> (float, near-clip distance for cheap water rendering). | Sets the cheap-water start distance threshold; with no argument prints the current value. generated |
| 2107 | r_clip3Dskyboxneartoworldfar cl FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | -1 | none | -1: do whatever the sky_camera clip_3D_skybox_near_to_world_far says, 0: force no clip, 1: force clip |
| 2108 | r_clip3Dskyboxneartoworldfarfudge cl FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 0.0 | none | offset to pull the near clip plane in for the 3dskybox when using r_clip3Dskyboxneartoworldfar. This ensures that there is some overlap between the 3dskybox and the world, PROFIT! |
| 2109 | r_colorstaticprops eng FCVAR_CHEAT | 0 | integer | Rendering - controls colorstaticprops. generated |
| 2110 | r_debug_sequencesets cl FCVAR_NONE | -2 | integer | Rendering - controls debug sequencesets. generated |
| 2111 | r_debugcheapwater cl FCVAR_CHEAT | 0 | integer | Rendering - controls debugcheapwater. generated |
| 2112 | r_debugrandomstaticlighting eng FCVAR_CHEAT | 0 | none | Set to 1 to randomize static lighting for debugging. Must restart for change to take affect. |
| 2113 | r_decal_cover_count eng FCVAR_NONE | 4 | integer | Rendering - the count for decal cover. generated |
| 2114 | r_decal_overlap_area eng FCVAR_NONE | 0.4 | number (float) | Rendering - controls decal overlap area. generated |
| 2115 | r_decal_overlap_count eng FCVAR_NONE | 3 | integer | Rendering - the count for decal overlap. generated |
| 2116 | r_decals eng cl FCVAR_NONE | 2048 | integer | Rendering - controls decals. generated |
| 2117 | r_decalstaticprops eng FCVAR_NONE | 1 | none | Decal static props test |
| 2118 | r_depthoverlay cl FCVAR_CHEAT | 0 | none | Replaces opaque objects with their grayscaled depth values. r_showz_power scales the output. |
| 2119 | r_DispBuildable eng FCVAR_CHEAT | 0 | integer | Rendering - controls dispbuildable. generated |
| 2120 | r_DispWalkable eng FCVAR_CHEAT | 0 | integer | Rendering - controls dispwalkable. generated |
| 2121 | r_dopixelvisibility cl FCVAR_NONE | 1 | integer | Rendering - controls dopixelvisibility. generated |
| 2122 | r_draw_flashlight_3rd_person cl FCVAR_NONE | 1 | none | Draw flashlight beams for other players |
| 2123 | r_draw_lasersight_1st_person cl FCVAR_NONE | 1 | none | Draw laser sight for the local player |
| 2124 | r_draw_lasersight_3rd_person cl FCVAR_NONE | 1 | none | Draw laser sights for other players |
| 2125 | r_drawallrenderables cl FCVAR_CHEAT | 0 | none | Draw all renderables, even ones inside solid leaves. |
| 2126 | r_drawbatchdecals eng FCVAR_NONE | 1 | none | Render decals batched. |
| 2127 | r_DrawBeams cl FCVAR_CHEAT | 1 | none | 0=Off, 1=Normal, 2=Wireframe |
| 2128 | r_drawbrushmodels eng FCVAR_CHEAT | 1 | none | Render brush models. 0=Off, 1=Normal, 2=Wireframe |
| 2129 | r_drawdecals eng FCVAR_CHEAT | 1 | none | Render decals. |
| 2130 | r_DrawDetailProps cl FCVAR_NONE | 1 | none | 0=Off, 1=Normal, 2=Wireframe |
| 2131 | r_DrawDisp eng FCVAR_CHEAT | 1 | none | Toggles rendering of displacment maps |
| 2132 | r_drawentities eng FCVAR_CHEAT | 1 | integer | Rendering - controls drawentities. generated |
| 2133 | r_drawflecks cl FCVAR_NONE | 1 | integer | Rendering - controls drawflecks. generated |
| 2134 | r_drawfuncdetail eng FCVAR_CHEAT | 1 | none | Render func_detail |
| 2135 | r_drawleaf eng FCVAR_CHEAT | -1 | none | Draw the specified leaf. |
| 2136 | r_drawlightcache eng FCVAR_CHEAT | 0 | none | 0: off 1: draw light cache entries 2: draw rays |
| 2137 | r_drawmodeldecals eng cl FCVAR_NONE | 1 | integer | Rendering - controls drawmodeldecals. generated |
| 2138 | r_DrawModelLightOrigin eng cl FCVAR_CHEAT | 0 | integer | Rendering - controls drawmodellightorigin. generated |
| 2139 | r_drawmodelstatsoverlay eng cl FCVAR_CHEAT | 0 | integer | Rendering - controls drawmodelstatsoverlay. generated |
| 2140 | r_drawmodelstatsoverlaydistance eng FCVAR_CHEAT | 500 | integer | Rendering - controls drawmodelstatsoverlaydistance. generated |
| 2141 | r_drawmodelstatsoverlaymax eng FCVAR_ARCHIVE | 1.5 | none | time in milliseconds beyond which a model overlay is fully red in r_drawmodelstatsoverlay 2 |
| 2142 | r_drawmodelstatsoverlaymin eng FCVAR_ARCHIVE | 0.1 | none | time in milliseconds that a model must take to render before showing an overlay in r_drawmodelstatsoverlay 2 |
| 2143 | r_drawopaquerenderables cl FCVAR_CHEAT | 1 | integer | Rendering - controls drawopaquerenderables. generated |
| 2144 | r_drawopaqueworld cl FCVAR_CHEAT | 1 | integer | Rendering - controls drawopaqueworld. generated |
| 2145 | r_drawothermodels cl FCVAR_CHEAT | 1 | none | 0=Off, 1=Normal, 2=Wireframe |
| 2146 | r_drawparticles cl FCVAR_CHEAT | 1 | none | Enable/disable particle rendering |
| 2147 | r_drawpixelvisibility cl FCVAR_NONE | 0 | none | Show the occlusion proxies |
| 2148 | r_DrawRain cl FCVAR_CHEAT | 1 | none | Enable/disable rain rendering. |
| 2149 | r_drawrenderboxes cl FCVAR_CHEAT | 0 | integer | Rendering - controls drawrenderboxes. generated |
| 2150 | r_drawropes cl FCVAR_CHEAT | 1 | integer | Rendering - controls drawropes. generated |
| 2151 | r_DrawSpecificStaticProp eng FCVAR_NONE | -1 | integer | Rendering - controls drawspecificstaticprop. generated |
| 2152 | r_drawsprites cl FCVAR_CHEAT | 1 | integer | Rendering - controls drawsprites. generated |
| 2153 | r_drawstaticprops eng FCVAR_CHEAT | 1 | none | 0=Off, 1=Normal, 2=Wireframe |
| 2154 | r_drawtracers cl FCVAR_CHEAT | 1 | integer | Rendering - controls drawtracers. generated |
| 2155 | r_drawtracers_firstperson cl FCVAR_NONE | 1 | integer | Rendering - controls drawtracers firstperson. generated |
| 2156 | r_drawtranslucentrenderables cl FCVAR_CHEAT | 1 | integer | Rendering - controls drawtranslucentrenderables. generated |
| 2157 | r_drawtranslucentworld eng cl FCVAR_CHEAT | 1 | integer | Rendering - controls drawtranslucentworld. generated |
| 2158 | r_drawunderwaterfogblocker cl FCVAR_DEVELOPMENTONLY | 1 | integer | Rendering - controls drawunderwaterfogblocker. generated |
| 2159 | r_drawviewmodel cl FCVAR_CHEAT | 1 | integer | Rendering - controls drawviewmodel. generated |
| 2160 | r_drawworld eng FCVAR_CHEAT | 1 | none | Render the world. |
| 2161 | r_dscale_basefov eng FCVAR_CHEAT | 90 | integer | Rendering - controls dscale basefov. generated |
| 2162 | r_dscale_fardist eng FCVAR_CHEAT | 2000 | integer | Rendering - controls dscale fardist. generated |
| 2163 | r_dscale_farscale eng FCVAR_CHEAT | 4 | integer | Rendering - controls dscale farscale. generated |
| 2164 | r_dscale_neardist eng FCVAR_CHEAT | 100 | integer | Rendering - controls dscale neardist. generated |
| 2165 | r_dscale_nearscale eng FCVAR_CHEAT | 1 | integer | Rendering - controls dscale nearscale. generated |
| 2166 | r_dynamic eng FCVAR_NONE | 1 | integer | Rendering - controls dynamic. generated |
| 2167 | r_entity eng FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | -1 | integer | Rendering - controls entity. generated |
| 2168 | r_entityclips cl FCVAR_NONE | 1 | integer | Rendering - controls entityclips. generated |
| 2169 | r_eyeglintlodpixels eng FCVAR_NONE | 20.0 | none | The number of pixels wide an eyeball has to be before rendering an eyeglint. Is a floating point value. |
| 2170 | r_eyemove eng FCVAR_ARCHIVE | 1 | integer | Rendering - controls eyemove. generated |
| 2171 | r_eyes eng FCVAR_NONE | 1 | integer | Rendering - controls eyes. generated |
| 2172 | r_eyeshift_x eng FCVAR_ARCHIVE | 0 | integer | Rendering - controls eyeshift x. generated |
| 2173 | r_eyeshift_y eng FCVAR_ARCHIVE | 0 | integer | Rendering - controls eyeshift y. generated |
| 2174 | r_eyeshift_z eng FCVAR_ARCHIVE | 0 | integer | Rendering - controls eyeshift z. generated |
| 2175 | r_eyesize eng FCVAR_ARCHIVE | 0 | integer | Rendering - controls eyesize. generated |
| 2176 | r_eyewaterepsilon cl FCVAR_CHEAT | 7.0f | number (float) | Rendering - controls eyewaterepsilon. generated |
| 2177 | r_fade360style cl FCVAR_NONE | 1 | integer | Rendering - controls fade360style. generated |
| 2178 | r_farz cl FCVAR_CHEAT | -1 | none | Override the far clipping plane. -1 means to use the value in env_fog_controller. |
| 2179 | r_fastzreject eng cl FCVAR_NONE | 0 | none | Activate/deactivates a fast z-setting algorithm to take advantage of hardware with fast z reject. Use -1 to default to hardware settings |
| 2180 | r_fastzrejectdisp eng FCVAR_NONE | 0 | none | Activates/deactivates fast z rejection on displacements (360 only). Only active when r_fastzreject is on. |
| 2181 | r_flashlight_3rd_person_range cl FCVAR_NONE | 60 | none | Distance to draw flashlight beams for other players |
| 2182 | r_flashlight_attach_to_viewmodel cl FCVAR_CHEAT | 1 | none | Attach the flashlight effect to the viewmodel |
| 2183 | r_flashlight_topdown cl FCVAR_NONE | 0 | integer | Rendering - controls flashlight topdown. generated |
| 2184 | r_flashlightambient cl FCVAR_CHEAT | 0.0 | number (float) | Rendering - controls flashlightambient. generated |
| 2185 | r_flashlightbacktraceoffset cl FCVAR_CHEAT | 0.4 | number (float) | Rendering - controls flashlightbacktraceoffset. generated |
| 2186 | r_flashlightconstant cl FCVAR_CHEAT | 0.0 | number (float) | Rendering - controls flashlightconstant. generated |
| 2187 | r_flashlightdepthres cl FCVAR_NONE | 1024 | integer | Rendering - controls flashlightdepthres. generated |
| 2188 | r_flashlightdepthtexture eng cl FCVAR_NONE | 1 | integer | Rendering - controls flashlightdepthtexture. generated |
| 2189 | r_FlashlightDetailProps cl FCVAR_NONE | 1 | none | Enable a flashlight drawing pass on detail props. 0 = off, 1 = single pass, 2 = multipass (multipass is PC ONLY) |
| 2190 | r_flashlightdrawdepth cl FCVAR_NONE | 0 | integer | Rendering - controls flashlightdrawdepth. generated |
| 2191 | r_flashlightdrawfrustum cl FCVAR_NONE | 0 | integer | Rendering - controls flashlightdrawfrustum. generated |
| 2192 | r_flashlightfar cl FCVAR_CHEAT | 750.0 | number (float) | Rendering - controls flashlightfar. generated |
| 2193 | r_flashlightfov cl FCVAR_CHEAT | 53.0 | number (float) | Rendering - controls flashlightfov. generated |
| 2194 | r_flashlightinfectedfar cl FCVAR_NONE | 750 | integer | Rendering - controls flashlightinfectedfar. generated |
| 2195 | r_flashlightinfectedfov cl FCVAR_NONE | 90 | integer | Rendering - controls flashlightinfectedfov. generated |
| 2196 | r_flashlightinfectedlinear cl FCVAR_NONE | 100 | integer | Rendering - controls flashlightinfectedlinear. generated |
| 2197 | r_flashlightinfectedshadows cl FCVAR_NONE | 0 | integer | Rendering - controls flashlightinfectedshadows. generated |
| 2198 | r_flashlightinfectedtexture cl FCVAR_CHEAT | effects/flashlight001_infected | string | Rendering - controls flashlightinfectedtexture. generated |
| 2199 | r_flashlightladderdist cl FCVAR_CHEAT | 40.0 | number (float) | Rendering - controls flashlightladderdist. generated |
| 2200 | r_flashlightlinear cl FCVAR_CHEAT | 100.0 | number (float) | Rendering - controls flashlightlinear. generated |
| 2201 | r_flashlightlockposition cl FCVAR_CHEAT | 0 | integer | Rendering - controls flashlightlockposition. generated |
| 2202 | r_flashlightmodels cl FCVAR_NONE | 1 | integer | Rendering - controls flashlightmodels. generated |
| 2203 | r_flashlightmuzzleflash cl FCVAR_NONE | 1 | integer | Rendering - controls flashlightmuzzleflash. generated |
| 2204 | r_flashlightmuzzleflashfov cl FCVAR_CHEAT | 120 | integer | Rendering - controls flashlightmuzzleflashfov. generated |
| 2205 | r_flashlightnear cl FCVAR_CHEAT | 4.0 | number (float) | Rendering - controls flashlightnear. generated |
| 2206 | r_flashlightnearoffsetscale cl FCVAR_CHEAT | 0.3 | number (float) | Rendering - controls flashlightnearoffsetscale. generated |
| 2207 | r_flashlightoffsetforward cl FCVAR_CHEAT | 0.0 | number (float) | Rendering - controls flashlightoffsetforward. generated |
| 2208 | r_flashlightoffsetforward_low cl FCVAR_CHEAT | 0.0 | number (float) | Rendering - controls flashlightoffsetforward low. generated |
| 2209 | r_flashlightoffsetright cl FCVAR_CHEAT | 5.0 | number (float) | Rendering - controls flashlightoffsetright. generated |
| 2210 | r_flashlightoffsetright_low cl FCVAR_CHEAT | 10.0 | number (float) | Rendering - controls flashlightoffsetright low. generated |
| 2211 | r_flashlightoffsetup cl FCVAR_CHEAT | -5.0 | number (float) | Rendering - controls flashlightoffsetup. generated |
| 2212 | r_flashlightoffsetup_low cl FCVAR_CHEAT | -16.0 | number (float) | Rendering - controls flashlightoffsetup low. generated |
| 2213 | r_flashlightquadratic cl FCVAR_CHEAT | 0.0 | number (float) | Rendering - controls flashlightquadratic. generated |
| 2214 | r_flashlightshadowatten cl FCVAR_CHEAT | 0.35 | number (float) | Rendering - controls flashlightshadowatten. generated |
| 2215 | r_flashlighttracedistcutoff cl FCVAR_CHEAT | 32 | integer | Rendering - controls flashlighttracedistcutoff. generated |
| 2216 | r_flashlighttracedistwatercutoff cl FCVAR_CHEAT | 80 | integer | Rendering - controls flashlighttracedistwatercutoff. generated |
| 2217 | r_flashlightvisualizetrace cl FCVAR_CHEAT | 0 | integer | Rendering - controls flashlightvisualizetrace. generated |
| 2218 | r_flashlightvolumetrics cl FCVAR_NONE | 1 | integer | Rendering - controls flashlightvolumetrics. generated |
| 2219 | r_flashlightvolumetricsdrawnatend cl FCVAR_NONE | 1 | integer | Rendering - controls flashlightvolumetricsdrawnatend. generated |
| 2220 | r_flex eng FCVAR_NONE | 1 | integer | Rendering - controls flex. generated |
| 2221 | r_flushlod eng FCVAR_NONE | Command | none | Flush and reload LODs. |
| 2222 | r_ForceRestore eng FCVAR_NONE | 0 | integer | Rendering - controls forcerestore. generated |
| 2223 | r_ForceWaterLeaf cl FCVAR_NONE | 1 | none | Enable for optimization to water - considers view in leaf under water for purposes of culling |
| 2224 | r_hunkalloclightmaps eng FCVAR_NONE | 1 | integer | Rendering - controls hunkalloclightmaps. generated |
| 2225 | r_impactparticles cl FCVAR_NONE | 1 | integer | Rendering - controls impactparticles. generated |
| 2226 | r_itemblinkmax eng FCVAR_CHEAT | .3 | number (float) | Rendering - controls itemblinkmax. generated |
| 2227 | r_itemblinkrate eng FCVAR_CHEAT | 4.5 | number (float) | Rendering - controls itemblinkrate. generated |
| 2228 | r_JeepFOV srv FCVAR_REPLICATED FCVAR_CHEAT | 90 | integer | Rendering - controls jeepfov. generated |
| 2229 | r_JeepViewBlendTo cl FCVAR_CHEAT | 1 | integer | Rendering - controls jeepviewblendto. generated |
| 2230 | r_JeepViewBlendToScale cl FCVAR_CHEAT | 0.03 | number (float) | Rendering - controls jeepviewblendtoscale. generated |
| 2231 | r_JeepViewBlendToTime cl FCVAR_CHEAT | 1.5 | number (float) | Rendering - controls jeepviewblendtotime. generated |
| 2232 | r_JeepViewDampenDamp srv cl FCVAR_NOTIFY FCVAR_REPLICATED FCVAR_CHEAT | 1.0 | number (float) | Rendering - controls jeepviewdampendamp. generated |
| 2233 | r_JeepViewDampenFreq srv cl FCVAR_NOTIFY FCVAR_REPLICATED FCVAR_CHEAT | 7.0 | number (float) | Rendering - controls jeepviewdampenfreq. generated |
| 2234 | r_JeepViewZHeight srv cl FCVAR_NOTIFY FCVAR_REPLICATED FCVAR_CHEAT | 10.0 | number (float) | Rendering - controls jeepviewzheight. generated |
| 2235 | r_jiggle_bones cl FCVAR_NONE | 1 | integer | Rendering - controls jiggle bones. generated |
| 2236 | r_lightaverage eng FCVAR_NONE | 1 | none | Activates/deactivate light averaging |
| 2237 | r_lightcachemodel eng FCVAR_CHEAT | -1 | integer | Rendering - controls lightcachemodel. generated |
| 2238 | r_lightinterp eng FCVAR_CHEAT | 5 | none | Controls the speed of light interpolation, 0 turns off interpolation |
| 2239 | r_lightmap eng FCVAR_CHEAT FCVAR_MATERIAL_SYSTEM_THREAD | -1 | integer | Rendering - controls lightmap. generated |
| 2240 | r_lightstyle eng FCVAR_CHEAT FCVAR_MATERIAL_SYSTEM_THREAD | -1 | integer | Rendering - controls lightstyle. generated |
| 2241 | r_lockpvs eng FCVAR_CHEAT | 0 | none | Lock the PVS so you can fly around and inspect what is being drawn. |
| 2242 | r_lod eng cl FCVAR_NONE | -1 | integer | Rendering - controls lod. generated |
| 2243 | r_mapextents cl FCVAR_CHEAT | 16384 | none | Set the max dimension for the map. This determines the far clipping plane |
| 2244 | r_maxmodeldecal eng FCVAR_NONE | 50 | integer | Rendering - controls maxmodeldecal. generated |
| 2245 | r_modelwireframedecal eng FCVAR_CHEAT | 0 | integer | Rendering - controls modelwireframedecal. generated |
| 2246 | r_nohw eng FCVAR_CHEAT | 0 | integer | Rendering - controls nohw. generated |
| 2247 | r_norefresh eng FCVAR_NONE | 0 | integer | Rendering - controls norefresh. generated |
| 2248 | r_nosw eng FCVAR_CHEAT | 0 | integer | Rendering - controls nosw. generated |
| 2249 | r_novis eng cl FCVAR_CHEAT | 0 | none | Turn off the PVS. |
| 2250 | r_occludeemaxarea eng FCVAR_NONE | 0 | none | Prevents occlusion testing for entities that take up more than X% of the screen. 0 means use whatever the level said to use. |
| 2251 | r_occluderminarea eng FCVAR_NONE | 0 | none | Prevents this occluder from being used if it takes up less than X% of the screen. 0 means use whatever the level said to use. |
| 2252 | r_occludermincount eng FCVAR_NONE | 0 | none | At least this many occluders will be used, no matter how big they are. |
| 2253 | r_occlusion eng FCVAR_NONE | 1 | none | Activate/deactivate the occlusion system. |
| 2254 | r_occlusionspew eng FCVAR_CHEAT | 0 | none | Activate/deactivates spew about what the occlusion system is doing. |
| 2255 | r_overlayfadeenable eng FCVAR_NONE | 0 | integer | Rendering - controls overlayfadeenable. generated |
| 2256 | r_overlayfademax eng FCVAR_NONE | 2000 | integer | Rendering - controls overlayfademax. generated |
| 2257 | r_overlayfademin eng FCVAR_NONE | 1750 | integer | Rendering - controls overlayfademin. generated |
| 2258 | r_overlaywireframe eng FCVAR_NONE | 0 | integer | Rendering - controls overlaywireframe. generated |
| 2259 | r_particle_sim_spike_threshold_ms cl FCVAR_NONE | 5 | integer | Rendering - controls particle sim spike threshold ms. generated |
| 2260 | r_particle_timescale cl FCVAR_NONE | 1.0 | number (float) | Rendering - controls particle timescale. generated |
| 2261 | r_partition_level eng FCVAR_CHEAT | -1 | none | Displays a particular level of the spatial partition system. Use -1 to disable it. |
| 2262 | r_PhysPropStaticLighting cl FCVAR_RELEASE | 0 | integer | Rendering - controls physpropstaticlighting. generated |
| 2263 | r_pixelvisibility_partial cl FCVAR_NONE | 1 | integer | Rendering - controls pixelvisibility partial. generated |
| 2264 | r_pixelvisibility_spew cl FCVAR_NONE | 0 | integer | Rendering - controls pixelvisibility spew. generated |
| 2265 | r_portalsopenall cl FCVAR_CHEAT | 0 | none | Open all portals |
| 2266 | r_PortalTestEnts cl FCVAR_CHEAT | 1 | none | Clip entities against portal frustums. |
| 2267 | r_printdecalinfo eng FCVAR_NONE | Command | No arguments. | Prints the total decal count broken down into permanent and dynamic decals, along with the r_decals limit, to the console. generated |
| 2268 | r_proplightingfromdisk eng FCVAR_NONE | 1 | none | 0=Off, 1=On, 2=Show Errors |
| 2269 | r_proplightingpooling eng FCVAR_CHEAT | -1.0 | none | 0 - off, 1 - static prop color meshes are allocated from a single shared vertex buffer (on hardware that supports stream offset) |
| 2270 | r_propsmaxdist cl FCVAR_NONE | 1200 | none | Maximum visible distance |
| 2271 | r_queued_decals eng FCVAR_NONE | 0 | none | Offloads a bit of decal rendering setup work to the material system queue when enabled. |
| 2272 | r_queued_post_processing cl FCVAR_NONE | 0 | integer | Rendering - controls queued post processing. generated |
| 2273 | r_queued_ropes cl FCVAR_NONE | 1 | integer | Rendering - controls queued ropes. generated |
| 2274 | r_RainAllowInSplitScreen cl FCVAR_NONE | 1 | none | Allows rain in splitscreen |
| 2275 | r_rainalpha cl FCVAR_CHEAT | 0.4 | number (float) | Rendering - controls rainalpha. generated |
| 2276 | r_rainalphapow cl FCVAR_CHEAT | 0.8 | number (float) | Rendering - controls rainalphapow. generated |
| 2277 | r_RainCheck cl FCVAR_CHEAT | 0 | none | Enable/disable IsInAir() check for rain drops? |
| 2278 | r_RainDebugDuration cl FCVAR_CHEAT | 0 | none | Shows rain tracelines for this many seconds (0 disables) |
| 2279 | r_raindensity cl FCVAR_CHEAT | 0.001 | number (float) | Rendering - controls raindensity. generated |
| 2280 | r_RainHack cl FCVAR_CHEAT | 0 | integer | Rendering - controls rainhack. generated |
| 2281 | r_rainlength cl FCVAR_CHEAT | 0.1f | number (float) | Rendering - controls rainlength. generated |
| 2282 | r_RainParticleDensity cl FCVAR_NONE | 1 | none | Density of Particle Rain 0-1 |
| 2283 | r_RainProfile cl FCVAR_CHEAT | 0 | none | Enable/disable rain profiling. |
| 2284 | r_RainRadius cl FCVAR_CHEAT | 1500 | integer | Rendering - controls rainradius. generated |
| 2285 | r_RainSideVel cl FCVAR_CHEAT | 10 | none | How much sideways velocity rain gets. |
| 2286 | r_RainSimulate cl FCVAR_CHEAT | 1 | none | Enable/disable rain simulation. |
| 2287 | r_rainspeed cl FCVAR_CHEAT | 600.0f | number (float) | Rendering - controls rainspeed. generated |
| 2288 | r_RainSplashPercentage cl FCVAR_CHEAT | 20 | integer | Rendering - controls rainsplashpercentage. generated |
| 2289 | r_rainwidth cl FCVAR_CHEAT | 0.5 | number (float) | Rendering - controls rainwidth. generated |
| 2290 | r_renderoverlayfragment eng FCVAR_NONE | 1 | integer | Rendering - controls renderoverlayfragment. generated |
| 2291 | r_rootlod eng FCVAR_MATERIAL_SYSTEM_THREAD | 0 | min 0, max 7 | Root LOD |
| 2292 | r_ropetranslucent cl FCVAR_NONE | 1 | integer | Rendering - controls ropetranslucent. generated |
| 2293 | r_screenoverlay cl FCVAR_CHEAT FCVAR_SERVER_CAN_EXECUTE | Command | none | Draw specified material as an overlay |
| 2294 | r_sequence_debug cl FCVAR_NONE | 12196122 | integer | Rendering - controls sequence debug. generated |
| 2295 | r_shadow_debug_spew cl FCVAR_CHEAT | 0 | 0 or 1 | Rendering - toggles shadow spew (1 = on, 0 = off). generated |
| 2296 | r_shadow_half_update_rate cl FCVAR_NONE | 0 | none | Updates shadows at half the framerate |
| 2297 | r_shadow_lightpos_lerptime cl FCVAR_NONE | 0.5 | number (float) | Rendering - controls shadow lightpos lerptime. generated |
| 2298 | r_shadow_shortenfactor cl FCVAR_NONE | 2 | none | Makes shadows cast from local lights shorter |
| 2299 | r_shadowangles cl FCVAR_CHEAT | Command | none | Set shadow angles |
| 2300 | r_shadowblobbycutoff cl FCVAR_CHEAT | Command | none | some shadow stuff |
| 2301 | r_shadowcolor cl FCVAR_CHEAT | Command | none | Set shadow color |
| 2302 | r_shadowdir cl FCVAR_CHEAT | Command | none | Set shadow direction |
| 2303 | r_shadowdist cl FCVAR_CHEAT | Command | none | Set shadow distance |
| 2304 | r_shadowfromanyworldlight cl FCVAR_CHEAT | 0 | integer | Rendering - controls shadowfromanyworldlight. generated |
| 2305 | r_shadowfromworldlights cl FCVAR_NONE | 1 | none | Enable shadowing from world lights |
| 2306 | r_shadowfromworldlights_debug cl FCVAR_CHEAT | 0 | 0 or 1 | Rendering - toggles shadowfromworldlights (1 = on, 0 = off). generated |
| 2307 | r_shadowlod eng cl FCVAR_NONE | -1 | integer | Rendering - controls shadowlod. generated |
| 2308 | r_shadowlodbias eng FCVAR_NONE | 2 | integer | Rendering - controls shadowlodbias. generated |
| 2309 | r_shadowmaxrendered cl FCVAR_NONE | 32 | integer | Rendering - controls shadowmaxrendered. generated |
| 2310 | r_shadowrendertotexture eng cl FCVAR_NONE | 0 | integer | Rendering - controls shadowrendertotexture. generated |
| 2311 | r_shadows cl FCVAR_NONE | 1 | integer | Rendering - controls shadows. generated |
| 2312 | r_shadows_gamecontrol cl FCVAR_CHEAT | -1 | integer | Rendering - controls shadows gamecontrol. generated |
| 2313 | r_shadows_on_renderables_enable cl FCVAR_NONE | 0 | none | Support casting RTT shadows onto other renderables |
| 2314 | r_showenvcubemap eng FCVAR_CHEAT | 0 | integer | Rendering - controls showenvcubemap. generated |
| 2315 | r_skin eng FCVAR_CHEAT | 0 | integer | Rendering - controls skin. generated |
| 2316 | r_skybox cl FCVAR_CHEAT | 1 | none | Enable the rendering of sky boxes |
| 2317 | r_skyboxfogfactor cl FCVAR_NONE | Command | none | Lerp between 2D skybox rendering and fog color. 0.0 means regular 2D skybox rendering, 1.0 is fully fog color. |
| 2318 | r_slowpathwireframe eng FCVAR_CHEAT | 0 | integer | Rendering - controls slowpathwireframe. generated |
| 2319 | r_SnowColorBlue cl FCVAR_CHEAT | 200 | none | Snow. |
| 2320 | r_SnowColorGreen cl FCVAR_CHEAT | 175 | none | Snow. |
| 2321 | r_SnowColorRed cl FCVAR_CHEAT | 150 | none | Snow. |
| 2322 | r_SnowDebugBox cl FCVAR_CHEAT | 0 | none | Snow Debug Boxes. |
| 2323 | r_SnowEnable cl FCVAR_CHEAT | 1 | none | Snow Enable |
| 2324 | r_SnowEndAlpha cl FCVAR_CHEAT | 255 | none | Snow. |
| 2325 | r_SnowEndSize cl FCVAR_CHEAT | 0 | none | Snow. |
| 2326 | r_SnowFallSpeed cl FCVAR_CHEAT | 1.5 | none | Snow fall speed scale. |
| 2327 | r_SnowInsideRadius cl FCVAR_CHEAT | 256 | none | Snow. |
| 2328 | r_SnowOutsideRadius cl FCVAR_CHEAT | 1024 | none | Snow. |
| 2329 | r_SnowParticles cl FCVAR_CHEAT | 500 | none | Snow. |
| 2330 | r_SnowPosScale cl FCVAR_CHEAT | 1 | none | Snow. |
| 2331 | r_SnowRayEnable cl FCVAR_CHEAT | 1 | none | Snow. |
| 2332 | r_SnowRayLength cl FCVAR_CHEAT | 8192.0f | none | Snow. |
| 2333 | r_SnowRayRadius cl FCVAR_CHEAT | 256 | none | Snow. |
| 2334 | r_SnowSpeedScale cl FCVAR_CHEAT | 1 | none | Snow. |
| 2335 | r_SnowStartAlpha cl FCVAR_CHEAT | 25 | none | Snow. |
| 2336 | r_SnowStartSize cl FCVAR_CHEAT | 1 | none | Snow. |
| 2337 | r_SnowWindScale cl FCVAR_CHEAT | 0.0035 | none | Snow. |
| 2338 | r_SnowZoomOffset cl FCVAR_CHEAT | 384.0f | none | Snow. |
| 2339 | r_SnowZoomRadius cl FCVAR_CHEAT | 512.0f | none | Snow. |
| 2340 | r_spray_lifetime eng FCVAR_NONE | 10 | none | Number of rounds player sprays are visible |
| 2341 | r_staticlight_streams eng FCVAR_NONE | 1 | integer | Rendering - controls staticlight streams. generated |
| 2342 | r_staticprop_lod eng FCVAR_NONE | -1 | integer | Rendering - controls staticprop lod. generated |
| 2343 | r_staticpropinfo eng FCVAR_NONE | 0 | integer | Rendering - controls staticpropinfo. generated |
| 2344 | r_swingflashlight cl FCVAR_CHEAT | 1 | integer | Rendering - controls swingflashlight. generated |
| 2345 | r_teeth eng FCVAR_NONE | 1 | integer | Rendering - controls teeth. generated |
| 2346 | r_threaded_particles cl FCVAR_NONE | 1 | integer | Rendering - controls threaded particles. generated |
| 2347 | r_threadeddetailprops cl FCVAR_NONE | 1 | none | enable threading of detail prop drawing |
| 2348 | r_unlimitedrefract cl FCVAR_NONE | 0 | integer | Rendering - controls unlimitedrefract. generated |
| 2349 | r_unloadlightmaps eng FCVAR_NONE | 0 | integer | Rendering - controls unloadlightmaps. generated |
| 2350 | r_updaterefracttexture cl FCVAR_CHEAT | 1 | integer | Rendering - controls updaterefracttexture. generated |
| 2351 | r_vehicleBrakeRate srv FCVAR_CHEAT | 1.5 | number (float) | Rendering - controls vehiclebrakerate. generated |
| 2352 | r_VehicleViewClamp cl FCVAR_CHEAT | 1 | integer | Rendering - controls vehicleviewclamp. generated |
| 2353 | r_VehicleViewDampen srv cl FCVAR_NOTIFY FCVAR_REPLICATED FCVAR_CHEAT | 1 | integer | Rendering - controls vehicleviewdampen. generated |
| 2354 | r_visocclusion eng cl FCVAR_CHEAT | 0 | integer | Activate/deactivate wireframe rendering of what the occlusion system is doing. |
| 2355 | r_visualizeproplightcaching cl FCVAR_NONE | 0 | integer | Rendering - controls visualizeproplightcaching. generated |
| 2356 | r_visualizetraces srv cl FCVAR_CHEAT | 0 | integer | Rendering - controls visualizetraces. generated |
| 2357 | r_WaterDrawReflection cl FCVAR_NONE | 1 | none | Enable water reflection |
| 2358 | r_WaterDrawRefraction cl FCVAR_NONE | 1 | none | Enable water refraction |
| 2359 | r_waterforceexpensive cl FCVAR_NONE | 0 | integer | Rendering - controls waterforceexpensive. generated |
| 2360 | r_waterforcereflectentities cl FCVAR_NONE | 0 | integer | Rendering - controls waterforcereflectentities. generated |
| 2361 | r_worldlistcache cl FCVAR_NONE | 1 | integer | Rendering - controls worldlistcache. generated |
| 2362 | radialmenu cl FCVAR_NONE | Command | none | Opens a radial menu |
| 2363 | radius_damage_show_hits srv FCVAR_REPLICATED FCVAR_CHEAT | 0 | 0 or 1 | toggles radius damage hits (1 = on, 0 = off). generated |
| 2364 | ragdoll_collide srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 0 | none | none |
| 2365 | ragdoll_door_uncollide_time srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 4.0 | number (float) | the time for door uncollide. generated |
| 2366 | ragdoll_force_to_sleep_time srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 10 | integer | the time for force to sleep. generated |
| 2367 | ragdoll_self_collision srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 1 | none | none |
| 2368 | ragdoll_sleepaftertime srv cl FCVAR_REPLICATED | 5 | none | After this many seconds of being basically stationary, the ragdoll will go to sleep. |
| 2369 | ragdoll_slowdown srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 1.0 | none | none |
| 2370 | ragdoll_slowdown_time srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 5.0 | number (float) | the time for slowdown. generated |
| 2371 | ragdoll_velocity_multiplier cl FCVAR_CLIENTDLL FCVAR_CHEAT | 0 | none | Acceleration to last living velocity given to new ragdolls |
| 2372 | rangefinder srv FCVAR_CHEAT | Command | none | Measures distance along a ray |
| 2373 | rcon_password eng FCVAR_DONTRECORD FCVAR_RELEASE FCVAR_SERVER_CANNOT_QUERY | 2914772 | none | remote console password. |
| 2374 | recompute_speed eng FCVAR_CHEAT | Command | none | Recomputes clock speed (for debugging purposes). |
| 2375 | reload eng FCVAR_NONE | Command | none | Reload the most recent saved game (add setpos to jump to current view position on reload). |
| 2376 | removeid eng FCVAR_NONE | Command | none | Remove a user ID from the ban list. |
| 2377 | removeip eng FCVAR_NONE | Command | none | Remove an IP address from the ban list. |
| 2378 | report srv FCVAR_NONE | Command | Optional: <player_filter> [section] (player name or 'me'/'all'/'survivor'; optional section keyword). | Prints a player stat report to the console; can filter by player name ('me', 'all', 'survivor', or a specific name) and report section ('injuries', 'victims', 'death', 'medic', 'skill'). generated |
| 2379 | report_cliententitysim cl FCVAR_CHEAT | 0 | none | List all clientside simulations and time - will report and turn itself off. |
| 2380 | report_clientthinklist cl FCVAR_CHEAT | 0 | none | List all clientside entities thinking and time - will report and turn itself off. |
| 2381 | report_entities srv FCVAR_CHEAT | Command | none | Lists all entities |
| 2382 | report_simthinklist srv FCVAR_NONE | Command | none | Lists all simulating/thinking entities |
| 2383 | report_soundpatch srv FCVAR_NONE | Command | none | reports sound patch count |
| 2384 | report_touchlinks srv FCVAR_CHEAT | Command | none | Lists all touchlinks |
| 2385 | rescue_distance srv FCVAR_CHEAT | 4500 | none | Living survivors must travel this far past a dead survivor's corpse to be able to rescue him |
| 2386 | rescue_finale_ignore_distance srv FCVAR_CHEAT | 4000 | none | If living survivors are this far past a rescuable survivor, he stops calling for help |
| 2387 | rescue_finale_spawn_range srv FCVAR_CHEAT | 4000 | none | info_survivor_rescue ents will be considered if they are this close to the leading survivor |
| 2388 | rescue_ignore_distance srv FCVAR_CHEAT | 2000 | none | If living survivors are this far past a rescuable survivor, he stops calling for help |
| 2389 | rescue_interval srv FCVAR_CHEAT | 2.5 | none | Dead survivors are checked to start calling for help this often |
| 2390 | rescue_min_dead_time srv FCVAR_CHEAT | 60 | none | Duration in seconds a survivor must be dead before being rescuable |
| 2391 | rescue_range srv FCVAR_CHEAT | 1000 | none | if a survivor gets this close to an active info_survivor_rescue, it will be triggered |
| 2392 | rescue_show srv FCVAR_CHEAT | Command | none | Shows debugging info for info_survivor_rescue ents |
| 2393 | rescue_show_blocked srv FCVAR_CHEAT | Command | none | Shows bboxes for blocked info_survivor_rescue ents |
| 2394 | rescue_spawn_flow srv FCVAR_CHEAT | 400 | none | info_survivor_rescue ents will be considered if they are no more than this far ahead in flow distance from the leading survivor |
| 2395 | rescue_spawn_range srv FCVAR_CHEAT | 2000 | none | info_survivor_rescue ents will be considered if they are this close to the leading survivor |
| 2396 | rescue_update_nav srv FCVAR_CHEAT | Command | none | Updates RESCUE_CLOSET nav flags |
| 2397 | rescue_yell_delay srv FCVAR_CHEAT | 1 | none | Delay before yelling when activating |
| 2398 | rescue_yell_interval srv FCVAR_CHEAT | 6 | none | Interval at which an info_survivor_rescue yells for help |
| 2399 | reset_gameconvars eng FCVAR_CHEAT | Command | none | Reset a bunch of game convars to default values |
| 2400 | reset_spawnmenu_counts cl FCVAR_NONE | Command | No arguments. | Iterates all connected players and resets their spawn-menu stat counters (slots 0x18 through 0x1e) to zero via the stats interface. generated |
| 2401 | Reset_Steam_Stats cl FCVAR_DEVELOPMENTONLY | Command | none | Resets your currently signed in Steam stats!!! |
| 2402 | respawn_entities srv FCVAR_SPONLY FCVAR_CHEAT | Command | none | Respawn all the entities in the map. |
| 2403 | restart eng FCVAR_NONE | Command | none | Restart the game on the same level (add setpos to jump to current view position on restart). |
| 2404 | rope_averagelight cl FCVAR_NONE | 1 | none | Makes ropes use average of cubemap lighting instead of max intensity. |
| 2405 | rope_collide cl FCVAR_NONE | 1 | none | Collide rope with the world |
| 2406 | rope_rendersolid cl FCVAR_NONE | 1 | integer | Rope - controls rendersolid. generated |
| 2407 | rope_shake cl FCVAR_NONE | 0 | integer | Rope - controls shake. generated |
| 2408 | rope_smooth cl FCVAR_NONE | 1 | none | Do an antialiasing effect on ropes |
| 2409 | rope_smooth_enlarge cl FCVAR_NONE | 1.4 | none | How much to enlarge ropes in screen space for antialiasing effect |
| 2410 | rope_smooth_maxalpha cl FCVAR_NONE | 0.5 | none | Alpha for rope antialiasing effect |
| 2411 | rope_smooth_maxalphawidth cl FCVAR_NONE | 1.75 | number (float) | Rope - controls smooth maxalphawidth. generated |
| 2412 | rope_smooth_minalpha cl FCVAR_NONE | 0.2 | none | Alpha for rope antialiasing effect |
| 2413 | rope_smooth_minwidth cl FCVAR_NONE | 0.3 | none | When using smoothing, this is the min screenspace width it lets a rope shrink to |
| 2414 | rope_solid_maxalpha cl FCVAR_NONE | 1 | integer | Rope - controls solid maxalpha. generated |
| 2415 | rope_solid_maxwidth cl FCVAR_NONE | 1 | integer | Rope - controls solid maxwidth. generated |
| 2416 | rope_solid_minalpha cl FCVAR_NONE | 0.0 | number (float) | Rope - controls solid minalpha. generated |
| 2417 | rope_solid_minwidth cl FCVAR_NONE | 0.3 | number (float) | Rope - controls solid minwidth. generated |
| 2418 | rope_subdiv cl FCVAR_MATERIAL_SYSTEM_THREAD | 2 | min 0, max 8 | Rope subdivision amount |
| 2419 | rope_wind_dist cl FCVAR_NONE | 1000 | none | Don't use CPU applying small wind gusts to ropes when they're past this distance. |
| 2420 | rpt_vprof_time eng FCVAR_HIDDEN FCVAR_DONTRECORD | 0.25 | number (float) | the time for vprof. generated |
| 2421 | rr_debugplayer srv FCVAR_NONE | -1 | none | Player entindex for which to print speech attempts (0 for all) |
| 2422 | rr_debugresponseconcept srv FCVAR_NONE | 13973954 | none | If set, rr_debugresponses will print only responses testing for the specified concept |
| 2423 | rr_debugresponseconcept_exclude srv FCVAR_NONE | Command | none | Set a list of concepts to exclude from rr_debugresponseconcept. Separate multiple concepts with spaces. Call with no arguments to see current list. Call 'rr_debug_responseconcept_exclude !' to reset. |
| 2424 | rr_debugresponses srv FCVAR_NONE | 0 | none | Show verbose matching output (1 for simple, 2 for rule scoring, 3 for noisy). If set to 4, it will only show response success/failure for npc_selected NPCs. |
| 2425 | rr_debugrule srv FCVAR_NONE | 13973954 | none | If set to the name of the rule, that rule's score will be shown whenever a concept is passed into the response rules system. |
| 2426 | rr_dumpresponses srv FCVAR_NONE | 0 | none | Dump all response_rules.txt and rules (requires restart) |
| 2427 | rr_followup_maxdist srv FCVAR_CHEAT | 1800 | none | 'then ANY' or 'then ALL' response followups will be dispatched only to characters within this distance. |
| 2428 | rr_forceconcept srv FCVAR_CHEAT | Command | none | fire a response concept directly at a given character. USAGE: rr_forceconcept <target> <concept> "criteria1:value1,criteria2:value2,..." criteria values are optional. target may also be 'any', 'all', etc. |
| 2429 | rr_reloadresponsesystems srv FCVAR_NONE | Command | none | Reload all response system scripts. |
| 2430 | rr_remarkable_maxdist srv FCVAR_CHEAT | 1500 | none | info_remarkables more distant than this from a player will not even be tested to see if a rule matches them. |
| 2431 | rr_remarkable_world_entities_replay_limit srv FCVAR_CHEAT | 1 | none | TLK_REMARKs will be dispatched no more than this many times for any given info_remarkable |
| 2432 | rr_thenany_score_slop srv FCVAR_ARCHIVE FCVAR_CHEAT | 0.0 | none | When computing respondents for a 'THEN ANY' rule, all rule-matching scores within this much of the best score will be considered. |
| 2433 | +score cl FCVAR_NONE | Command | none | none |
| 2434 | +showscores cl FCVAR_NONE | Command | none | none |
| 2435 | +showstats cl FCVAR_DEVELOPMENTONLY | Command | none | none |
| 2436 | +speed cl FCVAR_NONE | Command | none | none |
| 2437 | +strafe cl FCVAR_NONE | Command | none | none |
| 2438 | -score cl FCVAR_NONE | Command | none | none |
| 2439 | -showscores cl FCVAR_NONE | Command | none | none |
| 2440 | -showstats cl FCVAR_DEVELOPMENTONLY | Command | none | none |
| 2441 | -speed cl FCVAR_NONE | Command | none | none |
| 2442 | -strafe cl FCVAR_NONE | Command | none | none |
| 2443 | say srv FCVAR_NONE | Command | none | Display player message |
| 2444 | say_team srv FCVAR_NONE | Command | none | Display player message to team |
| 2445 | sb_add srv FCVAR_GAMEDLL | Command | none | Add a Survivor Bot. |
| 2446 | sb_all_bot_game srv FCVAR_CHEAT | 0 | none | Allow a server of nothing but bots |
| 2447 | sb_allow_leading srv FCVAR_NONE | 0 | none | If nonzero, SurvivorBots can take the lead and won't always wait behind the lead human player |
| 2448 | sb_allow_shoot_through_survivors srv FCVAR_CHEAT | 1 | none | Allow survivorbots to shoot through fellow survivors |
| 2449 | sb_battlestation_give_up_range_from_human srv FCVAR_CHEAT | 1500 | integer | Survivor bots - controls battlestation give up range from human. generated |
| 2450 | sb_battlestation_human_hold_time srv FCVAR_CHEAT | 4 | none | How long the nearest human must hold their place before SurvivorBots will re-evaluate their Battlestations |
| 2451 | sb_close_checkpoint_door_interval srv FCVAR_CHEAT | 2 | integer | Survivor bots - the interval between occurrences for close checkpoint door. generated |
| 2452 | sb_close_threat_range srv FCVAR_CHEAT | 200 | integer | Survivor bots - the effective range for close threat. generated |
| 2453 | sb_combat_saccade_speed srv FCVAR_CHEAT | 1000 | integer | Survivor bots - movement speed for combat saccade. generated |
| 2454 | sb_crouch srv FCVAR_CHEAT | 0 | none | Forces survivor bots to crouch |
| 2455 | sb_debug_apoproach_wait_time srv FCVAR_CHEAT | 5 | none | How long a SurvivorBot waits once it reaches its debug move-to spot |
| 2456 | sb_debug_buddy srv FCVAR_CHEAT | 0 | 0 or 1 | Survivor bots - toggles buddy (1 = on, 0 = off). generated |
| 2457 | sb_debug_locomotion srv FCVAR_CHEAT | 0 | 0 or 1 | Survivor bots - toggles locomotion (1 = on, 0 = off). generated |
| 2458 | sb_debug_retreat srv FCVAR_CHEAT | 0 | 0 or 1 | Survivor bots - toggles retreat (1 = on, 0 = off). generated |
| 2459 | sb_debug_team_avoidance srv FCVAR_CHEAT | 0 | 0 or 1 | Survivor bots - toggles avoidance (1 = on, 0 = off). generated |
| 2460 | sb_dont_bash srv FCVAR_CHEAT | 0 | none | Force SurvivorBots to not bash |
| 2461 | sb_dont_shoot srv FCVAR_CHEAT | 0 | none | Force SurvivorBots to not fire their weapons |
| 2462 | sb_enforce_proximity_lookat_timeout srv FCVAR_CHEAT | 10 | integer | Survivor bots - controls enforce proximity lookat timeout. generated |
| 2463 | sb_enforce_proximity_range srv FCVAR_CHEAT | 1500 | integer | Survivor bots - the effective range for enforce proximity. generated |
| 2464 | sb_escort srv FCVAR_CHEAT | 0 | integer | Survivor bots - controls escort. generated |
| 2465 | sb_far_hearing_range srv FCVAR_CHEAT | 1500 | integer | Survivor bots - the effective range for far hearing. generated |
| 2466 | sb_flashlight srv FCVAR_CHEAT | 0 | none | Forces survivor bots to use flashlights (-1 to force off) |
| 2467 | sb_follow_stress_factor srv FCVAR_CHEAT | 0.5 | number (float) | Survivor bots - a scaling factor for follow stress. generated |
| 2468 | sb_force_max_intensity srv FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Force intensity of selected SurvivorBot to maximum level. |
| 2469 | sb_friend_immobilized_reaction_time_expert srv FCVAR_CHEAT | 0.5 | none | How quickly a SurvivorBot realizes a friend has been Pounced or Tongued |
| 2470 | sb_friend_immobilized_reaction_time_hard srv FCVAR_CHEAT | 1.0 | none | How quickly a SurvivorBot realizes a friend has been Pounced or Tongued |
| 2471 | sb_friend_immobilized_reaction_time_normal srv FCVAR_CHEAT | 2.0 | none | How quickly a SurvivorBot realizes a friend has been Pounced or Tongued |
| 2472 | sb_friend_immobilized_reaction_time_vs srv FCVAR_CHEAT | 0.5 | none | How quickly a SurvivorBot realizes a friend has been Pounced or Tongued |
| 2473 | sb_friendlyfire srv FCVAR_CHEAT | 0 | integer | Survivor bots - controls friendlyfire. generated |
| 2474 | sb_give srv FCVAR_CHEAT | Command | none | Give an item to each Survivor bot |
| 2475 | sb_give_random_weapon srv FCVAR_CHEAT | Command | none | Give a random weapon to each Survivor bot |
| 2476 | sb_hindrance_range srv FCVAR_CHEAT | 150 | integer | Survivor bots - the effective range for hindrance. generated |
| 2477 | sb_hold_position srv FCVAR_CHEAT | 0 | none | Force SurvivorBots to stand still |
| 2478 | sb_l4d1_survivor_behavior srv FCVAR_CHEAT | 1 | integer | Survivor bots - controls l4d1 survivor behavior. generated |
| 2479 | sb_locomotion_wait_threshold srv FCVAR_CHEAT | 10 | integer | Survivor bots - the threshold for locomotion wait. generated |
| 2480 | sb_max_battlestation_range_from_human srv FCVAR_CHEAT | 750 | integer | Survivor bots - controls max battlestation range from human. generated |
| 2481 | sb_max_scavenge_separation srv FCVAR_CHEAT | 750 | none | SurvivorBots won't scavenge items farther away from the group than this |
| 2482 | sb_max_team_melee_weapons srv FCVAR_CHEAT | 0 | none | The total number of melee weapons allowed on the team. 0 = bots never use melee |
| 2483 | sb_melee_approach_victim srv FCVAR_NONE | 0 | integer | Survivor bots - controls melee approach victim. generated |
| 2484 | sb_min_attention_notice_time srv FCVAR_CHEAT | 0.5 | none | If someone looks at me longer than this, I'll notice |
| 2485 | sb_min_orphan_time_to_cover srv FCVAR_CHEAT | 1 | integer | Survivor bots - controls min orphan time to cover. generated |
| 2486 | sb_minigun_distance srv cl FCVAR_REPLICATED FCVAR_CHEAT | 30.0 | number (float) | Survivor bots - the distance for minigun. generated |
| 2487 | sb_move srv FCVAR_CHEAT | 1 | none | Stop all SurvivorBots from moving |
| 2488 | sb_move_to_cursor srv FCVAR_GAMEDLL | Command | none | Sends survivor bots to cursor target |
| 2489 | sb_narrow_corridor_width srv FCVAR_CHEAT | 100 | integer | Survivor bots - the width for narrow corridor. generated |
| 2490 | sb_near_hearing_range srv FCVAR_CHEAT | 500 | integer | Survivor bots - the effective range for near hearing. generated |
| 2491 | sb_neighbor_range srv FCVAR_CHEAT | 300 | none | How close a friend needs to be to feel safe |
| 2492 | sb_normal_saccade_speed srv FCVAR_CHEAT | 350 | integer | Survivor bots - movement speed for normal saccade. generated |
| 2493 | sb_open_fire srv FCVAR_CHEAT | 0 | none | Forces survivor bots to fire continuously |
| 2494 | sb_path_lookahead_range srv FCVAR_CHEAT | 200 | integer | Survivor bots - the effective range for path lookahead. generated |
| 2495 | sb_perf_collect cl FCVAR_DEVELOPMENTONLY | 0 | none | Collect perf for Steam stats |
| 2496 | sb_perf_crawl srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | If true, survivor bot will be doing a perf-crawl walk through the map |
| 2497 | sb_perf_crawl_ang srv FCVAR_CHEAT | 5 | none | Rotation angles at perf-crawl snapshots in the map |
| 2498 | sb_perf_crawl_dist srv FCVAR_CHEAT | 128 | none | Distance between perf-crawl snapshots in the map |
| 2499 | sb_perf_crawl_time srv FCVAR_CHEAT | 1.0 | none | How much time is spent at each perf-crawl spot/ang in the map |
| 2500 | sb_perf_dump srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | If true, low perf places will be dumped |
| 2501 | sb_perf_dump_bots srv cl FCVAR_REPLICATED FCVAR_CHEAT | 13973954 | none | Which bots to use for dumping: namvet, girl, biker, manager |
| 2502 | sb_perf_dump_low cl FCVAR_DEVELOPMENTONLY | 40 | none | Low perf threshold |
| 2503 | sb_perf_dump_low_dist cl FCVAR_DEVELOPMENTONLY | 64 | none | Dump low perf points at least this distance apart |
| 2504 | sb_pushscale srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1.0 | number (float) | Survivor bots - controls pushscale. generated |
| 2505 | sb_reachability_cache_lifetime srv FCVAR_CHEAT | 3 | integer | Survivor bots - controls reachability cache lifetime. generated |
| 2506 | sb_reachable_cache_paranoia srv FCVAR_NONE | 0 | integer | Survivor bots - controls reachable cache paranoia. generated |
| 2507 | sb_replacement_interval srv FCVAR_CHEAT | 0 | none | Force SurvivorBots to be replaced after this many seconds for stress testing |
| 2508 | sb_rescue_vehicle_loading_range srv FCVAR_CHEAT | 300 | none | How close to the arrival point of the rescue vehicle SurvivorBots try to get |
| 2509 | sb_revive_friend_distance srv FCVAR_CHEAT | 125.0 | number (float) | Survivor bots - the distance for revive friend. generated |
| 2510 | sb_separation_danger_max_range srv FCVAR_CHEAT | 600 | none | A Survivor teammate this far away needs to be gathered back into the group |
| 2511 | sb_separation_danger_min_range srv FCVAR_CHEAT | 200 | none | A Survivor teammate this far away is straying from the group |
| 2512 | sb_separation_range srv FCVAR_CHEAT | 200 | none | Desired distance between Survivors |
| 2513 | sb_show_threat_areas srv FCVAR_CHEAT | 0 | 0 or 1 | Survivor bots - toggles threat areas (1 = on, 0 = off). generated |
| 2514 | sb_sidestep_for_horde srv FCVAR_CHEAT | 0 | none | Allow sidestepping left/right to acquire common infected targets |
| 2515 | sb_skill srv FCVAR_NONE | survivor | string | Survivor bots - controls skill. generated |
| 2516 | sb_stop srv FCVAR_CHEAT | 0 | none | Forces survivor bots to stand still |
| 2517 | sb_takecontrol srv FCVAR_CHEAT | Command | none | Take control of a bot. |
| 2518 | sb_temp_health_consider_factor srv FCVAR_NONE | 0.5 | none | Temporary health is multiplied by this when SurvivorBots consider who needs healing |
| 2519 | sb_threat_close_range srv FCVAR_CHEAT | 150 | none | Very close range for threats |
| 2520 | sb_threat_exposure_stop srv FCVAR_CHEAT | 200000 | integer | Survivor bots - controls threat exposure stop. generated |
| 2521 | sb_threat_exposure_walk srv FCVAR_CHEAT | 50000 | integer | Survivor bots - controls threat exposure walk. generated |
| 2522 | sb_threat_far_range srv FCVAR_CHEAT | 600 | none | Close enough to be a threat if near several other threats |
| 2523 | sb_threat_medium_range srv FCVAR_CHEAT | 300 | none | Too close for comfort, even when neutral |
| 2524 | sb_threat_very_close_range srv FCVAR_CHEAT | 150 | integer | Survivor bots - the effective range for threat very close. generated |
| 2525 | sb_threat_very_far_range srv FCVAR_CHEAT | 1500 | none | Too far to be a threat, even for boss infected |
| 2526 | sb_toughness_buffer srv FCVAR_NONE | 15 | none | How much more SurvivorBots must be hurt to conider themselves equally valid as a healing target |
| 2527 | sb_transition srv FCVAR_NONE | 1 | none | If true, survivor bots will be used as placeholders for survivors who are still changing levels |
| 2528 | sb_unstick srv FCVAR_CHEAT | 1 | integer | Survivor bots - controls unstick. generated |
| 2529 | sb_use_button_range srv FCVAR_CHEAT | 1000 | integer | Survivor bots - the effective range for use button. generated |
| 2530 | sb_use_upgrades srv FCVAR_CHEAT | 1 | 0 or 1 | Survivor bots - toggles upgrades (1 = on, 0 = off). generated |
| 2531 | sb_vomit_blind_time srv FCVAR_CHEAT | 5 | none | How long Boomer vomit/explosion gore blinds us |
| 2532 | sc_draw_inv_slot_glyphs cl FCVAR_ARCHIVE | 0 | none | Whether or not to draw Steam Input glyphs for weapon slots. |
| 2533 | sc_enable cl FCVAR_ARCHIVE FCVAR_SS | 1.0 | none | Enable SteamController |
| 2534 | sc_mouse_sensitivity cl FCVAR_ARCHIVE FCVAR_SS | 0.10 | none | SteamInput global mouse sensitivity factor |
| 2535 | sc_pitch_sensitivity cl FCVAR_ARCHIVE FCVAR_SS | 0.9 | none | SteamController pitch factor. |
| 2536 | sc_pitch_sensitivity_default cl FCVAR_NONE | 0.9 | none | none |
| 2537 | sc_say cl FCVAR_NONE | Command | none | Opens the Steam keyboard for Deck |
| 2538 | sc_yaw_sensitivity cl FCVAR_ARCHIVE FCVAR_SS | 1.0 | none | SteamController yaw factor. |
| 2539 | sc_yaw_sensitivity_default cl FCVAR_NONE | 1.0 | none | none |
| 2540 | scavenge_cluster_bonus_time srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 15 | none | Time added to the clock every time a cluster is cleared (in linear scavenge) |
| 2541 | scavenge_cluster_range_squared srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 100000 | none | Cans closer than this range will be combined into a single cluster. |
| 2542 | scavenge_cluster_remove_on_pour srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 1 | integer | Scavenge mode - controls cluster remove on pour. generated |
| 2543 | scavenge_increment_score srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | Command | none | Increment the scavenge team score |
| 2544 | scavenge_item_respawn_delay srv FCVAR_CHEAT | 20 | none | After being destroyed, time until a scavenge item will respawn |
| 2545 | scavenge_match_finished_delay srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 5 | none | After a match ends, move on to post-round state after this many seconds. |
| 2546 | scavenge_overtime_grace_time srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 1 | none | How long survivors can go without a scavenge item before overtime will end. |
| 2547 | scavenge_round_initial_time srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 90 | none | Initial time on the clock when a scavenge round starts |
| 2548 | scavenge_round_restart_delay srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 10 | none | After a round, restart the round after this many seconds. |
| 2549 | scavenge_round_restart_delay_tied srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 15 | none | After a tie, restart the round after this many seconds. |
| 2550 | scavenge_round_setup_time srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 45 | none | Setup time before the round starts |
| 2551 | scavenge_score_bonus_time srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 20 | none | Time added to the clock every time a team scores |
| 2552 | scavenge_scoreboard_round_sound_effect_interval cl FCVAR_DEVELOPMENTONLY | 0.1 | number (float) | Scavenge mode - the interval between occurrences for scoreboard round sound effect. generated |
| 2553 | scavenge_scoreboard_round_time_effect_delay cl FCVAR_DEVELOPMENTONLY | 0.05 | number (float) | Scavenge mode - the delay before it happens for scoreboard round time effect. generated |
| 2554 | scavenge_scoreboard_round_time_effect_duration cl FCVAR_DEVELOPMENTONLY | 3.0 | number (float) | Scavenge mode - how long it lasts for scoreboard round time effect. generated |
| 2555 | scavenge_scoreboard_survivor_score_effect_delay cl FCVAR_DEVELOPMENTONLY | 0.25 | number (float) | Scavenge mode - the delay before it happens for scoreboard survivor score effect. generated |
| 2556 | scavenge_start srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | Command | none | Force the scavenge round to start |
| 2557 | scavenge_wanderer_respawn_chance srv FCVAR_CHEAT | 3 | none | Percent chance that a new wanderer will spawn in a cleared nav area. |
| 2558 | scenario_end srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | Command | none | Force the current scenario to end |
| 2559 | scene_async_prefetch_spew srv FCVAR_NONE | 0 | none | Display async .ani file loading info. |
| 2560 | scene_clientflex srv cl FCVAR_REPLICATED | 1 | none | Do client side flex animation. |
| 2561 | scene_clientplayback srv FCVAR_NONE | 1 | none | Play all vcds on the clients. |
| 2562 | scene_flush srv FCVAR_NONE | Command | none | Flush all .vcds from the cache and reload from disk. |
| 2563 | scene_forcecombined srv FCVAR_NONE | 0 | none | When playing back, force use of combined .wav files even in english. |
| 2564 | scene_maxcaptionradius srv FCVAR_NONE | 1200 | none | Only show closed captions if recipient is within this many units of speaking actor (0==disabled). |
| 2565 | scene_print srv cl FCVAR_REPLICATED | 0 | none | When playing back a scene, print timing and event info to console. |
| 2566 | scene_showlook srv FCVAR_ARCHIVE | 0 | none | When playing back, show the directions of look events. |
| 2567 | scene_showmoveto srv FCVAR_ARCHIVE | 0 | none | When moving, show the end location. |
| 2568 | scene_showunlock srv FCVAR_ARCHIVE | 0 | none | Show when a vcd is playing but normal AI is running. |
| 2569 | scene_vcdautosave cl FCVAR_NONE | 0 | none | Create a savegame before VCD playback |
| 2570 | scr_centertime cl FCVAR_NONE | 2 | none | none |
| 2571 | script srv FCVAR_CHEAT | Command | none | Run the text as a script |
| 2572 | script_add_debug_filter srv FCVAR_CHEAT | Command | none | Add a filter to the game debug overlay |
| 2573 | script_add_watch srv FCVAR_CHEAT | Command | none | Add a watch to the game debug overlay |
| 2574 | script_add_watch_pattern srv FCVAR_CHEAT | Command | none | Add a watch to the game debug overlay |
| 2575 | script_attach_debugger srv FCVAR_CHEAT | Command | none | Connect the vscript VM to the script debugger |
| 2576 | script_attach_debugger_at_startup srv FCVAR_NONE | 0 | none | none |
| 2577 | script_break_in_native_debugger_on_error srv FCVAR_NONE | 0 | none | none |
| 2578 | script_clear_watches srv FCVAR_CHEAT | Command | none | Clear all watches from the game debug overlay |
| 2579 | script_debug srv FCVAR_CHEAT | Command | none | Toggle the in-game script debug features |
| 2580 | script_dump_all srv FCVAR_CHEAT | Command | none | Dump the state of the VM to the console |
| 2581 | script_execute srv FCVAR_CHEAT | Command | none | Run a vscript file |
| 2582 | script_find srv FCVAR_CHEAT | Command | none | Find a key in the VM |
| 2583 | script_help srv FCVAR_CHEAT | Command | none | Output help for script functions, optionally with a search string |
| 2584 | script_reload_code srv FCVAR_CHEAT | Command | none | Execute a vscript file, replacing existing functions with the functions in the run script |
| 2585 | script_reload_enity_code srv FCVAR_CHEAT | Command | none | Execute all of this entity's VScripts, replacing existing functions with the functions in the run scripts |
| 2586 | script_reload_think srv FCVAR_CHEAT | Command | none | Execute an activation script, replacing existing functions with the functions in the run script |
| 2587 | script_remove_debug_filter srv FCVAR_CHEAT | Command | none | Remove a filter from the game debug overlay |
| 2588 | script_remove_watch srv FCVAR_CHEAT | Command | none | Remove a watch from the game debug overlay |
| 2589 | script_remove_watch_pattern srv FCVAR_CHEAT | Command | none | Remove a watch from the game debug overlay |
| 2590 | script_resurrect_unreachable srv FCVAR_CHEAT | Command | none | Use the garbage collector to track down reference cycles |
| 2591 | script_trace_disable srv FCVAR_CHEAT | Command | none | Turn off a particular trace output by file or function name |
| 2592 | script_trace_disable_all srv FCVAR_CHEAT | Command | none | Turn off all trace output |
| 2593 | script_trace_disable_key srv FCVAR_CHEAT | Command | none | Turn off a particular trace output by table/instance |
| 2594 | script_trace_enable srv FCVAR_CHEAT | Command | none | Turn on a particular trace output by file or function name |
| 2595 | script_trace_enable_all srv FCVAR_CHEAT | Command | none | Turn on all trace output |
| 2596 | script_trace_enable_key srv FCVAR_CHEAT | Command | none | Turn on a particular trace output by table/instance |
| 2597 | scripted_mode_activate srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | Command | none | Activate scripted mode. |
| 2598 | scripted_mode_increment_stage srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | Command | none | Force the scripted mode to move to the next stage in the script. |
| 2599 | scripted_mode_shutdown srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | Command | none | Shutdown scripted mode. |
| 2600 | scripted_user_func srv FCVAR_NONE | Command | none | Call script from this user, with the value |
| 2601 | scriptedmode_journal srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | Command | none | Toggle journaling - defaults to logging special location. |
| 2602 | select_cliff srv FCVAR_CHEAT | Command | none | Selects all NAV_MESH_CLIFF areas. |
| 2603 | select_invalid_finale_nospawn srv FCVAR_CHEAT | Command | none | Selects all FINALE_NOSPAWN areas that aren't also FINALE. |
| 2604 | select_with_attribute srv FCVAR_CHEAT | Command | none | Selects areas with the given attribute. |
| 2605 | sensitivity cl FCVAR_ARCHIVE | 3 | min 0.0001, max 10000000 | Mouse sensitivity. |
| 2606 | server_game_time srv FCVAR_NONE | Command | none | Gives the game time in seconds (server's curtime) |
| 2607 | servercfgfile srv FCVAR_NONE | server.cfg | none | none |
| 2608 | setang srv FCVAR_CHEAT | Command | none | Snap player eyes to specified pitch yaw <roll:optional> (must have sv_cheats). |
| 2609 | setang_exact srv FCVAR_CHEAT | Command | none | Snap player eyes and orientation to specified pitch yaw <roll:optional> (must have sv_cheats). |
| 2610 | setmaster eng FCVAR_NONE | Command | none | add/remove/enable/disable master servers |
| 2611 | setmodel srv FCVAR_CHEAT | Command | none | Changes's player's model |
| 2612 | setpause eng FCVAR_NONE | Command | none | Set the pause state of the server. |
| 2613 | setpos srv FCVAR_CHEAT | Command | none | Move player to specified origin (must have sv_cheats). |
| 2614 | setpos_exact srv FCVAR_CHEAT | Command | none | Move player to an exact specified origin (must have sv_cheats). |
| 2615 | setpos_player srv FCVAR_CHEAT | Command | none | Move specified player to specified origin (must have sv_cheats). |
| 2616 | sfm_record_hz cl FCVAR_NONE | 30 | none | none |
| 2617 | shake srv FCVAR_CHEAT | Command | none | Shake the screen. |
| 2618 | shake_show cl FCVAR_NONE | 0 | none | Displays a list of the active screen shakes. |
| 2619 | shake_stop cl FCVAR_CHEAT | Command | none | Stops all active screen shakes. |
| 2620 | shotgun_reload_cancel_delay srv cl FCVAR_REPLICATED | 0.5 | none | On reload from empty, time before a fire command is recognized to cancel the reload. |
| 2621 | shout_going_to_die_interval srv FCVAR_CHEAT | 20 | integer | the interval between occurrences for going to die. generated |
| 2622 | shout_make_way_interval srv FCVAR_CHEAT | 2 | integer | the interval between occurrences for make way. generated |
| 2623 | shout_max_warn_range srv FCVAR_CHEAT | 2000 | integer | the effective range for max warn. generated |
| 2624 | shout_min_special_warn_interval srv FCVAR_CHEAT | 5 | integer | the interval between occurrences for min special warn. generated |
| 2625 | shout_min_use_range srv FCVAR_CHEAT | 200 | integer | the effective range for min use. generated |
| 2626 | shout_min_warn_interval srv FCVAR_CHEAT | 10 | integer | the interval between occurrences for min warn. generated |
| 2627 | shout_threat_range srv FCVAR_CHEAT | 500 | integer | the effective range for threat. generated |
| 2628 | shout_view_motion_threshold srv FCVAR_CHEAT | 0.01 | number (float) | the threshold for view motion. generated |
| 2629 | shout_view_target_threahold srv FCVAR_CHEAT | 0.01 | none | none |
| 2630 | show_addon_load_order eng FCVAR_NONE | Command | none | Display's the load order for custom addon files. |
| 2631 | show_addon_metadata eng FCVAR_NONE | Command | none | Display's the collected metadata for custom addon files. |
| 2632 | show_menu cl FCVAR_NONE | Command | none | Opens a menu |
| 2633 | showinfo cl FCVAR_NONE | Command | none | Shows a info panel: <type> <title> <message> [<command>] |
| 2634 | showpanel cl FCVAR_NONE | Command | none | Shows a viewport panel <name> |
| 2635 | showparticlecounts cl FCVAR_NONE | 0 | none | Display number of particles drawn per frame |
| 2636 | showschemevisualizer cl FCVAR_NONE | Command | none | Show borders, fonts and colors for a particular scheme. The default is ClientScheme.res |
| 2637 | ShowSteamStatsSessionID cl FCVAR_DEVELOPMENTONLY | Command | none | Prints out the client and server session ID's (developer convar must be set to non-zero). |
| 2638 | showtriggers srv FCVAR_CHEAT | 0 | none | Shows trigger brushes |
| 2639 | showtriggers_toggle srv FCVAR_CHEAT | Command | none | Toggle show triggers |
| 2640 | singlestep eng FCVAR_CHEAT | 0 | none | Run engine in single step mode ( set next to 1 to advance a frame ) |
| 2641 | sk_autoaim_mode srv cl FCVAR_ARCHIVE FCVAR_REPLICATED | 1 | none | none |
| 2642 | sk_player_arm srv FCVAR_NONE | 1 | none | none |
| 2643 | sk_player_chest srv FCVAR_NONE | 1 | none | none |
| 2644 | sk_player_head srv FCVAR_NONE | 2 | none | none |
| 2645 | sk_player_leg srv FCVAR_NONE | 1 | none | none |
| 2646 | sk_player_stomach srv FCVAR_NONE | 1 | none | none |
| 2647 | skill srv eng FCVAR_ARCHIVE | 1 | min 1, max 3 | Game skill level (1-3). |
| 2648 | slot0 cl FCVAR_SERVER_CAN_EXECUTE | Command | No arguments. | Selects inventory slot 0 (grenade/throwable quick-select) via CHudWeaponSelection. generated |
| 2649 | slot1 cl FCVAR_SERVER_CAN_EXECUTE | Command | No arguments. | Selects inventory slot 1 (primary weapon quick-select) via CHudWeaponSelection. generated |
| 2650 | slot10 cl FCVAR_SERVER_CAN_EXECUTE | Command | No arguments. | Selects inventory slot 10 via CHudWeaponSelection. generated |
| 2651 | slot2 cl FCVAR_SERVER_CAN_EXECUTE | Command | No arguments. | Selects inventory slot 2 (secondary weapon quick-select) via CHudWeaponSelection. generated |
| 2652 | slot3 cl FCVAR_SERVER_CAN_EXECUTE | Command | No arguments. | Selects inventory slot 3 (melee weapon quick-select) via CHudWeaponSelection. generated |
| 2653 | slot4 cl FCVAR_SERVER_CAN_EXECUTE | Command | No arguments. | Selects inventory slot 4 (health item quick-select) via CHudWeaponSelection. generated |
| 2654 | slot5 cl FCVAR_SERVER_CAN_EXECUTE | Command | No arguments. | Selects inventory slot 5 via CHudWeaponSelection. generated |
| 2655 | slot6 cl FCVAR_SERVER_CAN_EXECUTE | Command | No arguments. | Selects inventory slot 6 via CHudWeaponSelection. generated |
| 2656 | slot7 cl FCVAR_SERVER_CAN_EXECUTE | Command | No arguments. | Selects inventory slot 7 via CHudWeaponSelection. generated |
| 2657 | slot8 cl FCVAR_SERVER_CAN_EXECUTE | Command | No arguments. | Selects inventory slot 8 via CHudWeaponSelection. generated |
| 2658 | slot9 cl FCVAR_SERVER_CAN_EXECUTE | Command | No arguments. | Selects inventory slot 9 via CHudWeaponSelection. generated |
| 2659 | Smoker_escape_range srv FCVAR_CHEAT | 750 | integer | Smoker - the effective range for escape. generated |
| 2660 | smoker_pz_claw_dmg srv cl FCVAR_REPLICATED FCVAR_CHEAT | 4 | none | Amount of damage done by a PZ smoker's regular melee attack |
| 2661 | smoker_tongue_delay srv FCVAR_CHEAT | 1.5 | number (float) | Smoker - the delay before it happens for tongue. generated |
| 2662 | smoothstairs srv cl FCVAR_REPLICATED | 1 | none | Smooth player eye z coordinate when traversing stairs. |
| 2663 | snapto cl FCVAR_NONE | Command | No arguments. | Toggles the snap-to-grid flag in the view angle system based on whether the player is not currently using a controller. generated |
| 2664 | snd_foliage_db_loss eng FCVAR_CHEAT | 4 | none | foliage dB loss per 1200 units |
| 2665 | snd_gain eng FCVAR_CHEAT | 1 | integer | Sound - controls gain. generated |
| 2666 | snd_gain_max eng FCVAR_CHEAT | 1 | integer | Sound - the maximum value for gain. generated |
| 2667 | snd_gain_min eng FCVAR_CHEAT | 0.01 | number (float) | Sound - the minimum value for gain. generated |
| 2668 | snd_play_in_out srv FCVAR_CHEAT | Command | none | Plays one of two sounds from entity depending on players in/out location |
| 2669 | snd_playsounds cl FCVAR_SERVER_CAN_EXECUTE FCVAR_CLIENTCMD_CAN_EXECUTE | Command | none | Play sounds from the game sounds txt file at a given location |
| 2670 | snd_refdb eng FCVAR_CHEAT | 60 | none | Reference dB at snd_refdist |
| 2671 | snd_refdist eng FCVAR_CHEAT | 36 | none | Reference distance for snd_refdb |
| 2672 | snd_restart eng FCVAR_NONE | Command | none | Restart sound system. |
| 2673 | snd_set_custom_zombat_suffix srv FCVAR_CHEAT | Command | none | Overrides the per campaign zombat music suffix |
| 2674 | snd_setsoundparam cl FCVAR_SERVER_CAN_EXECUTE FCVAR_CLIENTCMD_CAN_EXECUTE | Command | none | Set a sound paramater |
| 2675 | snd_vox_captiontrace eng FCVAR_NONE | 0 | none | Shows sentence name for sentences which are set not to show captions. |
| 2676 | snd_vox_globaltimeout eng FCVAR_NONE | 300 | integer | Sound - controls vox globaltimeout. generated |
| 2677 | snd_vox_sectimetout eng FCVAR_NONE | 300 | integer | Sound - controls vox sectimetout. generated |
| 2678 | snd_vox_seqtimetout eng FCVAR_NONE | 300 | integer | Sound - controls vox seqtimetout. generated |
| 2679 | soundpatch_captionlength srv cl FCVAR_REPLICATED | 2.0 | none | How long looping soundpatch captions should display for. |
| 2680 | soundscape_debug srv FCVAR_CHEAT | 0 | none | When on, draws lines to all env_soundscape entities. Green lines show the active soundscape, red lines show soundscapes that aren't in range, and white lines show soundscapes that are in range, but not the active soundscape. |
| 2681 | soundscape_dumpclient cl FCVAR_CHEAT | Command | none | Dumps the client's soundscape data. |
| 2682 | soundscape_fadetime cl FCVAR_CHEAT | 3.0 | none | Time to crossfade sound effects between soundscapes |
| 2683 | soundscape_flush srv FCVAR_NONE | Command | none | Flushes the server & client side soundscapes |
| 2684 | soundscape_message cl FCVAR_NONE | 0 | none | none |
| 2685 | soundscape_radius_debug cl FCVAR_CHEAT | 0 | none | Prints current volume of radius sounds |
| 2686 | spawn_behind_survivors_distance srv FCVAR_CHEAT | 0 | integer | Spawn - the distance for behind survivors. generated |
| 2687 | spawnboomermenu cl FCVAR_NONE | Command | none | Show the Spawn Mode menu for boomers |
| 2688 | spawnchargermenu cl FCVAR_NONE | Command | none | Show the Spawn Mode menu for chargers |
| 2689 | spawnhuntermenu cl FCVAR_NONE | Command | none | Show the Spawn Mode menu for hunters |
| 2690 | spawnjockeymenu cl FCVAR_NONE | Command | none | Show the Spawn Mode menu for jockeys |
| 2691 | spawnmodemenu cl FCVAR_NONE | Command | none | Show the Spawn Mode menu |
| 2692 | spawnsmokermenu cl FCVAR_NONE | Command | none | Show the Spawn Mode menu for smokers |
| 2693 | spawnspittermenu cl FCVAR_NONE | Command | none | Show the Spawn Mode menu for spitters |
| 2694 | spec_allowroaming cl FCVAR_ARCHIVE FCVAR_USERINFO | 0 | none | none |
| 2695 | spec_autodirector cl FCVAR_CLIENTDLL FCVAR_CLIENTCMD_CAN_EXECUTE | 1 | none | Auto-director chooses best view modes while spectating |
| 2696 | spec_centerchasecam cl FCVAR_ARCHIVE | 0 | none | Looks at the target player's center, instead of his eye position, in chase came mode |
| 2697 | spec_chasedistance cl FCVAR_NONE | 96 | min 16, max 296 | Chase cam's ideal distance from target |
| 2698 | spec_chasedistancestep cl FCVAR_ARCHIVE | 10 | none | Amount to adjust the chase cam's distance on a zoom request |
| 2699 | spec_cinematic cl FCVAR_ARCHIVE FCVAR_USERINFO | 0 | none | none |
| 2700 | spec_closeup_range cl FCVAR_NONE | 10 | none | Range at which we framing the head of our subject |
| 2701 | spec_filter srv FCVAR_NONE | any | none | Spectate a subset of all players (any\|human\|bot\|survivor\|infected) |
| 2702 | spec_filter_infected srv FCVAR_NONE | any | none | Spectate filter for infected players (any\|human\|bot\|survivor\|infected) |
| 2703 | spec_filter_survivors srv FCVAR_NONE | survivor | none | Spectate filter for survivor players (any\|human\|bot\|survivor\|infected) |
| 2704 | spec_freeze_distance_max cl FCVAR_CHEAT | 200 | none | Maximum random distance from the target to stop when framing them in observer freeze cam. |
| 2705 | spec_freeze_distance_min cl FCVAR_CHEAT | 96 | none | Minimum random distance from the target to stop when framing them in observer freeze cam. |
| 2706 | spec_freeze_time srv cl FCVAR_REPLICATED FCVAR_CHEAT | 4.0 | none | Time spend frozen in observer freeze cam. |
| 2707 | spec_freeze_traveltime srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.4 | min 0.01 | Time taken to zoom in to frame a target in observer freeze cam. |
| 2708 | spec_help cl FCVAR_CLIENTCMD_CAN_EXECUTE | Command | none | Show spectator help screen |
| 2709 | spec_keep_team_cc cl FCVAR_CHEAT | 1 | none | Use team color correction even when spectating in vs mode |
| 2710 | spec_keep_team_glows cl FCVAR_CHEAT | 1 | none | Use team glows even when spectating in vs mode |
| 2711 | spec_lockedchasecam cl FCVAR_NONE | 1 | none | Spectator chase camera centers behind the spectated player |
| 2712 | spec_lockedchasecam_center_speed cl FCVAR_NONE | 1.5 | min 0.01 | Controls rate that camera is centered on the target |
| 2713 | spec_lockedchasecam_delay cl FCVAR_NONE | 3 | none | Locked chasecam doesn't auto-center this many seconds after mouse movement |
| 2714 | spec_lockedchasecam_pitch cl FCVAR_NONE | 15 | none | none |
| 2715 | spec_lockedchasecam_yaw cl FCVAR_NONE | 15 | none | none |
| 2716 | spec_longshot_range cl FCVAR_NONE | 75 | none | Range at which we framing the whole body of our subject |
| 2717 | spec_max_tracking_error cl FCVAR_NONE | 1000 | none | none |
| 2718 | spec_menu cl FCVAR_CLIENTCMD_CAN_EXECUTE | Command | none | Activates spectator menu |
| 2719 | spec_mode cl FCVAR_CLIENTCMD_CAN_EXECUTE | Command | none | Set spectator mode |
| 2720 | spec_next cl FCVAR_CLIENTCMD_CAN_EXECUTE | Command | none | Spectate next player |
| 2721 | spec_player cl FCVAR_CLIENTCMD_CAN_EXECUTE | Command | none | Spectate player by name |
| 2722 | spec_pos cl FCVAR_NONE | Command | none | dump position and angles to the console |
| 2723 | spec_prev cl FCVAR_CLIENTCMD_CAN_EXECUTE | Command | none | Spectate previous player |
| 2724 | spec_scoreboard cl FCVAR_CLIENTDLL FCVAR_ARCHIVE | 0 | none | none |
| 2725 | spec_target srv FCVAR_NONE | Command | Optional: <player_name> (name of the player to spectate; omit to use eye-trace targeting). | Sets the observer's spectator target: with no argument performs a trace from the player's eye and targets whatever entity is hit; with a player name targets that player. generated |
| 2726 | spec_target_clear srv FCVAR_NONE | Command | No arguments. | Clears the command client's current spectator target, returning the observer to free-roam mode. generated |
| 2727 | spec_track cl FCVAR_NONE | 0 | none | Tracks an entity in spec mode |
| 2728 | spec_tracking_power cl FCVAR_NONE | 5 | none | none |
| 2729 | spew_consolelog_to_debugstring eng FCVAR_NONE | 0 | none | Send console log to PLAT_DebugString() |
| 2730 | spike eng FCVAR_CHEAT | Command | none | generates a fake spike |
| 2731 | spit_scaling_min_scale srv FCVAR_GAMEDLL FCVAR_RELEASE | 0.5 | min 0.1, max 1 | minimum percent of maximum common dps required to start scaling down spit damage |
| 2732 | spitter_pz_claw_dmg srv cl FCVAR_REPLICATED FCVAR_CHEAT | 4 | none | Amount of damage done by a PZ spitter's regular melee attack |
| 2733 | ss_debug_draw_player cl FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | -1 | none | none |
| 2734 | ss_map eng FCVAR_DONTRECORD | Command | none | Start playing on specified map with max allowed splitscreen players. |
| 2735 | ss_mimic cl FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 0 | none | Split screen users mimic base player's CUserCmds |
| 2736 | ss_splitmode cl FCVAR_ARCHIVE | 0 | none | Two player split screen mode (0 - recommended settings base on the width, 1 - horizontal, 2 - vertical (only allowed in widescreen) |
| 2737 | ss_teleport cl FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | Command | none | Teleport other splitscreen player to my location. |
| 2738 | ss_verticalsplit cl FCVAR_NONE | 0 | none | Two player split screen uses vertical split (do not set this directly, use ss_splitmode instead). |
| 2739 | ss_voice_hearpartner eng FCVAR_NONE | 0 | none | Route voice between splitscreen players on same system. |
| 2740 | star_memory eng FCVAR_NONE | Command | none | Dump memory stats |
| 2741 | stats eng FCVAR_NONE | Command | none | Prints server performance variables |
| 2742 | stats_highlight_interval cl FCVAR_NONE | 10 | none | Interval between hightlight screens in the transition stats panel |
| 2743 | stats_nexthighlight cl FCVAR_NONE | Command | No arguments. | Advances to the next stat-highlight entry in the end-of-round stats panel and refreshes the display. generated |
| 2744 | stats_show_empty cl FCVAR_CHEAT | 0 | 0 or 1 | toggles stats empty (1 = on, 0 = off). generated |
| 2745 | status eng FCVAR_NONE | Command | none | Display map and connection status. |
| 2746 | steam_controller_haptics srv cl FCVAR_REPLICATED FCVAR_RELEASE | 1 | none | none |
| 2747 | steam_stats_write_to_keyvalue cl FCVAR_DEVELOPMENTONLY | 0 | none | If enabled, steam stats will be written to a keyvalue. |
| 2748 | steamworks_client_sessionid cl FCVAR_HIDDEN | 0 | none | The client session ID for the new steam works gamestats. |
| 2749 | steamworks_immediate_upload srv cl FCVAR_HIDDEN FCVAR_REPLICATED | 1 | none | If set to zero the stats will only be uploaded at the end of the session. If set to non-zero, stats will immediately be uploaded. |
| 2750 | steamworks_server_sessionid srv cl FCVAR_HIDDEN FCVAR_REPLICATED | 0 | none | The server session ID for the new steam works gamestats. |
| 2751 | steamworks_show_uploads srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 0 | none | If set to non-zero, will show when submitting tables. |
| 2752 | steamworks_stats_disable srv cl FCVAR_HIDDEN FCVAR_REPLICATED | 0 | none | If set to non-zero then no steam works game stats will be used. |
| 2753 | step_spline srv FCVAR_NONE | 0 | none | none |
| 2754 | still_vel_limit srv cl FCVAR_REPLICATED | 5 | none | if player velocity is lower than this, he is 'still' |
| 2755 | still_view_accel_limit srv cl FCVAR_REPLICATED | 1500 | none | if player's view is accelerating less than this, his view is 'still' |
| 2756 | stopsoundscape cl FCVAR_CHEAT | Command | none | Stops all soundscape processing and fades current looping sounds |
| 2757 | stringtable_alwaysrebuilddictionaries eng FCVAR_NONE | 0 | none | Rebuild dictionary file on every level load |
| 2758 | stringtable_usedictionaries eng FCVAR_NONE | 1 | none | Use dictionaries for string table networking |
| 2759 | stringtabledictionary eng FCVAR_NONE | Command | none | Create dictionary for current strings. |
| 2760 | stuffcmds eng FCVAR_NONE | Command | none | Parses and stuffs command line + commands to command buffer. |
| 2761 | suitvolume srv FCVAR_ARCHIVE | 0.25 | none | none |
| 2762 | surfaceprop srv FCVAR_CHEAT | Command | none | Reports the surface properties at the cursor |
| 2763 | survival_boomer_limit_increase srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 0 | none | After each special wave, increase max boomers by this amount. |
| 2764 | survival_charger_limit_increase srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 0 | none | After each special wave, increase max chargers by this amount. |
| 2765 | survival_generate_fake_times srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED FCVAR_CHEAT | 1 | none | none |
| 2766 | survival_horde_stage_interval srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 60 | none | Seconds between horde attacks |
| 2767 | survival_horde_stage_interval_decay srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 2 | none | After each horde attack, reduce the interval by this many seconds |
| 2768 | survival_hunter_limit_increase srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 1 | none | After each special wave, increase max hunters by this amount. |
| 2769 | survival_jockey_limit_increase srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 1 | none | After each special wave, increase max jockeys by this amount. |
| 2770 | survival_lull_time srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 15 | none | Lull duration between survival waves. |
| 2771 | survival_lull_time_increment srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 15 | none | Increment for the lull time per wave. |
| 2772 | survival_lull_time_max srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 60 | none | Max lull duration. |
| 2773 | survival_max_boomers srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 2 | none | Max boomers alive at one time. |
| 2774 | survival_max_chargers srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 2 | none | Max chargers alive at one time. |
| 2775 | survival_max_hunters srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 3 | none | Max hunters alive at one time. |
| 2776 | survival_max_jockeys srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 2 | none | Max jockeys alive at one time. |
| 2777 | survival_max_smokers srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 4 | none | Max smokers alive at one time. |
| 2778 | survival_max_specials srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 8 | none | Max number of special zombies alive at one time. |
| 2779 | survival_max_spitters srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 3 | none | Max spitters alive at one time. |
| 2780 | survival_round_restart_delay srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 15 | none | After a loss, restart the round after this many seconds. |
| 2781 | survival_smoker_limit_increase srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 1 | none | After each special wave, increase max smokers by this amount. |
| 2782 | survival_special_limit_increase srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 1 | none | After each special wave, increase max specials by this amount. |
| 2783 | survival_special_spawn_interval srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 20 | none | Seconds between special spawn waves |
| 2784 | survival_special_spawn_interval_decay srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 1 | none | After each special wave, reduce the spawn interval by this many seconds |
| 2785 | survival_special_stage_interval srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 60 | none | After this many seconds, increase special zombie limits |
| 2786 | survival_spitter_limit_increase srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 1 | none | After each special wave, increase max spitters by this amount. |
| 2787 | survival_start srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | Command | none | Force the survival round to start |
| 2788 | survival_tank_multiple_spawn_delay srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 10 | none | Delay between the two tanks during double spawns. |
| 2789 | survival_tank_stage_interval srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 80 | none | Seconds between tank attacks |
| 2790 | survival_tank_stage_interval_decay srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 20 | none | After some number of waves, reduce the interval by this many seconds |
| 2791 | survivor_accuracy_upgrade_factor srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.5 | number (float) | Survivors - a scaling factor for accuracy upgrade. generated |
| 2792 | survivor_allow_crawling srv cl FCVAR_REPLICATED | 0 | 0 or 1 | Survivors - toggles crawling (1 = on, 0 = off). generated |
| 2793 | survivor_autolook_voc_delay cl FCVAR_CHEAT | 1 | none | After staring an object for this many seconds, a survivor will say a smartlook concept for it if available. |
| 2794 | survivor_burn_factor_easy srv FCVAR_CHEAT | 0.2 | none | Flame damage multiplier |
| 2795 | survivor_burn_factor_expert srv FCVAR_CHEAT | 1 | none | Flame damage multiplier |
| 2796 | survivor_burn_factor_hard srv FCVAR_CHEAT | 0.4 | none | Flame damage multiplier |
| 2797 | survivor_burn_factor_normal srv FCVAR_CHEAT | 0.2 | none | Flame damage multiplier |
| 2798 | survivor_calm_damage_delay srv FCVAR_CHEAT | 5 | none | survivors are not calm for this many seconds after taking damage |
| 2799 | survivor_calm_deploy_delay srv FCVAR_CHEAT | 2 | none | survivors are not calm for this many seconds after switching weapons |
| 2800 | survivor_calm_intensity srv FCVAR_CHEAT | 0.25 | none | survivors are not calm if their intensity level is above this point |
| 2801 | survivor_calm_no_flashlight srv FCVAR_CHEAT | 1 | none | survivors are not calm if they have their flashlight on, to keep the weapon pointing along the flashlight beam |
| 2802 | survivor_calm_recent_enemy_delay srv FCVAR_CHEAT | 5 | none | survivors are not calm for this many seconds after seeing an enemy |
| 2803 | survivor_calm_weapon_delay srv FCVAR_CHEAT | 5 | none | survivors are not calm for this many seconds after firing |
| 2804 | survivor_crawl_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 15 | integer | Survivors - movement speed for crawl. generated |
| 2805 | survivor_crouch_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 75 | integer | Survivors - movement speed for crouch. generated |
| 2806 | survivor_damage_speed_factor srv FCVAR_CHEAT | 0.25f | none | How much a Survivor is slowed when hit by an Infected |
| 2807 | survivor_death_anims srv FCVAR_NONE | 0 | integer | Survivors - controls death anims. generated |
| 2808 | survivor_debug_active_area_set srv FCVAR_CHEAT | 0 | 0 or 1 | Survivors - toggles active area set (1 = on, 0 = off). generated |
| 2809 | survivor_debug_in_combat srv FCVAR_CHEAT | 0 | 0 or 1 | Survivors - toggles in combat (1 = on, 0 = off). generated |
| 2810 | survivor_debug_visibility srv FCVAR_CHEAT | 0 | 0 or 1 | Survivors - toggles visibility (1 = on, 0 = off). generated |
| 2811 | survivor_drag_continuous_fire srv cl FCVAR_REPLICATED | 1 | none | Survivors need to hold +attack2 to drag incapacitated survivors |
| 2812 | survivor_drag_speed_multiplier srv cl FCVAR_REPLICATED FCVAR_CHEAT | .5 | none | Multiplier to speed when we are dragging somebody. |
| 2813 | survivor_drag_type srv FCVAR_CHEAT | 0 | none | 0: no dragging, 1: short tug, 2: continuous drag |
| 2814 | survivor_expressions cl FCVAR_NONE | 1 | integer | Survivors - controls expressions. generated |
| 2815 | survivor_expressions_anger cl FCVAR_NONE | -1 | integer | Survivors - controls expressions anger. generated |
| 2816 | survivor_expressions_fear cl FCVAR_NONE | -1 | integer | Survivors - controls expressions fear. generated |
| 2817 | survivor_ff_avoidance srv FCVAR_CHEAT | 0 | integer | Survivors - controls ff avoidance. generated |
| 2818 | survivor_ff_avoidance_pitch srv FCVAR_CHEAT | 20 | integer | Survivors - controls ff avoidance pitch. generated |
| 2819 | survivor_ff_avoidance_yaw srv FCVAR_CHEAT | 10 | integer | Survivors - controls ff avoidance yaw. generated |
| 2820 | survivor_ff_tolerance srv FCVAR_CHEAT | 26 | integer | Survivors - controls ff tolerance. generated |
| 2821 | survivor_fog_vocalize_percent srv FCVAR_CHEAT | .23 | none | The percent of the fog end distance that stops vocalizations. |
| 2822 | survivor_friendly_fire_factor_easy srv FCVAR_CHEAT | 0 | integer | Survivors - controls friendly fire factor easy. generated |
| 2823 | survivor_friendly_fire_factor_expert srv FCVAR_CHEAT | 0.5 | number (float) | Survivors - controls friendly fire factor expert. generated |
| 2824 | survivor_friendly_fire_factor_hard srv FCVAR_CHEAT | 0.3 | number (float) | Survivors - controls friendly fire factor hard. generated |
| 2825 | survivor_friendly_fire_factor_normal srv FCVAR_CHEAT | 0.1 | number (float) | Survivors - controls friendly fire factor normal. generated |
| 2826 | survivor_fumes_walk_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 85 | integer | Survivors - movement speed for fumes walk. generated |
| 2827 | survivor_give_attract_timeout srv FCVAR_CHEAT | 12 | none | How long to try and attract a recipient for an item give before giving up |
| 2828 | survivor_hanging_eye_height srv cl FCVAR_REPLICATED FCVAR_CHEAT | 85 | integer | Survivors - the height for hanging eye. generated |
| 2829 | survivor_hanging_from_tongue_eye_height srv cl FCVAR_REPLICATED FCVAR_CHEAT | 40 | integer | Survivors - the height for hanging from tongue eye. generated |
| 2830 | survivor_helping_hand_inhibit_duration srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1 | integer | Survivors - how long it lasts for helping hand inhibit. generated |
| 2831 | survivor_hitsound_interval_timer srv FCVAR_CHEAT | 0.1 | number (float) | Survivors - controls hitsound interval timer. generated |
| 2832 | survivor_incap_decay_rate srv cl FCVAR_REPLICATED | 3 | integer | Survivors - the rate for incap decay. generated |
| 2833 | survivor_incap_health srv cl FCVAR_REPLICATED | 300 | integer | Survivors - health for incap. generated |
| 2834 | survivor_incap_hopeless_decay_rate srv FCVAR_NONE | 12 | none | If all survivors are incapacitated, their health decays at this speed |
| 2835 | survivor_incap_max_fall_damage srv FCVAR_NONE | 200 | none | Taking falling damage greater than this will kill survivors outright instead of incapacitating them |
| 2836 | survivor_incap_tongued_decay_rate srv FCVAR_NONE | 12 | integer | Survivors - the rate for incap tongued decay. generated |
| 2837 | survivor_incapacitated_accuracy_penalty srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.4 | none | Penalty given for shooting while incapacitated. |
| 2838 | survivor_incapacitated_cycle_time srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.3 | none | New cycle time (RoF) used when incapacitated, overriding weapon. |
| 2839 | survivor_incapacitated_dizzy_severity srv cl FCVAR_REPLICATED FCVAR_CHEAT | 2.0 | none | From negative to positive this, how much bump we add to a incap'd player's mouse. |
| 2840 | survivor_incapacitated_dizzy_timer srv cl FCVAR_REPLICATED FCVAR_CHEAT | 2.5 | none | How often our incap'd dizzy-drift changes directions. |
| 2841 | survivor_incapacitated_eye_height srv cl FCVAR_REPLICATED FCVAR_CHEAT | 24 | integer | Survivors - the height for incapacitated eye. generated |
| 2842 | survivor_incapacitated_reload_multiplier srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1.25 | none | Multiplier to reload time when incapacitated. |
| 2843 | survivor_incapacitated_roll srv cl FCVAR_REPLICATED FCVAR_CHEAT | 20 | integer | Survivors - controls incapacitated roll. generated |
| 2844 | survivor_intensity_decay_threat_range srv FCVAR_CHEAT | 750 | integer | Survivors - the effective range for intensity decay threat. generated |
| 2845 | survivor_intensity_recent_enemy_duration srv FCVAR_CHEAT | 5 | integer | Survivors - how long it lasts for intensity recent enemy. generated |
| 2846 | survivor_it_duration srv cl FCVAR_REPLICATED FCVAR_CHEAT | 20 | integer | Survivors - how long it lasts for it. generated |
| 2847 | survivor_it_fade_in_interval cl FCVAR_NONE | 0.2 | number (float) | Survivors - the interval between occurrences for it fade in. generated |
| 2848 | survivor_it_fade_out_interval cl FCVAR_NONE | 2 | integer | Survivors - the interval between occurrences for it fade out. generated |
| 2849 | survivor_knockdown_roll srv FCVAR_CHEAT | -20 | integer | Survivors - controls knockdown roll. generated |
| 2850 | survivor_lazy_active_set srv FCVAR_CHEAT | 1 | integer | Survivors - controls lazy active set. generated |
| 2851 | survivor_lean srv cl FCVAR_REPLICATED | 0 | integer | Survivors - controls lean. generated |
| 2852 | survivor_ledge_grab_ground_check_time srv FCVAR_CHEAT | 3.0 | number (float) | Survivors - the time for ledge grab ground check. generated |
| 2853 | survivor_ledge_grab_health srv cl FCVAR_REPLICATED | 300 | integer | Survivors - health for ledge grab. generated |
| 2854 | survivor_ledge_scales_health srv FCVAR_CHEAT | 1 | integer | Survivors - health for ledge scales. generated |
| 2855 | survivor_limit srv FCVAR_NOTIFY | 4 | min 1, max 4 | Max # of survivors |
| 2856 | survivor_limp_health srv cl FCVAR_REPLICATED FCVAR_CHEAT | 40 | integer | Survivors - health for limp. generated |
| 2857 | survivor_limp_walk_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 85 | integer | Survivors - movement speed for limp walk. generated |
| 2858 | survivor_max_incapacitated_count srv FCVAR_CHEAT | 2 | none | How many times you can be incapacitated instead of killed between health kits. |
| 2859 | survivor_max_lunge_stagger_distance srv FCVAR_CHEAT | 30 | none | Max distance a stationary, crouched survivor can stagger after being lunged. |
| 2860 | survivor_max_lunge_stagger_speed srv FCVAR_CHEAT | 220 | none | Hunters lunging this fast stagger survivors with full power. |
| 2861 | survivor_max_tongue_stagger_distance srv FCVAR_CHEAT | 200 | integer | Survivors - the distance for max tongue stagger. generated |
| 2862 | survivor_max_tongue_stagger_duration srv FCVAR_CHEAT | 1.5 | number (float) | Survivors - how long it lasts for max tongue stagger. generated |
| 2863 | survivor_max_tug_distance srv FCVAR_CHEAT | 300 | integer | Survivors - the distance for max tug. generated |
| 2864 | survivor_max_tug_duration srv FCVAR_CHEAT | 1.5 | number (float) | Survivors - how long it lasts for max tug. generated |
| 2865 | survivor_min_lunge_stagger_speed srv FCVAR_CHEAT | 50 | none | Hunters must be lunging this fast to stagger a survivor. |
| 2866 | survivor_model_selection srv FCVAR_NONE | -1 | integer | Survivors - controls model selection. generated |
| 2867 | survivor_no_pounce_or_hang srv FCVAR_CHEAT | 0 | 0 or 1 | Survivors - toggles whether pounce or hang is disabled (1 = disabled, 0 = active). generated |
| 2868 | survivor_pounce_victim_eye_height srv cl FCVAR_REPLICATED FCVAR_CHEAT | 12 | integer | Survivors - the height for pounce victim eye. generated |
| 2869 | survivor_push srv FCVAR_CHEAT | 0 | integer | Survivors - controls push. generated |
| 2870 | survivor_respawn_with_guns srv FCVAR_NONE | 1 | none | 0: Just a pistol, 1: Downgrade of last primary weapon, 2: Last primary weapon. |
| 2871 | survivor_revive_after_drag srv cl FCVAR_REPLICATED | 0 | none | Standing still after dragging someone will start reviving him |
| 2872 | survivor_revive_continuous_fire srv cl FCVAR_REPLICATED | 1 | none | Players need to hold +attack to revive |
| 2873 | survivor_revive_duration srv FCVAR_CHEAT | 5 | integer | Survivors - how long it lasts for revive. generated |
| 2874 | survivor_revive_health srv FCVAR_CHEAT | 30 | none | How much temp health you get revived with. |
| 2875 | survivor_shove_teammates srv FCVAR_CHEAT | 0 | integer | Survivors - controls shove teammates. generated |
| 2876 | survivor_speed srv FCVAR_CHEAT | 210 | integer | Survivors - movement speed. generated |
| 2877 | survivor_speed_boost_factor srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1.2 | none | Speed boost from upgrade |
| 2878 | survivor_sprint_multiplier srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1.5 | number (float) | Survivors - a scaling multiplier for sprint. generated |
| 2879 | survivor_stun_immunity_duration srv FCVAR_CHEAT | 0 | integer | Survivors - how long it lasts for stun immunity. generated |
| 2880 | survivor_team_hit_pitch_max srv FCVAR_CHEAT | 10 | integer | Survivors - the maximum value for team hit pitch. generated |
| 2881 | survivor_team_hit_pitch_min srv FCVAR_CHEAT | -10 | integer | Survivors - the minimum value for team hit pitch. generated |
| 2882 | survivor_team_hit_yaw_max srv FCVAR_CHEAT | 10 | integer | Survivors - the maximum value for team hit yaw. generated |
| 2883 | survivor_team_hit_yaw_min srv FCVAR_CHEAT | -10 | integer | Survivors - the minimum value for team hit yaw. generated |
| 2884 | survivor_teammatefocus_enabled srv cl FCVAR_REPLICATED | 0 | none | Enable or disable focusing on teammates via the use key |
| 2885 | survivor_teammatefocus_speed srv cl FCVAR_REPLICATED | 10.0 | min 0, max 30 | Scalar speed for locking on a teammate in focus |
| 2886 | survivor_teammatefocus_stickyness srv cl FCVAR_REPLICATED | 5 | none | Amount the look controller must move before unlocking a teammate in focus |
| 2887 | survivor_unstoppable_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 150 | integer | Survivors - movement speed for unstoppable. generated |
| 2888 | survivor_upgrade_reload_duration srv cl FCVAR_REPLICATED | 0.5 | min 0.1, max 1 | Upgraded survivors reload in this fraction of the base time. |
| 2889 | survivor_vision_range srv FCVAR_CHEAT | 1500 | integer | Survivors - the effective range for vision. generated |
| 2890 | survivor_vision_range_obscured srv FCVAR_CHEAT | 750 | integer | Survivors - controls vision range obscured. generated |
| 2891 | sv__ragdoll_max_remove_per_frame srv FCVAR_NONE | 1 | integer | Server - controls ragdoll max remove per frame. generated |
| 2892 | sv_accelerate srv cl FCVAR_DEVELOPMENTONLY FCVAR_NOTIFY FCVAR_REPLICATED | 5 | integer | Server - controls accelerate. generated |
| 2893 | sv_airaccelerate srv cl FCVAR_DEVELOPMENTONLY FCVAR_NOTIFY FCVAR_REPLICATED | 10 | integer | Server - controls airaccelerate. generated |
| 2894 | sv_allow_lobby_connect_only eng FCVAR_NONE | 1 | none | If set, players may only join this server from matchmaking lobby, may not connect directly. |
| 2895 | sv_allow_votes srv FCVAR_NONE | 1 | none | Allow voting? (Requires mod's support first.) |
| 2896 | sv_allow_wait_command eng FCVAR_REPLICATED FCVAR_RELEASE | 1 | none | Allow or disallow the wait command on clients connected to this server. |
| 2897 | sv_allowdownload eng FCVAR_NONE | 1 | none | Allow clients to download files |
| 2898 | sv_allowupload eng FCVAR_NONE | 1 | none | Allow clients to upload customizations files |
| 2899 | sv_alltalk srv FCVAR_NOTIFY FCVAR_RELEASE | 0 | none | Players can hear all other players' voice communication, no team restrictions |
| 2900 | sv_alternateticks srv eng cl FCVAR_SPONLY | 0 | none | If set, server only simulates entities on even numbered ticks. |
| 2901 | sv_always_full_flush eng FCVAR_CHEAT | 0 | integer | Server - controls always full flush. generated |
| 2902 | sv_anim_dumpstate srv FCVAR_DEVELOPMENTONLY FCVAR_GAMEDLL FCVAR_CHEAT | Command | none | Dump the animation state for all the player classes. |
| 2903 | sv_autosave srv FCVAR_NONE | 1 | none | Set to 1 to autosave game on level transition. Does not affect autosave triggers. |
| 2904 | sv_backspeed srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 0.6 | none | How much to slow down backwards motion |
| 2905 | sv_banid_dev_enabled eng FCVAR_NONE | 0 | 0 or 1 | Server - toggles banid dev (1 = on, 0 = off). generated |
| 2906 | sv_banid_enabled eng FCVAR_NONE | 1 | none | Whether server supports banid command |
| 2907 | sv_benchmark_autovprofrecord srv FCVAR_NONE | 0 | none | If running a benchmark and this is set, it will record a vprof file over the duration of the benchmark with filename benchmark.vprof. |
| 2908 | sv_benchmark_force_start srv FCVAR_NONE | Command | none | Force start the benchmark. This is only for debugging. It's better to set sv_benchmark to 1 and restart the level. |
| 2909 | sv_benchmark_numticks srv FCVAR_NONE | 3300 | none | If > 0, then it only runs the benchmark for this # of ticks. |
| 2910 | sv_bonus_challenge srv FCVAR_REPLICATED | 0 | none | Set to values other than 0 to select a bonus map challenge type. |
| 2911 | sv_bounce srv cl FCVAR_DEVELOPMENTONLY FCVAR_NOTIFY FCVAR_REPLICATED | 0 | none | Bounce multiplier for when physically simulated objects collide with other objects. |
| 2912 | sv_cacheencodedents eng FCVAR_NONE | 1 | none | If set to 1, does an optimization to prevent extra SendTable_Encode calls. |
| 2913 | sv_cheats eng FCVAR_NOTIFY FCVAR_REPLICATED FCVAR_RELEASE | 0 | none | Allow cheats on server |
| 2914 | sv_clearhinthistory srv FCVAR_NONE | Command | none | Clear memory of server side hints displayed to the player. |
| 2915 | sv_client_cmdrate_difference eng FCVAR_REPLICATED | 20 | none | cl_cmdrate is moved to within sv_client_cmdrate_difference units of cl_updaterate before it is clamped between sv_mincmdrate and sv_maxcmdrate. |
| 2916 | sv_client_max_interp_ratio eng FCVAR_REPLICATED | 5 | none | This can be used to limit the value of cl_interp_ratio for connected clients (only while they are connected). If sv_client_min_interp_ratio is -1, then this cvar has no effect. |
| 2917 | sv_client_min_interp_ratio eng FCVAR_REPLICATED | 1 | none | This can be used to limit the value of cl_interp_ratio for connected clients (only while they are connected). -1 = let clients set cl_interp_ratio to anything any other value = set minimum value for cl_interp_ratio |
| 2918 | sv_client_predict eng FCVAR_REPLICATED | -1 | none | This can be used to force the value of cl_predict for connected clients (only while they are connected). -1 = let clients set cl_predict to anything 0 = force cl_predict to 0 1 = force cl_predict to 1 |
| 2919 | sv_clockcorrection_msecs srv FCVAR_NONE | 60 | none | The server tries to keep each player's m_nTickBase withing this many msecs of the server absolute tickcount |
| 2920 | sv_consistency eng FCVAR_REPLICATED FCVAR_RELEASE | 1 | none | Whether the server enforces file consistency for critical files |
| 2921 | sv_contact eng FCVAR_NOTIFY FCVAR_RELEASE | 2914772 | none | Contact email for server sysop |
| 2922 | sv_crash srv FCVAR_CHEAT | Command | none | Causes a server crash for testing |
| 2923 | sv_creationtickcheck eng FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 1 | none | Do extended check for encoding of timestamps against tickcount |
| 2924 | sv_cycle_latch_timer srv FCVAR_CHEAT | 0.2 | none | How often to transmit our cycle to the client for corrections. |
| 2925 | sv_debug_entity srv FCVAR_NONE | 13973954 | integer | Server - controls debug entity. generated |
| 2926 | sv_debug_player_use srv cl FCVAR_REPLICATED | 0 | none | Visualizes +use logic. Green cross=trace success, Red cross=trace too far, Green box=radius success |
| 2927 | sv_debugmanualmode eng FCVAR_NONE | 0 | none | Make sure entities correctly report whether or not their network data has changed. |
| 2928 | sv_debugtempentities eng FCVAR_NONE | 0 | none | Show temp entity bandwidth usage. |
| 2929 | sv_deltaprint eng FCVAR_NONE | 0 | none | Print accumulated CalcDelta profiling data (only if sv_deltatime is on) |
| 2930 | sv_deltatime eng FCVAR_NONE | 0 | none | Enable profiling of CalcDelta calls |
| 2931 | sv_demo_entity_record_rate srv FCVAR_GAMEDLL FCVAR_SPONLY FCVAR_CHEAT | 30 | none | Set the server demo record rate for entities. |
| 2932 | sv_disable_glow_faritems srv cl FCVAR_REPLICATED | 0 | none | Disable glows around items that are too far away to pickup. |
| 2933 | sv_disable_glow_survivors srv cl FCVAR_REPLICATED | 0 | none | Disable glows around Survivors. |
| 2934 | sv_disable_querycache srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | debug - disable trace query cache |
| 2935 | sv_doors_push_players srv FCVAR_CHEAT | 0 | none | If true, a door will push players out of the way as it opens and closes. |
| 2936 | sv_downloadurl eng FCVAR_REPLICATED FCVAR_RELEASE | 2914772 | none | Location from which clients can download missing files |
| 2937 | sv_dumpstringtables eng FCVAR_CHEAT | 0 | integer | Server - controls dumpstringtables. generated |
| 2938 | sv_enableoldqueries eng FCVAR_NONE | 0 | none | Enable support for old style (HL1) server queries |
| 2939 | sv_extra_client_connect_time eng FCVAR_NONE | 15.0 | none | Seconds after client connect during which extra frames are buffered to prevent non-delta'd update |
| 2940 | sv_fallen_survivor_health_multiplier srv FCVAR_CHEAT | 20.0 | number (float) | Server - a scaling multiplier for fallen survivor health. generated |
| 2941 | sv_filterban eng FCVAR_NONE | 1 | none | Set packet filtering by IP mode |
| 2942 | sv_findsoundname srv FCVAR_DEVELOPMENTONLY | Command | none | Find sound names which reference the specified wave files. |
| 2943 | sv_footstepinterval srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.22 | number (float) | Server - controls footstepinterval. generated |
| 2944 | sv_footsteps srv cl FCVAR_DEVELOPMENTONLY FCVAR_NOTIFY FCVAR_REPLICATED | 1 | none | Play footstep sound for players |
| 2945 | sv_force_time_of_day srv FCVAR_CHEAT | -1 | none | 0 - midnight, 3 - afternoon |
| 2946 | sv_force_transmit_ents srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 0 | none | Will transmit all entities to client, regardless of PVS conditions (will still skip based on transmit flags, however). |
| 2947 | sv_forcepreload eng FCVAR_ARCHIVE | 0 | none | Force server side preloading. |
| 2948 | sv_friction srv cl FCVAR_DEVELOPMENTONLY FCVAR_NOTIFY FCVAR_REPLICATED | 4 | none | World friction. |
| 2949 | sv_gameinstructor_disable srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 0 | none | Force all clients to disable their game instructors. |
| 2950 | sv_gametypes srv FCVAR_RELEASE | 13973954 | none | Allowable game types, usually set on server launch command line. |
| 2951 | sv_glowenable cl FCVAR_REPLICATED | 1 | none | Turns on and off the terror glow highlight effects |
| 2952 | sv_gravity srv cl FCVAR_NOTIFY FCVAR_REPLICATED | 800 | none | World gravity. |
| 2953 | sv_healing_gnome_replenish_rate srv FCVAR_GAMEDLL FCVAR_CHEAT | 1.5 | number (float) | Server - the rate for healing gnome replenish. generated |
| 2954 | sv_hibernate_ms eng FCVAR_NONE | 20 | none | # of milliseconds to sleep per frame while hibernating |
| 2955 | sv_hibernate_ms_vgui eng FCVAR_NONE | 20 | none | # of milliseconds to sleep per frame while hibernating but running the vgui dedicated server frontend |
| 2956 | sv_hibernate_postgame_delay eng FCVAR_NONE | 5 | none | # of seconds to wait after final client leaves before hibernating. |
| 2957 | sv_hibernate_when_empty srv eng FCVAR_NONE | 1 | none | Puts the server into extremely low CPU usage mode when no clients connected |
| 2958 | sv_hosting_lobby eng FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 0 | integer | Server - controls hosting lobby. generated |
| 2959 | sv_infected_ceda_vomitjar_probability srv FCVAR_CHEAT | 0.1 | number (float) | Server - controls infected ceda vomitjar probability. generated |
| 2960 | sv_infected_police_tonfa_probability srv FCVAR_CHEAT | 0.03 | number (float) | Server - controls infected police tonfa probability. generated |
| 2961 | sv_infected_riot_control_tonfa_probability srv FCVAR_CHEAT | 0.15 | number (float) | Server - controls infected riot control tonfa probability. generated |
| 2962 | sv_infected_scale_max srv FCVAR_NONE | 1 | integer | Server - the maximum value for infected scale. generated |
| 2963 | sv_infected_scale_min srv FCVAR_NONE | 1 | integer | Server - the minimum value for infected scale. generated |
| 2964 | sv_infinite_ammo srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | Player's active weapon will never run out of ammo |
| 2965 | sv_infinite_primary_ammo srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | Player's primary weapon will never run out of ammo |
| 2966 | sv_instancebaselines eng FCVAR_DEVELOPMENTONLY | 1 | none | Enable instanced baselines. Saves network overhead. |
| 2967 | sv_lagcompensationforcerestore srv FCVAR_CHEAT | 1 | none | Don't test validity of a lag comp restore, just do it. |
| 2968 | sv_lagflushbonecache srv FCVAR_DEVELOPMENTONLY | 1 | none | Flushes entity bone cache on lag compensation |
| 2969 | sv_lagpushticks srv FCVAR_DEVELOPMENTONLY | 0 | none | Push computed lag compensation amount by this many ticks. |
| 2970 | sv_lan eng FCVAR_NONE | 0 | none | Server is a lan server ( no heartbeat, no authentication, no non-class C addresses ) |
| 2971 | sv_log_onefile eng FCVAR_ARCHIVE | 0 | none | Log server information to only one file. |
| 2972 | sv_logbans eng FCVAR_ARCHIVE | 0 | none | Log server bans in the server logs. |
| 2973 | sv_logblocks eng FCVAR_NONE | 0 | none | If true when log when a query is blocked (can cause very large log files) |
| 2974 | sv_logblocks_summary eng FCVAR_NONE | 1 | none | If true, log once when a query was blocked over the previous window |
| 2975 | sv_logdownloadlist eng FCVAR_NONE | 0 | integer | Server - controls logdownloadlist. generated |
| 2976 | sv_logecho eng FCVAR_ARCHIVE | 1 | none | Echo log information to the console. |
| 2977 | sv_logfile eng FCVAR_ARCHIVE | 1 | none | Log server information in the log file. |
| 2978 | sv_logflush eng FCVAR_ARCHIVE | 0 | none | Flush the log file to disk on each write (slow). |
| 2979 | sv_logsdir eng FCVAR_ARCHIVE | logs | none | Folder in the game directory where server logs will be stored. |
| 2980 | sv_massreport srv FCVAR_NONE | 0 | integer | Server - controls massreport. generated |
| 2981 | sv_master_legacy_mode eng FCVAR_NONE | 0 | none | Use (outside-of-Steam) code to communicate with master servers. |
| 2982 | sv_master_share_game_socket eng FCVAR_NONE | 1 | none | Use the game's socket to communicate to the master server. If this is 0, then it will create a socket on -steamport + 1 to communicate to the master server on. |
| 2983 | sv_max_queries_sec eng FCVAR_NONE | 3.0 | none | Maximum queries per second to respond to from a single IP address. |
| 2984 | sv_max_queries_sec_global eng FCVAR_NONE | 60 | none | Maximum queries per second to respond to from anywhere. |
| 2985 | sv_max_queries_window eng FCVAR_NONE | 15 | none | Window over which to average queries per second averages. |
| 2986 | sv_max_usercmd_future_ticks srv FCVAR_NONE | 8 | none | Prevents clients from running usercmds too far in the future. Prevents speed hacks. |
| 2987 | sv_maxclientframes eng FCVAR_NONE | 128 | integer | Server - controls maxclientframes. generated |
| 2988 | sv_maxcmdrate eng FCVAR_REPLICATED FCVAR_RELEASE | 40 | none | (If sv_mincmdrate is > 0), this sets the maximum value for cl_cmdrate. |
| 2989 | sv_maxrate eng FCVAR_REPLICATED FCVAR_RELEASE | 0 | min 0, max 30000 | Max bandwidth rate allowed on server, 0 == unlimited |
| 2990 | sv_maxreplay eng FCVAR_NONE | 0 | min 0, max 15 | Maximum replay time in seconds |
| 2991 | sv_maxroutable eng FCVAR_NONE | 1200 | min 576, max 1200 | Server upper bound on net_maxroutable that a client can use. |
| 2992 | sv_maxspeed srv cl FCVAR_DEVELOPMENTONLY FCVAR_NOTIFY FCVAR_REPLICATED | 320 | integer | Server - controls maxspeed. generated |
| 2993 | sv_maxunlag srv FCVAR_DEVELOPMENTONLY | 1.0 | min 0, max 1 | Maximum lag compensation in seconds |
| 2994 | sv_maxupdaterate eng FCVAR_REPLICATED | 60 | none | Maximum updates per second that the server will allow |
| 2995 | sv_maxvelocity srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 3500 | none | Maximum speed any ballistically moving object is allowed to attain per axis. |
| 2996 | sv_memlimit eng FCVAR_CHEAT | 0 | none | If set, whenever a game ends, if the total memory used by the server is greater than this # of megabytes, the server will exit. |
| 2997 | sv_mincmdrate eng FCVAR_REPLICATED FCVAR_RELEASE | 0 | none | This sets the minimum value for cl_cmdrate. 0 == unlimited. |
| 2998 | sv_minrate eng FCVAR_REPLICATED FCVAR_RELEASE | 5000 | min 0, max 30000 | Min bandwidth rate allowed on server, 0 == unlimited |
| 2999 | sv_minupdaterate eng FCVAR_REPLICATED | 10 | none | Minimum updates per second that the server will allow |
| 3000 | sv_multiplayer_maxtempentities eng FCVAR_NONE | 32 | integer | Server - controls multiplayer maxtempentities. generated |
| 3001 | sv_multiplayer_sounds eng FCVAR_NONE | 20 | integer | Server - controls multiplayer sounds. generated |
| 3002 | sv_music_debug srv FCVAR_NONE | 0 | 0 or 1 | Server - toggles music (1 = on, 0 = off). generated |
| 3003 | sv_netvisdist srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 10000 | none | Test networking visibility distance |
| 3004 | sv_new_delta_bits eng FCVAR_NONE | 1 | integer | Server - controls new delta bits. generated |
| 3005 | sv_no_navmesh srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 0 | none | Block loading of the navmesh. Unplayable, only used for memory sampling. |
| 3006 | sv_noclipaccelerate srv cl FCVAR_ARCHIVE FCVAR_NOTIFY FCVAR_REPLICATED | 5 | integer | Server - controls noclipaccelerate. generated |
| 3007 | sv_noclipduringpause srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | If cheats are enabled, then you can noclip with the game paused (for doing screenshots, etc.). |
| 3008 | sv_noclipfriction srv cl FCVAR_NOTIFY FCVAR_REPLICATED | 4 | none | Friction during noclip move. |
| 3009 | sv_noclipspeed srv cl FCVAR_ARCHIVE FCVAR_NOTIFY FCVAR_REPLICATED | 5 | integer | Server - controls noclipspeed. generated |
| 3010 | sv_optimizedmovement srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 1 | integer | Server - controls optimizedmovement. generated |
| 3011 | sv_parallel_packentities eng FCVAR_NONE | 1 | integer | Server - controls parallel packentities. generated |
| 3012 | sv_parallel_sendsnapshot eng FCVAR_NONE | 1 | integer | Server - controls parallel sendsnapshot. generated |
| 3013 | sv_password eng FCVAR_PROTECTED FCVAR_NOTIFY FCVAR_DONTRECORD FCVAR_RELEASE | 2914772 | none | Server password for entry into multiplayer games |
| 3014 | sv_pausable eng FCVAR_NONE | 0 | none | Is the server pausable. |
| 3015 | sv_pausable_dev eng FCVAR_DEVELOPMENTONLY | 1 | none | Whether listen server is pausable when running -dev and playing solo against bots |
| 3016 | sv_pausable_dev_ds eng FCVAR_DEVELOPMENTONLY | 0 | none | Whether dedicated server is pausable when running -dev and playing solo against bots |
| 3017 | sv_permawipe srv FCVAR_CHEAT | 0 | none | If set, the campaign will restart fully if the Survivors die. |
| 3018 | sv_phys2_stats srv FCVAR_CHEAT | Command | none | Dumps server physics stats |
| 3019 | sv_play_music srv FCVAR_CHEAT | Command | none | Play some music through the music engine |
| 3020 | sv_player_max_separation_force srv FCVAR_DEVELOPMENTONLY | 500 | integer | Server - the applied force for player max separation. generated |
| 3021 | sv_player_stuck_tolerance srv FCVAR_CHEAT | 10 | integer | Server - controls player stuck tolerance. generated |
| 3022 | sv_playerperfhistorycount srv FCVAR_NONE | 20 | min 1, max 128 | Number of samples to maintain in player perf history |
| 3023 | sv_precacheinfo eng FCVAR_NONE | Command | none | Show precache info. |
| 3024 | sv_prop_door_max_close_attempts srv FCVAR_CHEAT | 8 | none | Number of times blocked doors will try to close before becoming non-solid and forcing a close. |
| 3025 | sv_pure eng FCVAR_NONE | Command | none | Show user data. |
| 3026 | sv_pure_kick_clients eng FCVAR_NONE | 1 | none | If set to 1, the server will kick clients with mismatching files. Otherwise, it will issue a warning to the client. |
| 3027 | sv_pure_trace eng FCVAR_NONE | 0 | none | If set to 1, the server will print a message whenever a client is verifying a CRC for a file. |
| 3028 | sv_pushaway_clientside srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 0 | none | Clientside physics push away (0=off, 1=only localplayer, 1=all players) |
| 3029 | sv_pushaway_clientside_size srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 15 | none | Minimum size of pushback objects |
| 3030 | sv_pushaway_force srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 300000 | none | How hard physics objects are pushed away from the players on the server. |
| 3031 | sv_pushaway_max_force srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 2000 | none | Maximum amount of force applied to physics objects by players. |
| 3032 | sv_pushaway_max_player_force srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED FCVAR_CHEAT | 10000 | none | Maximum of how hard the player is pushed away from physics objects. |
| 3033 | sv_pushaway_min_force srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 500 | none | Minimum amount of force applied to physics objects by players. |
| 3034 | sv_pushaway_min_player_speed srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 75 | none | If a player is moving slower than this, don't push away physics objects (enables ducking behind things). |
| 3035 | sv_pushaway_player_force srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED FCVAR_CHEAT | 200000 | none | How hard the player is pushed away from physics objects (falls off with inverse square of distance). |
| 3036 | sv_pvsskipanimation srv FCVAR_ARCHIVE | 1 | none | Skips SetupBones when npc's are outside the PVS |
| 3037 | sv_pz_endgame_vote_period srv FCVAR_NONE | 12 | none | How long players get to vote to play again in a game with player controlled zombies. |
| 3038 | sv_pz_endgame_vote_post_period srv FCVAR_NONE | 5 | none | Post period after end game vote. |
| 3039 | sv_querycache_stats srv FCVAR_NONE | Command | none | Display status of the query cache (client only) |
| 3040 | sv_quota_stringcmdspersecond eng FCVAR_NONE | 1024 | none | How many string commands per second clients are allowed to submit, 0 to disallow all string commands |
| 3041 | sv_ragdoll_maxcount srv FCVAR_DEVELOPMENTONLY | 75 | none | Clients will only show this many ragdolls overall |
| 3042 | sv_ragdoll_maxcount_boss srv FCVAR_DEVELOPMENTONLY | 3 | none | Clients will only show this many boss ragdolls |
| 3043 | sv_ragdoll_maxcount_generic srv FCVAR_DEVELOPMENTONLY | 45 | none | Clients will only show this many generic infected ragdolls |
| 3044 | sv_ragdoll_maxcount_gib srv FCVAR_DEVELOPMENTONLY | 30 | none | Clients will only show this many gib ragdolls |
| 3045 | sv_ragdoll_maxcount_special srv FCVAR_DEVELOPMENTONLY | 9 | none | Clients will only show this many special ragdolls |
| 3046 | sv_ragdoll_maxcount_survivor srv FCVAR_DEVELOPMENTONLY | 3 | none | Clients will only show this many survivor ragdolls |
| 3047 | sv_ragdoll_version srv FCVAR_NONE | 1 | integer | Server - controls ragdoll version. generated |
| 3048 | sv_rcon_banpenalty eng FCVAR_NONE | 0 | min 0 | Number of minutes to ban users who fail rcon authentication |
| 3049 | sv_rcon_log eng FCVAR_NONE | 1 | none | Enable/disable rcon logging. |
| 3050 | sv_rcon_maxfailures eng FCVAR_NONE | 10 | min 1, max 20 | Max number of times a user can fail rcon authentication before being banned |
| 3051 | sv_rcon_minfailures eng FCVAR_NONE | 5 | min 1, max 20 | Number of times a user can fail rcon authentication in sv_rcon_minfailuretime before being banned |
| 3052 | sv_rcon_minfailuretime eng FCVAR_NONE | 30 | min 1 | Number of seconds to track failed rcon authentications |
| 3053 | sv_regeneration_force_on srv FCVAR_CHEAT | 0 | none | Cheat to test regenerative health systems |
| 3054 | sv_regeneration_wait_time srv FCVAR_REPLICATED | 1.0 | number (float) | Server - the time for regeneration wait. generated |
| 3055 | sv_region eng FCVAR_NONE | -1 | none | The region of the world to report this server in. |
| 3056 | sv_rescue_disabled srv FCVAR_NONE | 0 | none | If set to 1, dead survivors will never be rescue-able. |
| 3057 | sv_reservation_grace eng FCVAR_NONE | 5 | min 3, max 30 | Time in seconds given for a lobby reservation. |
| 3058 | sv_reservation_timeout eng FCVAR_NONE | 120 | min 5, max 180 | Time in seconds before lobby reservation expires. |
| 3059 | sv_rollangle srv cl FCVAR_DEVELOPMENTONLY FCVAR_NOTIFY FCVAR_REPLICATED | 0 | none | Max view roll angle |
| 3060 | sv_rollspeed srv cl FCVAR_DEVELOPMENTONLY FCVAR_NOTIFY FCVAR_REPLICATED | 200 | integer | Server - controls rollspeed. generated |
| 3061 | sv_runcmds srv FCVAR_NONE | 1 | integer | Server - controls runcmds. generated |
| 3062 | sv_script_think_interval srv FCVAR_NONE | 0.1 | number (float) | Server - the interval between occurrences for script think. generated |
| 3063 | sv_search_key eng FCVAR_NONE | 2914772 | none | When searching for a dedicated server from lobby, restrict search to only dedicated servers having the same sv_search_key. |
| 3064 | sv_search_team_key mm FCVAR_RELEASE | public | none | When initiating team search, set this key to match with known opponents team |
| 3065 | sv_sendtables eng FCVAR_DEVELOPMENTONLY | 0 | none | Force full sendtable sending path. |
| 3066 | sv_show_whitelist_msg eng FCVAR_HIDDEN | 0 | 0 or 1 | Server - toggles whitelist msg (1 = on, 0 = off). generated |
| 3067 | sv_showanimstate srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | -1 | none | Show the (server) animation state for the specified entity (-1 for none). |
| 3068 | sv_showanimstate_activities srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 1 | none | Show activities in the (server) animation state display. |
| 3069 | sv_showanimstate_log srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 0 | none | 1 to output sv_showanimstate to Msg(). 2 to store in AnimStateServer.log. 3 for both. |
| 3070 | sv_showdamage srv cl FCVAR_REPLICATED | 0 | none | Shows base damage below what sv_showimpacts would show, and if a player was hit he'll show the damage he took above it (as healthdamage (armorabsorbed)). 1 = show hits. 2 = show hits and misses |
| 3071 | sv_showdebugtracers srv cl FCVAR_REPLICATED | 0 | none | 1: Shows a line following bullet path. Blue on client, red on server. (They should always match.) 2:Show autoaim candidates. |
| 3072 | sv_showfootsteps srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | Shows client (red) and server (green) footsteps (1=client-only, 2=server-only, 3=both) |
| 3073 | sv_showhitboxes srv FCVAR_CHEAT | -1 | none | Send server-side hitboxes for specified entity to client (NOTE: this uses lots of bandwidth, use on listen server only). |
| 3074 | sv_showhitboxes_cursor srv FCVAR_CHEAT | Command | none | Show the hitboxes of the pointed-at entity |
| 3075 | sv_showimpacts srv cl FCVAR_REPLICATED | 0 | none | Shows client (red) and server (blue) bullet impact point (1=both, 2=client-only, 3=server-only) |
| 3076 | sv_showladders srv FCVAR_NONE | 0 | none | Show bbox and dismount points for all ladders (must be set before level load.) |
| 3077 | sv_showlagcompensation srv FCVAR_CHEAT | 0 | none | Show lag compensated hitboxes whenever a player is lag compensated. |
| 3078 | sv_showonlyhitbox srv FCVAR_CHEAT | -1 | integer | Server - controls showonlyhitbox. generated |
| 3079 | sv_showplayerhitboxes srv cl FCVAR_REPLICATED | 0 | none | Show lag compensated hitboxes for the specified player index whenever a player fires. |
| 3080 | sv_showprecachedsounds eng FCVAR_DEVELOPMENTONLY | 0 | none | Enumerate all sounds being precached (with index). |
| 3081 | sv_showtags eng FCVAR_NONE | Command | none | Describe current gametags. |
| 3082 | sv_shutdown eng FCVAR_NONE | Command | none | Sets the server to shutdown when all games have completed |
| 3083 | sv_skyname srv cl FCVAR_ARCHIVE FCVAR_REPLICATED | sky_urb01 | none | Current name of the skybox texture |
| 3084 | sv_sound_discardextraunreliable eng FCVAR_NONE | 1 | integer | Server - controls sound discardextraunreliable. generated |
| 3085 | sv_soundemitter_filecheck srv FCVAR_DEVELOPMENTONLY | Command | none | Report missing wave files for sounds and game_sounds files. |
| 3086 | sv_soundemitter_flush srv FCVAR_DEVELOPMENTONLY | Command | none | Flushes the sounds.txt system (server only) |
| 3087 | sv_soundemitter_reload srv FCVAR_NONE | Command | none | Flushes the sounds.txt system |
| 3088 | sv_soundemitter_spew srv FCVAR_DEVELOPMENTONLY | Command | none | Print details about a sound. |
| 3089 | sv_soundemitter_trace srv cl FCVAR_REPLICATED | -1 | none | Show all EmitSound calls including their symbolic name and the actual wave file they resolved to. (-1 = for nobody, 0 = for everybody, n = for one entity) |
| 3090 | sv_soundscape_printdebuginfo srv FCVAR_CHEAT | Command | none | print soundscapes |
| 3091 | sv_specaccelerate srv cl FCVAR_ARCHIVE FCVAR_NOTIFY FCVAR_REPLICATED | 5 | integer | Server - controls specaccelerate. generated |
| 3092 | sv_specnoclip srv cl FCVAR_ARCHIVE FCVAR_NOTIFY FCVAR_REPLICATED | 1 | integer | Server - controls specnoclip. generated |
| 3093 | sv_specspeed srv cl FCVAR_ARCHIVE FCVAR_NOTIFY FCVAR_REPLICATED | 3 | integer | Server - controls specspeed. generated |
| 3094 | sv_spectatoridletime srv FCVAR_CHEAT | 3 | integer | Server - controls spectatoridletime. generated |
| 3095 | sv_stats eng FCVAR_NONE | 1 | none | Collect CPU usage stats |
| 3096 | sv_steamgroup eng FCVAR_NOTIFY FCVAR_RELEASE | 2914772 | none | The ID of the steam group that this server belongs to. You can find your group's ID on the admin profile page in the steam community. |
| 3097 | sv_steamgroup_exclusive eng FCVAR_NONE | 0 | none | If set, only members of Steam group will be able to join the server when it's empty, public people will be able to join the server only if it has players. |
| 3098 | sv_stepsize srv cl FCVAR_DEVELOPMENTONLY FCVAR_NOTIFY FCVAR_REPLICATED | 18 | integer | Server - controls stepsize. generated |
| 3099 | sv_stickysprint_default cl FCVAR_NONE | 0 | integer | Server - controls stickysprint default. generated |
| 3100 | sv_stop_music srv FCVAR_CHEAT | Command | none | Stop some music through the music engine |
| 3101 | sv_stopspeed srv cl FCVAR_DEVELOPMENTONLY FCVAR_NOTIFY FCVAR_REPLICATED | 75 | none | Minimum stopping speed when on ground. |
| 3102 | sv_stressbots eng FCVAR_DEVELOPMENTONLY | 0 | none | If set to 1, the server calculates data and fills packets to bots. Used for perf testing. |
| 3103 | sv_strict_notarget srv FCVAR_NONE | 0 | none | If set, notarget will cause entities to never think they are in the pvs |
| 3104 | sv_suppress_viewpunch srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED FCVAR_CHEAT | 0 | integer | Server - controls suppress viewpunch. generated |
| 3105 | sv_sync_anims_spawn srv FCVAR_CHEAT | 0 | integer | Server - controls sync anims spawn. generated |
| 3106 | sv_sync_client_updates eng FCVAR_NONE | 0 | none | (Only used when hosting xbox games). Send clients updates at the same time. This saves CPU because the server will encode and calc deltas on less frames. |
| 3107 | sv_tags eng FCVAR_NOTIFY FCVAR_RELEASE | 2914772 | none | Server tags. Used to provide extra information to clients when they're browsing for servers. Separate tags with a comma. |
| 3108 | sv_tankpropfade srv FCVAR_CHEAT | 1 | integer | Server - controls tankpropfade. generated |
| 3109 | sv_teststepsimulation srv FCVAR_NONE | 1 | integer | Server - controls teststepsimulation. generated |
| 3110 | sv_thinktimecheck srv FCVAR_NONE | 0 | none | Check for thinktimes all on same timestamp. |
| 3111 | sv_threaded_init srv FCVAR_NONE | 0 | integer | Server - controls threaded init. generated |
| 3112 | sv_timeout eng FCVAR_NONE | 65 | none | After this many seconds without a message from a client, the client is dropped |
| 3113 | sv_tracereffects_limit_general srv cl FCVAR_REPLICATED | 15 | none | Limits the number of visible tracers per frame |
| 3114 | sv_turbophysics srv cl FCVAR_REPLICATED | 1 | none | Turns on turbo physics |
| 3115 | sv_turbophysics_shadow srv FCVAR_CHEAT | 0 | none | players have physics shadows even when sv_turbophysics is 1 |
| 3116 | sv_unlag srv FCVAR_DEVELOPMENTONLY | 1 | none | Enables player lag compensation |
| 3117 | sv_unlag_debug srv FCVAR_DEVELOPMENTONLY FCVAR_GAMEDLL | 0 | 0 or 1 | Server - toggles unlag (1 = on, 0 = off). generated |
| 3118 | sv_unlag_fixstuck srv FCVAR_DEVELOPMENTONLY | 0 | none | Disallow backtracking a player for lag compensation if it will cause them to become stuck |
| 3119 | sv_unlockedchapters srv FCVAR_ARCHIVE | 1 | integer | Server - controls unlockedchapters. generated |
| 3120 | sv_useexplicitdelete eng FCVAR_DEVELOPMENTONLY | 1 | none | Explicitly delete dormant client entities caused by AllowImmediateReuse(). |
| 3121 | sv_vehicle_autoaim_scale srv FCVAR_NONE | 8 | integer | Server - a scaling multiplier for vehicle autoaim. generated |
| 3122 | sv_visiblemaxplayers eng FCVAR_NONE | -1 | none | Overrides the max players reported to prospective clients |
| 3123 | sv_voicecodec eng FCVAR_NONE | vaudio_speex | none | Specifies which voice codec DLL to use in a game. Set to the name of the DLL without the extension. |
| 3124 | sv_voiceenable eng FCVAR_ARCHIVE FCVAR_NOTIFY FCVAR_RELEASE | 1 | integer | Server - controls voiceenable. generated |
| 3125 | sv_vote_command_delay srv FCVAR_DEVELOPMENTONLY | 2 | max 4.5 | How long after a vote passes until the action happens |
| 3126 | sv_vote_creation_timer srv FCVAR_REPLICATED FCVAR_CHEAT | 180 | none | How often someone can individually call a vote. |
| 3127 | sv_vote_failure_timer srv FCVAR_DEVELOPMENTONLY | 0 | none | A vote that fails cannot be re-submitted for this long |
| 3128 | sv_vote_issue_change_difficulty_allowed srv FCVAR_NONE | 1 | none | Can people hold votes to change the difficulty? |
| 3129 | sv_vote_issue_change_map_later_allowed srv FCVAR_NONE | 1 | none | Can people hold votes to change the map after this round? |
| 3130 | sv_vote_issue_change_map_now_allowed srv FCVAR_NONE | 1 | none | Can people hold votes to immediately change the map? |
| 3131 | sv_vote_issue_change_mission_allowed srv FCVAR_NONE | 1 | none | Can people hold votes to change missions? |
| 3132 | sv_vote_issue_kick_allowed srv FCVAR_NONE | 1 | none | Can people hold votes to kick players from the server? |
| 3133 | sv_vote_issue_restart_game_allowed srv FCVAR_NONE | 1 | none | Can people hold votes to restart the game? |
| 3134 | sv_vote_kick_ban_duration srv FCVAR_NONE | 5 | none | How long should a kick vote ban someone from the server? (in minutes) |
| 3135 | sv_vote_plr_map_limit srv FCVAR_REPLICATED FCVAR_CHEAT | 3 | none | Number of failed votes a user can call per map |
| 3136 | sv_vote_show_caller srv FCVAR_REPLICATED FCVAR_CHEAT | 1 | none | Show the name of the person that called the vote? (1: Yes, 0: No) |
| 3137 | sv_vote_timer_duration srv FCVAR_DEVELOPMENTONLY | 15 | none | How long to allow voting on an issue |
| 3138 | sv_wateraccelerate srv cl FCVAR_DEVELOPMENTONLY FCVAR_NOTIFY FCVAR_REPLICATED | 10 | integer | Server - controls wateraccelerate. generated |
| 3139 | sv_waterdist srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 12 | none | Vertical view fixup when eyes are near water plane. |
| 3140 | sv_waterfriction srv cl FCVAR_DEVELOPMENTONLY FCVAR_NOTIFY FCVAR_REPLICATED | 1 | integer | Server - controls waterfriction. generated |
| 3141 | sv_zombie_touch_trigger_delay srv FCVAR_CHEAT | 0.5 | none | Time between trigger tests for infected. This is throttled for perf reasons. |
| 3142 | sv_zoo_model_filter srv FCVAR_DEVELOPMENTONLY | 13973954 | none | Only models matching the substring will be displayed |
| 3143 | sv_zoo_spacing srv FCVAR_DEVELOPMENTONLY | 64 | none | How much space between models in a row |
| 3144 | sv_zoo_spacing_rows srv FCVAR_DEVELOPMENTONLY | 192 | none | How much space between subsequent rows |
| 3145 | sv_zoo_spacing_wrap srv FCVAR_DEVELOPMENTONLY | 80 | none | How much space between wrapped rows |
| 3146 | sv_zoo_tint_clr srv FCVAR_DEVELOPMENTONLY | 153 153 153 255 | none | Tint color to force on all model variations (needs sv_zoo_tint_loop 0) |
| 3147 | sv_zoo_tint_loop srv FCVAR_DEVELOPMENTONLY | 1 | none | 1: Tint colors will loop across model variations in a row, 0: will use sv_zoo_tint_clr |
| 3148 | sv_zoo_wrap_skin srv FCVAR_DEVELOPMENTONLY | 1 | none | Whether model rows wrap when changing skins |
| 3149 | sys_minidumpexpandedspew eng FCVAR_NONE | 1 | none | none |
| 3150 | sys_minidumpspewlines eng FCVAR_NONE | 500 | none | Lines of crash dump console spew to keep. |
| 3151 | tank_attack_range srv cl FCVAR_REPLICATED FCVAR_CHEAT | 50 | none | Distance from Survivor that tank triggers own swing. |
| 3152 | tank_auto_swing srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | integer | Tank - controls auto swing. generated |
| 3153 | tank_burn_duration srv FCVAR_CHEAT | 75 | min 1 | Number of seconds a burning Tank takes to die in easy, normal, versus and survival |
| 3154 | tank_burn_duration_expert srv FCVAR_CHEAT | 85 | min 1 | Number of seconds a burning Tank takes to die in expert |
| 3155 | tank_burn_duration_hard srv FCVAR_CHEAT | 80 | min 1 | Number of seconds a burning Tank takes to die in hard |
| 3156 | tank_fist_radius srv cl FCVAR_REPLICATED FCVAR_CHEAT | 15 | integer | Tank - the effect radius for fist. generated |
| 3157 | tank_ground_pound_duration srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1.5 | number (float) | Tank - how long it lasts for ground pound. generated |
| 3158 | tank_ground_pound_reveal_distance srv FCVAR_CHEAT | 500 | integer | Tank - the distance for ground pound reveal. generated |
| 3159 | tank_pz_forward srv cl FCVAR_REPLICATED | -0.5 | number (float) | Tank - controls player Infected forward. generated |
| 3160 | tank_raffle_debug srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | Fill the tank raffle with dummy values for debugging |
| 3161 | tank_rock_overhead_percent srv FCVAR_NONE | 100 | none | Percent of time the tank throws overhand (0-100) |
| 3162 | tank_run_spawn_delay srv FCVAR_CHEAT | 15 | integer | Tank - the delay before it happens for run spawn. generated |
| 3163 | tank_stasis_time_suicide srv FCVAR_CHEAT | 30 | integer | Tank - controls stasis time suicide. generated |
| 3164 | tank_stuck_failsafe srv FCVAR_CHEAT | 1 | integer | Tank - controls stuck failsafe. generated |
| 3165 | tank_stuck_time_choose_new_target srv FCVAR_CHEAT | 2 | integer | Tank - controls stuck time choose new target. generated |
| 3166 | tank_stuck_time_suicide srv FCVAR_CHEAT | 10 | integer | Tank - controls stuck time suicide. generated |
| 3167 | tank_stuck_visibility_tolerance_choose_new_target srv FCVAR_CHEAT | 5 | integer | Tank - controls stuck visibility tolerance choose new target. generated |
| 3168 | tank_stuck_visibility_tolerance_suicide srv FCVAR_CHEAT | 15 | integer | Tank - controls stuck visibility tolerance suicide. generated |
| 3169 | tank_swing_arc srv cl FCVAR_REPLICATED FCVAR_CHEAT | 180 | integer | Tank - controls swing arc. generated |
| 3170 | tank_swing_duration srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.2 | none | Duration of the actual swing |
| 3171 | tank_swing_fast_interval srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.6 | none | Interval between tank swings when he is clearing zombies out of his path |
| 3172 | tank_swing_interval srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1.5 | none | Interval between tank swings |
| 3173 | tank_swing_miss_interval srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1.0 | none | Interval between tank swings after a miss |
| 3174 | tank_swing_physics_prop_force srv cl FCVAR_REPLICATED FCVAR_CHEAT | 4.0 | none | Multiplier for tank hitting a phys prop. |
| 3175 | tank_swing_range srv cl FCVAR_REPLICATED FCVAR_CHEAT | 56 | none | Range of the actual swing |
| 3176 | tank_swing_yaw srv cl FCVAR_REPLICATED FCVAR_CHEAT | 80 | integer | Tank - controls swing yaw. generated |
| 3177 | tank_throw_aim_error srv FCVAR_CHEAT | 100 | none | Margin of error for Easy mode Tank rock throws |
| 3178 | tank_throw_allow_range srv FCVAR_CHEAT | 250 | none | How far away our victim must be before we'll try to throw debris at them |
| 3179 | tank_throw_lead_time_factor srv FCVAR_CHEAT | 0.5 | none | How much to lead a moving target |
| 3180 | tank_throw_loft_rate srv FCVAR_CHEAT | .01 | none | Beyond no-loft range, Tank adds this angle/distance when throwing |
| 3181 | tank_throw_max_loft_angle srv FCVAR_CHEAT | 30 | none | Maximum loft angle for Tank throw angle adjustment |
| 3182 | tank_throw_min_interval srv FCVAR_CHEAT | 8 | none | Minimum interval between Tank rock throws |
| 3183 | tank_visibility_tolerance_suicide srv FCVAR_CHEAT | 60 | integer | Tank - controls visibility tolerance suicide. generated |
| 3184 | tank_windup_time srv cl FCVAR_REPLICATED FCVAR_CHEAT | .5 | none | Time from intent to swing that swing actually happens. |
| 3185 | target_scan_use_query_cache srv FCVAR_NONE | 1 | 0 or 1 | toggles target scan query cache (1 = on, 0 = off). generated |
| 3186 | tauntfrequency srv FCVAR_NOTIFY | 1 | none | none |
| 3187 | teamwork_event_display_time cl FCVAR_NONE | 8.0 | number (float) | the time for event display. generated |
| 3188 | teamwork_event_fade_in_time cl FCVAR_NONE | 0.25 | number (float) | the time for event fade in. generated |
| 3189 | teamwork_event_fade_out_time cl FCVAR_NONE | 2.0 | number (float) | the time for event fade out. generated |
| 3190 | teamwork_event_min_interval cl FCVAR_NONE | 3.0 | number (float) | the interval between occurrences for event min. generated |
| 3191 | telemetry_demoend eng FCVAR_NONE | 0 | none | When playing demo, stop telemetry on tick # |
| 3192 | telemetry_demostart eng FCVAR_NONE | 0 | none | When playing demo, start telemetry on tick # |
| 3193 | telemetry_filtervalue eng FCVAR_NONE | 500 | none | Set Telemetry ZoneFilterVal (MicroSeconds) |
| 3194 | telemetry_framecount eng FCVAR_NONE | 0 | none | Set Telemetry count of frames to capture |
| 3195 | telemetry_level eng FCVAR_NONE | 0 | none | Set Telemetry profile level: 0 being off. Hight bit set for mask: 0x8####### |
| 3196 | telemetry_pause eng FCVAR_NONE | 0 | none | Pause Telemetry |
| 3197 | telemetry_resume eng FCVAR_NONE | 0 | none | Resume Telemetry |
| 3198 | telemetry_server eng FCVAR_NONE | localhost | none | Set Telemetry server |
| 3199 | template_debug srv FCVAR_NONE | 0 | 0 or 1 | toggles template (1 = on, 0 = off). generated |
| 3200 | terror_ammo_multiplier srv FCVAR_CHEAT | 2 | integer | a scaling multiplier for ammo. generated |
| 3201 | terror_gamerules cl FCVAR_CLIENTDLL FCVAR_PROTECTED FCVAR_USERINFO FCVAR_PRINTABLEONLY | CTerrorGameRulesProxy | none | none |
| 3202 | terror_reload_team_display cl FCVAR_DEVELOPMENTONLY | Command | none | Reload team display |
| 3203 | terror_test_hud_glow cl FCVAR_DEVELOPMENTONLY | Command | none | Tests hud glow |
| 3204 | Test_CreateEntity srv FCVAR_CHEAT | Command | <classname> (entity classname string, e.g. 'prop_physics'). | Creates a server entity by classname using CreateEntityByName and prints an error if creation fails. generated |
| 3205 | test_dispatcheffect srv FCVAR_CHEAT | Command | none | Test a clientside dispatch effect. Usage: test_dispatcheffect <effect name> <distance away> <flags> <magnitude> <scale> Defaults are: <distance 1024> <flags 0> <magnitude 0> <scale 0> |
| 3206 | Test_EHandle srv FCVAR_CHEAT | Command | No arguments. | Tests entity handle (EHANDLE) round-trip fidelity by creating handle_test and handle_dummy entities, linking them, and toggling their visibility to verify network transmission; run once to create, again to transmit. generated |
| 3207 | test_entity_blocker srv FCVAR_CHEAT | Command | none | Test command that drops an entity blocker out in front of the player. |
| 3208 | test_freezeframe cl FCVAR_CHEAT | Command | none | Test the freeze frame code. |
| 3209 | Test_InitRandomEntitySpawner srv FCVAR_CHEAT | Command | Optional: <slot_count> (integer number of entity slots to pre-allocate; default 100). | Initialises the random entity stress-spawner by collecting all registered stress-entity types and allocating a slot array of the specified size. generated |
| 3210 | Test_Loop eng FCVAR_NONE | Command | none | Test_Loop <loop name> - loop back to the specified loop start point unconditionally. |
| 3211 | Test_LoopCount eng FCVAR_NONE | Command | none | Test_LoopCount <loop name> <count> - loop back to the specified loop start point the specified # of times. |
| 3212 | Test_LoopForNumSeconds eng FCVAR_NONE | Command | none | Test_LoopForNumSeconds <loop name> <time> - loop back to the specified start point for the specified # of seconds. |
| 3213 | test_outtro_pzendgame srv FCVAR_CHEAT | Command | No arguments. | Triggers the 'PZEndGame' output on the env_outtro_stats entity, creating one if it does not exist, to test the end-game outro sequence. generated |
| 3214 | test_outtro_stats srv FCVAR_CHEAT | Command | No arguments. | Triggers the 'RollStatsCrawl' output on the env_outtro_stats entity to test the stat-crawl outro sequence; does nothing if the entity does not exist. generated |
| 3215 | test_point srv FCVAR_NONE | Command | <x> <y> <z> (three float world-space coordinates, exactly 3 args required). | Checks whether a given world coordinate is inside the playable area of the current map and prints the result to the developer console. generated |
| 3216 | Test_ProxyToggle_EnableProxy srv FCVAR_CHEAT | Command | <0\|1> (0 to disable the proxy, 1 to enable it). | Enables or disables the test proxy toggle system used for network proxy testing. generated |
| 3217 | Test_ProxyToggle_EnsureValue cl FCVAR_CHEAT | Command | none | Test_ProxyToggle_EnsureValue |
| 3218 | Test_ProxyToggle_SetValue srv FCVAR_CHEAT | Command | <value> (integer to assign to the proxy-toggle entity's networked field). | Sets the integer value on the active proxy-toggle test entity and marks it dirty for network transmission. generated |
| 3219 | Test_RandomChance eng FCVAR_NONE | Command | none | Test_RandomChance <percent chance, 0-100> <token1> <token2...> - Roll the dice and maybe run the command following the percentage chance. |
| 3220 | Test_RandomizeInPVS srv FCVAR_CHEAT | Command | <chance> (integer 0-100, percentage chance each entity changes its visibility state). | Randomly toggles the EF_NODRAW flag on stress-spawned entities based on a percentage chance, testing PVS transmit state updates. generated |
| 3221 | Test_RandomPlayerPosition srv FCVAR_CHEAT | Command | No arguments. | Teleports the local player to a random position within the world entity's bounding box using RandomFloat on each axis. generated |
| 3222 | Test_RemoveAllRandomEntities srv FCVAR_CHEAT | Command | No arguments. | Removes all entities currently tracked by the random entity stress-spawner via UTIL_Remove. generated |
| 3223 | Test_RunFrame eng FCVAR_NONE | Command | No arguments. | Tells the test script manager to pause execution until the end of the current frame (sets a 'frame_end' wait checkpoint). generated |
| 3224 | Test_SendKey eng FCVAR_NONE | Command | <key_name> (name of the key to inject, e.g. 'SPACE'). | Injects a synthetic key event into the engine's test input system. generated |
| 3225 | Test_SpawnRandomEntities srv FCVAR_CHEAT | Command | <min_count> <max_count> (integers defining the random spawn range; requires Test_InitRandomEntitySpawner first). | Spawns a random number of stress-test entities (between min and max) into the pre-allocated spawner slots, replacing existing occupants. generated |
| 3226 | Test_StartLoop eng FCVAR_NONE | Command | none | Test_StartLoop <loop name> - Denote the start of a loop. Really just defines a named point you can jump to. |
| 3227 | Test_StartScript eng FCVAR_NONE | Command | none | Start a test script running.. |
| 3228 | Test_Wait eng FCVAR_NONE | Command | <seconds> (float duration to wait). | Pauses the test script for a specified number of seconds by setting a timestamp in the test script manager. generated |
| 3229 | Test_WaitForCheckPoint eng FCVAR_NONE | Command | <checkpoint_name> [once] (checkpoint name string; append 'once' to consume the checkpoint on first hit). | Pauses the test script until a named checkpoint is signalled; optionally waits only until the checkpoint fires once. generated |
| 3230 | testhudanim cl FCVAR_CHEAT | Command | none | Test a hud element animation. Arguments: <anim name> |
| 3231 | testscript_debug eng FCVAR_NONE | 0 | none | Debug test scripts. |
| 3232 | tf_arena_max_streak srv cl FCVAR_NOTIFY FCVAR_REPLICATED | 5 | none | Teams will be scrambled if one team reaches this streak |
| 3233 | tf_arena_preround_time srv cl FCVAR_NOTIFY FCVAR_REPLICATED | 10 | min 5, max 15 | Length of the Pre-Round time |
| 3234 | tf_arena_round_time srv cl FCVAR_DEVELOPMENTONLY FCVAR_NOTIFY FCVAR_REPLICATED FCVAR_CHEAT | 0 | integer | the time for arena round. generated |
| 3235 | tf_escort_score_rate srv FCVAR_CHEAT | 1 | none | Score for escorting the train, in points per second |
| 3236 | think_limit srv cl FCVAR_REPLICATED FCVAR_RELEASE | 10 | none | Maximum think time in milliseconds, warning is printed if this is exceeded. |
| 3237 | thirdperson cl FCVAR_CHEAT | Command | none | Switch to thirdperson camera. |
| 3238 | thirdperson_mayamode cl FCVAR_CHEAT | Command | none | Switch to thirdperson Maya-like camera controls. |
| 3239 | thirdperson_platformer cl FCVAR_NONE | 0 | none | Player will aim in the direction they are moving. |
| 3240 | thirdperson_screenspace cl FCVAR_NONE | 0 | none | Movement will be relative to the camera, eg: left means screen-left |
| 3241 | thirdpersonshoulder cl FCVAR_NONE | Command | none | Switch to thirdperson-shoulder camera. |
| 3242 | thread_test_tslist eng FCVAR_NONE | Command | Optional: <iterations> (integer number of test iterations; default 10000). | Runs the thread-safe list (CTSList) stress test for a given number of iterations, defaulting to 10000. generated |
| 3243 | thread_test_tsqueue eng FCVAR_NONE | Command | Optional: <iterations> (integer number of test iterations; default 10000). | Runs the thread-safe queue (CTSQueue) stress test for a given number of iterations, defaulting to 10000. generated |
| 3244 | threadpool_affinity eng FCVAR_NONE | 1 | none | Enable setting affinity |
| 3245 | threadpool_cycle_reserve eng FCVAR_NONE | Command | none | Cycles threadpool reservation by powers of 2 |
| 3246 | threadpool_reserve eng FCVAR_NONE | 0 | none | Consume the specified number of threads in the thread pool |
| 3247 | threadpool_run_tests eng FCVAR_NONE | Command | Optional: <count> (integer number of times to run the full test suite; default 1). | Runs the thread pool test suite a specified number of times, defaulting to 1 run. generated |
| 3248 | timeline_show_all_events cl FCVAR_NONE | 0 | 0 or 1 | toggles timeline all events (1 = on, 0 = off). generated |
| 3249 | toggle eng FCVAR_NONE | Command | none | Toggles a convar on or off, or cycles through a set of values. |
| 3250 | toggle_duck cl FCVAR_NONE | Command | Optional: <convar_name> (name of the convar controlling duck toggle behavior). | Toggles the duck (crouch) state for the local player using the current convar value; optionally accepts a convar name argument to use instead. generated |
| 3251 | togglescores cl FCVAR_CLIENTCMD_CAN_EXECUTE | Command | none | Toggles score panel |
| 3252 | tongue_allow_voluntary_release srv FCVAR_CHEAT | 0 | none | Can a Smoker let go with his tongue by clicking or turning away? |
| 3253 | tongue_bend_point_deflection srv FCVAR_CHEAT | 5 | none | How far off the first obstacle the tongue bends. |
| 3254 | tongue_bend_point_needs_LOS srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | Does a bent tongue still need LOS from the bend point? |
| 3255 | tongue_break_from_damage_amount srv FCVAR_CHEAT | 50 | none | How much damage to the smoker makes him let go of his victim. |
| 3256 | tongue_bullet_radius srv FCVAR_NONE | 6 | integer | the effect radius for bullet. generated |
| 3257 | tongue_choke_damage_amount srv FCVAR_CHEAT | 10 | none | How much damage the choke does. |
| 3258 | tongue_choke_damage_interval srv FCVAR_CHEAT | 1 | none | How often the choke does damage. |
| 3259 | tongue_cone_start_tolerance srv FCVAR_CHEAT | .1 | none | How wide the cone is for a tongue hit. |
| 3260 | tongue_debug srv FCVAR_CHEAT | 0 | none | Print debug info for tongue |
| 3261 | tongue_drag_damage_amount srv FCVAR_CHEAT | 3 | none | How much damage the tongue drag does. |
| 3262 | tongue_dropping_to_ground_time srv FCVAR_CHEAT | 2 | none | A miss or a wall hit will wait this long before pulling back. |
| 3263 | tongue_fly_speed srv FCVAR_CHEAT | 1000 | none | How fast a tongue flies through the air. |
| 3264 | tongue_force_break srv FCVAR_CHEAT | 0 | none | Force an existing attached tongue to break, for debugging |
| 3265 | tongue_gravity_force srv cl FCVAR_REPLICATED FCVAR_CHEAT | 4000 | none | The speed that gravity tries to pull us downwards while being tongued. |
| 3266 | tongue_health srv FCVAR_CHEAT | 100 | none | Tongue health |
| 3267 | tongue_hit_delay srv cl FCVAR_REPLICATED FCVAR_CHEAT | 20 | none | How long a smoker must wait to shoot his tongue after a hit, from the time he lets go. |
| 3268 | tongue_los_forgiveness_time srv FCVAR_CHEAT | 1.0 | none | A traveling tongue can lose LOS for this amount of time and still hit. |
| 3269 | tongue_miss_delay srv cl FCVAR_REPLICATED FCVAR_CHEAT | 15 | none | How long a smoker must wait to shoot his tongue after a miss. |
| 3270 | tongue_no_progress_break_interval srv FCVAR_CHEAT | 10 | none | How long of the victim making no progress until we break the tongue. |
| 3271 | tongue_no_progress_choke_early_ambush_delay srv FCVAR_CHEAT | 0.5 | none | Use a smaller delay if the smoker started choking us from behind. So this plus TongueNoProgressChokeTime equals the earliest start of a ground choke in the event of an ambush. |
| 3272 | tongue_no_progress_choke_early_delay srv FCVAR_CHEAT | 1.5 | none | We won't think about ground choking for this long after the hit. So this plus TongueNoProgressChokeTime equals the earliest start of a ground choke. |
| 3273 | tongue_no_progress_choke_time srv FCVAR_CHEAT | .5 | none | If our victim doesn't make tongue_no_progress_tolerance progress towards in this time, start to hurt him. |
| 3274 | tongue_no_progress_damage_interval srv FCVAR_CHEAT | .5 | none | How long of the victim making no progress until we start choking him. |
| 3275 | tongue_no_progress_tolerance srv FCVAR_CHEAT | 25 | none | If our victim doesn't make this much progress in tongue_no_progress_release_time, start to hurt him. |
| 3276 | tongue_player_dropping_to_ground_time srv FCVAR_CHEAT | 1 | none | How long after the tongue disconnects will a player need to wait. |
| 3277 | tongue_range srv FCVAR_CHEAT | 750 | none | How far a smoker can shoot his tongue. |
| 3278 | tongue_release_fatigue_penalty srv FCVAR_CHEAT | 2500 | none | How much fatigue the victim gets when released, to slow him down. |
| 3279 | tongue_start_pull_delay srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.1 | none | How long from tongue contact to tongue pulling. |
| 3280 | tongue_unbend srv FCVAR_CHEAT | 1 | none | Can the smoker tongue unbend? |
| 3281 | tongue_vertical_choke_dot srv FCVAR_CHEAT | 0 | none | DotProduct between tongue and vertical required to start choking. |
| 3282 | tongue_vertical_choke_height srv FCVAR_CHEAT | 40 | none | Need to have victim this high off ground to choke him. |
| 3283 | tongue_vertical_choke_time_off_ground srv FCVAR_CHEAT | .5 | none | Need to have victim off ground for this long to choke him. |
| 3284 | tongue_victim_acceleration srv cl FCVAR_REPLICATED FCVAR_CHEAT | 30 | none | Acceleration while tongued. |
| 3285 | tongue_victim_accuracy_penalty srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.133 | none | How much someone's accuracy suffers while being dragged by a tongue. |
| 3286 | tongue_victim_max_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 175 | none | The fastest the tongue can get you going. |
| 3287 | tongue_vs_cone_start_tolerance srv FCVAR_CHEAT | 0.015 | none | How wide the cone is for a tongue hit in versus. |
| 3288 | tp_schedule_post_think srv FCVAR_CHEAT | 1 | none | Schedule post-think operations to run at 10hz |
| 3289 | trace_report srv FCVAR_NONE | 0 | none | none |
| 3290 | traceline_spin srv FCVAR_NONE | 1 | none | none |
| 3291 | tracer_extra cl FCVAR_NONE | 1 | none | none |
| 3292 | TransmitEvents eng FCVAR_DEVELOPMENTONLY | Command | none | Transmits Game Events to <address:port> |
| 3293 | travel_distance srv FCVAR_CHEAT | Command | none | Build the shortest path from the previously marked area to the currently selected one and print the length of that path. |
| 3294 | tutor srv FCVAR_NONE | 0 | none | Enable the tutor to learn to play the game |
| 3295 | tv_allow_camera_man srv FCVAR_NONE | 1 | none | Auto director allows spectators to become camera man |
| 3296 | tv_allow_static_shots srv FCVAR_NONE | 1 | none | Auto director uses fixed level cameras for shots |
| 3297 | tv_autorecord eng FCVAR_NONE | 0 | none | Automatically records all games as SourceTV demos. |
| 3298 | tv_autoretry eng FCVAR_NONE | 1 | none | Relay proxies retry connection after network timeout |
| 3299 | tv_chatgroupsize eng FCVAR_NONE | 0 | none | Set the default chat group size |
| 3300 | tv_chattimelimit eng FCVAR_NONE | 8 | none | Limits spectators to chat only every n seconds |
| 3301 | tv_clients eng FCVAR_NONE | Command | none | Shows list of connected SourceTV clients. |
| 3302 | tv_debug eng FCVAR_NONE | 0 | none | SourceTV debug info. |
| 3303 | tv_delay srv FCVAR_NONE | 30 | min 0, max 120 | SourceTV broadcast delay in seconds |
| 3304 | tv_delaymapchange srv FCVAR_NONE | 0 | none | Delays map change until broadcast is complete |
| 3305 | tv_deltacache eng FCVAR_NONE | 2 | none | Enable delta entity bit stream cache |
| 3306 | tv_dispatchmode eng FCVAR_NONE | 1 | none | Dispatch clients to relay proxies: 0=never, 1=if appropriate, 2=always |
| 3307 | tv_enable eng FCVAR_NOTIFY | 0 | none | Activates SourceTV on server. |
| 3308 | tv_maxclients eng FCVAR_NONE | 128 | min 0, max 255 | Maximum client number on SourceTV server. |
| 3309 | tv_maxrate eng FCVAR_NONE | 8000 | none | Max SourceTV spectator bandwidth rate allowed, 0 == unlimited |
| 3310 | tv_msg eng FCVAR_NONE | Command | none | Send a screen message to all clients. |
| 3311 | tv_name eng FCVAR_NONE | SourceTV | none | SourceTV host name |
| 3312 | tv_overridemaster eng FCVAR_NONE | 0 | none | Overrides the SourceTV master root address. |
| 3313 | tv_password eng FCVAR_PROTECTED FCVAR_NOTIFY FCVAR_DONTRECORD | 2914772 | none | SourceTV password for all clients |
| 3314 | tv_port eng FCVAR_NONE | 27020 | none | Host SourceTV port |
| 3315 | tv_record eng FCVAR_NONE | Command | none | Starts SourceTV demo recording. |
| 3316 | tv_relay eng FCVAR_NONE | Command | none | Connect to SourceTV server and relay broadcast. |
| 3317 | tv_relaypassword eng FCVAR_PROTECTED FCVAR_NOTIFY FCVAR_DONTRECORD | 2914772 | none | SourceTV password for relay proxies |
| 3318 | tv_relayvoice eng FCVAR_NONE | 1 | none | Relay voice data: 0=off, 1=on |
| 3319 | tv_retry eng FCVAR_NONE | Command | none | Reconnects the SourceTV relay proxy. |
| 3320 | tv_snapshotrate eng FCVAR_NONE | 16 | none | Snapshots broadcasted per second |
| 3321 | tv_status eng FCVAR_NONE | Command | none | Show SourceTV server status. |
| 3322 | tv_stop eng FCVAR_NONE | Command | none | Stops the SourceTV broadcast. |
| 3323 | tv_stoprecord eng FCVAR_NONE | Command | none | Stops SourceTV demo recording. |
| 3324 | tv_timeout eng FCVAR_NONE | 30 | none | SourceTV connection timeout in seconds. |
| 3325 | tv_title eng FCVAR_NONE | SourceTV | none | Set title for SourceTV spectator UI |
| 3326 | tv_transmitall eng FCVAR_REPLICATED | 0 | none | Transmit all entities (not only director view) |
| 3327 | +use cl FCVAR_NONE | Command | none | none |
| 3328 | -use cl FCVAR_NONE | Command | none | none |
| 3329 | ui_posedebug_fade_in_time cl FCVAR_NONE | 0.2 | none | Time during which a new pose activity layer is shown in green in +posedebug UI |
| 3330 | ui_posedebug_fade_out_time cl FCVAR_NONE | 0.8 | none | Time to keep a no longer active pose activity layer in red until removing it from +posedebug UI |
| 3331 | unbind eng FCVAR_NONE | Command | none | Unbind a key. |
| 3332 | unbindall eng FCVAR_NONE | Command | none | Unbind all keys. |
| 3333 | unload_all_addons eng FCVAR_NONE | Command | none | Unloads all addons and addon search paths. |
| 3334 | unpause eng FCVAR_NONE | Command | none | Unpause the game. |
| 3335 | update_addon_paths eng FCVAR_NONE | Command | none | Reloads the search paths for game addons. |
| 3336 | upgrade_add srv FCVAR_CHEAT | Command | none | Adds an upgrade to the survivor |
| 3337 | upgrade_explosive_bullet_force srv cl FCVAR_REPLICATED FCVAR_CHEAT | 2 | integer | the applied force for explosive bullet. generated |
| 3338 | upgrade_explosive_slug_force srv cl FCVAR_REPLICATED FCVAR_CHEAT | 4 | integer | the applied force for explosive slug. generated |
| 3339 | upgrade_laser_sight_spread_factor srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.4 | number (float) | a scaling factor for laser sight spread. generated |
| 3340 | upgrade_pack_use_duration srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1.9 | number (float) | how long it lasts for pack use. generated |
| 3341 | upgrade_remove srv FCVAR_CHEAT | Command | none | Removes an upgrade from the survivor |
| 3342 | upgrade_show_explosive_ammo_radius srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | integer | the effect radius for show explosive ammo. generated |
| 3343 | upgradepack_forward_dist srv FCVAR_CHEAT | 30 | none | none |
| 3344 | upgradepack_max_drop_dist srv FCVAR_CHEAT | 30 | none | none |
| 3345 | use srv FCVAR_NONE | Command | none | Use a particular weapon Arguments: <weapon_name> |
| 3346 | user eng FCVAR_NONE | Command | none | Show user data. |
| 3347 | users eng FCVAR_NONE | Command | none | Show user info for players on server. |
| 3348 | v_centermove cl FCVAR_NONE | 0.15 | none | none |
| 3349 | v_centerspeed cl FCVAR_NONE | 500 | none | none |
| 3350 | vcollide_wireframe cl FCVAR_CHEAT | 0 | none | Render physics collision models in wireframe |
| 3351 | vcr_verbose eng FCVAR_NONE | 0 | none | Write extra information into .vcr file. |
| 3352 | vehicle_flushscript srv FCVAR_NONE | Command | none | Flush and reload all vehicle scripts |
| 3353 | verbose_tank_music cl FCVAR_NONE | 0 | none | none |
| 3354 | version eng FCVAR_NONE | Command | none | Print version info string. |
| 3355 | versus_boss_buffer srv FCVAR_CHEAT | 2200 | integer | Versus mode - controls boss buffer. generated |
| 3356 | versus_boss_debug srv FCVAR_CHEAT | 0 | none | Enable debug output for versus tank/witch spawning logic |
| 3357 | versus_boss_flow_max srv FCVAR_CHEAT | 0.9 | none | Max fraction of map flow for tank/witch spawn location |
| 3358 | versus_boss_flow_max_finale srv FCVAR_CHEAT | 0.6 | none | Max fraction of map flow for tank/witch spawn location within the finale map of a campaign |
| 3359 | versus_boss_flow_max_intro srv FCVAR_CHEAT | 0.75 | none | Max fraction of map flow for tank/witch spawn location within the first map of a campaign |
| 3360 | versus_boss_flow_min srv FCVAR_CHEAT | 0.25 | none | Min fraction of map flow for tank/witch spawn location |
| 3361 | versus_boss_flow_min_finale srv FCVAR_CHEAT | 0.25 | none | Min fraction of map flow for tank/witch spawn location within the finale map of a campaign |
| 3362 | versus_boss_flow_min_intro srv FCVAR_CHEAT | 0.5 | none | Min fraction of map flow for tank/witch spawn location within the first map of a campaign |
| 3363 | versus_boss_flow_test srv FCVAR_CHEAT | Command | none | Force start the versus game, so PZs can spawn even if survivors are still in the safe room |
| 3364 | versus_boss_padding_max srv FCVAR_CHEAT | 0.3 | none | How far apart the tank/witch have to be along the flow |
| 3365 | versus_boss_padding_min srv FCVAR_CHEAT | 0.1 | none | How far apart the tank/witch have to be along the flow |
| 3366 | versus_force_start_time srv FCVAR_NONE | 90 | min 10 | Starts versus game after this amount of time, even if survivors are still inside the safe room |
| 3367 | versus_level_restart_delay srv FCVAR_CHEAT | 4 | none | After a successful vote, restart the map after this many seconds. |
| 3368 | versus_marker_num srv FCVAR_DEVELOPMENTONLY | 3 | none | Number of travel markers we expose to survivors in Versus mode. |
| 3369 | versus_round_restarttimer srv FCVAR_NONE | 15 | integer | Versus mode - controls round restarttimer. generated |
| 3370 | versus_round_restarttimer_finale srv FCVAR_NONE | 10 | integer | Versus mode - controls round restarttimer finale. generated |
| 3371 | versus_shove_hunter_fov srv cl FCVAR_REPLICATED FCVAR_CHEAT | 90 | none | Angle that survivor shove will hit hunters |
| 3372 | versus_shove_hunter_fov_pouncing srv cl FCVAR_REPLICATED FCVAR_CHEAT | 45 | none | Angle that survivor shove will hit hunters while pouncing |
| 3373 | versus_shove_jockey_fov_leaping srv FCVAR_REPLICATED FCVAR_CHEAT | 45 | none | Angle that survivor shove will hit jockeys while leaping |
| 3374 | versus_special_respawn_interval srv FCVAR_CHEAT | 20 | integer | Versus mode - the interval between occurrences for special respawn. generated |
| 3375 | versus_stats_highlight_interval cl FCVAR_NONE | 5 | none | Interval between hightlight screens in the transition stats panel for versus mode |
| 3376 | versus_tank_chance srv FCVAR_CHEAT | 0.75 | none | Chance of a tank spawning within a regular versus map |
| 3377 | versus_tank_chance_finale srv FCVAR_CHEAT | 0.1 | none | Chance of a tank spawning within the finale map of a campaign |
| 3378 | versus_tank_chance_intro srv FCVAR_CHEAT | 0.3 | none | Chance of a tank spawning within the first map of a campaign |
| 3379 | versus_tank_flow_team_variation srv FCVAR_CHEAT | 0.1 | none | Window of flow distance that the tank can spawn in for the second team in versus |
| 3380 | versus_wandering_zombie_density srv FCVAR_HIDDEN FCVAR_CHEAT | 0.027 | number (float) | Versus mode - controls wandering zombie density. generated |
| 3381 | versus_winning_team_goes_last srv FCVAR_CHEAT | 1 | none | In versus mode, the team that is losing plays as survivors first |
| 3382 | versus_witch_chance srv FCVAR_CHEAT | 0.75 | none | Chance of a witch spawning within a regular versus map |
| 3383 | versus_witch_chance_finale srv FCVAR_CHEAT | 0.1 | none | Chance of a witch spawning within the finale map of a campaign |
| 3384 | versus_witch_chance_intro srv FCVAR_CHEAT | 0.3 | none | Chance of a witch spawning within the first map of a campaign |
| 3385 | versus_witch_flow_team_variation srv FCVAR_CHEAT | 0.0 | none | Window of flow distance that the witch can spawn in for the second team in versus |
| 3386 | view_offset srv cl FCVAR_REPLICATED | 0 | integer | View - the offset. generated |
| 3387 | view_offset_down srv cl FCVAR_REPLICATED FCVAR_CHEAT | 16 | none | none |
| 3388 | view_offset_forward srv cl FCVAR_REPLICATED FCVAR_CHEAT | 8 | none | none |
| 3389 | view_offset_up srv cl FCVAR_REPLICATED FCVAR_CHEAT | -16 | none | none |
| 3390 | viewangleanim cl FCVAR_CLIENTDLL FCVAR_HIDDEN FCVAR_SPONLY FCVAR_USERINFO FCVAR_PRINTABLEONLY | CViewAngleAnimation | none | none |
| 3391 | viewanim_addkeyframe cl FCVAR_CHEAT | Command | Optional: <blend_time> (float seconds to blend to this keyframe). Optional second: <frame_index> (integer target frame). | Adds a keyframe at the current eye position to the active view animation sequence; optionally takes a blend time and frame index. generated |
| 3392 | viewanim_create cl FCVAR_CHEAT | Command | none | viewanim_create |
| 3393 | viewanim_load cl FCVAR_CHEAT | Command | none | load animation from file |
| 3394 | viewanim_reset cl FCVAR_CHEAT | Command | none | reset view angles! |
| 3395 | viewanim_save cl FCVAR_CHEAT | Command | none | Save current animation to file |
| 3396 | viewanim_test cl FCVAR_CHEAT | Command | none | test view animation |
| 3397 | viewmodel cl FCVAR_CLIENTDLL FCVAR_PRINTABLEONLY FCVAR_UNLOGGED | CBaseViewModel | none | none |
| 3398 | viewmodel_fov cl FCVAR_RELEASE | 50 | integer | View model - controls field of view. generated |
| 3399 | viewmodel_offset_x cl FCVAR_ARCHIVE | 0.0 | number (float) | View model - controls offset x. generated |
| 3400 | viewmodel_offset_y cl FCVAR_ARCHIVE | 0.0 | number (float) | View model - controls offset y. generated |
| 3401 | viewmodel_offset_z cl FCVAR_ARCHIVE | 0.0 | number (float) | View model - controls offset z. generated |
| 3402 | violence_ablood srv eng cl FCVAR_NONE | 1 | none | Draw alien blood |
| 3403 | violence_agibs srv eng cl FCVAR_NONE | 1 | none | Show alien gib entities |
| 3404 | violence_hblood srv eng cl FCVAR_NONE | 1 | none | Draw human blood |
| 3405 | violence_hgibs srv eng cl FCVAR_NONE | 1 | none | Show human gib entities |
| 3406 | vis_debug srv FCVAR_CHEAT | 0 | 0 or 1 | toggles vis (1 = on, 0 = off). generated |
| 3407 | vis_force srv FCVAR_CHEAT | 0 | integer | Vis - the applied force. generated |
| 3408 | vismon_poll_frequency srv FCVAR_CHEAT | .5 | none | none |
| 3409 | vismon_trace_limit srv FCVAR_CHEAT | 12 | integer | the limit for trace. generated |
| 3410 | vm_camera cl FCVAR_NONE | 1 | none | none |
| 3411 | vm_camera_interp_speed cl FCVAR_NONE | 8.0 | number (float) | movement speed for camera interp. generated |
| 3412 | vm_camera_no_roll cl FCVAR_NONE | 0 | 0 or 1 | toggles whether vm camera roll is disabled (1 = disabled, 0 = active). generated |
| 3413 | vm_camera_scale cl FCVAR_NONE | 1.0f | number (float) | a scaling multiplier for camera. generated |
| 3414 | vm_debug cl FCVAR_CHEAT | 0 | 0 or 1 | toggles vm (1 = on, 0 = off). generated |
| 3415 | vm_draw_addon cl FCVAR_NONE | 1 | 0 or 1 | toggles vm addon (1 = on, 0 = off). generated |
| 3416 | vm_draw_always cl FCVAR_NONE | 0 | 0 or 1 | toggles vm always (1 = on, 0 = off). generated |
| 3417 | vm_fade cl FCVAR_NONE | 1 | none | none |
| 3418 | voice_all_icons cl FCVAR_CHEAT | 0 | none | Draw all players' voice icons |
| 3419 | voice_clientdebug cl FCVAR_NONE | 0 | none | none |
| 3420 | voice_debugfeedbackfrom eng FCVAR_NONE | 0 | none | none |
| 3421 | voice_head_icon_height cl FCVAR_NONE | 20 | none | Voice icons are this many inches over player eye positions |
| 3422 | voice_head_icon_size cl FCVAR_NONE | 6 | none | Size of voice icon over player heads in inches |
| 3423 | voice_inputfromfile eng FCVAR_NONE | 0 | none | Get voice input from 'voice_input.wav' rather than from the microphone. |
| 3424 | voice_local_icon cl FCVAR_NONE | 0 | none | Draw local player's voice icon |
| 3425 | voice_modenable cl FCVAR_ARCHIVE FCVAR_CLIENTCMD_CAN_EXECUTE | 1 | none | Enable/disable voice in this mod. |
| 3426 | voice_mute mmds mm FCVAR_NONE | Command | none | Mute a specific Steam user |
| 3427 | voice_recordtofile eng FCVAR_NONE | 0 | none | Record mic data and decompressed voice data into 'voice_micdata.wav' and 'voice_decompressed.wav' |
| 3428 | voice_reset_mutelist mmds mm FCVAR_NONE | Command | none | Reset all mute information for all players who were ever muted. |
| 3429 | voice_serverdebug srv FCVAR_NONE | 0 | none | none |
| 3430 | voice_show_mute mmds mm FCVAR_NONE | Command | none | Show whether current players are muted. |
| 3431 | voice_spatialize cl FCVAR_USERINFO | 0 | min 0, max 1 | Spatializes voice chat |
| 3432 | voice_unmute mmds mm FCVAR_NONE | Command | none | Unmute a specific Steam user, or `all` to unmute all connected players. |
| 3433 | voice_vox cl FCVAR_ARCHIVE | 0 | min 0, max 1 | Voice chat uses a vox-style always on |
| 3434 | voice_xsend_debug eng FCVAR_NONE | 0 | 0 or 1 | toggles voice xsend (1 = on, 0 = off). generated |
| 3435 | vomitjar_duration_infected_bot srv FCVAR_REPLICATED FCVAR_CHEAT | 20 | integer | Bile jar - controls duration infected bot. generated |
| 3436 | vomitjar_duration_infected_pz srv FCVAR_REPLICATED FCVAR_CHEAT | 20 | integer | Bile jar - controls duration infected player Infected. generated |
| 3437 | vomitjar_duration_survivor srv FCVAR_REPLICATED FCVAR_CHEAT | 5 | integer | Bile jar - controls duration survivor. generated |
| 3438 | vomitjar_radius srv FCVAR_REPLICATED FCVAR_CHEAT | 110 | integer | Bile jar - the effect radius. generated |
| 3439 | vomitjar_radius_survivors srv FCVAR_REPLICATED FCVAR_CHEAT | 0 | integer | Bile jar - controls radius survivors. generated |
| 3440 | vox_reload eng FCVAR_CHEAT | Command | none | Reload sentences.txt file |
| 3441 | voxeltree_box srv FCVAR_CHEAT | Command | none | View entities in the voxel-tree inside box <Vector(min), Vector(max)>. |
| 3442 | voxeltree_playerview srv FCVAR_CHEAT | Command | none | View entities in the voxel-tree at the player position. |
| 3443 | voxeltree_sphere srv FCVAR_CHEAT | Command | none | View entities in the voxel-tree inside sphere <Vector(center), float(radius)>. |
| 3444 | voxeltree_view srv FCVAR_CHEAT | Command | none | View entities in the voxel-tree. |
| 3445 | vphysics_client_threaded cl FCVAR_NONE | 1 | integer | Physics - controls client threaded. generated |
| 3446 | vphysics_client_threaded_min_cpus cl FCVAR_DEVELOPMENTONLY | 4 | integer | Physics - controls client threaded min cpus. generated |
| 3447 | vprof eng FCVAR_NONE | Command | none | Toggle VProf profiler |
| 3448 | vprof_cachemiss eng FCVAR_NONE | Command | none | Toggle VProf cache miss checking |
| 3449 | vprof_cachemiss_off eng FCVAR_NONE | Command | none | Turn off VProf cache miss checking |
| 3450 | vprof_cachemiss_on eng FCVAR_NONE | Command | none | Turn on VProf cache miss checking |
| 3451 | vprof_counters eng FCVAR_NONE | 0 | none | none |
| 3452 | vprof_counters_show_minmax eng FCVAR_NONE | 0 | 0 or 1 | toggles vprof counters minmax (1 = on, 0 = off). generated |
| 3453 | vprof_dump_counters eng FCVAR_NONE | Command | none | Dump vprof counters to the console |
| 3454 | vprof_dump_groupnames eng FCVAR_NONE | Command | none | Write the names of all of the vprof groups to the console. |
| 3455 | vprof_dump_oninterval eng FCVAR_NONE | 0 | none | Interval (in seconds) at which vprof will batch up data and dump it to the console. |
| 3456 | vprof_dump_spikes eng FCVAR_NONE | 0 | none | Framerate at which vprof will begin to dump spikes to the console. 0 = disabled, negative to reset after dump |
| 3457 | vprof_dump_spikes_budget_group eng FCVAR_NONE | 2914772 | none | Budget gtNode to start report from when doing a dump spikes |
| 3458 | vprof_dump_spikes_hiearchy eng FCVAR_NONE | 0 | none | Set to 1 to get a hierarchy report whith vprof_dump_spikes |
| 3459 | vprof_dump_spikes_node eng FCVAR_NONE | 2914772 | none | Node to start report from when doing a dump spikes |
| 3460 | vprof_dump_spikes_terse eng FCVAR_NONE | 0 | none | Whether to use most terse output |
| 3461 | vprof_generate_report eng FCVAR_NONE | Command | none | Generate a report to the console. |
| 3462 | vprof_generate_report_AI eng FCVAR_NONE | Command | none | Generate a report to the console. |
| 3463 | vprof_generate_report_AI_only eng FCVAR_NONE | Command | none | Generate a report to the console. |
| 3464 | vprof_generate_report_budget eng FCVAR_NONE | Command | none | Generate a report to the console based on budget group. |
| 3465 | vprof_generate_report_hierarchy eng FCVAR_NONE | Command | none | Generate a report to the console. |
| 3466 | vprof_generate_report_hierarchy_per_frame_and_count_only eng FCVAR_NONE | Command | none | Generate a minimal hiearchical report to the console. |
| 3467 | vprof_generate_report_map_load eng FCVAR_NONE | Command | none | Generate a report to the console. |
| 3468 | vprof_off eng FCVAR_NONE | Command | none | Turn off VProf profiler |
| 3469 | vprof_on eng FCVAR_NONE | Command | none | Turn on VProf profiler |
| 3470 | vprof_playback_average eng FCVAR_NONE | Command | none | Average the next N frames. |
| 3471 | vprof_playback_start eng FCVAR_NONE | Command | none | Start playing back a recorded .vprof file. |
| 3472 | vprof_playback_step eng FCVAR_NONE | Command | none | While playing back a .vprof file, step to the next tick. |
| 3473 | vprof_playback_stepback eng FCVAR_NONE | Command | none | While playing back a .vprof file, step to the previous tick. |
| 3474 | vprof_playback_stop eng FCVAR_NONE | Command | none | Stop playing back a recorded .vprof file. |
| 3475 | vprof_record_start eng FCVAR_NONE | Command | none | Start recording vprof data for playback later. |
| 3476 | vprof_record_stop eng FCVAR_NONE | Command | none | Stop recording vprof data |
| 3477 | vprof_reset eng FCVAR_NONE | Command | none | Reset the stats in VProf profiler |
| 3478 | vprof_reset_peaks eng FCVAR_NONE | Command | none | Reset just the peak time in VProf profiler |
| 3479 | vprof_scope_entity_gamephys srv FCVAR_NONE | 0 | none | none |
| 3480 | vprof_scope_entity_thinks srv FCVAR_NONE | 0 | none | none |
| 3481 | vprof_server_spike_threshold eng FCVAR_NONE | 999.0 | number (float) | the threshold for server spike. generated |
| 3482 | vprof_server_thread eng FCVAR_NONE | 0 | none | none |
| 3483 | vprof_think_limit srv FCVAR_NONE | 0 | integer | the limit for think. generated |
| 3484 | vprof_to_csv eng FCVAR_NONE | Command | none | Convert a recorded .vprof file to .csv. |
| 3485 | vprof_vtune_group eng FCVAR_NONE | Command | none | enable vtune for a particular vprof group ("disable" to disable) |
| 3486 | vs_defib_penalty srv cl FCVAR_REPLICATED FCVAR_CHEAT | 25 | none | Score penalty for each time a defibrillator is used |
| 3487 | vs_incap_bonus srv cl FCVAR_REPLICATED FCVAR_CHEAT | 10 | none | Bonus score for infected, per incap in a chapter |
| 3488 | vs_max_team_switches srv FCVAR_CHEAT | 1 | integer | Versus mode - controls max team switches. generated |
| 3489 | vs_score_pp_health srv FCVAR_NONE | 0.5 | number (float) | Versus mode - health for score pp. generated |
| 3490 | vs_score_pp_healthbuffer srv FCVAR_NONE | 0.25 | number (float) | Versus mode - controls score pp healthbuffer. generated |
| 3491 | vs_survival_bonus srv cl FCVAR_REPLICATED FCVAR_CHEAT | 25 | none | Bonus score per survivor for completing a chapter |
| 3492 | vs_survivor_damage_reduction srv FCVAR_CHEAT | 0.8 | number (float) | Versus mode - controls survivor damage reduction. generated |
| 3493 | vs_tank_damage srv FCVAR_CHEAT | 24 | none | Amount of damage done by a vs tank's melee attack |
| 3494 | vs_threat_initial_distance_first_map_max srv FCVAR_CHEAT | 12000 | none | Max distance of starting threat area in vs mode on the first map |
| 3495 | vs_threat_initial_distance_first_map_min srv FCVAR_CHEAT | 8000 | none | Min distance of starting threat area in vs mode on the first map |
| 3496 | vs_threat_initial_distance_max srv FCVAR_CHEAT | 8000 | none | Max distance of starting threat area in vs mode |
| 3497 | vs_threat_initial_distance_min srv FCVAR_CHEAT | 3000 | none | Min distance of starting threat area in vs mode |
| 3498 | vs_threat_radius srv FCVAR_CHEAT | 200 | none | Distance from the escape route for placing threats |
| 3499 | vs_tiebreak_bonus srv cl FCVAR_REPLICATED FCVAR_CHEAT | 25 | none | Score awarded for winning a versus tiebreaker |
| 3500 | +walk cl FCVAR_NONE | Command | none | none |
| 3501 | -walk cl FCVAR_NONE | Command | none | none |
| 3502 | warp_all_survivors_here srv FCVAR_CHEAT | Command | none | Warp all survivors to the player's cursor |
| 3503 | warp_all_survivors_to_battlefield srv FCVAR_CHEAT | Command | none | Warp all Survivors to the battlefield |
| 3504 | warp_all_survivors_to_checkpoint srv FCVAR_CHEAT | Command | none | Warp all Survivors to the exit checkpoint |
| 3505 | warp_all_survivors_to_finale srv FCVAR_CHEAT | Command | none | Warp all Survivors to the finale radio |
| 3506 | warp_far_survivor_here srv FCVAR_CHEAT | Command | none | Teleport the farthest away Survivor to your cursor position |
| 3507 | warp_to_start_area srv FCVAR_CHEAT | Command | none | Warp yourself to a survivor spawn area |
| 3508 | weapon_cola_bottles cl FCVAR_GAMEDLL FCVAR_PROTECTED FCVAR_SPONLY FCVAR_ARCHIVE FCVAR_PRINTABLEONLY FCVAR_UNLOGGED | CColaBottles | string | Weapon - controls cola bottles. generated |
| 3509 | weapon_cubemap cl FCVAR_HIDDEN FCVAR_PROTECTED FCVAR_SPONLY FCVAR_ARCHIVE FCVAR_NOTIFY FCVAR_UNLOGGED | C_WeaponCubemap | string | Weapon - controls cubemap. generated |
| 3510 | weapon_defibrillator cl FCVAR_GAMEDLL FCVAR_CLIENTDLL FCVAR_PROTECTED FCVAR_SPONLY FCVAR_ARCHIVE FCVAR_PRINTABLEONLY FCVAR_UNLOGGED | CItemDefibrillator | string | Weapon - controls defibrillator. generated |
| 3511 | weapon_first_aid_kit cl FCVAR_PROTECTED FCVAR_SPONLY FCVAR_ARCHIVE FCVAR_PRINTABLEONLY FCVAR_UNLOGGED | CFirstAidKit | string | Weapon - controls first aid kit. generated |
| 3512 | weapon_gascan cl FCVAR_CLIENTDLL FCVAR_PROTECTED FCVAR_SPONLY FCVAR_ARCHIVE FCVAR_PRINTABLEONLY FCVAR_UNLOGGED | CGasCan | string | Weapon - controls gascan. generated |
| 3513 | weapon_melee cl FCVAR_PROTECTED FCVAR_NOTIFY FCVAR_PRINTABLEONLY FCVAR_UNLOGGED | CTerrorMeleeWeapon | string | Weapon - controls melee. generated |
| 3514 | weapon_pain_pills cl FCVAR_CLIENTDLL FCVAR_HIDDEN FCVAR_SPONLY FCVAR_ARCHIVE FCVAR_PRINTABLEONLY FCVAR_UNLOGGED | CPainPills | string | Weapon - controls pain pills. generated |
| 3515 | weapon_reparse_client cl FCVAR_CHEAT | Command | none | Reloads the weapon script files |
| 3516 | weapon_reparse_server srv FCVAR_CHEAT | Command | none | Reloads the weapon script files |
| 3517 | weapon_showproficiency srv FCVAR_NONE | 0 | integer | Weapon - controls showproficiency. generated |
| 3518 | weapon_spawn_fade_distance cl FCVAR_NONE | 1000 | none | Maximum visible distance of weapon spawns |
| 3519 | weapon_tank_claw cl FCVAR_NOTIFY FCVAR_PRINTABLEONLY FCVAR_UNLOGGED | CTankClaw | string | Weapon - controls tank claw. generated |
| 3520 | wipe_attributes srv FCVAR_CHEAT | Command | none | Clear all attributes of selected area. |
| 3521 | wipe_nav_attributes srv FCVAR_CHEAT | Command | none | Clear all nav attributes of selected area. |
| 3522 | witch_force_wander srv FCVAR_CHEAT | 0 | 0 or 1 | Witch - toggles wander (1 = on, 0 = off). generated |
| 3523 | witch_rage_ramp_duration srv FCVAR_DEVELOPMENTONLY | 5.0 | number (float) | Witch - how long it lasts for rage ramp. generated |
| 3524 | workshop_filter_items_by_history eng FCVAR_CHEAT | 0 | none | Tells the client if it should filter items using the play history. |
| 3525 | writeid eng FCVAR_NONE | Command | none | Writes a list of permanently-banned user IDs to banned_user.cfg. |
| 3526 | writeip eng FCVAR_NONE | Command | none | Save the ban list to banned_ip.cfg. |
| 3527 | xbox_autothrottle srv FCVAR_ARCHIVE | 1 | none | none |
| 3528 | xbox_steering_deadzone srv FCVAR_NONE | 0.0 | none | none |
| 3529 | xbox_throttlebias srv FCVAR_ARCHIVE | 100 | none | none |
| 3530 | xbox_throttlespoof srv FCVAR_ARCHIVE | 200 | none | none |
| 3531 | xc_crouch_debounce srv FCVAR_NONE | 0 | none | none |
| 3532 | xlook cl FCVAR_NONE | Command | No arguments. | Stub for joystick horizontal look input; compiled to a no-op in this build. generated |
| 3533 | xmove cl FCVAR_NONE | Command | No arguments. | Stub for joystick horizontal move input; shares the same no-op implementation as xlook in this build. generated |
| 3534 | +zoom cl FCVAR_NONE | Command | none | none |
| 3535 | -zoom cl FCVAR_NONE | Command | none | none |
| 3536 | z_acquire_far_range srv FCVAR_CHEAT | 2500 | integer | Director/Infected tuning - the effective range for acquire far. generated |
| 3537 | z_acquire_far_time srv FCVAR_CHEAT | 5.0 | number (float) | Director/Infected tuning - the time for acquire far. generated |
| 3538 | z_acquire_near_range srv FCVAR_CHEAT | 200 | integer | Director/Infected tuning - the effective range for acquire near. generated |
| 3539 | z_acquire_near_time srv FCVAR_CHEAT | 0.5 | number (float) | Director/Infected tuning - the time for acquire near. generated |
| 3540 | z_acquire_time_variance_factor srv FCVAR_CHEAT | 0.25 | number (float) | Director/Infected tuning - a scaling factor for acquire time variance. generated |
| 3541 | z_add srv FCVAR_CHEAT | Command | none | Add an Infected - optional x y z arguments for world position to add them |
| 3542 | z_added_light_debug cl FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles added light (1 = on, 0 = off). generated |
| 3543 | z_added_light_max srv cl FCVAR_REPLICATED | 0.25 | number (float) | Director/Infected tuning - the maximum value for added light. generated |
| 3544 | z_added_light_min srv cl FCVAR_REPLICATED | 0.025 | number (float) | Director/Infected tuning - the minimum value for added light. generated |
| 3545 | z_added_light_scale cl FCVAR_NONE | 0.2 | min 0, max 1 | Scales added light after min/max clamping |
| 3546 | z_alert_dot srv FCVAR_CHEAT | 0.3 | number (float) | Director/Infected tuning - controls alert dot. generated |
| 3547 | z_alert_range srv FCVAR_CHEAT | 1000 | integer | Director/Infected tuning - the effective range for alert. generated |
| 3548 | z_allow_ai_to_use_abilities srv FCVAR_CHEAT | 1 | none | If zero, Hunters wont pounce, Tanks wont throw rocks, etc |
| 3549 | z_anim_idle_speed_max srv cl FCVAR_REPLICATED | 85 | none | Players moving slower than this and not pressing any movement buttons use an ACT_IDLE variant |
| 3550 | z_anim_idle_speed_min srv cl FCVAR_REPLICATED | 20 | none | Players moving slower than this use an ACT_IDLE variant |
| 3551 | z_atomize_gibbed_limbs_probability cl FCVAR_NONE | 100 | integer | Director/Infected tuning - controls atomize gibbed limbs probability. generated |
| 3552 | z_attack_change_target_range srv FCVAR_REPLICATED | 100 | integer | Director/Infected tuning - the effective range for attack change target. generated |
| 3553 | z_attack_flow_range srv FCVAR_CHEAT | 1500 | integer | Director/Infected tuning - the effective range for attack flow. generated |
| 3554 | z_attack_incapacitated_damage srv FCVAR_CHEAT | 10 | integer | Director/Infected tuning - damage dealt for attack incapacitated. generated |
| 3555 | z_attack_infected_it_damage srv FCVAR_CHEAT | 10 | none | Damage done per claw hit by infected on other infected who are IT |
| 3556 | z_attack_interval srv FCVAR_REPLICATED | 1 | integer | Director/Infected tuning - the interval between occurrences for attack. generated |
| 3557 | z_attack_max_range srv FCVAR_REPLICATED | 20 | integer | Director/Infected tuning - the effective range for attack max. generated |
| 3558 | z_attack_min_range srv FCVAR_REPLICATED | 10 | integer | Director/Infected tuning - the effective range for attack min. generated |
| 3559 | z_attack_movement_penalty srv FCVAR_NONE | 0.5 | number (float) | Director/Infected tuning - the penalty amount for attack movement. generated |
| 3560 | z_attack_on_the_run_range srv FCVAR_REPLICATED | 35 | integer | Director/Infected tuning - the effective range for attack on the run. generated |
| 3561 | z_attack_pz_it_damage srv FCVAR_CHEAT | 20 | none | Damage done by infected on IT PZs |
| 3562 | z_attention_range_lying_modifier srv FCVAR_CHEAT | 0.15 | number (float) | Director/Infected tuning - controls attention range lying modifier. generated |
| 3563 | z_attention_range_sitting_modifier srv FCVAR_CHEAT | 0.35 | number (float) | Director/Infected tuning - controls attention range sitting modifier. generated |
| 3564 | z_avoid_max_range srv FCVAR_CHEAT | 100 | integer | Director/Infected tuning - the effective range for avoid max. generated |
| 3565 | z_avoid_min_range srv FCVAR_CHEAT | 30 | integer | Director/Infected tuning - the effective range for avoid min. generated |
| 3566 | z_avoid_power srv FCVAR_CHEAT | 10 | integer | Director/Infected tuning - controls avoid power. generated |
| 3567 | z_avoidforce srv cl FCVAR_REPLICATED FCVAR_CHEAT | 2500 | integer | Director/Infected tuning - controls avoidforce. generated |
| 3568 | z_avoidteammates srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1 | integer | Director/Infected tuning - controls avoidteammates. generated |
| 3569 | z_award_debug srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | Get debugging info on all award calcs to the console. (0\|1\|2\|3 for none\|yes-no thoughts\|every thought\|every spammy calc) |
| 3570 | z_background_limit srv FCVAR_CHEAT | 20 | none | How many common infected are on the background map at once. |
| 3571 | z_backspeed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 450 | integer | Director/Infected tuning - controls backspeed. generated |
| 3572 | z_bbq_min srv FCVAR_NONE | 0.0 | none | Min amount for the bbq effect |
| 3573 | z_bbq_rate srv FCVAR_NONE | 0.005 | none | How fast the bbq effect grows on burning players |
| 3574 | z_boomer_gibs cl FCVAR_CHEAT | 1 | integer | Director/Infected tuning - controls boomer gibs. generated |
| 3575 | z_boomer_limit srv FCVAR_CHEAT | 1 | integer | Director/Infected tuning - the limit for boomer. generated |
| 3576 | z_boomer_near_dist srv FCVAR_CHEAT | 180 | integer | Director/Infected tuning - controls boomer near dist. generated |
| 3577 | z_boss_crouch srv FCVAR_CHEAT | 0 | none | Forces boss zombie bots to crouch |
| 3578 | z_boundary_clear_type srv FCVAR_CHEAT | 1 | none | 0 = floodfill, 1 = new creep |
| 3579 | z_boundary_max_range srv FCVAR_CHEAT | 5000 | integer | Director/Infected tuning - the effective range for boundary max. generated |
| 3580 | z_boundary_spread_speed srv FCVAR_CHEAT | 200 | integer | Director/Infected tuning - movement speed for boundary spread. generated |
| 3581 | z_brawl_chance srv FCVAR_CHEAT | 2 | integer | Director/Infected tuning - the probability (0-1) for brawl. generated |
| 3582 | z_breakable_damage srv FCVAR_CHEAT | 4 | integer | Director/Infected tuning - damage dealt for breakable. generated |
| 3583 | z_burn_decay_rate cl FCVAR_NONE | 0.0 | none | How fast the burn effect dies on burning ragdolls |
| 3584 | z_burn_effect_duration cl FCVAR_CHEAT | 10.0f | number (float) | Director/Infected tuning - how long it lasts for burn effect. generated |
| 3585 | z_burn_effect_strength cl FCVAR_CHEAT | 0.6f | number (float) | Director/Infected tuning - controls burn effect strength. generated |
| 3586 | z_burn_max srv FCVAR_NONE | 0.85 | none | Max amount for the burn effect |
| 3587 | z_burn_rate srv FCVAR_NONE | 0.01 | none | How fast the burn effect grows on burning players |
| 3588 | z_burning_lifetime srv FCVAR_CHEAT | 30 | none | Number of seconds a burning zombie takes to crisp |
| 3589 | z_camo_decay_rate cl FCVAR_CHEAT | 0.001 | none | How fast the camouflage effect dies on ragdolls |
| 3590 | z_carry_max_mass srv cl FCVAR_REPLICATED FCVAR_CHEAT | 250 | integer | Director/Infected tuning - controls carry max mass. generated |
| 3591 | z_chance srv FCVAR_CHEAT | 60 | integer | Director/Infected tuning - the probability (0-1). generated |
| 3592 | z_charge_duration srv cl FCVAR_REPLICATED FCVAR_CHEAT | 2.5 | number (float) | Director/Infected tuning - how long it lasts for charge. generated |
| 3593 | z_charge_impact_angle srv FCVAR_CHEAT | .7 | number (float) | Director/Infected tuning - controls charge impact angle. generated |
| 3594 | z_charge_impact_radius srv FCVAR_CHEAT | 120 | integer | Director/Infected tuning - the effect radius for charge impact. generated |
| 3595 | z_charge_interval srv cl FCVAR_REPLICATED FCVAR_CHEAT | 12 | integer | Director/Infected tuning - the interval between occurrences for charge. generated |
| 3596 | z_charge_max_damage srv cl FCVAR_REPLICATED FCVAR_CHEAT | 10 | integer | Director/Infected tuning - damage dealt for charge max. generated |
| 3597 | z_charge_max_force srv cl FCVAR_REPLICATED FCVAR_CHEAT | 800 | integer | Director/Infected tuning - the applied force for charge max. generated |
| 3598 | z_charge_max_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 500 | integer | Director/Infected tuning - movement speed for charge max. generated |
| 3599 | z_charge_min_force srv cl FCVAR_REPLICATED FCVAR_CHEAT | 550 | integer | Director/Infected tuning - the applied force for charge min. generated |
| 3600 | z_charge_prop_damage srv FCVAR_CHEAT | 20 | integer | Director/Infected tuning - damage dealt for charge prop. generated |
| 3601 | z_charge_start_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 250 | integer | Director/Infected tuning - movement speed for charge start. generated |
| 3602 | z_charge_tooshort srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | integer | Director/Infected tuning - controls charge tooshort. generated |
| 3603 | z_charge_warmup srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.5 | number (float) | Director/Infected tuning - controls charge warmup. generated |
| 3604 | z_charger_allow_shove srv FCVAR_CHEAT | 0 | none | 0 = Cannot be shoved, 1 = Can be shoved |
| 3605 | z_charger_health srv FCVAR_CHEAT | 600 | none | Charger max health |
| 3606 | z_charger_impact_epsilon srv FCVAR_CHEAT | 8 | integer | Director/Infected tuning - controls charger impact epsilon. generated |
| 3607 | z_charger_limit srv FCVAR_CHEAT | 1 | integer | Director/Infected tuning - the limit for charger. generated |
| 3608 | z_charger_max_prop_force srv FCVAR_CHEAT | 3000 | integer | Director/Infected tuning - the applied force for charger max prop. generated |
| 3609 | z_charger_pound_dmg srv FCVAR_CHEAT | 15 | integer | Director/Infected tuning - controls charger pound dmg. generated |
| 3610 | z_charger_probe_alone srv FCVAR_CHEAT | 6 | integer | Director/Infected tuning - controls charger probe alone. generated |
| 3611 | z_charger_probe_attack srv FCVAR_CHEAT | 24 | integer | Director/Infected tuning - controls charger probe attack. generated |
| 3612 | z_checkpoint_debug srv FCVAR_NONE | 0 | 0 or 1 | Director/Infected tuning - toggles checkpoint (1 = on, 0 = off). generated |
| 3613 | z_claw_hit_pitch_max srv FCVAR_CHEAT | 20 | integer | Director/Infected tuning - the maximum value for claw hit pitch. generated |
| 3614 | z_claw_hit_pitch_min srv FCVAR_CHEAT | -20 | integer | Director/Infected tuning - the minimum value for claw hit pitch. generated |
| 3615 | z_claw_hit_yaw_max srv FCVAR_CHEAT | 20 | integer | Director/Infected tuning - the maximum value for claw hit yaw. generated |
| 3616 | z_claw_hit_yaw_min srv FCVAR_CHEAT | -20 | integer | Director/Infected tuning - the minimum value for claw hit yaw. generated |
| 3617 | z_clear_area_range srv FCVAR_CHEAT | 300 | integer | Director/Infected tuning - the effective range for clear area. generated |
| 3618 | z_clear_max_time srv FCVAR_CHEAT | 5 | integer | Director/Infected tuning - the time for clear max. generated |
| 3619 | z_clear_min_time srv FCVAR_CHEAT | 0.2 | number (float) | Director/Infected tuning - the time for clear min. generated |
| 3620 | z_clear_min_time_range srv FCVAR_CHEAT | 300 | integer | Director/Infected tuning - the effective range for clear min time. generated |
| 3621 | z_clear_range srv FCVAR_CHEAT | 750 | integer | Director/Infected tuning - the effective range for clear. generated |
| 3622 | z_close_target_notice_distance srv FCVAR_CHEAT | 60 | none | How far an attacking zombie will look for a nearby target on their way to their chosen victim. |
| 3623 | z_common_limit srv FCVAR_CHEAT | 30 | none | How many common infecteds we can have at once. |
| 3624 | z_cooldown_spawn_safety_range srv FCVAR_CHEAT | 1000 | integer | Director/Infected tuning - the effective range for cooldown spawn safety. generated |
| 3625 | z_cough_cloud_expire srv FCVAR_CHEAT | 14 | none | You don't cough after a smoke cloud has existed this long. |
| 3626 | z_cough_cloud_initial_cough_delay srv FCVAR_CHEAT | 0 | none | You don't cough until smoke cloud exists for this long. |
| 3627 | z_cough_cloud_radius srv FCVAR_CHEAT | 175 | none | How far from center of smoke cloud makes you cough. |
| 3628 | z_credits_interval srv FCVAR_CHEAT | 0 | integer | Director/Infected tuning - the interval between occurrences for credits. generated |
| 3629 | z_crouch_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 75 | integer | Director/Infected tuning - movement speed for crouch. generated |
| 3630 | z_cull_timeout srv FCVAR_CHEAT | 5 | none | Grace period before player zombie is culled for being too far away |
| 3631 | z_damage_screen_fade_alpha srv FCVAR_NONE | 30 | integer | Director/Infected tuning - controls damage screen fade alpha. generated |
| 3632 | z_damage_screen_fade_duration srv FCVAR_NONE | 0.5 | number (float) | Director/Infected tuning - how long it lasts for damage screen fade. generated |
| 3633 | z_deafen_radius_one srv FCVAR_CHEAT | 100 | integer | Director/Infected tuning - controls deafen radius one. generated |
| 3634 | z_deafen_radius_three srv FCVAR_CHEAT | 200 | integer | Director/Infected tuning - controls deafen radius three. generated |
| 3635 | z_deafen_radius_two srv FCVAR_CHEAT | 150 | integer | Director/Infected tuning - controls deafen radius two. generated |
| 3636 | z_debug srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles this behavior (1 = on, 0 = off). generated |
| 3637 | z_debug_avoid srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles avoid (1 = on, 0 = off). generated |
| 3638 | z_debug_breakables srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles breakables (1 = on, 0 = off). generated |
| 3639 | z_debug_climb srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles climb (1 = on, 0 = off). generated |
| 3640 | z_debug_cull srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles cull (1 = on, 0 = off). generated |
| 3641 | z_debug_escape_route srv FCVAR_CHEAT | 0 | none | If nonzero, display information when escape route fails |
| 3642 | z_debug_escape_scan srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles escape scan (1 = on, 0 = off). generated |
| 3643 | z_debug_falling_damage srv FCVAR_CHEAT | 0 | integer | Director/Infected tuning - damage dealt for debug falling. generated |
| 3644 | z_debug_fog srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles fog (1 = on, 0 = off). generated |
| 3645 | z_debug_infected_anim cl FCVAR_NONE | 0 | 0 or 1 | Director/Infected tuning - toggles anim (1 = on, 0 = off). generated |
| 3646 | z_debug_infected_anim_report srv FCVAR_CHEAT | Command | none | Prints the server's layer info for the specified infected |
| 3647 | z_debug_infected_server_anim srv FCVAR_NONE | 0 | 0 or 1 | Director/Infected tuning - toggles server anim (1 = on, 0 = off). generated |
| 3648 | z_debug_ledges srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles ledges (1 = on, 0 = off). generated |
| 3649 | z_debug_mob_spawn srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles mob (1 = on, 0 = off). generated |
| 3650 | z_debug_neighbors srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles neighbors (1 = on, 0 = off). generated |
| 3651 | z_debug_path_stress_test srv FCVAR_CHEAT | Command | none | Stress-tests Path::Compute() on an Infected. Optional argument is number of times to invoke Compute() |
| 3652 | z_debug_population srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles population (1 = on, 0 = off). generated |
| 3653 | z_debug_shared_random srv cl FCVAR_REPLICATED | 0 | 0 or 1 | Director/Infected tuning - toggles shared random (1 = on, 0 = off). generated |
| 3654 | z_debug_spawn_ahead srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles ahead (1 = on, 0 = off). generated |
| 3655 | z_debug_spawn_set srv FCVAR_CHEAT | -1 | none | 0=Anywhere, 1=Behind, 2=IT, 3=Specials in front, 4=Specials anywhere, 5=Far Away, 6=Above |
| 3656 | z_debug_spawnable_areas srv FCVAR_CHEAT | 0 | none | Draws areas mobs can spawn from in green (normal) or blue (marked as OBSCURED in the nav) |
| 3657 | z_debug_stuck srv FCVAR_DEVELOPMENTONLY | 0 | 0 or 1 | Director/Infected tuning - toggles stuck (1 = on, 0 = off). generated |
| 3658 | z_debug_tank_spawn srv FCVAR_CHEAT | 1 | none | When console spawning a tank automatically give it to a player. |
| 3659 | z_decals srv FCVAR_CHEAT | Command | none | Splat decals on all infected |
| 3660 | z_density_region_length srv FCVAR_CHEAT | 1500 | integer | Director/Infected tuning - controls density region length. generated |
| 3661 | z_destroy_on_attack srv FCVAR_CHEAT | 0 | none | When an infected starts punching its victim, destroy it. Useful for demos. |
| 3662 | z_difficulty srv cl FCVAR_REPLICATED FCVAR_RELEASE | Normal | none | Difficulty of the current game (Easy, Normal, Hard, Impossible) |
| 3663 | z_director_special_spawn_delay srv FCVAR_CHEAT | 10 | integer | Director/Infected tuning - the delay before it happens for director special spawn. generated |
| 3664 | z_discard_min_range srv FCVAR_CHEAT | 1000 | none | Don't relocate PZs closer than this regardless of flow distance |
| 3665 | z_discard_range srv FCVAR_CHEAT | 2500 | none | Discard Zombies farther away than this |
| 3666 | z_do_tracers srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1 | none | Do we want tracers at all? |
| 3667 | z_dont_clear srv FCVAR_CHEAT | 0 | integer | Director/Infected tuning - controls dont clear. generated |
| 3668 | z_door_pound_damage srv FCVAR_REPLICATED | 60 | integer | Director/Infected tuning - damage dealt for door pound. generated |
| 3669 | z_door_reopen_interval srv FCVAR_CHEAT | 0.5 | none | Closed doors can be re-opened after this amount of time |
| 3670 | z_door_retry_interval srv FCVAR_CHEAT | 1 | none | Interval at which blocked doors will try to reopen |
| 3671 | z_escape_route_alpha cl FCVAR_CHEAT | 25 | integer | Director/Infected tuning - controls escape route alpha. generated |
| 3672 | z_escape_route_far cl FCVAR_NONE | 500 | none | Escape route draws segments that are this close to the local player |
| 3673 | z_escape_route_force_visible cl FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles escape route visible (1 = on, 0 = off). generated |
| 3674 | z_escape_route_near cl FCVAR_NONE | 200 | none | Escape route draws segments that are this far from the local player |
| 3675 | z_escape_route_segment_fade_in_rate cl FCVAR_NONE | 150 | integer | Director/Infected tuning - the rate for escape route segment fade in. generated |
| 3676 | z_escape_route_segment_fade_out_rate cl FCVAR_NONE | 150 | integer | Director/Infected tuning - the rate for escape route segment fade out. generated |
| 3677 | z_experimental_blast_damage_probability srv FCVAR_CHEAT | 100 | none | Damage to zombie from explosion will use new cutouts - probability, % |
| 3678 | z_exploding_force srv FCVAR_NONE | 5000 | integer | Director/Infected tuning - the applied force for exploding. generated |
| 3679 | z_exploding_health srv FCVAR_CHEAT | 50 | none | Exploding Zombie max health |
| 3680 | z_exploding_inner_radius srv FCVAR_NONE | 130 | integer | Director/Infected tuning - the effect radius for exploding inner. generated |
| 3681 | z_exploding_outer_radius srv FCVAR_NONE | 200 | integer | Director/Infected tuning - the effect radius for exploding outer. generated |
| 3682 | z_exploding_shove_interval srv FCVAR_CHEAT | 10 | integer | Director/Infected tuning - the interval between occurrences for exploding shove. generated |
| 3683 | z_exploding_shove_max srv FCVAR_CHEAT | 5 | integer | Director/Infected tuning - the maximum value for exploding shove. generated |
| 3684 | z_exploding_shove_min srv FCVAR_CHEAT | 4 | integer | Director/Infected tuning - the minimum value for exploding shove. generated |
| 3685 | z_exploding_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 175 | integer | Director/Infected tuning - movement speed for exploding. generated |
| 3686 | z_exploding_splat srv FCVAR_CHEAT | 50 | none | Boomers splat instead of making a thud when taking this much falling damage |
| 3687 | z_exploding_splat_radius srv FCVAR_CHEAT | 200 | none | Boomers splattering on the ground make survivors inside this radius it |
| 3688 | z_expressions srv FCVAR_CHEAT | 1 | integer | Director/Infected tuning - controls expressions. generated |
| 3689 | z_fallen_kill_suppress_time srv FCVAR_CHEAT | 300 | integer | Director/Infected tuning - the time for fallen kill suppress. generated |
| 3690 | z_fallen_max_count srv FCVAR_CHEAT | 1 | integer | Director/Infected tuning - the count for fallen max. generated |
| 3691 | z_falling_land_forward_speed srv FCVAR_CHEAT | 200 | none | Minimum falling speed to cause a stumbling forward landing animation to occur |
| 3692 | z_falling_land_hard_speed srv FCVAR_CHEAT | 200 | none | Minimum falling speed to cause a 'hard' landing animation to occur |
| 3693 | z_falling_land_speed srv FCVAR_CHEAT | 200 | none | Minimum falling speed to cause a landing animation to occur |
| 3694 | z_fatal_blast_incineration_probability srv FCVAR_NONE | 0 | integer | Director/Infected tuning - controls fatal blast incineration probability. generated |
| 3695 | z_fatal_blast_max_ragdolls srv FCVAR_NONE | 16 | integer | Director/Infected tuning - controls fatal blast max ragdolls. generated |
| 3696 | z_fatal_blast_min_ragdolls srv FCVAR_NONE | 2 | integer | Director/Infected tuning - controls fatal blast min ragdolls. generated |
| 3697 | z_female_boomer_spawn_chance srv FCVAR_GAMEDLL FCVAR_CHEAT | 25 | integer | Director/Infected tuning - the probability (0-1) for female boomer spawn. generated |
| 3698 | z_finale_chance srv FCVAR_CHEAT | 100 | integer | Director/Infected tuning - the probability (0-1) for finale. generated |
| 3699 | z_finale_ghost_player_spawn_on_survivor srv FCVAR_CHEAT | 1 | none | If set to zero, ghost spawn warping in finale's put the ghost out of the world instead of cycling through survivors. |
| 3700 | z_finale_spawn_mob_safety_range srv FCVAR_CHEAT | 600 | integer | Director/Infected tuning - the effective range for finale spawn mob safety. generated |
| 3701 | z_finale_spawn_safety_range srv FCVAR_CHEAT | 300 | integer | Director/Infected tuning - the effective range for finale spawn safety. generated |
| 3702 | z_finale_spawn_safety_range_override srv FCVAR_NONE | 0.0 | number (float) | Director/Infected tuning - controls finale spawn safety range override. generated |
| 3703 | z_finale_spawn_tank_safety_range srv FCVAR_CHEAT | 600 | integer | Director/Infected tuning - the effective range for finale spawn tank safety. generated |
| 3704 | z_fog_spawn srv FCVAR_CHEAT | 0 | none | Set to 1 to use fogged areas as valid spawn areas |
| 3705 | z_force_attack_from_sound_range srv FCVAR_CHEAT | 750 | integer | Director/Infected tuning - the effective range for force attack from sound. generated |
| 3706 | z_forcezombiemodel srv FCVAR_CHEAT | 0 | none | remove variability in infected models and instead use the specified model from z_zombieforcemodelname |
| 3707 | z_forcezombiemodelname srv FCVAR_CHEAT | common_male01 | none | base name for the model from the models/infected directory to use for all infected if z_forcezombiemodel is set. |
| 3708 | z_forwardspeed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 450 | integer | Director/Infected tuning - controls forwardspeed. generated |
| 3709 | z_friendly_fire_forgiveness srv FCVAR_CHEAT | 1 | none | Ignore friendly fire that appears to be unintentional. |
| 3710 | z_frustration srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1 | integer | Director/Infected tuning - controls frustration. generated |
| 3711 | z_frustration_blink_percent cl FCVAR_CHEAT | 0.75 | number (float) | Director/Infected tuning - the percentage for frustration blink. generated |
| 3712 | z_frustration_blink_rate cl FCVAR_CHEAT | 10 | integer | Director/Infected tuning - the rate for frustration blink. generated |
| 3713 | z_frustration_lifetime srv FCVAR_CHEAT | 20 | none | Frustration will accumulate for this many seconds before forcing an AI tank takeover |
| 3714 | z_frustration_los_delay srv FCVAR_CHEAT | 2 | integer | Director/Infected tuning - the delay before it happens for frustration line of sight. generated |
| 3715 | z_frustration_spawn_delay srv FCVAR_CHEAT | 10 | integer | Director/Infected tuning - the delay before it happens for frustration spawn. generated |
| 3716 | z_gas_health srv FCVAR_CHEAT | 250 | none | Gas Zombie max health |
| 3717 | z_gas_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 210 | integer | Director/Infected tuning - movement speed for gas. generated |
| 3718 | z_ghost_ahead_flow srv cl FCVAR_REPLICATED | 500 | none | Ghosts must be this far ahead of the survivors to materialize |
| 3719 | z_ghost_checkpoint_spawn_interval srv FCVAR_CHEAT | 30 | none | Interval for spawning special zombies while survivors are in the checkpoint |
| 3720 | z_ghost_cooldown srv FCVAR_NONE | 0 | integer | Director/Infected tuning - the cooldown for ghost. generated |
| 3721 | z_ghost_delay_max srv FCVAR_CHEAT | 30 | integer | Director/Infected tuning - the maximum value for ghost delay. generated |
| 3722 | z_ghost_delay_min srv FCVAR_CHEAT | 20 | integer | Director/Infected tuning - the minimum value for ghost delay. generated |
| 3723 | z_ghost_delay_minspawn srv FCVAR_REPLICATED | 3 | integer | Director/Infected tuning - controls ghost delay minspawn. generated |
| 3724 | z_ghost_duration srv FCVAR_NONE | 1 | none | dead PZs will become ghosts when they are this close to being able to spawn |
| 3725 | z_ghost_finale_spawn_interval srv FCVAR_CHEAT | 20 | none | Interval for spawning special zombies during the finale |
| 3726 | z_ghost_friction srv cl FCVAR_REPLICATED | 1.5 | number (float) | Director/Infected tuning - controls ghost friction. generated |
| 3727 | z_ghost_group_spawn srv FCVAR_NONE | 1 | none | Should ghosts all spawn at once instead of a set time after death? |
| 3728 | z_ghost_line_of_scrimmage_far srv FCVAR_NONE | 2000 | integer | Director/Infected tuning - controls ghost line of scrimmage far. generated |
| 3729 | z_ghost_line_of_scrimmage_near srv FCVAR_NONE | 1000 | integer | Director/Infected tuning - controls ghost line of scrimmage near. generated |
| 3730 | z_ghost_line_of_scrimmage_safety srv FCVAR_NONE | 10 | none | If the survivors are this close to the checkpoint, allow ghosts based on time |
| 3731 | z_ghost_line_of_scrimmage_threat_bonus srv FCVAR_NONE | 1000 | integer | Director/Infected tuning - the bonus amount for ghost line of scrimmage threat. generated |
| 3732 | z_ghost_los_expected_progress srv FCVAR_NONE | 1500 | integer | Director/Infected tuning - controls ghost line of sight expected progress. generated |
| 3733 | z_ghost_offer_acceptance_time srv FCVAR_NONE | 0 | none | Ghosts who accept offers extend their timers to this much |
| 3734 | z_ghost_offer_spawn_safety_time srv FCVAR_NONE | 20 | none | Ghost offers don't go to ghosts who spawn sooner than this |
| 3735 | z_ghost_runner_spawn_multiplier srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 0.5 | number (float) | Director/Infected tuning - a scaling multiplier for ghost runner spawn. generated |
| 3736 | z_ghost_runner_spawn_multiplier_dist srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 3000 | integer | Director/Infected tuning - controls ghost runner spawn multiplier dist. generated |
| 3737 | z_ghost_spawn_distance srv FCVAR_NONE | 300 | none | ghosts will be placed this far ahead of survivors when they cross the line of scrimmage |
| 3738 | z_ghost_spawn_in_start srv FCVAR_CHEAT | 0 | none | Allow ghosts to materialize while players are in the start area |
| 3739 | z_ghost_spawn_interval srv FCVAR_CHEAT | 60 | none | Interval for spawning special zombies |
| 3740 | z_ghost_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 450 | integer | Director/Infected tuning - movement speed for ghost. generated |
| 3741 | z_ghost_travel_distance srv FCVAR_CHEAT | 1000 | none | Ghosts this far away from survivors in travel distance can materialize regardless of linear distance from survivors |
| 3742 | z_gib_despawn_time cl FCVAR_CHEAT | 10.0f | number (float) | Director/Infected tuning - the time for gib despawn. generated |
| 3743 | z_gib_explosion_force_factor srv FCVAR_CHEAT | 0.1 | number (float) | Director/Infected tuning - a scaling factor for gib explosion force. generated |
| 3744 | z_gib_force_factor srv FCVAR_CHEAT | 10.0 | number (float) | Director/Infected tuning - a scaling factor for gib force. generated |
| 3745 | z_gib_limb_distance cl FCVAR_CHEAT | 400 | none | Rifles and sniper rifles can dismember at this range |
| 3746 | z_gib_limb_distance_zoomed cl FCVAR_CHEAT | 800 | none | Sniper rifles can dismember at this range when zoomed |
| 3747 | z_gib_spread_force cl FCVAR_NONE | 10000 | integer | Director/Infected tuning - the applied force for gib spread. generated |
| 3748 | z_gib_spread_randomize cl FCVAR_NONE | 0.1 | number (float) | Director/Infected tuning - controls gib spread randomize. generated |
| 3749 | z_gib_spread_torque cl FCVAR_NONE | 150 | integer | Director/Infected tuning - controls gib spread torque. generated |
| 3750 | z_gibs_per_frame cl FCVAR_CHEAT | 2 | integer | Director/Infected tuning - controls gibs per frame. generated |
| 3751 | z_grab_force srv FCVAR_CHEAT | 0 | none | For testing - always grab ledges regardless of estimated falling damage |
| 3752 | z_grab_ledges_solo srv FCVAR_CHEAT | 0 | none | For testing - grab ledges even if you're the last survivor |
| 3753 | z_gun_damage srv cl FCVAR_REPLICATED FCVAR_CHEAT | 10 | integer | Director/Infected tuning - damage dealt for gun. generated |
| 3754 | z_gun_debug_player_index srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles gun player index (1 = on, 0 = off). generated |
| 3755 | z_gun_debug_spread srv cl FCVAR_GAMEDLL FCVAR_REPLICATED FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles gun spread (1 = on, 0 = off). generated |
| 3756 | z_gun_force srv FCVAR_CHEAT | 300 | integer | Director/Infected tuning - the applied force for gun. generated |
| 3757 | z_gun_horiz_punch srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | Toggles horizontal punchangles for guns |
| 3758 | z_gun_kick srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | Firing a gun can knock the player's view this amount of the current spread |
| 3759 | z_gun_physics_force srv FCVAR_CHEAT | 25 | none | How hard we push things that aren't players or doors. |
| 3760 | z_gun_range srv cl FCVAR_REPLICATED FCVAR_CHEAT | 75 | integer | Director/Infected tuning - the effective range for gun. generated |
| 3761 | z_gun_stun_duration srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1.25 | number (float) | Director/Infected tuning - how long it lasts for gun stun. generated |
| 3762 | z_gun_survivor_force srv FCVAR_CHEAT | 200 | integer | Director/Infected tuning - the applied force for gun survivor. generated |
| 3763 | z_gun_survivor_friend_push srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1 | none | Allow survivors to push survivors with a right click. |
| 3764 | z_gun_survivor_shove_dot srv FCVAR_CHEAT | 0.95 | none | Max dot of a shove swing that can push a fellow survivor |
| 3765 | z_gun_swing_coop_max_penalty srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 8 | integer | Director/Infected tuning - the penalty amount for gun swing coop max. generated |
| 3766 | z_gun_swing_coop_min_penalty srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 5 | integer | Director/Infected tuning - the penalty amount for gun swing coop min. generated |
| 3767 | z_gun_swing_duration srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.2 | number (float) | Director/Infected tuning - how long it lasts for gun swing. generated |
| 3768 | z_gun_swing_interval srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.7 | number (float) | Director/Infected tuning - the interval between occurrences for gun swing. generated |
| 3769 | z_gun_swing_vs_amt_penalty srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 1.0 | number (float) | Director/Infected tuning - the penalty amount for gun swing vs amt. generated |
| 3770 | z_gun_swing_vs_cooldown srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 1.0 | number (float) | Director/Infected tuning - the cooldown for gun swing vs. generated |
| 3771 | z_gun_swing_vs_max_penalty srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 6 | integer | Director/Infected tuning - the penalty amount for gun swing vs max. generated |
| 3772 | z_gun_swing_vs_min_penalty srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 3 | integer | Director/Infected tuning - the penalty amount for gun swing vs min. generated |
| 3773 | z_gun_swing_vs_restore_time srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED | 4.0 | number (float) | Director/Infected tuning - the time for gun swing vs restore. generated |
| 3774 | z_gun_vertical_punch srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1 | none | Toggles vertical punchangles for guns |
| 3775 | z_head_damage_causes_wounds srv FCVAR_NONE | 0 | none | Head damage with any weapon can cause wounds. Used in realism mode. |
| 3776 | z_health srv FCVAR_CHEAT | 50 | none | Zombie max health |
| 3777 | z_hear_gunfire_range srv FCVAR_CHEAT | 200 | integer | Director/Infected tuning - the effective range for hear gunfire. generated |
| 3778 | z_hear_runner_far_range srv FCVAR_CHEAT | 750 | integer | Director/Infected tuning - the effective range for hear runner far. generated |
| 3779 | z_hear_runner_near_range srv FCVAR_CHEAT | 500 | integer | Director/Infected tuning - the effective range for hear runner near. generated |
| 3780 | z_hit_chainsawer_factor srv FCVAR_CHEAT | 0.5 | none | Damage multiplier if zombie hits someone using a chainsaw |
| 3781 | z_hit_from_behind_cosine srv FCVAR_CHEAT | 0.0 | number (float) | Director/Infected tuning - controls hit from behind cosine. generated |
| 3782 | z_hit_from_behind_factor srv FCVAR_CHEAT | 0.5 | none | Damage multiplier if zombie hits Survivor from behind |
| 3783 | z_hit_incap_factor_easy srv FCVAR_CHEAT | 0.1 | none | Damage multiplier if zombie hits incapacitated Survivor |
| 3784 | z_hit_incap_factor_expert srv FCVAR_CHEAT | 1.0 | none | Damage multiplier if zombie hits incapacitated Survivor |
| 3785 | z_hit_incap_factor_hard srv FCVAR_CHEAT | 1.0 | none | Damage multiplier if zombie hits incapacitated Survivor |
| 3786 | z_hit_incap_factor_normal srv FCVAR_CHEAT | 1.0 | none | Damage multiplier if zombie hits incapacitated Survivor |
| 3787 | z_holiday_gift_drop_chance srv FCVAR_GAMEDLL FCVAR_CHEAT | 0.3 | min 0, max 1 | Director/Infected tuning - the probability (0-1) for holiday gift drop. generated |
| 3788 | z_hunter_ground_normal srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.2 | number (float) | Director/Infected tuning - controls hunter ground normal. generated |
| 3789 | z_hunter_health srv FCVAR_CHEAT | 250 | none | Zombie max health |
| 3790 | z_hunter_limit srv FCVAR_CHEAT | 1 | integer | Director/Infected tuning - the limit for hunter. generated |
| 3791 | z_hunter_lunge_distance srv FCVAR_NONE | 750 | min 1 | Distance at which bot hunters will try to lunge |
| 3792 | z_hunter_lunge_pitch srv FCVAR_NONE | 25 | none | Extra pitch bot hunters will lunge with at their max range (goes to 0 when bots are lunging up close) |
| 3793 | z_hunter_lunge_stagger_time srv FCVAR_CHEAT | 1 | integer | Director/Infected tuning - the time for hunter lunge stagger. generated |
| 3794 | z_hunter_max_pounce_bonus_damage srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 24 | integer | Director/Infected tuning - damage dealt for hunter max pounce bonus. generated |
| 3795 | z_hunter_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 300 | integer | Director/Infected tuning - movement speed for hunter. generated |
| 3796 | z_increment_head srv FCVAR_CHEAT | Command | none | Switch to next head bodygroup |
| 3797 | z_increment_lower srv FCVAR_CHEAT | Command | none | Switch to next lower body bodygroup |
| 3798 | z_increment_skin srv FCVAR_CHEAT | Command | none | Switch to next skin |
| 3799 | z_increment_upper srv FCVAR_CHEAT | Command | none | Switch to next upper body bodygroup |
| 3800 | z_infected_burn_strength cl FCVAR_CHEAT | 0.9 | number (float) | Director/Infected tuning - controls infected burn strength. generated |
| 3801 | z_infected_damage_cutouts srv cl FCVAR_REPLICATED | 1 | integer | Director/Infected tuning - controls infected damage cutouts. generated |
| 3802 | z_Infected_debug srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles this behavior (1 = on, 0 = off). generated |
| 3803 | z_infected_decals cl FCVAR_NONE | 0 | integer | Director/Infected tuning - controls infected decals. generated |
| 3804 | z_infected_flashlight srv FCVAR_CHEAT | 1 | integer | Director/Infected tuning - controls infected flashlight. generated |
| 3805 | z_infected_gib_count cl FCVAR_NONE | 1 | integer | Director/Infected tuning - the count for infected gib. generated |
| 3806 | z_infected_gib_max_speed cl FCVAR_NONE | 500 | integer | Director/Infected tuning - movement speed for infected gib max. generated |
| 3807 | z_infected_gib_min_speed cl FCVAR_NONE | 300 | integer | Director/Infected tuning - movement speed for infected gib min. generated |
| 3808 | z_infected_invuln srv FCVAR_CHEAT | 0 | integer | Director/Infected tuning - controls infected invuln. generated |
| 3809 | z_infected_move srv FCVAR_CHEAT | 1 | integer | Director/Infected tuning - controls infected move. generated |
| 3810 | z_infected_shadows cl FCVAR_NONE | 1 | integer | Director/Infected tuning - controls infected shadows. generated |
| 3811 | z_infected_tinting srv cl FCVAR_REPLICATED | 1 | integer | Director/Infected tuning - controls infected tinting. generated |
| 3812 | z_it_decay_rate cl FCVAR_NONE | 0.001 | none | How fast the IT effect dies |
| 3813 | z_jockey_area_current_factor srv FCVAR_CHEAT | 1.0 | number (float) | Director/Infected tuning - a scaling factor for jockey area current. generated |
| 3814 | z_jockey_area_hazard_bonus srv FCVAR_CHEAT | 3000.0 | number (float) | Director/Infected tuning - the bonus amount for jockey area hazard. generated |
| 3815 | z_jockey_area_range_factor srv FCVAR_CHEAT | 2.0 | number (float) | Director/Infected tuning - a scaling factor for jockey area range. generated |
| 3816 | z_jockey_area_visibility_factor srv FCVAR_CHEAT | 500.0 | number (float) | Director/Infected tuning - a scaling factor for jockey area visibility. generated |
| 3817 | z_jockey_attach_delay cl FCVAR_CHEAT | 0.2 | none | Time between hitting a player and visually attaching |
| 3818 | z_jockey_blend_rate srv FCVAR_CHEAT | 1.0 | number (float) | Director/Infected tuning - the rate for jockey blend. generated |
| 3819 | z_jockey_control_max srv FCVAR_CHEAT | 0.8 | number (float) | Director/Infected tuning - the maximum value for jockey control. generated |
| 3820 | z_jockey_control_min srv FCVAR_CHEAT | 0.8 | number (float) | Director/Infected tuning - the minimum value for jockey control. generated |
| 3821 | z_jockey_control_variance srv FCVAR_CHEAT | 0.7 | number (float) | Director/Infected tuning - controls jockey control variance. generated |
| 3822 | z_jockey_debug srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles this behavior (1 = on, 0 = off). generated |
| 3823 | z_jockey_health srv FCVAR_CHEAT | 325 | none | Zombie max health |
| 3824 | z_jockey_leap_again_timer srv FCVAR_CHEAT | 5.0 | none | How long after a dismount before the jockey can leap again. |
| 3825 | z_jockey_leap_range srv FCVAR_CHEAT | 200 | none | If victim is this close, leap at them |
| 3826 | z_jockey_leap_time srv FCVAR_CHEAT | 1.0 | none | Time allowed between jockey bot leaps. |
| 3827 | z_jockey_limit srv FCVAR_CHEAT | 1 | integer | Director/Infected tuning - the limit for jockey. generated |
| 3828 | z_jockey_lookahead srv FCVAR_CHEAT | 400.0 | number (float) | Director/Infected tuning - controls jockey lookahead. generated |
| 3829 | z_jockey_min_ledge_distance srv FCVAR_CHEAT | 200.0f | none | z-delta required for the jockey to try to run you off a ledge |
| 3830 | z_jockey_min_mounted_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.6 | number (float) | Director/Infected tuning - movement speed for jockey min mounted. generated |
| 3831 | z_jockey_pounced_surv_bark srv FCVAR_CHEAT | 1 | none | Select between behaviors for survivor shouts when pounced by jockey. 0 dispatches a SurvivorJockeyed concept to all players via THEN_ANY, 1 dispatches SurvivorJockeyed only to the pounced player and SurvivorJockeyedOther to all other players. |
| 3832 | z_jockey_ride_damage srv FCVAR_CHEAT | 4 | integer | Director/Infected tuning - damage dealt for jockey ride. generated |
| 3833 | z_jockey_ride_damage_delay srv FCVAR_CHEAT | 1.0 | number (float) | Director/Infected tuning - the delay before it happens for jockey ride damage. generated |
| 3834 | z_jockey_ride_damage_interval srv FCVAR_CHEAT | 1.0 | number (float) | Director/Infected tuning - the interval between occurrences for jockey ride damage. generated |
| 3835 | z_jockey_ride_hazard_scan_distance srv FCVAR_CHEAT | 500.0 | number (float) | Director/Infected tuning - the distance for jockey ride hazard scan. generated |
| 3836 | z_jockey_ride_scan_distance srv FCVAR_CHEAT | 800.0 | number (float) | Director/Infected tuning - the distance for jockey ride scan. generated |
| 3837 | z_jockey_ride_scan_interval srv FCVAR_CHEAT | 3.0 | number (float) | Director/Infected tuning - the interval between occurrences for jockey ride scan. generated |
| 3838 | z_jockey_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 250.0 | number (float) | Director/Infected tuning - movement speed for jockey. generated |
| 3839 | z_jockey_speed_blend srv FCVAR_CHEAT | 2.0 | number (float) | Director/Infected tuning - controls jockey speed blend. generated |
| 3840 | z_jockey_stagger_amount srv FCVAR_CHEAT | 0.0 | number (float) | Director/Infected tuning - controls jockey stagger amount. generated |
| 3841 | z_jockey_stagger_speed srv FCVAR_CHEAT | 2.0 | number (float) | Director/Infected tuning - movement speed for jockey stagger. generated |
| 3842 | z_kill srv FCVAR_CHEAT | Command | none | Kill the pointed-at common infected |
| 3843 | z_large_volume_mob_too_far_xy srv FCVAR_CHEAT | 1600 | integer | Director/Infected tuning - controls large volume mob too far xy. generated |
| 3844 | z_large_volume_mob_too_far_z srv FCVAR_CHEAT | 128 | integer | Director/Infected tuning - controls large volume mob too far z. generated |
| 3845 | z_last_area_update_tolerance srv FCVAR_CHEAT | 4.0 | none | Distance a character needs to travel in order to invalidate cached area |
| 3846 | z_last_man_run_interval srv FCVAR_CHEAT | 3 | integer | Director/Infected tuning - the interval between occurrences for last man run. generated |
| 3847 | z_lean_wall_align_speed srv FCVAR_CHEAT | 300 | integer | Director/Infected tuning - movement speed for lean wall align. generated |
| 3848 | z_leap_attach_distance srv FCVAR_CHEAT | 60.0 | number (float) | Director/Infected tuning - the distance for leap attach. generated |
| 3849 | z_leap_cooldown srv cl FCVAR_REPLICATED | 0.0 | none | Cooldown after leap where zombies can't attack |
| 3850 | z_leap_far_attach_delay srv FCVAR_CHEAT | 0.4 | number (float) | Director/Infected tuning - the delay before it happens for leap far attach. generated |
| 3851 | z_leap_force_attach_distance srv FCVAR_CHEAT | 40.0 | number (float) | Director/Infected tuning - the distance for leap force attach. generated |
| 3852 | z_leap_interval srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.5 | number (float) | Director/Infected tuning - the interval between occurrences for leap. generated |
| 3853 | z_leap_interval_post_incap srv cl FCVAR_REPLICATED FCVAR_CHEAT | 30.0 | number (float) | Director/Infected tuning - controls leap interval post incap. generated |
| 3854 | z_leap_interval_post_ride srv cl FCVAR_REPLICATED FCVAR_CHEAT | 6.0 | number (float) | Director/Infected tuning - controls leap interval post ride. generated |
| 3855 | z_leap_max_distance srv cl FCVAR_REPLICATED FCVAR_CHEAT | 200.0 | number (float) | Director/Infected tuning - the distance for leap max. generated |
| 3856 | z_leap_power srv cl FCVAR_REPLICATED FCVAR_CHEAT | 400 | integer | Director/Infected tuning - controls leap power. generated |
| 3857 | z_look_at_local_player srv FCVAR_CHEAT | 0 | none | For demo purposes |
| 3858 | z_lunge_cooldown srv cl FCVAR_REPLICATED | 0.1 | none | Cooldown after lunge where zombies can't attack |
| 3859 | z_lunge_interval srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.1 | number (float) | Director/Infected tuning - the interval between occurrences for lunge. generated |
| 3860 | z_lunge_power srv cl FCVAR_REPLICATED FCVAR_CHEAT | 600 | integer | Director/Infected tuning - controls lunge power. generated |
| 3861 | z_lunge_reflect srv cl FCVAR_REPLICATED | 0 | none | Reflects wall-kick lunges |
| 3862 | z_lunge_up srv cl FCVAR_REPLICATED FCVAR_CHEAT | 200 | integer | Director/Infected tuning - controls lunge up. generated |
| 3863 | z_max_blood_scale cl FCVAR_CHEAT | 3 | none | The biggest starting scale a blood puff can be. |
| 3864 | z_max_hunter_pounce_stagger_duration srv FCVAR_CHEAT | 0.5 | none | Max time a PZ staggers when bashed by a survivor that was pounced by said hunter. |
| 3865 | z_max_neighbor_range srv FCVAR_CHEAT | 200 | none | Max range for neighbor collection for avoidance |
| 3866 | z_max_path_length srv FCVAR_CHEAT | 5000 | integer | Director/Infected tuning - controls max path length. generated |
| 3867 | z_max_player_zombies srv cl FCVAR_REPLICATED | 4 | min 0, max 4 | Max number of humans that can be controlling zombies at one time. |
| 3868 | z_max_stagger_duration srv FCVAR_CHEAT | 6 | none | Max time a PZ staggers when bashed by a survivor. |
| 3869 | z_max_survivor_damage srv FCVAR_NONE | 300 | integer | Director/Infected tuning - damage dealt for max survivor. generated |
| 3870 | z_mega_mob_size srv FCVAR_CHEAT | 50 | integer | Director/Infected tuning - the size for mega mob. generated |
| 3871 | z_mega_mob_spawn_max_interval srv FCVAR_CHEAT | 900 | integer | Director/Infected tuning - the interval between occurrences for mega mob spawn max. generated |
| 3872 | z_mega_mob_spawn_min_interval srv FCVAR_CHEAT | 420 | integer | Director/Infected tuning - the interval between occurrences for mega mob spawn min. generated |
| 3873 | z_min_ladder_mount_dot srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.5 | none | Minimum 2D dot product from player's view to a ladder to be able to grab it |
| 3874 | z_minigun_atomize srv FCVAR_NONE | 0 | none | minigun should atomize zombies |
| 3875 | z_minigun_cooldown_time srv FCVAR_CHEAT | 3 | min 0.1, max 100 | Minigun cooldown time |
| 3876 | z_minigun_damage_rate srv FCVAR_CHEAT | 48000 | min 60 | Minigun damage rate, in health/minute |
| 3877 | z_minigun_debug srv cl FCVAR_REPLICATED | 0 | 0 or 1 | Director/Infected tuning - toggles minigun (1 = on, 0 = off). generated |
| 3878 | z_minigun_fire_anim_speed srv cl FCVAR_REPLICATED | 1 | none | cycle rate for main sequence when firing miniguns |
| 3879 | z_minigun_fire_think_interval srv FCVAR_CHEAT | 0.2 | number (float) | Director/Infected tuning - the interval between occurrences for minigun fire think. generated |
| 3880 | z_minigun_firing_speed srv cl FCVAR_REPLICATED | 15 | integer | Director/Infected tuning - movement speed for minigun firing. generated |
| 3881 | z_minigun_overheat_time srv FCVAR_CHEAT | 20 | min 0.1, max 100 | Minigun overheat time |
| 3882 | z_minigun_particles cl FCVAR_NONE | 1 | none | 1=attachment, 2=control points (like smoker_tongue drip) |
| 3883 | z_minigun_rate_of_fire srv FCVAR_CHEAT | 1500 | min 60 | Minigun rate of fire, in bullets/minute |
| 3884 | z_minigun_spin_down_speed srv cl FCVAR_REPLICATED | 4 | integer | Director/Infected tuning - movement speed for minigun spin down. generated |
| 3885 | z_minigun_spin_up_speed srv cl FCVAR_REPLICATED | 15 | integer | Director/Infected tuning - movement speed for minigun spin up. generated |
| 3886 | z_minigun_spread srv cl FCVAR_REPLICATED | 7 | none | Minigun spray in degrees from forward |
| 3887 | z_minigun_stand_distance srv cl FCVAR_REPLICATED | 36 | integer | Director/Infected tuning - the distance for minigun stand. generated |
| 3888 | z_minion_aim_tolerance srv FCVAR_CHEAT | 0.05 | number (float) | Director/Infected tuning - controls minion aim tolerance. generated |
| 3889 | z_minion_limit srv FCVAR_CHEAT | 3 | integer | Director/Infected tuning - the limit for minion. generated |
| 3890 | z_mob_min_notify_count srv FCVAR_CHEAT | 10 | none | Mobs at least this large trigger 'mob' events |
| 3891 | z_mob_music_size srv FCVAR_CHEAT | 2 | none | Spotting a mob this large plays music |
| 3892 | z_mob_population_density srv FCVAR_CHEAT | 0.0064 | none | Density of mob spawns, per square inch (0.0064 = 4 per 1x1 nav area) |
| 3893 | z_mob_recharge_rate srv FCVAR_CHEAT | 0.0025 | number (float) | Director/Infected tuning - the rate for mob recharge. generated |
| 3894 | z_mob_sacrifice_timeout srv FCVAR_CHEAT | 5 | integer | Director/Infected tuning - controls mob sacrifice timeout. generated |
| 3895 | z_mob_simple_shadows cl FCVAR_NONE | 0 | none | Control shadow quality on mobs: 0 - full shadows, 1 - blobby, 2 - no shadows |
| 3896 | z_mob_spawn_finale_size srv FCVAR_CHEAT | 20 | integer | Director/Infected tuning - the size for mob spawn finale. generated |
| 3897 | z_mob_spawn_max_interval_easy srv FCVAR_CHEAT | 240 | integer | Director/Infected tuning - controls mob spawn max interval easy. generated |
| 3898 | z_mob_spawn_max_interval_expert srv FCVAR_CHEAT | 180 | integer | Director/Infected tuning - controls mob spawn max interval expert. generated |
| 3899 | z_mob_spawn_max_interval_hard srv FCVAR_CHEAT | 180 | integer | Director/Infected tuning - controls mob spawn max interval hard. generated |
| 3900 | z_mob_spawn_max_interval_normal srv FCVAR_CHEAT | 180 | integer | Director/Infected tuning - controls mob spawn max interval normal. generated |
| 3901 | z_mob_spawn_max_size srv FCVAR_CHEAT | 30 | integer | Director/Infected tuning - the size for mob spawn max. generated |
| 3902 | z_mob_spawn_min_interval_easy srv FCVAR_CHEAT | 120 | integer | Director/Infected tuning - controls mob spawn min interval easy. generated |
| 3903 | z_mob_spawn_min_interval_expert srv FCVAR_CHEAT | 90 | integer | Director/Infected tuning - controls mob spawn min interval expert. generated |
| 3904 | z_mob_spawn_min_interval_hard srv FCVAR_CHEAT | 90 | integer | Director/Infected tuning - controls mob spawn min interval hard. generated |
| 3905 | z_mob_spawn_min_interval_normal srv FCVAR_CHEAT | 90 | integer | Director/Infected tuning - controls mob spawn min interval normal. generated |
| 3906 | z_mob_spawn_min_size srv FCVAR_CHEAT | 10 | integer | Director/Infected tuning - the size for mob spawn min. generated |
| 3907 | z_mounted_gun_fire_think_interval srv FCVAR_CHEAT | 0.05 | number (float) | Director/Infected tuning - the interval between occurrences for mounted gun fire think. generated |
| 3908 | z_must_wander srv FCVAR_CHEAT | 0 | none | For testing. 0: default. 1: wandering zombies don't sit/lie down. -1: wandering zombies always sit/lie down. |
| 3909 | z_mute_infected srv FCVAR_CHEAT | 0 | none | If nonzero, common infected will not growl, yell, etc |
| 3910 | z_nav_debug srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles this behavior (1 = on, 0 = off). generated |
| 3911 | z_network_compression eng FCVAR_NONE | 1 | none | Enables bz2 compression |
| 3912 | z_nightvision_b cl FCVAR_ARCHIVE | 128 | integer | Director/Infected tuning - controls nightvision b. generated |
| 3913 | z_nightvision_g cl FCVAR_ARCHIVE | 192 | integer | Director/Infected tuning - controls nightvision g. generated |
| 3914 | z_nightvision_r cl FCVAR_ARCHIVE | 255 | integer | Director/Infected tuning - controls nightvision r. generated |
| 3915 | z_no_cull srv FCVAR_CHEAT | 0 | none | If nonzero, the Director will not cull common infected |
| 3916 | z_noise_level_display srv FCVAR_CHEAT | 0 | none | Show noise levels on players? |
| 3917 | z_noise_level_fade_rate srv cl FCVAR_REPLICATED FCVAR_CHEAT | 40 | none | How much noise we lose each tick, after hold_time expires. |
| 3918 | z_noise_level_footstep srv FCVAR_CHEAT | 135 | none | How much noise we make with a footstep. |
| 3919 | z_noise_level_hold_time srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.5 | none | How long we hold a given noise level before it starts to fade. |
| 3920 | z_noise_level_max srv cl FCVAR_REPLICATED FCVAR_CHEAT | 135 | none | The highest the noise level can go. |
| 3921 | z_noise_level_vocalize srv FCVAR_CHEAT | 135 | none | How much noise we make when we say things. |
| 3922 | z_non_head_damage_factor_easy srv FCVAR_CHEAT | 2 | none | Damage to zombie from non-headshots is multiplied by this factor |
| 3923 | z_non_head_damage_factor_expert srv FCVAR_CHEAT | 0.5 | none | Damage to zombie from non-headshots is multiplied by this factor |
| 3924 | z_non_head_damage_factor_hard srv FCVAR_CHEAT | 0.75 | none | Damage to zombie from non-headshots is multiplied by this factor |
| 3925 | z_non_head_damage_factor_multiplier srv FCVAR_NONE | 1.0 | none | Damage to zombie from non-headshots is multiplied by this factor. Used in realism mode. |
| 3926 | z_non_head_damage_factor_normal srv FCVAR_CHEAT | 1.0 | none | Damage to zombie from non-headshots is multiplied by this factor |
| 3927 | z_notice_it_range srv FCVAR_CHEAT | 1500 | integer | Director/Infected tuning - the effective range for notice it. generated |
| 3928 | z_notice_near_range srv FCVAR_CHEAT | 100 | integer | Director/Infected tuning - the effective range for notice near. generated |
| 3929 | z_play_activity srv FCVAR_CHEAT | Command | none | Play a specific activity on the pointed-at common infected |
| 3930 | z_player_lunge_up srv cl FCVAR_REPLICATED FCVAR_CHEAT | 150 | integer | Director/Infected tuning - controls player lunge up. generated |
| 3931 | z_player_zombie_debug srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles player (1 = on, 0 = off). generated |
| 3932 | z_player_zombie_land_delay srv FCVAR_CHEAT | 0.5 | number (float) | Director/Infected tuning - the delay before it happens for player zombie land. generated |
| 3933 | z_population srv FCVAR_NONE | default | none | Default population on the current map (saved/loaded in the nav mesh) |
| 3934 | z_pounce_allow_partial_hidden srv FCVAR_CHEAT | 1 | 0 or 1 | Director/Infected tuning - toggles pounce partial hidden (1 = on, 0 = off). generated |
| 3935 | z_pounce_crouch_delay srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1 | integer | Director/Infected tuning - the delay before it happens for pounce crouch. generated |
| 3936 | z_pounce_damage srv FCVAR_CHEAT | 5 | integer | Director/Infected tuning - damage dealt for pounce. generated |
| 3937 | z_pounce_damage_delay srv FCVAR_CHEAT | 1 | integer | Director/Infected tuning - the delay before it happens for pounce damage. generated |
| 3938 | z_pounce_damage_interrupt srv FCVAR_CHEAT | 50 | none | Taking this much damage interrupts a pounce attempt |
| 3939 | z_pounce_damage_interval srv FCVAR_CHEAT | 0.5 | number (float) | Director/Infected tuning - the interval between occurrences for pounce damage. generated |
| 3940 | z_pounce_delay srv FCVAR_CHEAT | 0 | integer | Director/Infected tuning - the delay before it happens for pounce. generated |
| 3941 | z_pounce_door_damage srv FCVAR_CHEAT | 500 | integer | Director/Infected tuning - damage dealt for pounce door. generated |
| 3942 | z_pounce_shake_amplitude srv FCVAR_NONE | 4 | integer | Director/Infected tuning - controls pounce shake amplitude. generated |
| 3943 | z_pounce_shake_duration srv FCVAR_NONE | 1.5 | number (float) | Director/Infected tuning - how long it lasts for pounce shake. generated |
| 3944 | z_pounce_shake_radius srv FCVAR_NONE | 250 | integer | Director/Infected tuning - the effect radius for pounce shake. generated |
| 3945 | z_pounce_silence_range srv FCVAR_CHEAT | 500 | integer | Director/Infected tuning - the effective range for pounce silence. generated |
| 3946 | z_pounce_stumble_force srv FCVAR_CHEAT | 5 | none | Force of the stumble effect when a hunter pounces on someone |
| 3947 | z_pounce_stumble_radius srv FCVAR_NONE | 0 | none | Radius of the stumble effect when a hunter pounces on someone |
| 3948 | z_prevent_burrowing srv FCVAR_CHEAT | 1 | none | Use extra tracelines to prevent burrowing zombies |
| 3949 | z_puking_eye_height srv cl FCVAR_REPLICATED FCVAR_CHEAT | 44 | integer | Director/Infected tuning - the height for puking eye. generated |
| 3950 | z_push_force srv FCVAR_CHEAT | 2000 | integer | Director/Infected tuning - the applied force for push. generated |
| 3951 | z_push_mass_max srv FCVAR_CHEAT | 200 | integer | Director/Infected tuning - the maximum value for push mass. generated |
| 3952 | z_pushaway_force srv FCVAR_CHEAT | 100 | none | How hard the infected shove non-IT Survivors out of their way to reach the IT victim |
| 3953 | z_ragdoll_discard_range srv FCVAR_NONE | 2000 | none | Discard ragdolls farther away than this |
| 3954 | z_ragdoll_impact_strength cl FCVAR_NONE | 500 | integer | Director/Infected tuning - controls ragdoll impact strength. generated |
| 3955 | z_randombodygroups srv FCVAR_CHEAT | 1 | none | Set to zero to disable random body groups on infected |
| 3956 | z_randomskins srv FCVAR_CHEAT | 1 | none | Set to zero to disable random skins on infected |
| 3957 | z_reload_chatter_debug srv FCVAR_CHEAT | 0 | none | Should we give devtext explanations of why we didn't say "Reloading"? |
| 3958 | z_reload_chatter_intensity srv FCVAR_CHEAT | 0.25 | none | Intensity level at which players start saying "Reloading" |
| 3959 | z_reload_chatter_nearby_friend_range srv FCVAR_CHEAT | 600 | none | A friend needs to be this close to say"Reloading" |
| 3960 | z_reload_chatter_recent_enemy srv FCVAR_CHEAT | 1.5 | none | An enemy needs to have been seen this recently to say "Reloading" |
| 3961 | z_reload_chatter_shotgun_ammo_threshold srv FCVAR_CHEAT | 6 | none | Players don't say "Reloading" when reloading a shotgun that has this many shells already |
| 3962 | z_reload_chatter_shotgun_interval srv FCVAR_CHEAT | 10 | integer | Director/Infected tuning - the interval between occurrences for reload chatter shotgun. generated |
| 3963 | z_removeitems srv FCVAR_CHEAT | Command | none | Removes all items from survivors |
| 3964 | z_reserved_wanderers srv FCVAR_CHEAT | 0 | integer | Director/Infected tuning - controls reserved wanderers. generated |
| 3965 | z_reset_population_counter srv FCVAR_CHEAT | Command | none | For debugging |
| 3966 | z_respawn_distance srv FCVAR_CHEAT | 100 | none | Infected can try a respawn within this far of their original spawn |
| 3967 | z_respawn_interval srv FCVAR_CHEAT | 10 | none | Infected can try a respawn within this many seconds of spawning |
| 3968 | z_restrict_team_change srv FCVAR_CHEAT | 0 | integer | Director/Infected tuning - controls restrict team change. generated |
| 3969 | z_round_start_attack_prevention srv cl FCVAR_REPLICATED | 1 | none | How many seconds after round start until a player is allowed to use a weapon. |
| 3970 | z_round_start_replacement_time srv FCVAR_CHEAT | 30 | integer | Director/Infected tuning - the time for round start replacement. generated |
| 3971 | z_run_exertion_interval srv FCVAR_CHEAT | 1 | integer | Director/Infected tuning - the interval between occurrences for run exertion. generated |
| 3972 | z_safe_spawn_range srv FCVAR_CHEAT | 250 | none | Minimum range for spawning special zombies |
| 3973 | z_scout_mob_spawn_range srv FCVAR_CHEAT | 3000 | integer | Director/Infected tuning - the effective range for scout mob spawn. generated |
| 3974 | z_scrimmage_a_far cl FCVAR_NONE | 255 | integer | Director/Infected tuning - controls scrimmage a far. generated |
| 3975 | z_scrimmage_a_near cl FCVAR_NONE | 10 | integer | Director/Infected tuning - controls scrimmage a near. generated |
| 3976 | z_scrimmage_b cl FCVAR_NONE | 0 | integer | Director/Infected tuning - controls scrimmage b. generated |
| 3977 | z_scrimmage_creep_delay srv cl FCVAR_REPLICATED | 30 | integer | Director/Infected tuning - the delay before it happens for scrimmage creep. generated |
| 3978 | z_scrimmage_creep_rate srv cl FCVAR_REPLICATED | 50 | integer | Director/Infected tuning - the rate for scrimmage creep. generated |
| 3979 | z_scrimmage_debug cl FCVAR_NONE | 0 | 0 or 1 | Director/Infected tuning - toggles scrimmage (1 = on, 0 = off). generated |
| 3980 | z_scrimmage_far cl FCVAR_NONE | 3000 | integer | Director/Infected tuning - controls scrimmage far. generated |
| 3981 | z_scrimmage_g cl FCVAR_NONE | 255 | integer | Director/Infected tuning - controls scrimmage g. generated |
| 3982 | z_scrimmage_height cl FCVAR_NONE | 50 | integer | Director/Infected tuning - the height for scrimmage. generated |
| 3983 | z_scrimmage_r cl FCVAR_NONE | 0 | integer | Director/Infected tuning - controls scrimmage r. generated |
| 3984 | z_scrimmage_reset cl FCVAR_NONE | 0 | integer | Director/Infected tuning - controls scrimmage reset. generated |
| 3985 | z_scrimmage_sphere srv FCVAR_NONE | 1 | integer | Director/Infected tuning - controls scrimmage sphere. generated |
| 3986 | z_scrimmage_yardline_a_far cl FCVAR_NONE | 25 | integer | Director/Infected tuning - controls scrimmage yardline a far. generated |
| 3987 | z_scrimmage_yardline_a_near cl FCVAR_NONE | 15 | integer | Director/Infected tuning - controls scrimmage yardline a near. generated |
| 3988 | z_scrimmage_yardline_b cl FCVAR_NONE | 0 | integer | Director/Infected tuning - controls scrimmage yardline b. generated |
| 3989 | z_scrimmage_yardline_far cl FCVAR_NONE | 500 | integer | Director/Infected tuning - controls scrimmage yardline far. generated |
| 3990 | z_scrimmage_yardline_g cl FCVAR_NONE | 255 | integer | Director/Infected tuning - controls scrimmage yardline g. generated |
| 3991 | z_scrimmage_yardline_height cl FCVAR_NONE | 6 | integer | Director/Infected tuning - the height for scrimmage yardline. generated |
| 3992 | z_scrimmage_yardline_r cl FCVAR_NONE | 0 | integer | Director/Infected tuning - controls scrimmage yardline r. generated |
| 3993 | z_scrimmage_yardline_width cl FCVAR_NONE | 12 | integer | Director/Infected tuning - the width for scrimmage yardline. generated |
| 3994 | z_shotgun_bonus_damage_multiplier srv FCVAR_CHEAT | 5 | none | The multiplier to damage from a shotgun pellet within z_shotgun_bonus_damage_range range. |
| 3995 | z_shotgun_bonus_damage_range srv FCVAR_CHEAT | 100 | none | A shotgun pellet hitting a common infected within this distance will get the z_shotgun_bonus_damage_multiplier bonus. |
| 3996 | z_shove_friend_speed srv FCVAR_CHEAT | 130 | integer | Director/Infected tuning - movement speed for shove friend. generated |
| 3997 | z_show_bottlenecks srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles bottlenecks (1 = on, 0 = off). generated |
| 3998 | z_show_clear srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles clear (1 = on, 0 = off). generated |
| 3999 | z_show_completely_visible_to_survivor_team srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles completely visible to (1 = on, 0 = off). generated |
| 4000 | z_show_damaging srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles damaging (1 = on, 0 = off). generated |
| 4001 | z_show_escape_route srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles escape route (1 = on, 0 = off). generated |
| 4002 | z_show_flow_delta srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles flow delta (1 = on, 0 = off). generated |
| 4003 | z_show_flow_distance srv FCVAR_CHEAT | 0 | integer | Director/Infected tuning - the distance for show flow. generated |
| 4004 | z_show_infected srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles this behavior (1 = on, 0 = off). generated |
| 4005 | z_show_last_area srv FCVAR_CHEAT | 0 | none | Draws a line from each player to the center of their last known nav area |
| 4006 | z_show_mutually_visible_set srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles mutually visible set (1 = on, 0 = off). generated |
| 4007 | z_show_population_density srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles population density (1 = on, 0 = off). generated |
| 4008 | z_show_potentially_visible srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles potentially visible (1 = on, 0 = off). generated |
| 4009 | z_show_potentially_visible_to_survivor_team srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles potentially visible to (1 = on, 0 = off). generated |
| 4010 | z_show_swings srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles swings (1 = on, 0 = off). generated |
| 4011 | z_show_traffic srv FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles traffic (1 = on, 0 = off). generated |
| 4012 | z_sidespeed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 450 | integer | Director/Infected tuning - controls sidespeed. generated |
| 4013 | z_skip_wounds srv FCVAR_RELEASE | 0 | integer | Director/Infected tuning - controls skip wounds. generated |
| 4014 | z_skirmish_spawn_max_interval srv FCVAR_CHEAT | 90 | integer | Director/Infected tuning - the interval between occurrences for skirmish spawn max. generated |
| 4015 | z_skirmish_spawn_max_size srv FCVAR_CHEAT | 4 | integer | Director/Infected tuning - the size for skirmish spawn max. generated |
| 4016 | z_skirmish_spawn_min_interval srv FCVAR_CHEAT | 45 | integer | Director/Infected tuning - the interval between occurrences for skirmish spawn min. generated |
| 4017 | z_skirmish_spawn_min_size srv FCVAR_CHEAT | 1 | integer | Director/Infected tuning - the size for skirmish spawn min. generated |
| 4018 | z_smoker_limit srv FCVAR_CHEAT | 1 | integer | Director/Infected tuning - the limit for smoker. generated |
| 4019 | z_spawn srv FCVAR_CHEAT | Command | none | <tank\|boomer\|smoker\|witch\|hunter\|spitter\|jockey\|charger\|mob\|common> <auto> <ragdoll> <area>. Spawns the specified zombie(s) under your cursor, or out in the world/in the targetted nav area if auto or area is specified. |
| 4020 | z_spawn_const_ang srv FCVAR_CHEAT | Command | none | z_spawn will spawn new zombies at the yaw angle specified. Pass no arguments to disable. |
| 4021 | z_spawn_const_distance srv FCVAR_CHEAT | -1 | none | If positive, it's the distance from the player where z_spawn spawns a character (as opposed to raycasting to the nearest obstacle) |
| 4022 | z_spawn_const_pos srv FCVAR_CHEAT | Command | none | z_spawn will spawn new zombies at the x y z coordinates specified. Pass no arguments to disable. |
| 4023 | z_spawn_flow_limit srv FCVAR_CHEAT | 1500 | none | Closest map-flow distance, in Infected ahead of the Survivors, at which the Director may spawn them. generated |
| 4024 | z_spawn_health srv FCVAR_CHEAT | 0 | none | If non-0, health given to a zombie spawned with z_spawn |
| 4025 | z_spawn_height srv FCVAR_CHEAT | 12 | none | Height above ground z_spawn places new infected |
| 4026 | z_spawn_mobs_behind_chance srv FCVAR_CHEAT | 75 | none | Percentage chance that a mob will spawn behind the Survivor team |
| 4027 | z_spawn_mobs_from_selected_set srv FCVAR_CHEAT | 0 | none | Spawn subsequent mobs from the currently selected set via the nav mesh editor |
| 4028 | z_spawn_old srv FCVAR_CHEAT | Command | none | [OLD VERSION] <tank\|boomer\|smoker\|witch\|hunter\|spitter\|jockey\|charger\|mob\|common> <auto> <ragdoll> <area>. Spawns the specified zombie(s) under your cursor, or out in the world/in the targetted nav area if auto or area is specified. |
| 4029 | z_spawn_range srv FCVAR_CHEAT | 1500 | integer | Director/Infected tuning - the effective range for spawn. generated |
| 4030 | z_spawn_safety_range srv FCVAR_CHEAT | 550 | integer | Director/Infected tuning - the effective range for spawn safety. generated |
| 4031 | z_spawn_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 450 | integer | Director/Infected tuning - movement speed for spawn. generated |
| 4032 | z_spec_nightvision srv cl FCVAR_REPLICATED | 1 | none | In-eye spectators will see 0=no glow, 1=normal glow, 2=weak glow |
| 4033 | z_special_burn_dmg_scale srv FCVAR_CHEAT | 3 | integer | Director/Infected tuning - a scaling multiplier for special burn dmg. generated |
| 4034 | z_special_spawn_interval srv FCVAR_CHEAT | 45 | none | Interval for spawning special zombies |
| 4035 | z_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 250 | integer | Director/Infected tuning - movement speed. generated |
| 4036 | z_spew_areas srv FCVAR_CHEAT | 0 | integer | Director/Infected tuning - controls spew areas. generated |
| 4037 | z_spit_detonate_delay srv FCVAR_CHEAT | 0.1 | number (float) | Director/Infected tuning - the delay before it happens for spit detonate. generated |
| 4038 | z_spit_interval srv cl FCVAR_REPLICATED FCVAR_CHEAT | 20 | integer | Director/Infected tuning - the interval between occurrences for spit. generated |
| 4039 | z_spit_latency srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.3 | number (float) | Director/Infected tuning - controls spit latency. generated |
| 4040 | z_spit_range srv cl FCVAR_REPLICATED FCVAR_CHEAT | 900 | integer | Director/Infected tuning - the effective range for spit. generated |
| 4041 | z_spit_spread_delay srv FCVAR_CHEAT | 0.2 | number (float) | Director/Infected tuning - the delay before it happens for spit spread. generated |
| 4042 | z_spit_velocity srv FCVAR_CHEAT | 900 | integer | Director/Infected tuning - controls spit velocity. generated |
| 4043 | z_spitter_health srv FCVAR_CHEAT | 100 | none | Spitter zombie max health |
| 4044 | z_spitter_high_chance srv FCVAR_CHEAT | 10 | integer | Director/Infected tuning - the probability (0-1) for spitter high. generated |
| 4045 | z_spitter_limit srv FCVAR_CHEAT | 1 | integer | Director/Infected tuning - the limit for spitter. generated |
| 4046 | z_spitter_max_wait_time srv FCVAR_CHEAT | 30 | integer | Director/Infected tuning - the time for spitter max wait. generated |
| 4047 | z_spitter_range srv FCVAR_CHEAT | 850 | integer | Director/Infected tuning - the effective range for spitter. generated |
| 4048 | z_spitter_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 210 | integer | Director/Infected tuning - movement speed for spitter. generated |
| 4049 | z_splat_survivor_pitch_max srv FCVAR_CHEAT | 25 | integer | Director/Infected tuning - the maximum value for splat survivor pitch. generated |
| 4050 | z_splat_survivor_pitch_min srv FCVAR_CHEAT | 15 | integer | Director/Infected tuning - the minimum value for splat survivor pitch. generated |
| 4051 | z_splat_survivor_shake_amplitude srv FCVAR_CHEAT | 50 | integer | Director/Infected tuning - controls splat survivor shake amplitude. generated |
| 4052 | z_splat_survivor_shake_duration srv FCVAR_CHEAT | 1 | integer | Director/Infected tuning - how long it lasts for splat survivor shake. generated |
| 4053 | z_splat_survivor_shake_frequency srv FCVAR_CHEAT | 150 | integer | Director/Infected tuning - controls splat survivor shake frequency. generated |
| 4054 | z_splat_survivor_shake_radius srv FCVAR_CHEAT | 10 | integer | Director/Infected tuning - the effect radius for splat survivor shake. generated |
| 4055 | z_splat_survivor_yaw_max srv FCVAR_CHEAT | 10 | integer | Director/Infected tuning - the maximum value for splat survivor yaw. generated |
| 4056 | z_splat_survivor_yaw_min srv FCVAR_CHEAT | -10 | integer | Director/Infected tuning - the minimum value for splat survivor yaw. generated |
| 4057 | z_splatter_delay cl FCVAR_NONE | 0.25 | number (float) | Director/Infected tuning - the delay before it happens for splatter. generated |
| 4058 | z_splatter_delay_melee cl FCVAR_NONE | 0.1 | number (float) | Director/Infected tuning - controls splatter delay melee. generated |
| 4059 | z_splatterdistance srv cl FCVAR_REPLICATED | 100 | integer | Director/Infected tuning - controls splatterdistance. generated |
| 4060 | z_stand_still srv FCVAR_CHEAT | 0 | none | For testing. 0: default. 1: unalerted common infected will stand still instead of wandering, turning, sitting, etc. |
| 4061 | z_state_debug srv FCVAR_CHEAT | 0 | none | Gives feedback on current zombie state. |
| 4062 | z_stomp_always srv FCVAR_CHEAT | 0 | none | Force melee attacks on single infected to always be stomps. |
| 4063 | z_stumble_max_curve_accel srv FCVAR_CHEAT | 5 | none | Rate of turn increase per second |
| 4064 | z_stumble_max_curve_rate srv FCVAR_CHEAT | 10 | none | Maximum degrees/sec turning while stumbling forward |
| 4065 | z_survivor_respawn_health srv FCVAR_NONE | 50 | none | How much health does a respawned survivor get? |
| 4066 | z_tank_attack_interval srv FCVAR_CHEAT | 1.5 | number (float) | Director/Infected tuning - the interval between occurrences for tank attack. generated |
| 4067 | z_tank_autoshotgun_dmg_scale srv FCVAR_CHEAT | 0.85 | none | percent damage taken by the tank from the autoshotgun |
| 4068 | z_tank_damage_slow_max_range srv FCVAR_CHEAT | 400 | none | Range at which Tank is slowed by gunfire |
| 4069 | z_tank_damage_slow_min_range srv FCVAR_CHEAT | 200 | none | Range at which Tank is slowed by gunfire |
| 4070 | z_tank_footstep_shake_amplitude srv FCVAR_NONE | 5 | integer | Director/Infected tuning - controls tank footstep shake amplitude. generated |
| 4071 | z_tank_footstep_shake_duration srv FCVAR_NONE | 2 | integer | Director/Infected tuning - how long it lasts for tank footstep shake. generated |
| 4072 | z_tank_footstep_shake_interval srv FCVAR_NONE | 0.4 | number (float) | Director/Infected tuning - the interval between occurrences for tank footstep shake. generated |
| 4073 | z_tank_footstep_shake_radius srv FCVAR_NONE | 750 | integer | Director/Infected tuning - the effect radius for tank footstep shake. generated |
| 4074 | z_tank_grenade_damage srv FCVAR_CHEAT | 750 | none | How much damage a Tank takes from a grenade. |
| 4075 | z_tank_grenade_launcher_dmg_scale srv FCVAR_CHEAT | 3.0 | none | percent increase in damage done to the tank by grenade launcher |
| 4076 | z_tank_grenade_roll srv cl FCVAR_REPLICATED FCVAR_CHEAT | -10 | integer | Director/Infected tuning - controls tank grenade roll. generated |
| 4077 | z_tank_grenade_slowdown srv FCVAR_CHEAT | 0 | none | The speed setting put on a Tank when hit by a grenade. |
| 4078 | z_tank_has_special_blood srv FCVAR_CHEAT | 0 | none | Does the Tank get his own blood effect instead of the normal infected one? |
| 4079 | z_tank_health srv FCVAR_CHEAT | 4000 | none | Tank Zombie max health |
| 4080 | z_tank_incapacitated_decay_rate srv FCVAR_CHEAT | 1 | none | How much health a dying Tank loses each update. |
| 4081 | z_tank_incapacitated_health srv FCVAR_CHEAT | 5000 | none | Health Tank starts with in death throes. |
| 4082 | z_tank_max_stagger_distance srv FCVAR_CHEAT | 400 | none | Max distance a Tank staggers when hurt by a grenade. |
| 4083 | z_tank_max_stagger_duration srv FCVAR_CHEAT | 6 | none | Max time a Tank staggers when hit by a grenade. |
| 4084 | z_tank_max_stagger_fade_duration srv FCVAR_CHEAT | 6 | none | Fade in time when a Tank is staggered by a grenade. |
| 4085 | z_tank_rock_debug srv FCVAR_CHEAT | 0 | none | Show debug for the rock thinking about detonating on people. |
| 4086 | z_tank_rock_radius srv FCVAR_CHEAT | 100 | integer | Director/Infected tuning - the effect radius for tank rock. generated |
| 4087 | z_tank_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 210 | integer | Director/Infected tuning - movement speed for tank. generated |
| 4088 | z_tank_speed_vs srv cl FCVAR_REPLICATED FCVAR_CHEAT | 210 | integer | Director/Infected tuning - controls tank speed vs. generated |
| 4089 | z_tank_stagger_fade_alpha srv FCVAR_CHEAT | 192 | none | How opaque the screen fade is when a Tank is hit by a grenade. |
| 4090 | z_tank_stagger_fade_duration srv FCVAR_CHEAT | 3 | none | How long the screen fade lasts when a Tank is hit by a grenade. |
| 4091 | z_tank_throw_fail_interval srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | How soon a tank can try again after failing to throw. |
| 4092 | z_tank_throw_force srv FCVAR_CHEAT | 800 | integer | Director/Infected tuning - the applied force for tank throw. generated |
| 4093 | z_tank_throw_health srv FCVAR_CHEAT | 50 | none | Health of the tank projectile (0 disables) |
| 4094 | z_tank_throw_interval srv cl FCVAR_REPLICATED FCVAR_CHEAT | 5 | none | How often a tank can throw. |
| 4095 | z_tank_walk_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 100 | integer | Director/Infected tuning - movement speed for tank walk. generated |
| 4096 | z_tanks_block_molotovs srv FCVAR_CHEAT | 1 | integer | Director/Infected tuning - controls tanks block molotovs. generated |
| 4097 | z_throttle_hit_interval_easy srv FCVAR_CHEAT | 0.5 | none | Minimum time between damaging a Survivor from a mob |
| 4098 | z_throttle_hit_interval_expert srv FCVAR_CHEAT | 1 | none | Minimum time between damaging a Survivor from a mob |
| 4099 | z_throttle_hit_interval_hard srv FCVAR_CHEAT | 0.5 | none | Minimum time between damaging a Survivor from a mob |
| 4100 | z_throttle_hit_interval_normal srv FCVAR_CHEAT | 0.33 | none | Minimum time between damaging a Survivor from a mob |
| 4101 | z_tracer_particles srv cl FCVAR_REPLICATED | 1 | integer | Director/Infected tuning - controls tracer particles. generated |
| 4102 | z_tracer_spacing srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1 | min 1 | One in how many bullets is a tracer in automatic weapons. |
| 4103 | z_transitioning_player_addon_rebuild cl FCVAR_NONE | 1 | integer | Director/Infected tuning - controls transitioning player addon rebuild. generated |
| 4104 | z_transitioning_players_remove srv FCVAR_CHEAT | 1 | integer | Director/Infected tuning - controls transitioning players remove. generated |
| 4105 | z_unwound_all srv FCVAR_CHEAT | Command | none | Clears all wounds from all infected |
| 4106 | z_use_belt_item_tolerance srv cl FCVAR_DEVELOPMENTONLY FCVAR_REPLICATED FCVAR_CHEAT | 0.98 | number (float) | Director/Infected tuning - controls use belt item tolerance. generated |
| 4107 | z_use_next_difficulty_damage_factor srv FCVAR_NONE | 0 | none | If set, uses the next higher difficulty mode for the purposes of damage factoring. |
| 4108 | z_use_tolerance srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.82 | number (float) | Director/Infected tuning - controls use tolerance. generated |
| 4109 | z_versus_boomer_limit srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 1 | integer | Director/Infected tuning - the limit for versus boomer. generated |
| 4110 | z_versus_charger_limit srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 1 | integer | Director/Infected tuning - the limit for versus charger. generated |
| 4111 | z_versus_hunter_limit srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 1 | integer | Director/Infected tuning - the limit for versus hunter. generated |
| 4112 | z_versus_jockey_limit srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 1 | integer | Director/Infected tuning - the limit for versus jockey. generated |
| 4113 | z_versus_smoker_limit srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 1 | integer | Director/Infected tuning - the limit for versus smoker. generated |
| 4114 | z_versus_spitter_limit srv FCVAR_DEVELOPMENTONLY FCVAR_CHEAT | 1 | integer | Director/Infected tuning - the limit for versus spitter. generated |
| 4115 | z_view_distance cl FCVAR_CHEAT | 0 | none | Default camera distance when in-eye (non-zero is pulled back like staggering, hanging, etc) |
| 4116 | z_vision_range srv FCVAR_CHEAT | 500 | none | How far a Zombie can see. |
| 4117 | z_vision_range_alert srv FCVAR_CHEAT | 1500 | none | How far a Zombie can see when alert. |
| 4118 | z_vision_range_daylight srv FCVAR_CHEAT | 2400 | none | How far a Zombie can see in daylight |
| 4119 | z_vision_range_obscured srv FCVAR_CHEAT | 500 | none | How far a Zombie can see in OBSCURED areas. |
| 4120 | z_vision_range_obscured_alert srv FCVAR_CHEAT | 750 | none | How far a Zombie can see in OBSCURED areas when alert. |
| 4121 | z_vocalize_burn_max_interval srv FCVAR_CHEAT | 3 | none | The maximum time between vocalizing being burned |
| 4122 | z_vocalize_burn_min_interval srv FCVAR_CHEAT | 2 | none | The minimum time between vocalizing being burned |
| 4123 | z_vocalize_shot_interval srv FCVAR_CHEAT | .5 | none | The minimum time between vocalizing being shot |
| 4124 | z_vomit srv FCVAR_CHEAT | 1 | integer | Director/Infected tuning - controls vomit. generated |
| 4125 | z_vomit_boxsize srv FCVAR_CHEAT | 1.0 | none | Size of vomit damage entities. |
| 4126 | z_vomit_debug srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | Visualize the vomit damage. |
| 4127 | z_vomit_drag srv FCVAR_CHEAT | 0.89 | none | Air drag of vomit damage entities. |
| 4128 | z_vomit_duration srv cl FCVAR_REPLICATED FCVAR_CHEAT | 1.5 | none | How long a puker continuously pukes for. |
| 4129 | z_vomit_fade_duration srv cl FCVAR_REPLICATED FCVAR_CHEAT | 5 | none | How long the fade takes |
| 4130 | z_vomit_fade_start srv cl FCVAR_REPLICATED FCVAR_CHEAT | 5 | none | When the vomit starts to fade away |
| 4131 | z_vomit_fatigue srv cl FCVAR_REPLICATED FCVAR_CHEAT | 3000 | none | Stamina impact of puking. High number will pin in place for a long time, lower will just slow. |
| 4132 | z_vomit_float srv FCVAR_CHEAT | -130.0 | none | Upward float velocity of vomit damage entities. |
| 4133 | z_vomit_hit_pitch_max srv FCVAR_CHEAT | 15 | integer | Director/Infected tuning - the maximum value for vomit hit pitch. generated |
| 4134 | z_vomit_hit_pitch_min srv FCVAR_CHEAT | -15 | integer | Director/Infected tuning - the minimum value for vomit hit pitch. generated |
| 4135 | z_vomit_hit_yaw_max srv FCVAR_CHEAT | 10 | integer | Director/Infected tuning - the maximum value for vomit hit yaw. generated |
| 4136 | z_vomit_hit_yaw_min srv FCVAR_CHEAT | -10 | integer | Director/Infected tuning - the minimum value for vomit hit yaw. generated |
| 4137 | z_vomit_interval srv cl FCVAR_REPLICATED FCVAR_CHEAT | 30 | none | How often a puker can puke. |
| 4138 | z_vomit_lifetime srv FCVAR_CHEAT | 0.5 | none | Time to live of vomit damage entities. |
| 4139 | z_vomit_maxdamagedist srv FCVAR_CHEAT | 350.0 | none | Maximum damage distance for vomit. |
| 4140 | z_vomit_range srv cl FCVAR_REPLICATED FCVAR_CHEAT | 300 | integer | Director/Infected tuning - the effective range for vomit. generated |
| 4141 | z_vomit_slide_mult srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.5 | none | Multiplier for second texture slide rate |
| 4142 | z_vomit_slide_rate srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0.1 | none | Percentage of screen height per second |
| 4143 | z_vomit_target_dot cl FCVAR_CHEAT | 0.6 | number (float) | Director/Infected tuning - controls vomit target dot. generated |
| 4144 | z_vomit_target_range cl FCVAR_CHEAT | 280 | integer | Director/Infected tuning - the effective range for vomit target. generated |
| 4145 | z_vomit_vecrand srv FCVAR_CHEAT | 0.05 | none | Random vector added to initial velocity of vomit damage entities. |
| 4146 | z_vomit_velocity srv FCVAR_CHEAT | 1700.0 | none | Initial velocity of vomit damage entities. |
| 4147 | z_vomit_velocityfadeend srv FCVAR_CHEAT | .5 | none | Time at which attacker's velocity contribution finishes fading. |
| 4148 | z_vomit_velocityfadestart srv FCVAR_CHEAT | .3 | none | Time at which attacker's velocity contribution starts to fade. |
| 4149 | z_walk_speed srv cl FCVAR_REPLICATED FCVAR_CHEAT | 85 | integer | Director/Infected tuning - movement speed for walk. generated |
| 4150 | z_wandering_density srv FCVAR_CHEAT | 0.03 | number (float) | Director/Infected tuning - controls wandering density. generated |
| 4151 | z_wind_dir cl FCVAR_NONE | Command | none | sets wind direction and strength |
| 4152 | z_witch_allow_change_victim srv FCVAR_CHEAT | 1 | 0 or 1 | Director/Infected tuning - toggles change victim (1 = on, 0 = off). generated |
| 4153 | z_witch_always_kills srv FCVAR_NONE | 0 | integer | Director/Infected tuning - controls witch always kills. generated |
| 4154 | z_witch_anger_rate srv FCVAR_CHEAT | 0.2 | number (float) | Director/Infected tuning - the rate for witch anger. generated |
| 4155 | z_witch_attack_range srv FCVAR_CHEAT | 60 | integer | Director/Infected tuning - the effective range for witch attack. generated |
| 4156 | z_witch_berserk_range srv FCVAR_CHEAT | 200 | integer | Director/Infected tuning - the effective range for witch berserk. generated |
| 4157 | z_witch_burn_time srv FCVAR_CHEAT | 15 | integer | Director/Infected tuning - the time for witch burn. generated |
| 4158 | z_witch_damage srv FCVAR_CHEAT | 100 | integer | Director/Infected tuning - damage dealt for witch. generated |
| 4159 | z_witch_damage_per_kill_hit srv FCVAR_CHEAT | 30 | integer | Director/Infected tuning - controls witch damage per kill hit. generated |
| 4160 | z_witch_discard_range srv FCVAR_CHEAT | 2000 | integer | Director/Infected tuning - the effective range for witch discard. generated |
| 4161 | z_witch_flashlight_range srv FCVAR_CHEAT | 400 | integer | Director/Infected tuning - the effective range for witch flashlight. generated |
| 4162 | z_witch_health srv FCVAR_CHEAT | 1000 | none | Witch max health |
| 4163 | z_witch_hostile_at_me_anger srv FCVAR_CHEAT | 2 | integer | Director/Infected tuning - controls witch hostile at me anger. generated |
| 4164 | z_witch_max_retreat_range srv FCVAR_CHEAT | 2000 | integer | Director/Infected tuning - the effective range for witch max retreat. generated |
| 4165 | z_witch_max_threat_time srv FCVAR_CHEAT | 7 | integer | Director/Infected tuning - the time for witch max threat. generated |
| 4166 | z_witch_min_retreat_range srv FCVAR_CHEAT | 750 | integer | Director/Infected tuning - the effective range for witch min retreat. generated |
| 4167 | z_witch_min_threat_time srv FCVAR_CHEAT | 5 | integer | Director/Infected tuning - the time for witch min threat. generated |
| 4168 | z_witch_personal_space srv FCVAR_CHEAT | 100 | integer | Director/Infected tuning - controls witch personal space. generated |
| 4169 | z_witch_rage_smoothing cl FCVAR_NONE | 0.9 | number (float) | Director/Infected tuning - controls witch rage smoothing. generated |
| 4170 | z_witch_relax_rate srv FCVAR_CHEAT | 0.05 | number (float) | Director/Infected tuning - the rate for witch relax. generated |
| 4171 | z_witch_retreat_exit_hidden_duration srv FCVAR_CHEAT | 10 | integer | Director/Infected tuning - how long it lasts for witch retreat exit hidden. generated |
| 4172 | z_witch_retreat_exit_range srv FCVAR_CHEAT | 1000 | integer | Director/Infected tuning - the effective range for witch retreat exit. generated |
| 4173 | z_witch_retreat_min_duration srv FCVAR_CHEAT | 10 | integer | Director/Infected tuning - how long it lasts for witch retreat min. generated |
| 4174 | z_witch_speed srv FCVAR_REPLICATED FCVAR_CHEAT | 300 | integer | Director/Infected tuning - movement speed for witch. generated |
| 4175 | z_witch_speed_inured srv FCVAR_REPLICATED FCVAR_CHEAT | 200 | integer | Director/Infected tuning - controls witch speed inured. generated |
| 4176 | z_witch_threat_hostile_range srv FCVAR_CHEAT | 600 | integer | Director/Infected tuning - the effective range for witch threat hostile. generated |
| 4177 | z_witch_threat_normal_range srv FCVAR_CHEAT | 300 | integer | Director/Infected tuning - the effective range for witch threat normal. generated |
| 4178 | z_witch_tongue_range srv FCVAR_NONE | 100 | none | If a tongue passes this close to a witch's head, she will snap it |
| 4179 | z_witch_wander_hear_radius srv FCVAR_CHEAT | 72 | integer | Director/Infected tuning - the effect radius for witch wander hear. generated |
| 4180 | z_witch_wander_music_max_dist srv FCVAR_CHEAT | 2000000 | integer | Director/Infected tuning - controls witch wander music max dist. generated |
| 4181 | z_witch_wander_music_max_interval srv FCVAR_CHEAT | 20.0 | number (float) | Director/Infected tuning - the interval between occurrences for witch wander music max. generated |
| 4182 | z_witch_wander_music_min_dist srv FCVAR_CHEAT | 90000 | integer | Director/Infected tuning - controls witch wander music min dist. generated |
| 4183 | z_witch_wander_music_min_interval srv FCVAR_CHEAT | 3.0 | number (float) | Director/Infected tuning - the interval between occurrences for witch wander music min. generated |
| 4184 | z_witch_wander_personal_space srv FCVAR_CHEAT | 240 | integer | Director/Infected tuning - controls witch wander personal space. generated |
| 4185 | z_witch_wander_personal_time srv FCVAR_CHEAT | 10 | integer | Director/Infected tuning - the time for witch wander personal. generated |
| 4186 | z_wound srv FCVAR_CHEAT | Command | none | Cause a specified wound on the pointed-at common infected |
| 4187 | z_wound_all srv FCVAR_CHEAT | Command | none | Cause a random wound on every common infected |
| 4188 | z_wound_client_disabled cl FCVAR_ARCHIVE | 0 | 0 or 1 | Director/Infected tuning - toggles whether wound client is disabled (1 = disabled, 0 = active). generated |
| 4189 | z_wound_offset_enabled cl FCVAR_CHEAT | 0 | 0 or 1 | Director/Infected tuning - toggles wound offset (1 = on, 0 = off). generated |
| 4190 | z_wound_particles cl FCVAR_CHEAT | 1 | integer | Director/Infected tuning - controls wound particles. generated |
| 4191 | z_zombie_knockoff_death srv cl FCVAR_REPLICATED FCVAR_CHEAT | 0 | none | Knocking off a pouncing zombie instantly kills them. |
| 4192 | z_zombie_lunge_push srv FCVAR_CHEAT | 0 | none | Does the zombie lunge push players? |
| 4193 | zoom_sensitivity_ratio cl FCVAR_NONE | 1.0 | none | Additional mouse sensitivity scale factor applied when FOV is zoomed in. |
