// ============================================================================
// INFINITE UPGRADES - SourceMod port of Admin System InfiniteUpgradeCmd
// 0 = Stop, 1 = Incendiary, 2 = Explosive, 3 = Laser
// ============================================================================
void SetInfiniteUpgrade(int client, int mode)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) ||
        GetClientTeam(client) != 2)
        return;

    if (mode == 0)
    {
        g_bInfiniteIncendiary[client] = false;
        g_bInfiniteExplosive[client] = false;
        g_bInfiniteLaser[client] = false;

        CPrintToChat(client, "{olive}[SPM]{default} Infinite Upgrade dihentikan.");
        return;
    }

    if (mode == 1)
    {
        // Admin System: incendiary dan explosive saling menggantikan.
        g_bInfiniteExplosive[client] = false;
        g_bInfiniteIncendiary[client] = true;
        GiveInfiniteUpgradeNow(client, "incendiary_ammo");
        CPrintToChat(client, "{olive}[SPM]{default} Infinite {lightgreen}Incendiary Ammo{default} aktif.");
    }
    else if (mode == 2)
    {
        g_bInfiniteIncendiary[client] = false;
        g_bInfiniteExplosive[client] = true;
        GiveInfiniteUpgradeNow(client, "explosive_ammo");
        CPrintToChat(client, "{olive}[SPM]{default} Infinite {lightgreen}Explosive Ammo{default} aktif.");
    }
    else if (mode == 3)
    {
        // Sama seperti Admin System: laser boleh kekal bersama ammo upgrade.
        g_bInfiniteLaser[client] = true;
        GiveInfiniteUpgradeNow(client, "laser_sight");
        CPrintToChat(client, "{olive}[SPM]{default} Infinite {lightgreen}Laser Sight{default} aktif.");
    }
}

void GiveInfiniteUpgradeNow(int client, const char[] upgrade)
{
    if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != 2)
        return;

    int flags = GetCommandFlags("upgrade_add");
    SetCommandFlags("upgrade_add", flags & ~FCVAR_CHEAT);
    FakeClientCommand(client, "upgrade_add %s", upgrade);
    SetCommandFlags("upgrade_add", flags);
}

void RefreshInfiniteUpgrade(int client)
{
    if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != 2)
        return;

    int weapon = GetPlayerWeaponSlot(client, 0);
    if (weapon <= MaxClients || !IsValidEntity(weapon))
        return;

    // VSLib Admin System mengisi semula m_nUpgradedPrimaryAmmoLoaded
    // ketika weapon_fire supaya upgrade ammo tidak habis.
    if (g_bInfiniteIncendiary[client] || g_bInfiniteExplosive[client])
    {
        if (HasEntProp(weapon, Prop_Send, "m_nUpgradedPrimaryAmmoLoaded"))
        {
            int clip = 0;
            if (HasEntProp(weapon, Prop_Send, "m_iClip1"))
                clip = GetEntProp(weapon, Prop_Send, "m_iClip1");

            // Pastikan sentiasa ada upgrade rounds yang banyak.
            int upgraded = GetEntProp(weapon, Prop_Send, "m_nUpgradedPrimaryAmmoLoaded");
            if (upgraded < clip + 1)
                SetEntProp(weapon, Prop_Send, "m_nUpgradedPrimaryAmmoLoaded", clip + 1);
        }

        // Re-apply type, terutama selepas tukar/pickup senjata.
        if (g_bInfiniteIncendiary[client])
            GiveInfiniteUpgradeNow(client, "incendiary_ammo");
        else if (g_bInfiniteExplosive[client])
            GiveInfiniteUpgradeNow(client, "explosive_ammo");
    }

    if (g_bInfiniteLaser[client])
        GiveInfiniteUpgradeNow(client, "laser_sight");
}

public void Event_InfiniteUpgradeWeaponFire(Event event, const char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));
    if (client <= 0)
        return;

    if (g_bInfiniteIncendiary[client] || g_bInfiniteExplosive[client] || g_bInfiniteLaser[client])
        RequestFrame(Frame_RefreshInfiniteUpgrade, GetClientUserId(client));
}

public void Event_InfiniteUpgradeReload(Event event, const char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));
    if (client <= 0)
        return;

    if (g_bInfiniteIncendiary[client] || g_bInfiniteExplosive[client] || g_bInfiniteLaser[client])
        RequestFrame(Frame_RefreshInfiniteUpgrade, GetClientUserId(client));
}

public void Event_InfiniteUpgradePickup(Event event, const char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));
    if (client <= 0)
        return;

    if (g_bInfiniteIncendiary[client] || g_bInfiniteExplosive[client] || g_bInfiniteLaser[client])
        RequestFrame(Frame_RefreshInfiniteUpgrade, GetClientUserId(client));
}

public void Frame_RefreshInfiniteUpgrade(any userid)
{
    int client = GetClientOfUserId(userid);
    if (client > 0)
        RefreshInfiniteUpgrade(client);
}

