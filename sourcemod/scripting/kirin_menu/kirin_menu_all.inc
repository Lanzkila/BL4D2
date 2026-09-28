#if defined _kirin_menu_all_included
    #endinput
#endif
#define _kirin_menu_all_included

#pragma semicolon 1
#pragma newdecls required

#include <kirin_menu/kirin_menu_state>
#include <kirin_menu/kirin_menu_types>
// Dedicated protected bridge detector. Keep before menu/logic/helper modules.
#include <kirin_menu/kirin_menu_integrations>
// Safezone modules compile into the same Kirin Menu runtime plugin.
#include <kirin_menu/kirin_menu_safezone_marks>
#include <kirin_menu/kirin_menu_safezone_special52>
#include <kirin_menu/kirin_menu_menus>
#include <kirin_menu/kirin_menu_logic>
#include <kirin_menu/kirin_menu_helpers>
