#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
// v0.32: SuperTank bridge can bootstrap the installed Everice VPK before declaring it missing.
#include <multicolors>
#include <sdktools>
#include <sdkhooks>
#include <float>
#include <left4dhooks>

// Core modules + dedicated Integration Stability and Safezone modules.
#include <kirin_menu/kirin_menu_all>

public Plugin myinfo =
{
    name = "[SPM] Spawn Menu Master",
    author = "Kirin & Gemini AI",
    description = "Modular Kirin Menu + Safezone Special52 + Marks + Builder Bridge",
    version = "73.68.30.22.5.6.0.32-Special52-MarksBuiltIn-L4B2KirinMenu-UncommonPopulation-WorldEvents-Airstrike-FinaleWorkshopSafe-UncommonSpawnMenu-MenuReorg-SuperTankReconnect-Modular"
};