void ReopenUnlimitedCategoryMenu(int client, const char[] category) {
    if (StrEqual(category, "rifles")) Menu_Unlimited_Rifles(client);
    else if (StrEqual(category, "shotguns")) Menu_Unlimited_Shotguns(client);
    else if (StrEqual(category, "snipers")) Menu_Unlimited_Snipers(client);
    else if (StrEqual(category, "smgs")) Menu_Unlimited_SMG(client);
    else if (StrEqual(category, "pistols")) Menu_Unlimited_Pistols(client);
    else if (StrEqual(category, "special")) Menu_Unlimited_Special(client);
    else if (StrEqual(category, "melee")) Menu_Unlimited_Melee(client);
    else if (StrEqual(category, "bombs")) Menu_Unlimited_Bombs(client);
    else if (StrEqual(category, "items")) Menu_Unlimited_Items(client);
    else if (StrEqual(category, "upgrades")) Menu_Unlimited_Upgrades(client);
    else if (StrEqual(category, "misc")) Menu_Unlimited_Misc(client);
}

void SpawnUnlimitedItem(int client, const char[] itemCode, const char[] category, const char[] displayName)
{
    if (client <= 0 || !IsClientInGame(client) || !IsPlayerAlive(client))
        return;

    // Port terus daripada VSLib::Utils::SpawnWeapon():
    // Count = 0  -> SpawnFlags = 10, Count = 1
    // Ammo       -> 999999 (sama seperti AdminSystem.WeaponCmd)
    // Pos/angles -> crosshair, yaw + 90, roll 90

    float eyePos[3], eyeAng[3], spawnPos[3], spawnAng[3];
    GetClientEyePosition(client, eyePos);
    GetClientEyeAngles(client, eyeAng);

    TR_TraceRayFilter(
        eyePos,
        eyeAng,
        MASK_SOLID,
        RayType_Infinite,
        TraceEntityFilterPlayer,
        client
    );

    if (!TR_DidHit())
    {
        CPrintToChat(client, "{olive}[SPM]{default} Tiada permukaan pada crosshair.");
        return;
    }

    TR_GetEndPosition(spawnPos);
    spawnPos[2] += 2.0;

    spawnAng[0] = 0.0;
    spawnAng[1] = eyeAng[1] + 90.0;
    spawnAng[2] = 90.0;

    // VSLib SpawnWeapon Count == 0:
    const int VSLIB_UNLIMITED_COUNT = 1;
    const int VSLIB_UNLIMITED_SPAWNFLAGS = 10;
    const int VSLIB_AMMO = 999999;

    char spawnClass[96];
    char weaponSelection[64];
    char model[PLATFORM_MAX_PATH];
    char meleeName[64];

    bool isCSSSpecial = false;
    bool isMelee = false;
    bool setModel = false;
    int weaponID = -1;

    weaponSelection[0] = '\0';
    model[0] = '\0';
    meleeName[0] = '\0';

    // ------------------------------------------------------------
    // Melee
    // ------------------------------------------------------------
    if (StrEqual(category, "melee", false))
    {
        if (StrEqual(itemCode, "chainsaw", false))
        {
            strcopy(spawnClass, sizeof(spawnClass), "weapon_chainsaw_spawn");
        }
        else
        {
            strcopy(spawnClass, sizeof(spawnClass), "weapon_melee_spawn");
            strcopy(meleeName, sizeof(meleeName), itemCode);
            isMelee = true;
        }
    }
    // ------------------------------------------------------------
    // Laser upgrade box is its own entity, not weapon_*_spawn.
    // ------------------------------------------------------------
    else if (StrEqual(itemCode, "upgrade_laser_sight", false))
    {
        strcopy(spawnClass, sizeof(spawnClass), "upgrade_laser_sight");
    }
    // ------------------------------------------------------------
    // Gnome menu alias.
    // ------------------------------------------------------------
    else if (StrEqual(itemCode, "gnome", false))
    {
        strcopy(spawnClass, sizeof(spawnClass), "weapon_gnome_spawn");
    }
    // ------------------------------------------------------------
    // Four CS:S weapons exactly as VSLib SpawnWeapon().
    // They use generic weapon_spawn + weapon_selection/model/m_weaponID.
    // ------------------------------------------------------------
    else if (StrEqual(itemCode, "weapon_smg_mp5", false))
    {
        strcopy(spawnClass, sizeof(spawnClass), "weapon_spawn");
        strcopy(weaponSelection, sizeof(weaponSelection), "weapon_smg");
        strcopy(model, sizeof(model), "models/w_models/weapons/w_smg_mp5.mdl");
        weaponID = 33;
        isCSSSpecial = true;
        setModel = true;
    }
    else if (StrEqual(itemCode, "weapon_rifle_sg552", false))
    {
        strcopy(spawnClass, sizeof(spawnClass), "weapon_spawn");
        strcopy(weaponSelection, sizeof(weaponSelection), "weapon_rifle");
        strcopy(model, sizeof(model), "models/w_models/weapons/w_rifle_sg552.mdl");
        weaponID = 34;
        isCSSSpecial = true;
        setModel = true;
    }
    else if (StrEqual(itemCode, "weapon_sniper_awp", false))
    {
        strcopy(spawnClass, sizeof(spawnClass), "weapon_spawn");
        strcopy(weaponSelection, sizeof(weaponSelection), "weapon_sniper_military");
        strcopy(model, sizeof(model), "models/w_models/weapons/w_sniper_awp.mdl");
        weaponID = 35;
        isCSSSpecial = true;
        setModel = true;
    }
    else if (StrEqual(itemCode, "weapon_sniper_scout", false))
    {
        strcopy(spawnClass, sizeof(spawnClass), "weapon_spawn");
        strcopy(weaponSelection, sizeof(weaponSelection), "weapon_sniper_military");
        strcopy(model, sizeof(model), "models/w_models/weapons/w_sniper_scout.mdl");
        weaponID = 36;
        isCSSSpecial = true;
        setModel = true;
    }
    // ------------------------------------------------------------
    // Normal VSLib behavior:
    // if no _spawn suffix, append _spawn.
    // ------------------------------------------------------------
    else
    {
        if (StrContains(itemCode, "_spawn", false) == -1)
            Format(spawnClass, sizeof(spawnClass), "%s_spawn", itemCode);
        else
            strcopy(spawnClass, sizeof(spawnClass), itemCode);
    }

    int entity = CreateEntityByName(spawnClass);
    if (entity == -1)
    {
        CPrintToChat(client, "{olive}[SPM]{default} Gagal CreateEntityByName: {red}%s", spawnClass);
        return;
    }

    // VSLib CreateEntity() inserts all keyvalues before entity creation/spawn.
    // SourceMod equivalent: DispatchKeyValue before DispatchSpawn.
    char buffer[32];

    IntToString(VSLIB_UNLIMITED_COUNT, buffer, sizeof(buffer));
    DispatchKeyValue(entity, "count", buffer);

    IntToString(VSLIB_UNLIMITED_SPAWNFLAGS, buffer, sizeof(buffer));
    DispatchKeyValue(entity, "spawnflags", buffer);

    IntToString(VSLIB_AMMO, buffer, sizeof(buffer));
    DispatchKeyValue(entity, "ammo", buffer);

    if (isCSSSpecial)
    {
        DispatchKeyValue(entity, "spawn_without_director", "1");
        DispatchKeyValue(entity, "weapon_selection", weaponSelection);
    }

    if (isMelee)
    {
        DispatchKeyValue(entity, "melee_weapon", meleeName);
    }

    DispatchSpawn(entity);

    if (!IsValidEntity(entity))
    {
        CPrintToChat(client, "{olive}[SPM]{default} Entity gagal selepas DispatchSpawn: {red}%s", spawnClass);
        return;
    }

    ActivateEntity(entity);
    TeleportEntity(entity, spawnPos, spawnAng, NULL_VECTOR);

    // Sama seperti VSLib special CSS handling.
    if (setModel)
    {
        if (!IsModelPrecached(model))
            PrecacheModel(model, true);

        SetEntityModel(entity, model);

        if (weaponID >= 0 && HasEntProp(entity, Prop_Send, "m_weaponID"))
            SetEntProp(entity, Prop_Send, "m_weaponID", weaponID);
        else if (weaponID >= 0 && HasEntProp(entity, Prop_Data, "m_weaponID"))
            SetEntProp(entity, Prop_Data, "m_weaponID", weaponID);
    }

    RegisterSpawnedObject(entity);

    CPrintToChat(client, "{olive}[SPM]{default} Unlimited: {blue}%s {default}muncul! Jumlah spawn: {blue}%d", displayName, 1);
}

