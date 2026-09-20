///////////////////////////////////////
#if defined _zm_preview_included
 #endinput
#endif
#define _zm_preview_included
///////////////////////////////////////

#define PREVIEW_STATE_ON 0
#define PREVIEW_STATE_HIDE 1
#define PREVIEW_STATE_KILL 2
int g_iPreviewState = PREVIEW_STATE_KILL;

int g_iPreviewZombieClass = -1;
#define PREVIEW_GLOW_INTENSITY 50

#define PREVIEW_SPIN_RATE 45.0
float g_fPreviewTime;
float vPreviewAng[3];

#define PARTICLE_PREVIEW "env_embers_small"

int entref_preview = INVALID_ENT_REFERENCE; // prop_dynamic_override
int entref_preview_info = INVALID_ENT_REFERENCE; // info_target
int entref_preview_particle = INVALID_ENT_REFERENCE; // info_particle_system

// Draw transparent zombie preview at pos
void draw_preview_zombie(const float pos[3], const int state = SPAWNER_OK, const int alpha = 230)
{
    if (g_hPreview.IntValue<=0 || !IsValidClientZM() || zm_stage>=ZM_END)
    {
        delete_preview_zombie();
        return;
    }
    if (state!=SPAWNER_OK || zm_menu_state<ZM_MENU_COMMON || zm_menu_state>ZM_MENU_BOSS)
    {
        hide_preview_zombie();
        return;
    }
    
    int zClass = -1;

    if (zm_menu_state==ZM_MENU_COMMON || zm_menu_state==ZM_MENU_UNCOMMON)
    {
        zClass = ZOMBIECLASS_COMMON;
    }
    else if (zm_menu_state==ZM_MENU_BOSS)
    {
        zClass = get_spawner_zombieclass();
        bool change = !gamerules_allow_zClass(zClass) || (zClass>=ZOMBIECLASS_SMOKER && zClass<=ZOMBIECLASS_CHARGER);
        if (change)
        {
            if (gamerules_allow_zClass(ZOMBIECLASS_WITCH)) zClass = ZOMBIECLASS_WITCH;
            else if (gamerules_allow_zClass(ZOMBIECLASS_TANK)) zClass = ZOMBIECLASS_TANK;
            else if (gamerules_allow_zClass(ZOMBIECLASS_COMMON)) zClass = ZOMBIECLASS_COMMON;
        }
    }
    else if (zm_menu_state==ZM_MENU_SPECIAL)
    {
        zClass = get_spawner_zombieclass();
        if (zClass<ZOMBIECLASS_SMOKER || zClass>ZOMBIECLASS_CHARGER)
        {
            zClass = -1; // pick random SI
        }
    }
    
    if (!gamerules_allow_zClass(zClass))
    {
        zClass = -1;
        // Find viable class for spawning
        ArrayList classes = new ArrayList();
        for (int i = ZOMBIECLASS_COMMON; i <= ZOMBIECLASS_TANK; i++)
        {
            if (!gamerules_allow_zClass(i)) continue;
            if (zm_menu_state==ZM_MENU_SPECIAL) // Specials only, no Tanks
            {
                if (get_zombieclass_group(zClass)!=GROUP_SPECIAL) continue;
                if (i==ZOMBIECLASS_TANK) continue;
            }
            if (zm_menu_state==ZM_MENU_BOSS && (zClass>=ZOMBIECLASS_SMOKER && zClass<=ZOMBIECLASS_CHARGER)) continue;
            classes.Push(i);
        }
        if (classes.Length>0)
        {
            if (classes.Length==1) zClass = classes.Get(0);
            else zClass = classes.Get(GetRandomInt(0,classes.Length-1));
        }
        delete classes;

        if (!gamerules_allow_zClass(zClass))
        {
            hide_preview_zombie();
            return;
        }
    }

    bool class_changed = g_iPreviewZombieClass!=zClass; // should models be rerolled or not
    if (class_changed) update_spawner_zombieclass(zClass,true);

    static char model[PLATFORM_MAX_PATH];
    if (zClass==ZOMBIECLASS_COMMON) // Random Common Infected models every 1.5s
    {
        if (g_iPreviewZombieClass!=ZOMBIECLASS_COMMON)
        {
            GetRandomZombieModel(ZOMBIECLASS_COMMON,model);
            t_last_infected_model = GetGameTime();
        }
        else
        {
            float t_now = GetGameTime();
            if (FloatAbs(t_last_infected_model-t_now)>=1.5)
            {
                t_last_infected_model = t_now;
                GetRandomZombieModel(ZOMBIECLASS_COMMON,model);
            }
        }
    }
    else if (class_changed) // Random witch, SI models every class change
    {
        GetRandomZombieModel(zClass,model);
    }

    if (class_changed && g_iPreviewZombieClass==ZOMBIECLASS_WITCH)
    {
        delete_preview_zombie(); // prevent glowing eyes from transfering
    }

    if (!IsValidEntRef(entref_preview) || !IsValidEntRef(entref_preview_info))
    {
        delete_preview_zombie(); // kills all entities
        int info = CreateEntityByName("info_target"); // Origin - not interpolated
        if (!IsEntitySafe(info)) return;
        int prop = CreateEntityByName("prop_dynamic_override"); // Spinning model - interpolated
        if (!IsEntitySafe(prop))
        {
            RemoveEntity(info);
            return;
        }
        
        DispatchKeyValue(info, "spawnflags", "2"); // Always transmit to client (ignore PVS)
        DispatchKeyValue(info, "targetname", "zm_preview_info");
        DispatchKeyValue(info, "solid", "0");            // Not solid
        DispatchKeyValue(info, "disableshadows", "1");    // No cast shadows
        DispatchKeyValue(info, "disablereceiveshadows", "1"); // No receive shadows
        DispatchKeyValue(info, "DisableBoneFollowers", "1"); // Save edicts
        DispatchKeyValue(info, "glowstate", "OFF");
        DispatchSpawn(info);
        SET_TRANSMIT_ALWAYS(info);
        int effects = GetEntProp(info, Prop_Send, "m_fEffects");
		SetEntProp(info, Prop_Send, "m_fEffects", effects | 8); // EF_NOINTERP
        entref_preview_info = EntIndexToEntRef(info);
        RequestFrame(BeginTransmitOnlyZM,entref_preview_info);

        DISABLE_TRANSMIT_ALWAYS(prop);
        DispatchKeyValue(prop, "targetname", "zm_preview");
        DispatchKeyValue(prop, "model",model);
        DispatchKeyValue(prop, "solid", "0");            // Not solid
        DispatchKeyValue(prop, "disableshadows", "1");    // No cast shadows
        DispatchKeyValue(prop, "disablereceiveshadows", "1"); // No receive shadows
        DispatchKeyValue(prop, "DisableBoneFollowers", "1"); // Save edicts
        DispatchKeyValue(prop, "glowstate", "OFF");
        DispatchSpawn(prop);
        DISABLE_TRANSMIT_ALWAYS(prop);
        SDKHook(prop, SDKHook_SetTransmit, OnTransmitOnlyZM);
        SetEntityRenderMode(prop, view_as<RenderMode>(RENDER_NONE));
        SetEntityMoveType(prop, MOVETYPE_NONE);
        entref_preview = EntIndexToEntRef(prop);
        SetVariantString("!activator");
        AcceptEntityInput(prop, "SetParent", info);
        SetVariantString("!activator");
        AcceptEntityInput(prop, "SetAttached", info);
        TeleportEntity(prop,{0.0,0.0,0.0},NULL_VECTOR,NULL_VECTOR);
        RequestFrame(PreviewSpin,entref_preview);
        g_iPreviewState = PREVIEW_STATE_ON;
        g_fPreviewTime = GetGameTime();
        //LogMessage("draw_preview %d %d", prop, entref_preview);

        // Particle effect
        int particle = CreateParticle(PARTICLE_PREVIEW,{0.0,0.0,0.0},{0.0,0.0,0.0},prop,"",false);
        if (particle>0 && IsValidEntity(particle))
        {
            entref_preview_particle = EntIndexToEntRef(particle);
            RequestFrame(PreviewParticlePost,entref_preview_particle);
        }
    }

    TeleportEntity(entref_preview_info,pos,NULL_VECTOR,{0.0,0.0,0.0});

    DISABLE_TRANSMIT_ALWAYS(entref_preview);
    SetEntityModel(entref_preview,model);
    SetEntityRenderMode(entref_preview, view_as<RenderMode>(RENDER_GLOW));
    SetEntityRenderFx(entref_preview,view_as<RenderFx>(RENDERFX_PULSE_SLOW));
    SetEntityRenderColor(entref_preview,255,255,255,alpha);
    SetEntProp(entref_preview, Prop_Send, "m_iGlowType", 3);
    SetEntProp(entref_preview, Prop_Send, "m_glowColorOverride",PREVIEW_GLOW_INTENSITY|(PREVIEW_GLOW_INTENSITY<<8)|(PREVIEW_GLOW_INTENSITY<<16));
    SetEntProp(entref_preview, Prop_Send, "m_nGlowRangeMin", 0);
    SetEntProp(entref_preview, Prop_Send, "m_nGlowRange", 999999);
    AcceptEntityInput(entref_preview, "StartGlowing");
    int effects = GetEntProp(entref_preview, Prop_Send, "m_fEffects");
	SetEntProp(entref_preview, Prop_Send, "m_fEffects", effects&~32); // DRAW

    int sequence;
    switch (zClass)
    {
        case ZOMBIECLASS_COMMON: sequence = g_hCvarCommonSequence.IntValue;
        case ZOMBIECLASS_WITCH: sequence = g_bLastWitchMoving ? 10 : 4;
        case ZOMBIECLASS_SPITTER: sequence = 4;
        case ZOMBIECLASS_HUNTER: sequence = 3;
        default: sequence = 2;
    }
    SetEntProp(entref_preview,Prop_Send,"m_nSequence",sequence);
    SetEntPropFloat(entref_preview, Prop_Send, "m_flPlaybackRate", 0.33);
    if (g_iPreviewState!=PREVIEW_STATE_ON)
    {
        if (IsValidEntRef(entref_preview_particle)) AcceptEntityInput(entref_preview_particle,"Start");
        g_iPreviewState = PREVIEW_STATE_ON;
    }
    g_iPreviewZombieClass = zClass;
}

