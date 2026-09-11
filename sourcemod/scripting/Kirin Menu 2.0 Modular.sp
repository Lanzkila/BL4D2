#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <multicolors>
#include <sdktools>
#include <sdkhooks>
#include <float>
#include <left4dhooks>

// Semua variable, menu, handler, logic dan helper berada dalam modul .inc.
// Plugin luar tetap berasingan dan hanya disambungkan melalui bridge optional.
#include <kirin_menu/kirin_menu_all>

public Plugin myinfo =
{
    name = "[SPM] Spawn Menu Master",
    author = "Kirin & Gemini AI",
    description = "Script Khas Untuk Menu - Modular Source",
    version = "73.68.30.22.5.6.0.4"
};