// -----------------------------------------------------------------------------
// 05. MAPS LOGIC
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// ============================================================================
// -----------------------------------------------------------------------------
// 06. CVAR / SURVIVOR / EVENT / WARP / ACTION LOGIC
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
void ApplyWarpTarget(int admin, const char[] warpType, const char[] targetCode)
{
    bool selected[MAXPLAYERS + 1];
    int selectedCount = 0;

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || GetClientTeam(i) != 2 || !IsPlayerAlive(i))
            continue;

        bool match = false;

        if (StrEqual(targetCode, "all"))
            match = true;
        else if (StrEqual(targetCode, "bot"))
            match = IsFakeClient(i);
        else if (StrEqual(targetCode, "me"))
            match = (i == admin);
        else
            match = WarpSurvivorModelMatches(i, targetCode);

        if (match)
        {
            selected[i] = true;
            selectedCount++;
        }
    }

    if (selectedCount <= 0)
    {
        CPrintToChat(admin, "{olive}[SPM]{default} Survivor target tidak dijumpai.");
        return;
    }

    // ------------------------------------------------------------------------
    // WARP HERE
    // ------------------------------------------------------------------------
    if (StrEqual(warpType, "warp_here"))
    {
        // Untuk All kita kekalkan command Valve asal.
        if (StrEqual(targetCode, "all"))
        {
            ExecuteCheatCommand(admin, "warp_all_survivors_here", "");
            return;
        }

        float aim[3];
        GetClientAimCoordinates(admin, aim);
        aim[2] += 10.0;

        int slot = 0;
        for (int i = 1; i <= MaxClients; i++)
        {
            if (!selected[i])
                continue;

            float pos[3];
            pos = aim;

            // Sedikit jarak supaya beberapa bot tidak bertindan.
            if (selectedCount > 1)
            {
                float angle = float(slot) * 45.0;
                pos[0] += Cosine(DegToRad(angle)) * 28.0;
                pos[1] += Sine(DegToRad(angle)) * 28.0;
            }

            TeleportEntity(i, pos, NULL_VECTOR, NULL_VECTOR);
            slot++;
        }

        return;
    }

    // ------------------------------------------------------------------------
    // WARP TO START AREA
    // warp_to_start_area memang command single-player: siapa yang menjalankan
    // command itulah yang dipindahkan.
    // ------------------------------------------------------------------------
    if (StrEqual(warpType, "warp_to_start"))
    {
        for (int i = 1; i <= MaxClients; i++)
        {
            if (selected[i])
                ExecuteCheatCommand(i, "warp_to_start_area", "");
        }

        return;
    }

    // ------------------------------------------------------------------------
    // WARP TO SAFEROOM / CHECKPOINT
    //
    // Valve tidak menyediakan "warp satu survivor ke checkpoint".
    // Jadi:
    // 1. Simpan posisi survivor yang TIDAK dipilih.
    // 2. Jalankan command Valve warp_all_survivors_to_checkpoint.
    // 3. Next frame, survivor yang tidak dipilih dipulangkan ke posisi asal.
    //
    // Target yang dipilih sahaja akan kekal di checkpoint.
    // ------------------------------------------------------------------------
    if (StrEqual(warpType, "warp_to_cp"))
    {
        if (StrEqual(targetCode, "all"))
        {
            ExecuteCheatCommand(admin, "warp_all_survivors_to_checkpoint", "");
            return;
        }

        DataPack pack = new DataPack();

        int restoreCount = 0;
        for (int i = 1; i <= MaxClients; i++)
        {
            if (!IsClientInGame(i) || GetClientTeam(i) != 2 || !IsPlayerAlive(i) || selected[i])
                continue;

            restoreCount++;
        }

        pack.WriteCell(restoreCount);

        for (int i = 1; i <= MaxClients; i++)
        {
            if (!IsClientInGame(i) || GetClientTeam(i) != 2 || !IsPlayerAlive(i) || selected[i])
                continue;

            float pos[3], ang[3], vel[3];
            GetClientAbsOrigin(i, pos);
            GetClientAbsAngles(i, ang);
            GetEntPropVector(i, Prop_Data, "m_vecVelocity", vel);

            pack.WriteCell(GetClientUserId(i));

            pack.WriteFloat(pos[0]);
            pack.WriteFloat(pos[1]);
            pack.WriteFloat(pos[2]);

            pack.WriteFloat(ang[0]);
            pack.WriteFloat(ang[1]);
            pack.WriteFloat(ang[2]);

            pack.WriteFloat(vel[0]);
            pack.WriteFloat(vel[1]);
            pack.WriteFloat(vel[2]);
        }

        ExecuteCheatCommand(admin, "warp_all_survivors_to_checkpoint", "");

        if (restoreCount > 0)
        {
            RequestFrame(Frame_RestoreUnselectedSurvivors, pack);
        }
        else
        {
            delete pack;
        }
    }
}