stock void BeginTransmitOnlyZM(const int entref)
{
    if (!IsValidEntRef(entref)) return;
    DISABLE_TRANSMIT_ALWAYS(entref);
    SDKHook(entref, SDKHook_SetTransmit, OnTransmitOnlyZM);
}

stock void PreviewParticlePost(const int entref)
{
    if (!IsValidEntRef(entref) || g_iPreviewState==PREVIEW_STATE_KILL) return;
    ActivateParticle(entref,FLAG_TRANSMIT_ZM_ONLY);
    if (g_iPreviewState==PREVIEW_STATE_HIDE) AcceptEntityInput(entref,"Stop");
}

void hide_preview_zombie()
{
    if (g_iPreviewState!=PREVIEW_STATE_ON) return; // already hidden or deleted
    if (g_iPreviewZombieClass==ZOMBIECLASS_WITCH)
    {
        delete_preview_zombie(); // hide glowing eyes
        return;
    }
    if (IsValidEntRef(entref_preview) && IsValidEntRef(entref_preview_info))
    {
        int effects = GetEntProp(entref_preview, Prop_Send, "m_fEffects");
	    SetEntProp(entref_preview, Prop_Send, "m_fEffects", effects|32); // EF_NODRAW
        SetEntityRenderMode(entref_preview, view_as<RenderMode>(RENDER_NONE));
        SetEntityRenderFx(entref_preview,view_as<RenderFx>(RENDERFX_NONE));
        SetEntityRenderColor(entref_preview,0,0,0,0);
        SetEntProp(entref_preview, Prop_Send, "m_iGlowType", 0);
        SetEntProp(entref_preview, Prop_Send, "m_glowColorOverride", 0);
        AcceptEntityInput(entref_preview, "StopGlowing");
        SET_TRANSMIT_ALWAYS(entref_preview);
        if (IsValidEntRef(entref_preview_particle)) AcceptEntityInput(entref_preview_particle,"Stop");
        g_iPreviewState = PREVIEW_STATE_HIDE;
    }
    else
    {
        delete_preview_zombie(); // PREVIEW_STATE_KILL
    }
}

