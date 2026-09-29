#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
// v0.40: Dedicated Kirin Commands Movement slot; aliases cannot fall through to infected spawn.
// v0.38: Sync standalone SuperTank v17 Custom20 + clean Config + Singularity name fix; keep v16 stable spawn contract.
// v0.36: SuperTank persistent menu + passive probe + one-shot fallback + ALL game modes.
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
    version = "73.68.30.22.5.6.0.40"
};