public void Frame_RestoreUnselectedSurvivors(any data)
{
    DataPack pack = view_as<DataPack>(data);
    pack.Reset();

    int count = pack.ReadCell();

    for (int n = 0; n < count; n++)
    {
        int userid = pack.ReadCell();

        float pos[3], ang[3], vel[3];

        pos[0] = pack.ReadFloat();
        pos[1] = pack.ReadFloat();
        pos[2] = pack.ReadFloat();

        ang[0] = pack.ReadFloat();
        ang[1] = pack.ReadFloat();
        ang[2] = pack.ReadFloat();

        vel[0] = pack.ReadFloat();
        vel[1] = pack.ReadFloat();
        vel[2] = pack.ReadFloat();

        int client = GetClientOfUserId(userid);

        if (client > 0 && IsClientInGame(client) && GetClientTeam(client) == 2 && IsPlayerAlive(client))
        {
            TeleportEntity(client, pos, ang, vel);
        }
    }

    delete pack;
}

bool WarpSurvivorModelMatches(int client, const char[] modelCode)
{
    char model[128];
    GetClientModel(client, model, sizeof(model));

    return StrContains(model, modelCode, false) != -1;
}

// Fungsi pembantu supaya karakter yang ditekan (cth: Zoey) betul-betul datang ke aim kau
stock void WarpSpecificSurvivorByName(int client, const char[] targetChar) {
    float vTargetPos[3];
    GetClientAimCoordinates(client, vTargetPos);
    vTargetPos[2] += 10.0; // Elak terbenam

    for (int i = 1; i <= MaxClients; i++) {
        if (IsClientInGame(i) && GetClientTeam(i) == 2 && IsPlayerAlive(i)) {
            char modelName[128];
            GetClientModel(i, modelName, sizeof(modelName));
            
            bool isMatch = false;
            if (StrEqual(targetChar, "ellis", false) && StrContains(modelName, "gambler", false) != -1) isMatch = true;
            else if (StrEqual(targetChar, "coach", false) && StrContains(modelName, "coach", false) != -1) isMatch = true;
            else if (StrEqual(targetChar, "rochelle", false) && StrContains(modelName, "producer", false) != -1) isMatch = true;
            else if (StrEqual(targetChar, "nick", false) && StrContains(modelName, "mechanic", false) != -1) isMatch = true;
            else if (StrEqual(targetChar, "zoey", false) && StrContains(modelName, "teenangst", false) != -1) isMatch = true;
            else if (StrEqual(targetChar, "bill", false) && StrContains(modelName, "namvet", false) != -1) isMatch = true;
            else if (StrEqual(targetChar, "francis", false) && StrContains(modelName, "biker", false) != -1) isMatch = true;
            else if (StrEqual(targetChar, "louis", false) && StrContains(modelName, "manager", false) != -1) isMatch = true;

            if (isMatch) {
                TeleportEntity(i, vTargetPos, NULL_VECTOR, NULL_VECTOR);
                break;
            }
        }
    }
}