void delete_preview_zombie()
{
    if (zm_stage>=ZM_END || !IsValidClientZM())
    {
        vPreviewAng[0] = 0.0;
        vPreviewAng[1] = GetRandomFloat(-180.0,180.0); // reset angle to small number to avoid overflow
        vPreviewAng[2] = 0.0;
    }
    g_iPreviewZombieClass = -1;
    if (g_iPreviewState == PREVIEW_STATE_KILL) return;
    if (IsValidEntRef(entref_preview_particle)) NextFrame_Remove(entref_preview_particle);
    if (IsValidEntRef(entref_preview)) NextFrame_Remove(entref_preview);
    if (IsValidEntRef(entref_preview_info)) NextFrame_Remove(entref_preview_info);
    entref_preview = INVALID_ENT_REFERENCE;
    entref_preview_info = INVALID_ENT_REFERENCE;
    entref_preview_particle = INVALID_ENT_REFERENCE;
    g_iPreviewState = PREVIEW_STATE_KILL;
}

bool preview_spin_dir = true; // clockwise or counter-clockwise

// Called once upon JoinZM
stock void RandomizePreviewSpin()
{
    preview_spin_dir = GetRandomInt(0,1)==0 ? true : false;
    vPreviewAng[0] = 0.0;
    vPreviewAng[1] = GetRandomFloat(-180.0,180.0); // reset angle to small number to avoid overflow
    vPreviewAng[2] = 0.0;
}

// Fires every frame.
stock void PreviewSpin(const int entref)
{
    if (!IsValidEntRef(entref) || g_iPreviewState==PREVIEW_STATE_KILL) return;
    if (g_iPreviewState==PREVIEW_STATE_ON)
    {
        float t = GetGameTime();
        if (preview_spin_dir) vPreviewAng[1] += (t-g_fPreviewTime)*PREVIEW_SPIN_RATE;
        else vPreviewAng[1] -= (t-g_fPreviewTime)*PREVIEW_SPIN_RATE;
        TeleportEntity(entref,NULL_VECTOR,vPreviewAng,{0.0,0.0,0.0});
        g_fPreviewTime = t;
    }
    else
    {
        g_fPreviewTime = GetGameTime(); // hold angle
    }
    RequestFrame(PreviewSpin,entref);
}