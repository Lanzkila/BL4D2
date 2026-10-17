// Kirin Menu v0.40.12.16 - modular aggregator, extra-item Auto Clean synced
// Generated directly from authoritative Single source.
// Include order preserves the Single source exactly.

#include "header_state.inc"
#include "safezone_marks.inc"
#include "special_safezones.inc"
#include "map_resume_state.inc"
#include "types_tables.inc"
#include "menus_admin_infected.inc"
#include "menus_weapons_maps.inc"
#include "menus_survivor_events.inc"
#include "menus_safezone_world.inc"
#include "menus_display_movement_props.inc"
#include "logic_core_lifecycle.inc"
#include "logic_admin_infected.inc"
#include "logic_weapons_survivor.inc"
#include "logic_safezone_world_display.inc"
#include "logic_movement_props_map.inc"
#include "helpers_integrations.inc"
#include "helpers_legacy_speak.inc"

// Enam gameplay system disepadukan ke Kirin Menu Modular yang sama.
#define KM2_DRUM 0
#define KM2_CARS 1
#define KM2_GIFT 2
#define KM2_C4 3
#define KM2_FIREZONE 4
#define KM2_GENERATOR 5
#include "part2/drum.inc"
#include "part2/cars.inc"
#include "part2/gift.inc"
#include "part2/c4.inc"
#include "part2/firezone.inc"
#include "part2/generator.inc"
#include "part2/menu_hub.inc"
public void OnConfigsExecuted() { KM2_Integrated_OnConfigsExecuted(); }
public void OnClientConnected(int client) { KM2_Integrated_OnClientConnected(client); }