// Fungsi Ambil Koordinat Ikut Aim/Crosshair Pemain (Versi Standard & Stabil)
bool GetClientAimCoordinates(int client, float vResult[3]) {
    float vAngles[3], vOrigin[3];
    GetClientEyePosition(client, vOrigin);
    GetClientEyeAngles(client, vAngles);

    // Guna TR_TraceRay standard SourceMod
    TR_TraceRayFilter(vOrigin, vAngles, MASK_PLAYERSOLID, RayType_Infinite, TraceRayDontHitSelf, client);
    
    if (TR_DidHit()) {
        TR_GetEndPosition(vResult);
        return true;
    }
    
    // Fallback ke hadapan pemain jika tidak kena apa-apa permukaan
    GetClientAbsOrigin(client, vResult);
    float fwd[3];
    GetAngleVectors(vAngles, fwd, NULL_VECTOR, NULL_VECTOR);
    vResult[0] += fwd[0] * 100.0;
    vResult[1] += fwd[1] * 100.0;
    
    return false;
}

public bool TraceRayDontHitSelf(int entity, int mask, any data) {
    return entity != data;
}

// 2. Fungsi Warp Infected Mengikut Kelas (Dilengkapi Taburan Rawak Supaya Kemas & Tak Bertindan)
stock void WarpInfectedByClass(int client, int targetClass) {
    float vTargetPos[3];
    GetClientAimCoordinates(client, vTargetPos); // Ambil kedudukan aim
    
    // Loop dan warp setiap Special Infected yang aktif
    for (int i = 1; i <= MaxClients; i++) {
        if (IsClientInGame(i) && GetClientTeam(i) == 3) {
            int class = GetEntProp(i, Prop_Send, "m_zombieClass");
            
            if (targetClass == 0 || class == targetClass) {
                if (IsPlayerAlive(i)) {
                    // Beri jarak taburan rawak (radius 80.0) seperti gaya Director
                    float finalPos[3];
                    finalPos[0] = vTargetPos[0] + GetRandomFloat(-80.0, 80.0);
                    finalPos[1] = vTargetPos[1] + GetRandomFloat(-80.0, 80.0);
                    finalPos[2] = vTargetPos[2] + 10.0; // Naikkan sikit dari lantai
                    
                    TeleportEntity(i, finalPos, NULL_VECTOR, NULL_VECTOR);
                }
            }
        }
    }
}

// 3. Fungsi Warp Witch & Witch Bride Ikut Aim (Dengan Taburan Offset Juga)
stock void WarpWitchByType(int client, bool isBride) {
    float vTargetPos[3];
    GetClientAimCoordinates(client, vTargetPos);
    
    int entity = -1;
    char model[128];

    while ((entity = FindEntityByClassname(entity, "witch")) != -1) {
        if (IsValidEntity(entity)) {
            GetEntPropString(entity, Prop_Data, "m_ModelName", model, sizeof(model));
            
            bool match = false;
            if (isBride && StrContains(model, "bride", false) != -1) {
                match = true;
            } else if (!isBride && StrContains(model, "bride", false) == -1) {
                match = true;
            }

            if (match) {
                float finalPos[3];
                finalPos[0] = vTargetPos[0] + GetRandomFloat(-40.0, 40.0);
                finalPos[1] = vTargetPos[1] + GetRandomFloat(-40.0, 40.0);
                finalPos[2] = vTargetPos[2] + 10.0;

                TeleportEntity(entity, finalPos, NULL_VECTOR, NULL_VECTOR);
                break;
            }
        }
    }
}

// --------------------------------------------------------------------------
// Action name helper
// --------------------------------------------------------------------------
void GetActionName(ActionType action, char[] buffer, int maxlen)
{
    switch (action)
    {
        case Action_Kill:       strcopy(buffer, maxlen, "Kill");
        case Action_Ignite:     strcopy(buffer, maxlen, "Ignite");
        case Action_Extinguish: strcopy(buffer, maxlen, "Extinguish");
        case Action_Stagger:    strcopy(buffer, maxlen, "Stagger");
        case Action_Vomit:      strcopy(buffer, maxlen, "Vomit");
    }
}

// --------------------------------------------------------------------------
// Get source position for Stagger.
// L4D_StaggerPlayer(target, source_ent, source_position) akan menolak target
// menjauh daripada source_position, jadi ini menghasilkan rasa seperti shove.
// --------------------------------------------------------------------------
void GetActionSource(int admin, int target, float source[3])
{
    if (admin >= 1 && admin <= MaxClients && IsClientInGame(admin))
    {
        GetClientAbsOrigin(admin, source);

        // Kalau admin ialah target sendiri, letakkan source sedikit di depan
        // target supaya dia tetap mendapat arah stagger yang jelas.
        if (admin == target)
        {
            float ang[3];
            GetClientEyeAngles(target, ang);
            GetAngleVectors(ang, source, NULL_VECTOR, NULL_VECTOR);

            float pos[3];
            GetClientAbsOrigin(target, pos);
            source[0] = pos[0] + source[0] * 50.0;
            source[1] = pos[1] + source[1] * 50.0;
            source[2] = pos[2] + source[2] * 50.0;
        }
        return;
    }

    if (target >= 1 && target <= MaxClients && IsClientInGame(target))
    {
        GetClientAbsOrigin(target, source);
        source[0] += 50.0;
    }
    else if (IsValidEntity(target))
    {
        GetEntPropVector(target, Prop_Send, "m_vecOrigin", source);
        source[0] += 50.0;
    }
    else
    {
        source = NULL_VECTOR;
    }
}

