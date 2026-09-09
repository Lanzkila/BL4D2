#if defined _kirin_menu_types_included
    #endinput
#endif
#define _kirin_menu_types_included

#pragma semicolon 1
#pragma newdecls required

// ============================================================================
// TYPE DECLARATIONS MOVED FROM LOWER SECTIONS
// ============================================================================

enum SurvivorActionType
{
    Survivor_MaxHealth = 0,
    Survivor_Defib,
    Survivor_Respawn,
    Survivor_Freeze,
    Survivor_Hurt,
    Survivor_Revive,
    Survivor_Remove
};
enum ActionType
{
    Action_Kill = 0,
    Action_Ignite,
    Action_Extinguish,
    Action_Stagger,
    Action_Vomit
};