// --------------------------------------------------------------------------
// Stagger player / special infected.
// --------------------------------------------------------------------------
void Action_StaggerPlayer(int admin, int target)
{
    if (target < 1 || target > MaxClients)
        return;

    if (!IsClientInGame(target) || !IsPlayerAlive(target))
        return;

    float source[3];
    GetActionSource(admin, target, source);

    // Ini native engine CTerrorPlayer::Stagger melalui Left4DHooks.
    L4D_StaggerPlayer(target, (admin >= 1 && admin <= MaxClients && IsClientInGame(admin)) ? admin : 0, source);
}

// --------------------------------------------------------------------------
// Vomit player / special infected.
// Ini ialah OnVomitedUpon sebenar, sama konsep dengan terkena muntah Boomer.
// --------------------------------------------------------------------------
void Action_VomitPlayer(int admin, int target)
{
    if (target < 1 || target > MaxClients)
        return;

    if (!IsClientInGame(target) || !IsPlayerAlive(target))
        return;

    int attacker = 0;
    if (admin >= 1 && admin <= MaxClients && IsClientInGame(admin))
        attacker = admin;

    L4D_CTerrorPlayer_OnVomitedUpon(target, attacker);
}

// --------------------------------------------------------------------------
// Common infected / Witch stagger.
// Common infected bukan CTerrorPlayer, jadi gunakan DMG_STUMBLE yang memang
// merupakan stumble damage type L4D2.
// --------------------------------------------------------------------------
void Action_StaggerEntity(int admin, int entity)
{
    if (!IsValidEntity(entity))
        return;

    int attacker = 0;
    if (admin >= 1 && admin <= MaxClients && IsClientInGame(admin))
        attacker = admin;

    SDKHooks_TakeDamage(entity, attacker, attacker, 0.0, KIRIN_DMG_STUMBLE);
}

// --------------------------------------------------------------------------
// Common infected / Witch vomit.
// L4D2 menyediakan native khusus untuk entity infected yang terkena bile.
// --------------------------------------------------------------------------
void Action_VomitEntity(int admin, int entity)
{
    if (!IsValidEntity(entity))
        return;

    int attacker = 0;
    if (admin >= 1 && admin <= MaxClients && IsClientInGame(admin))
        attacker = admin;

    L4D2_Infected_OnHitByVomitJar(entity, attacker);
}

// --------------------------------------------------------------------------
// Universal action pada player/entity.
// --------------------------------------------------------------------------
void ApplyActionToTarget(int admin, int target, ActionType action)
{
    if (target >= 1 && target <= MaxClients)
    {
        if (!IsClientInGame(target) || !IsPlayerAlive(target))
            return;

        switch (action)
        {
            case Action_Kill:
                ForcePlayerSuicide(target);

            case Action_Ignite:
                IgniteEntity(target, 9999.0);

            case Action_Extinguish:
                ExtinguishEntity(target);

            case Action_Stagger:
                Action_StaggerPlayer(admin, target);

            case Action_Vomit:
                Action_VomitPlayer(admin, target);
        }
        return;
    }

    if (!IsValidEntity(target))
        return;

    switch (action)
    {
        case Action_Kill:
            AcceptEntityInput(target, "Kill");

        case Action_Ignite:
            IgniteEntity(target, 9999.0);

        case Action_Extinguish:
            ExtinguishEntity(target);

        case Action_Stagger:
            Action_StaggerEntity(admin, target);

        case Action_Vomit:
            Action_VomitEntity(admin, target);
    }
}

// --------------------------------------------------------------------------
// Survivor model lookup.
// --------------------------------------------------------------------------
bool IsSurvivorCharacter(int client, const char[] character)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return false;

    if (GetClientTeam(client) != 2 || !IsPlayerAlive(client))
        return false;

    char model[128];
    GetClientModel(client, model, sizeof(model));
    return (StrContains(model, character, false) != -1);
}

// --------------------------------------------------------------------------
// Infected class lookup.
// --------------------------------------------------------------------------
bool IsSpecialInfectedClass(int client, int zombieClass)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return false;

    if (GetClientTeam(client) != 3 || !IsPlayerAlive(client))
        return false;

    return GetEntProp(client, Prop_Send, "m_zombieClass") == zombieClass;
}

bool IsWitchEntity(int entity, bool bride)
{
    if (!IsValidEntity(entity))
        return false;

    if (!HasEntProp(entity, Prop_Data, "m_ModelName"))
        return false;

    char model[128];
    GetEntPropString(entity, Prop_Data, "m_ModelName", model, sizeof(model));

    bool isBride = (StrContains(model, "bride", false) != -1);
    return bride ? isBride : !isBride;
}

// --------------------------------------------------------------------------
// Apply action to ALL survivors.
// --------------------------------------------------------------------------
void ApplyActionAllSurvivors(int admin, ActionType action)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (IsClientInGame(i) && GetClientTeam(i) == 2 && IsPlayerAlive(i))
            ApplyActionToTarget(admin, i, action);
    }
}

// --------------------------------------------------------------------------
// Apply action to survivor bot only.
// --------------------------------------------------------------------------
void ApplyActionSurvivorBots(int admin, ActionType action)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (IsClientInGame(i) && IsFakeClient(i) && GetClientTeam(i) == 2 && IsPlayerAlive(i))
            ApplyActionToTarget(admin, i, action);
    }
}

// --------------------------------------------------------------------------
// Apply action to one survivor character type.
// --------------------------------------------------------------------------
void ApplyActionSurvivorCharacter(int admin, const char[] character, ActionType action)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (IsSurvivorCharacter(i, character))
            ApplyActionToTarget(admin, i, action);
    }
}

// --------------------------------------------------------------------------
// Apply action to ALL infected.
// Includes:
//   - common infected
//   - witch
//   - witch bride
//   - all special infected players
// --------------------------------------------------------------------------
void ApplyActionAllInfected(int admin, ActionType action)
{
    // Special infected + Tank
    for (int i = 1; i <= MaxClients; i++)
    {
        if (IsClientInGame(i) && GetClientTeam(i) == 3 && IsPlayerAlive(i))
            ApplyActionToTarget(admin, i, action);
    }

    // Common infected
    int entity = -1;
    while ((entity = FindEntityByClassname(entity, "infected")) != -1)
    {
        if (IsValidEntity(entity))
            ApplyActionToTarget(admin, entity, action);
    }

    // Witch / Witch Bride
    entity = -1;
    while ((entity = FindEntityByClassname(entity, "witch")) != -1)
    {
        if (IsValidEntity(entity))
            ApplyActionToTarget(admin, entity, action);
    }
}

// --------------------------------------------------------------------------
// Apply action to a specific infected type.
// --------------------------------------------------------------------------
void ApplyActionInfectedType(int admin, int zombieClass, ActionType action)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (IsSpecialInfectedClass(i, zombieClass))
            ApplyActionToTarget(admin, i, action);
    }
}

void ApplyActionWitches(int admin, bool bride, ActionType action)
{
    int entity = -1;
    while ((entity = FindEntityByClassname(entity, "witch")) != -1)
    {
        if (IsWitchEntity(entity, bride))
            ApplyActionToTarget(admin, entity, action);
    }
}

// ============================================================================
// CHAT ACTION CONFIG
// ============================================================================

bool ParseChatActionType(const char[] name, ActionType &action)
{
    if (StrEqual(name, "kill", false))
    {
        action = Action_Kill;
        return true;
    }

    if (StrEqual(name, "stagger", false))
    {
        action = Action_Stagger;
        return true;
    }

    if (StrEqual(name, "vomit", false))
    {
        action = Action_Vomit;
        return true;
    }

    if (StrEqual(name, "ignite", false))
    {
        action = Action_Ignite;
        return true;
    }

    if (StrEqual(name, "ext", false) || StrEqual(name, "extinguish", false))
    {
        action = Action_Extinguish;
        return true;
    }

    return false;
}

bool TryRunDirectActionChat(int client, const char[] chat)
{
    char buffer[128];
    strcopy(buffer, sizeof(buffer), chat);

    char actionName[24];
    int pos = BreakString(buffer, actionName, sizeof(actionName));

    if (pos == -1)
        return false;

    ActionType action;
    if (!ParseChatActionType(actionName, action))
        return false;

    char target[32];
    strcopy(target, sizeof(target), buffer[pos]);
    TrimString(target);

    if (target[0] == '\0')
    {
        CPrintToChat(
            client,
            "{green}[Action]{default} Guna: {blue}%s <target>",
            actionName
        );
        return true;
    }

    // Auto-detect target:
    // Survivor: coach/nick/rochelle/ellis/bill/zoey/louis/francis/me/bot/survivors
    // Infected: boomer/smoker/hunter/spitter/jockey/charger/tank/witch/witch_bride/infected
    if (IsChatSurvivorTarget(target))
    {
        RunConfiguredSurvivorAction(client, action, target);
        return true;
    }

    if (IsChatInfectedTarget(target))
    {
        RunConfiguredInfectedAction(client, action, target);
        return true;
    }

    CPrintToChat(client, "{green}[Action]{default} Target tidak sah: {red}%s", target);
    return true;
}

bool IsChatSurvivorTarget(const char[] target)
{
    return StrEqual(target, "coach", false)
        || StrEqual(target, "nick", false)
        || StrEqual(target, "rochelle", false)
        || StrEqual(target, "ellis", false)
        || StrEqual(target, "bill", false)
        || StrEqual(target, "zoey", false)
        || StrEqual(target, "louis", false)
        || StrEqual(target, "francis", false)
        || StrEqual(target, "me", false)
        || StrEqual(target, "onlyme", false)
        || StrEqual(target, "bot", false)
        || StrEqual(target, "bots", false)
        || StrEqual(target, "survivor", false)
        || StrEqual(target, "survivors", false);
}

bool IsChatInfectedTarget(const char[] target)
{
    return StrEqual(target, "boomer", false)
        || StrEqual(target, "smoker", false)
        || StrEqual(target, "hunter", false)
        || StrEqual(target, "spitter", false)
        || StrEqual(target, "jockey", false)
        || StrEqual(target, "charger", false)
        || StrEqual(target, "tank", false)
        || StrEqual(target, "witch", false)
        || StrEqual(target, "witch_bride", false)
        || StrEqual(target, "witchbride", false)
        || StrEqual(target, "bride", false)
        || StrEqual(target, "infected", false);
}

bool RunConfiguredAction(
    int client,
    const char[] actionName,
    const char[] team,
    const char[] target
)
{
    ActionType action;

    if (!ParseChatActionType(actionName, action))
    {
        CPrintToChat(
            client,
            "{green}[Action]{default} Action tidak sah: {red}%s",
            actionName
        );
        return false;
    }

    if (StrEqual(team, "survivor", false) || StrEqual(team, "survivors", false))
    {
        return RunConfiguredSurvivorAction(client, action, target);
    }

    if (StrEqual(team, "infected", false) || StrEqual(team, "infection", false))
    {
        return RunConfiguredInfectedAction(client, action, target);
    }

    CPrintToChat(
        client,
        "{green}[Action]{default} Team mesti {blue}survivor{default} atau {blue}infected{default}."
    );
    return false;
}

bool RunConfiguredSurvivorAction(int client, ActionType action, const char[] target)
{
    if (StrEqual(target, "all", false) ||
        StrEqual(target, "survivor", false) ||
        StrEqual(target, "survivors", false))
    {
        ApplyActionAllSurvivors(client, action);
    }
    else if (StrEqual(target, "bot", false) || StrEqual(target, "bots", false))
    {
        ApplyActionSurvivorBots(client, action);
    }
    else if (StrEqual(target, "me", false) || StrEqual(target, "onlyme", false))
    {
        if (GetClientTeam(client) == 2 && IsPlayerAlive(client))
            ApplyActionToTarget(client, client, action);
    }
    else
    {
        char modelCode[32];

        if (StrEqual(target, "coach", false))
            strcopy(modelCode, sizeof(modelCode), "coach");
        else if (StrEqual(target, "nick", false))
            strcopy(modelCode, sizeof(modelCode), "gambler");
        else if (StrEqual(target, "rochelle", false))
            strcopy(modelCode, sizeof(modelCode), "producer");
        else if (StrEqual(target, "ellis", false))
            strcopy(modelCode, sizeof(modelCode), "mechanic");
        else if (StrEqual(target, "bill", false))
            strcopy(modelCode, sizeof(modelCode), "namvet");
        else if (StrEqual(target, "zoey", false))
            strcopy(modelCode, sizeof(modelCode), "teenangst");
        else if (StrEqual(target, "louis", false))
            strcopy(modelCode, sizeof(modelCode), "manager");
        else if (StrEqual(target, "francis", false))
            strcopy(modelCode, sizeof(modelCode), "biker");
        else
        {
            CPrintToChat(
                client,
                "{green}[Action]{default} Survivor target tidak sah: {red}%s",
                target
            );
            return false;
        }

        ApplyActionSurvivorCharacter(client, modelCode, action);
    }

    char actionText[32];
    GetActionName(action, actionText, sizeof(actionText));

    CPrintToChat(
        client,
        "{green}[Action]{default} %s Survivor -> {blue}%s",
        actionText,
        target
    );

    return true;
}

bool RunConfiguredInfectedAction(int client, ActionType action, const char[] target)
{
    if (StrEqual(target, "all", false) ||
        StrEqual(target, "infected", false))
    {
        ApplyActionAllInfected(client, action);
    }
    else if (StrEqual(target, "smoker", false))
    {
        ApplyActionInfectedType(client, 1, action);
    }
    else if (StrEqual(target, "boomer", false))
    {
        ApplyActionInfectedType(client, 2, action);
    }
    else if (StrEqual(target, "hunter", false))
    {
        ApplyActionInfectedType(client, 3, action);
    }
    else if (StrEqual(target, "spitter", false))
    {
        ApplyActionInfectedType(client, 4, action);
    }
    else if (StrEqual(target, "jockey", false))
    {
        ApplyActionInfectedType(client, 5, action);
    }
    else if (StrEqual(target, "charger", false))
    {
        ApplyActionInfectedType(client, 6, action);
    }
    else if (StrEqual(target, "tank", false))
    {
        ApplyActionInfectedType(client, 8, action);
    }
    else if (StrEqual(target, "witch", false))
    {
        ApplyActionWitches(client, false, action);
    }
    else if (StrEqual(target, "witch_bride", false) ||
             StrEqual(target, "witchbride", false) ||
             StrEqual(target, "bride", false))
    {
        ApplyActionWitches(client, true, action);
    }
    else
    {
        CPrintToChat(
            client,
            "{green}[Action]{default} Infected target tidak sah: {red}%s",
            target
        );
        return false;
    }

    char actionText[32];
    GetActionName(action, actionText, sizeof(actionText));

    CPrintToChat(
        client,
        "{green}[Action]{default} %s Infected -> {blue}%s",
        actionText,
        target
    );

    return true;
}

// -----------------------------------------------------------------------------
