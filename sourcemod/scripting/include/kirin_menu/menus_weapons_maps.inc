// 04. WEAPONS
// -----------------------------------------------------------------------------

void Menu_Guns(int client) {
    Menu menu = new Menu(Handler_GunsMain);
    menu.SetTitle("== Weapons & Items ==");

    menu.AddItem("give_hub", "Give Weapons & Items");
    menu.AddItem("drop_spawn", "Drop / Spawn Items");
    menu.AddItem("upgrades", "Ammo & Upgrades");

    bool ammoSpawnReady = KirinExternal_CommandReady("sm_ammo_spawn");
    bool mountedReady = KirinExternal_CommandReady("sm_mg") || KirinExternal_CommandReady("sm_mgfire");
    bool cabinetReady = KirinExternal_NativeReady("GunCabinet_ShowMenu");
    // Sementara dimatikan: Health Cabinet.
    // bool healthCabinetReady = KirinExternal_CommandReady("sm_cabinet") || KirinExternal_CommandReady("sm_cabinetsave");
    bool flareGunReady = KirinExternal_NativeReady("FlareGun_ShowMenu");

    menu.AddItem(
        "ammo_spawn",
        ammoSpawnReady ? "Ammo Spawn Tools" : "Ammo Spawn Tools [MISSING]",
        ammoSpawnReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );
    menu.AddItem(
        "mounted_hub",
        mountedReady ? "Mounted Weapons" : "Mounted Weapons [MISSING]",
        mountedReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );

    // v0.28: weapon/item placement tools moved from World Events.
    menu.AddItem("cabinet", cabinetReady ? "Gun Cabinet" : "Gun Cabinet [MISSING]", cabinetReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    // Sementara dimatikan: Health Cabinet.
    // menu.AddItem("health_cabinet", healthCabinetReady ? "Health Cabinet" : "Health Cabinet [MISSING]", healthCabinetReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("flaregun", flareGunReady ? "Flare Gun" : "Flare Gun [MISSING]", flareGunReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("grenade", "Grenade");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_GunsMain(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "give_hub")) Menu_WeaponGiveHub(client);
        else if (StrEqual(info, "drop_spawn")) Menu_Unlimited(client);
        else if (StrEqual(info, "upgrades")) Menu_SubUpgrades(client);
        else if (StrEqual(info, "ammo_spawn"))
        {
            if (KirinExternal_CommandReady("sm_ammo_spawn")) Menu_AmmoSpawn(client);
            else CPrintToChat(client, "{olive}[Kirin]{default} Ammo Pile Spawner: {red}MISSING");
        }
        else if (StrEqual(info, "mounted_hub"))
        {
            if (KirinExternal_CommandReady("sm_mg") || KirinExternal_CommandReady("sm_mgfire")) Menu_MountedWeaponsHub(client);
            else CPrintToChat(client, "{olive}[Kirin]{default} Mounted Gun backend: {red}MISSING");
        }
        else if (StrEqual(info, "cabinet"))
        {
            if (KirinExternal_NativeReady("GunCabinet_ShowMenu")) Menu_GunCabinetManager(client);
            else
            {
                CPrintToChat(client, "{olive}[Kirin]{default} Gun Cabinet.sp tidak dijumpai / belum load.");
                Menu_Guns(client);
            }
        }
        // Sementara dimatikan: handler Health Cabinet.
        // else if (StrEqual(info, "health_cabinet"))
        // {
        //     if (KirinExternal_CommandReady("sm_cabinet") || KirinExternal_CommandReady("sm_cabinetsave")) Menu_HealthCabinetManager(client);
        //     else
        //     {
        //         CPrintToChat(client, "{olive}[Kirin]{default} Health Cabinet plugin: {red}MISSING");
        //         Menu_Guns(client);
        //     }
        // }
        else if (StrEqual(info, "flaregun"))
        {
            if (KirinExternal_NativeReady("FlareGun_ShowMenu")) Menu_FlareGunManager(client);
            else
            {
                CPrintToChat(client, "{olive}[Kirin]{default} Flare Gun.sp tidak dijumpai / belum load.");
                Menu_Guns(client);
            }
        }
        else if (StrEqual(info, "grenade"))
        {
            Menu_GrenadeHub(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Command_SPMMain(client, 0);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
}

void Menu_WeaponGiveHub(int client) {
    Menu menu = new Menu(Handler_WeaponGiveHub);
    menu.SetTitle("== Give Weapons & Items ==");

    menu.AddItem("guns", "Guns");
    menu.AddItem("melee", "Melee Weapons");
    menu.AddItem("bombs", "Explosives & Throwables");
    menu.AddItem("meds", "Medical Supplies");
    menu.AddItem("misc", "Quest & Misc");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_WeaponGiveHub(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "guns")) Menu_GunsCategory(client);
        else if (StrEqual(info, "melee")) Menu_SubMelee(client);
        else if (StrEqual(info, "bombs")) Menu_SubBombs(client);
        else if (StrEqual(info, "meds")) Menu_SubItems(client);
        else if (StrEqual(info, "misc")) Menu_SubMisc(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_Guns(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
}

void Menu_MountedWeaponsHub(int client) {
    Menu menu = new Menu(Handler_MountedWeaponsHub);
    menu.SetTitle("== Mounted Weapons ==");

    bool standardReady = KirinExternal_CommandReady("sm_mg");
    bool fireReady = KirinExternal_CommandReady("sm_mgfire");
    menu.AddItem("standard", standardReady ? "Standard Mounted Guns" : "Standard Mounted Guns [MISSING]", standardReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("fire", fireReady ? "Flamethrower Mounted Guns" : "Flamethrower Mounted Guns [MISSING]", fireReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_MountedWeaponsHub(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "standard"))
        {
            if (KirinExternal_CommandReady("sm_mg")) Menu_SubMinigun(client);
            else CPrintToChat(client, "{olive}[Kirin]{default} sm_mg backend {red}MISSING");
        }
        else if (StrEqual(info, "fire"))
        {
            if (KirinExternal_CommandReady("sm_mgfire")) Menu_SubMinigunFire(client);
            else CPrintToChat(client, "{olive}[Kirin]{default} sm_mgfire backend {red}MISSING");
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_Guns(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
}

void Menu_GunsCategory(int client) {
    Menu menu = new Menu(Handler_GunsCat);
    menu.SetTitle("== Pilih Jenis Senjata ==");
    
    menu.AddItem("rifles", "Assault Rifles");
    menu.AddItem("shotguns", "Shotguns");
    menu.AddItem("snipers", "Snipers");
    menu.AddItem("smgs", "SMGs"); // Dah asing
    menu.AddItem("pistols", "Pistols"); // Menu baru
    menu.AddItem("special", "Special Weapons");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- RIFLES ---
void Menu_SubRifles(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "rifles");
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Assault Rifles ==");
    menu.AddItem("weapon_rifle_ak47", "AK-47");
    menu.AddItem("weapon_rifle", "Assault Rifle (M16)");
    menu.AddItem("weapon_rifle_desert", "Desert Rifle (SCAR)");
    menu.AddItem("weapon_rifle_sg552", "SG-552");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- SHOTGUNS ---
void Menu_SubShotguns(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "shotguns");
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Shotguns ==");
    menu.AddItem("weapon_autoshotgun", "Tactical Shotgun");
    menu.AddItem("weapon_pumpshotgun", "Pump Shotgun");
    menu.AddItem("weapon_shotgun_chrome", "Chrome Shotgun");
    menu.AddItem("weapon_shotgun_spas", "Combat Shotgun (SPAS)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- SNIPERS ---
void Menu_SubSnipers(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "snipers");
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Snipers ==");
    menu.AddItem("weapon_sniper_scout", "Scout");
    menu.AddItem("weapon_sniper_awp", "AWP Sniper");
    menu.AddItem("weapon_hunting_rifle", "Hunting Rifle");
    menu.AddItem("weapon_sniper_military", "Military Sniper");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- SMG ---
void Menu_SubSMG(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "smgs");
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== SMG List ==");
    menu.AddItem("weapon_smg", "Mini Uzi");
    menu.AddItem("weapon_smg_silenced", "Silenced SMG");
    menu.AddItem("weapon_smg_mp5", "MP5");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- PISTOLS ---
void Menu_SubPistols(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "pistols");
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Pistols List ==");
    menu.AddItem("weapon_pistol", "Pistol (Dual)");
    menu.AddItem("weapon_pistol_magnum", "Magnum");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- SPECIAL ---
void Menu_SubSpecial(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "special");
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Special Weapons ==");
    menu.AddItem("weapon_rifle_m60", "M60 Machine Gun");
    menu.AddItem("weapon_grenade_launcher", "Grenade Launcher");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SubMelee(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "melee");
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Melee Weapons ==");
    menu.AddItem("chainsaw", "Chainsaw");
    menu.AddItem("frying_pan", "Frying Pan");
    menu.AddItem("katana", "Katana");
    menu.AddItem("machete", "Machete");
    menu.AddItem("fireaxe", "Fire Axe");
    menu.AddItem("crowbar", "Crowbar");
    menu.AddItem("cricket_bat", "Cricket Bat");
    menu.AddItem("baseball_bat", "Baseball Bat");
    menu.AddItem("golfclub", "Golf Club");
    menu.AddItem("electric_guitar", "Electric Guitar");
    menu.AddItem("tonfa", "Tonfa");
    menu.AddItem("knife", "Knife");
    menu.AddItem("pitchfork", "Pitchfork");
    menu.AddItem("shovel", "Shovel");
    menu.AddItem("riotshield", "Riot Shield");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SubBombs(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "bombs");
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Explosives Items ==");
	menu.AddItem("weapon_pipe_bomb", "Pipe Bomb");
    menu.AddItem("weapon_molotov", "Molotov");
    menu.AddItem("weapon_vomitjar", "Vomit Jar");
	menu.AddItem("weapon_gascan", "Gascan");
    menu.AddItem("weapon_propanetank", "Propane Tank");
    menu.AddItem("weapon_oxygentank", "Oxygen Tank");
    menu.AddItem("weapon_fireworkcrate", "Firework Crate");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// Guna nama Menu_SubItems supaya baris 1057 tak error
void Menu_SubItems(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "items"); 
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Medical Supplies ==");

    menu.AddItem("weapon_first_aid_kit", "First-aid Kit");
    menu.AddItem("weapon_defibrillator", "Defibrillator");
    menu.AddItem("weapon_pain_pills", "Pain Pills");
    menu.AddItem("weapon_adrenaline", "Adrenaline");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- UPGRADES ---
void Menu_SubUpgrades(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "upgrades"); // Set kategori kat sini
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Ammo & Upgrades ==");
    menu.AddItem("weapon_upgradepack_incendiary", "Incendiary Pack");
    menu.AddItem("weapon_upgradepack_explosive", "Explosive Pack");
    menu.AddItem("auto_incendiary", "Incendiary Ammo (Instant)");
    menu.AddItem("auto_explosive", "Explosive Ammo (Instant)");
    menu.AddItem("upgrade_laser_sight", "Laser Box");
    menu.AddItem("auto_laser", "Laser Sight (Instant)");

    // Infinite Upgrade - port SourceMod dari Admin System VSLib
    menu.AddItem("infinite_incendiary", "Infinite Incendiary Ammo");
    menu.AddItem("infinite_explosive", "Infinite Explosive Ammo");
    menu.AddItem("infinite_laser", "Infinite Laser Sight");
    menu.AddItem("infinite_stop", "Stop Infinite Upgrade");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- MISC ---
void Menu_SubMisc(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "misc"); // Set kategori kat sini
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Quest & Misc Items ==");
    menu.AddItem("gnome", "Gnome");
    menu.AddItem("weapon_cola_bottles", "Cola Bottles");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_GunsCat(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "rifles")) Menu_SubRifles(client);
        else if (StrEqual(info, "shotguns")) Menu_SubShotguns(client);
        else if (StrEqual(info, "snipers")) Menu_SubSnipers(client);
        else if (StrEqual(info, "smgs")) Menu_SubSMG(client); // Khusus SMG
        else if (StrEqual(info, "pistols")) Menu_SubPistols(client); // Khusus Pistol
        else if (StrEqual(info, "special")) Menu_SubSpecial(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_WeaponGiveHub(client);
    }
    return 0;
}

public int Handler_GunsAction(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char weapon[64];
        menu.GetItem(item, weapon, sizeof(weapon));
        if (StrEqual(weapon, "infinite_incendiary") ||
            StrEqual(weapon, "infinite_explosive") ||
            StrEqual(weapon, "infinite_laser") ||
            StrEqual(weapon, "infinite_stop"))
        {
            if (StrEqual(weapon, "infinite_incendiary"))
                SetInfiniteUpgrade(client, 1);
            else if (StrEqual(weapon, "infinite_explosive"))
                SetInfiniteUpgrade(client, 2);
            else if (StrEqual(weapon, "infinite_laser"))
                SetInfiniteUpgrade(client, 3);
            else
                SetInfiniteUpgrade(client, 0);

            Menu_SubUpgrades(client);
        }
        else if (StrEqual(weapon, "auto_incendiary") || StrEqual(weapon, "auto_explosive") || StrEqual(weapon, "auto_laser")) {
            
            int flags = GetCommandFlags("upgrade_add");
            SetCommandFlags("upgrade_add", flags & ~FCVAR_CHEAT);           
            if (StrEqual(weapon, "auto_incendiary")) {
                FakeClientCommand(client, "upgrade_add incendiary_ammo");
                CPrintToChat(client, "{olive}[SPM]{default} Peluru {lightgreen}Berapi{default} diaktifkan!");
            }
            else if (StrEqual(weapon, "auto_explosive")) {
                FakeClientCommand(client, "upgrade_add explosive_ammo");
                CPrintToChat(client, "{olive}[SPM]{default} Peluru {lightgreen}Meletup{default} diaktifkan!");
            }
            else if (StrEqual(weapon, "auto_laser")) {
                FakeClientCommand(client, "upgrade_add laser_sight");
                CPrintToChat(client, "{olive}[SPM]{default} {lightgreen}Laser Sight{default} dipasang!");
            }

            SetCommandFlags("upgrade_add", flags);
        }
        else {
              if (StrEqual(weapon, "upgrade_laser_sight")) {
                int entity = CreateEntityByName("upgrade_laser_sight");
                if (entity != -1) {
                DispatchKeyValue(entity, "model", "models/w_models/weapons/w_laser_sights.mdl");
                DispatchSpawn(entity);
        
                // --- Guna Logik TraceRay (macam SpawnInfectedByModel) ---
                float vecOrigin[3], vecAngles[3], vecEnd[3];
                GetClientEyePosition(client, vecOrigin);
                GetClientEyeAngles(client, vecAngles);
        
                TR_TraceRayFilter(vecOrigin, vecAngles, MASK_SOLID, RayType_Infinite, TraceEntityFilterPlayer);
        
                if (TR_DidHit()) {
                TR_GetEndPosition(vecEnd);
                 vecEnd[2] += 2.0; // Naik sikit supaya tak terbenam
        } else {
                 // Fallback kalau tembak langit
                 GetClientAbsOrigin(client, vecEnd);
                 float fwd[3];
                 GetAngleVectors(vecAngles, fwd, NULL_VECTOR, NULL_VECTOR);
                 vecEnd[0] += fwd[0] * 100.0;
                 vecEnd[1] += fwd[1] * 100.0;
                 vecEnd[2] += 5.0;
           }
        
                TeleportEntity(entity, vecEnd, NULL_VECTOR, NULL_VECTOR);
                CPrintToChat(client, "{olive}[SPM]{default} {lightgreen}Laser Box{default} berjaya muncul di lantai!");
               }
           } 
          else {
                int flags = GetCommandFlags("give");
                SetCommandFlags("give", flags & ~FCVAR_CHEAT);
                FakeClientCommand(client, "give %s", weapon);
                SetCommandFlags("give", flags);

                char cleanName[64];
                strcopy(cleanName, sizeof(cleanName), weapon);
                
                ReplaceString(cleanName, sizeof(cleanName), "weapon_", "");
                ReplaceString(cleanName, sizeof(cleanName), "upgrade_", "");
                ReplaceString(cleanName, sizeof(cleanName), "_", " ");
                
                // 3. --- LOGIK HURUF BESAR (TITLE CASE) ---
                if (cleanName[0] != '\0') {
                    cleanName[0] = CharToUpper(cleanName[0]);
                    for (int i = 1; i < strlen(cleanName); i++) {
                        if (cleanName[i-1] == ' ') {
                            cleanName[i] = CharToUpper(cleanName[i]);
                        }
                    }
                }

              CPrintToChat(client, "{olive}[SPM]{default} Berjaya ambil: {lightgreen}%s", cleanName);
            }
        }

        // --- TAMBAH LOGIK NI KAT BAWAH SEKALI DALAM Handler_GunsAction ---
        if (StrEqual(g_sCategory, "rifles")) Menu_SubRifles(client);
        else if (StrEqual(g_sCategory, "shotguns")) Menu_SubShotguns(client); // Tambah ni
        else if (StrEqual(g_sCategory, "snipers")) Menu_SubSnipers(client);   // Tambah ni
        else if (StrEqual(g_sCategory, "smgs")) Menu_SubSMG(client);         // Tambah ni
        else if (StrEqual(g_sCategory, "pistols")) Menu_SubPistols(client);   // Tambah ni
        else if (StrEqual(g_sCategory, "special")) Menu_SubSpecial(client);   // Tambah ni
        else if (StrEqual(g_sCategory, "melee")) Menu_SubMelee(client);
        else if (StrEqual(g_sCategory, "bombs")) Menu_SubBombs(client);
        else if (StrEqual(g_sCategory, "items")) Menu_SubItems(client);
        else if (StrEqual(g_sCategory, "upgrades")) Menu_SubUpgrades(client); // Tambah ni
        else if (StrEqual(g_sCategory, "misc")) Menu_SubMisc(client);         // Tambah ni

    } 
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        // Keep the original action backend; only return through the new UI hierarchy.
        if (StrEqual(g_sCategory, "rifles") || StrEqual(g_sCategory, "shotguns") ||
            StrEqual(g_sCategory, "snipers") || StrEqual(g_sCategory, "smgs") ||
            StrEqual(g_sCategory, "pistols") || StrEqual(g_sCategory, "special")) {
            Menu_GunsCategory(client);
        }
        else if (StrEqual(g_sCategory, "melee") || StrEqual(g_sCategory, "bombs") ||
                 StrEqual(g_sCategory, "items") || StrEqual(g_sCategory, "misc")) {
            Menu_WeaponGiveHub(client);
        }
        else {
            Menu_Guns(client);
        }
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
}

void Menu_AmmoSpawn(int client) {
    Menu menu = new Menu(Handler_AmmoSpawn);
    menu.SetTitle("== Ammo Spawn Tools ==");

    // Spawn Types
    menu.AddItem("spawn_1", "Spawn Temp (L4D Model)");
    menu.AddItem("spawn_2", "Spawn Temp (L4D2 Model)");
    menu.AddItem("spawn_3", "Spawn Temp (L4D2 Crate)");
    
    // Save Types
    menu.AddItem("save_1", "Spawn & Save (L4D Model)");
    menu.AddItem("save_2", "Spawn & Save (L4D2 Model)");
    menu.AddItem("save_3", "Spawn & Save (L4D2 Crate)");

    // Management Commands
    menu.AddItem("del", "Delete Aimed Ammo");
    menu.AddItem("clear", "Clear All Map Ammo");
    menu.AddItem("wipe", "Wipe All Map & Config");
    menu.AddItem("glow", "Toggle Ammo Glow");
    menu.AddItem("list", "List Ammo Positions");
    menu.AddItem("ang", "Adjust Aimed Angle");
    menu.AddItem("pos", "Adjust Aimed Position");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_AmmoSpawn(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        // Pelaksanaan Command menggunakan FakeClientCommandEx
        if (StrEqual(info, "spawn_1"))      FakeClientCommandEx(client, "sm_ammo_spawn 1");
        else if (StrEqual(info, "spawn_2")) FakeClientCommandEx(client, "sm_ammo_spawn 2");
        else if (StrEqual(info, "spawn_3")) FakeClientCommandEx(client, "sm_ammo_spawn 3");
        
        else if (StrEqual(info, "save_1"))  FakeClientCommandEx(client, "sm_ammo_spawn_save 1");
        else if (StrEqual(info, "save_2"))  FakeClientCommandEx(client, "sm_ammo_spawn_save 2");
        else if (StrEqual(info, "save_3"))  FakeClientCommandEx(client, "sm_ammo_spawn_save 3");

        else if (StrEqual(info, "del"))     FakeClientCommandEx(client, "sm_ammo_spawn_del");
        else if (StrEqual(info, "clear"))   FakeClientCommandEx(client, "sm_ammo_spawn_clear");
        else if (StrEqual(info, "wipe"))    FakeClientCommandEx(client, "sm_ammo_spawn_wipe");
        else if (StrEqual(info, "glow"))    FakeClientCommandEx(client, "sm_ammo_spawn_glow");
        else if (StrEqual(info, "list"))    FakeClientCommandEx(client, "sm_ammo_spawn_list");
        else if (StrEqual(info, "ang"))     FakeClientCommandEx(client, "sm_ammo_spawn_ang");
        else if (StrEqual(info, "pos"))     FakeClientCommandEx(client, "sm_ammo_spawn_pos");

        // Buka semula menu supaya pemain boleh terus menggunakan tool
        Menu_AmmoSpawn(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_Guns(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
}

void Menu_Unlimited(int client) {
    Menu menu = new Menu(Handler_UnlimitedWeapon);
    menu.SetTitle("== Drop / Spawn Items ==");

    menu.AddItem("unlimited_rifles", "Assault Rifles");
    menu.AddItem("unlimited_shotguns", "Shotguns");
    menu.AddItem("unlimited_snipers", "Snipers");
    menu.AddItem("unlimited_smgs", "SMG List");
    menu.AddItem("unlimited_pistols", "Pistols");
    menu.AddItem("unlimited_special", "Special Weapons");
    menu.AddItem("unlimited_melee", "Melee Weapons");
    menu.AddItem("unlimited_bombs", "Explosives");
    menu.AddItem("unlimited_items", "Medical Supplies");
    menu.AddItem("unlimited_upgrades", "Ammo & Upgrades");
    menu.AddItem("unlimited_misc", "Quest & Misc");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_UnlimitedWeapon(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "unlimited_rifles")) Menu_Unlimited_Rifles(client);
        else if (StrEqual(info, "unlimited_shotguns")) Menu_Unlimited_Shotguns(client);
        else if (StrEqual(info, "unlimited_snipers")) Menu_Unlimited_Snipers(client);
        else if (StrEqual(info, "unlimited_smgs")) Menu_Unlimited_SMG(client);
        else if (StrEqual(info, "unlimited_pistols")) Menu_Unlimited_Pistols(client);
        else if (StrEqual(info, "unlimited_special")) Menu_Unlimited_Special(client);
        else if (StrEqual(info, "unlimited_melee")) Menu_Unlimited_Melee(client);
        else if (StrEqual(info, "unlimited_bombs")) Menu_Unlimited_Bombs(client);
        else if (StrEqual(info, "unlimited_items")) Menu_Unlimited_Items(client);
        else if (StrEqual(info, "unlimited_upgrades")) Menu_Unlimited_Upgrades(client);
        else if (StrEqual(info, "unlimited_misc")) Menu_Unlimited_Misc(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_Guns(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
}

void Menu_Unlimited_Rifles(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "rifles");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Assault Rifles (Unlimited) ==");
    menu.AddItem("weapon_rifle_ak47", "AK-47");
    menu.AddItem("weapon_rifle", "Assault Rifle (M16)");
    menu.AddItem("weapon_rifle_desert", "Desert Rifle (SCAR)");
    menu.AddItem("weapon_rifle_sg552", "SG-552");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_Shotguns(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "shotguns");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Shotguns (Unlimited) ==");
    menu.AddItem("weapon_autoshotgun", "Tactical Shotgun");
    menu.AddItem("weapon_pumpshotgun", "Pump Shotgun");
    menu.AddItem("weapon_shotgun_chrome", "Chrome Shotgun");
    menu.AddItem("weapon_shotgun_spas", "Combat Shotgun (SPAS)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_Snipers(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "snipers");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Snipers (Unlimited) ==");
    menu.AddItem("weapon_sniper_scout", "Scout");
    menu.AddItem("weapon_sniper_awp", "AWP Sniper");
    menu.AddItem("weapon_hunting_rifle", "Hunting Rifle");
    menu.AddItem("weapon_sniper_military", "Military Sniper");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_SMG(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "smgs");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== SMG List (Unlimited) ==");
    menu.AddItem("weapon_smg", "Mini Uzi");
    menu.AddItem("weapon_smg_silenced", "Silenced SMG");
    menu.AddItem("weapon_smg_mp5", "MP5");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_Pistols(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "pistols");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Pistols List (Unlimited) ==");
    menu.AddItem("weapon_pistol", "Pistol (Dual)");
    menu.AddItem("weapon_pistol_magnum", "Magnum");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_Special(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "special");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Special Weapons (Unlimited) ==");
    menu.AddItem("weapon_rifle_m60", "M60 Machine Gun");
    menu.AddItem("weapon_grenade_launcher", "Grenade Launcher");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_Melee(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "melee");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Melee Weapons (Unlimited) ==");
    menu.AddItem("chainsaw", "Chainsaw");
    menu.AddItem("frying_pan", "Frying Pan");
    menu.AddItem("katana", "Katana");
    menu.AddItem("machete", "Machete");
    menu.AddItem("fireaxe", "Fire Axe");
    menu.AddItem("crowbar", "Crowbar");
    menu.AddItem("cricket_bat", "Cricket Bat");
    menu.AddItem("baseball_bat", "Baseball Bat");
    menu.AddItem("golfclub", "Golf Club");
    menu.AddItem("electric_guitar", "Electric Guitar");
    menu.AddItem("tonfa", "Tonfa");
    menu.AddItem("knife", "Knife");
    menu.AddItem("pitchfork", "Pitchfork");
    menu.AddItem("shovel", "Shovel");
    menu.AddItem("riotshield", "Riot Shield");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_Bombs(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "bombs");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Explosives Items (Unlimited) ==");
    menu.AddItem("weapon_pipe_bomb", "Pipe Bomb");
    menu.AddItem("weapon_molotov", "Molotov");
    menu.AddItem("weapon_vomitjar", "Vomit Jar");
    menu.AddItem("weapon_gascan", "Gascan");
    menu.AddItem("weapon_propanetank", "Propane Tank");
    menu.AddItem("weapon_oxygentank", "Oxygen Tank");
    menu.AddItem("weapon_fireworkcrate", "Firework Crate");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_Items(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "items"); 
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Medical Supplies (Unlimited) ==");
    menu.AddItem("weapon_first_aid_kit", "First-aid Kit");
    menu.AddItem("weapon_defibrillator", "Defibrillator");
    menu.AddItem("weapon_pain_pills", "Pain Pills");
    menu.AddItem("weapon_adrenaline", "Adrenaline");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_Upgrades(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "upgrades");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Ammo & Upgrades (Unlimited) ==");
    menu.AddItem("weapon_upgradepack_incendiary", "Incendiary Pack");
    menu.AddItem("weapon_upgradepack_explosive", "Explosive Pack");
    menu.AddItem("upgrade_laser_sight", "Laser Box");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_Misc(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "misc");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Quest & Misc Items (Unlimited) ==");
    menu.AddItem("gnome", "Gnome");
    menu.AddItem("weapon_cola_bottles", "Cola Bottles");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_GunsActionUnlimited(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[64];
        char displayName[64];
        menu.GetItem(item, info, sizeof(info), _, displayName, sizeof(displayName));

        // Drop item guna logik TraceRay Crosshair (Maksimum 200 unit)
        SpawnUnlimitedItem(client, info, g_sCategory, displayName);

        // Buka semula menu unlimited kategori semasa
        ReopenUnlimitedCategoryMenu(client, g_sCategory);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        // DIBAIKI: Kembali ke Menu Kategori Unlimited Items
        Menu_Unlimited(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
}

void Menu_SubMinigun(int client) {
    Menu menu = new Menu(Handler_SubMinigun);
    menu.SetTitle("== Mounted Guns / Minigun ==");

    menu.AddItem("mg_0", "Spawn .50 Cal");
    menu.AddItem("mg_1", "Spawn Minigun");
    menu.AddItem("mgsave_0", "Save .50 Cal");
    menu.AddItem("mgsave_1", "Save Minigun");
    menu.AddItem("mglist", "List Mounted Guns");
    menu.AddItem("mgdel", "Delete Nearest Gun");
    menu.AddItem("mgclear", "Clear All Guns (Map)");
    menu.AddItem("mgwipe", "Wipe All Guns");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_SubMinigun(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "mg_0")) FakeClientCommand(client, "sm_mg 0");
        else if (StrEqual(info, "mg_1")) FakeClientCommand(client, "sm_mg 1");
        else if (StrEqual(info, "mgsave_0")) FakeClientCommand(client, "sm_mgsave 0");
        else if (StrEqual(info, "mgsave_1")) FakeClientCommand(client, "sm_mgsave 1");
        else if (StrEqual(info, "mglist")) FakeClientCommand(client, "sm_mglist");
        else if (StrEqual(info, "mgdel")) FakeClientCommand(client, "sm_mgdel");
        else if (StrEqual(info, "mgclear")) FakeClientCommand(client, "sm_mgclear");
        else if (StrEqual(info, "mgwipe")) FakeClientCommand(client, "sm_mgwipe");

        // Buka semula menu mounted gun biasa selepas pilih item
        Menu_SubMinigun(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_MountedWeaponsHub(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
}

void Menu_SubMinigunFire(int client) {
    Menu menu = new Menu(Handler_SubMinigunFire);
    menu.SetTitle("== Flamethrower Minigun ==");

    menu.AddItem("mgfire_0", "Spawn .50 Cal Fire");
    menu.AddItem("mgfire_1", "Spawn Minigun Fire");
    menu.AddItem("mgfire_save_0", "Save .50 Cal Fire");
    menu.AddItem("mgfire_save_1", "Save Minigun Fire");
    menu.AddItem("mgfire_list", "List Flamethrowers");
    menu.AddItem("mgfire_del", "Delete Flamethrowers");
    menu.AddItem("mgfire_clear", "Clear Flamethrowers (Map)");
    menu.AddItem("mgfire_wipe", "Wipe Flamethrowers");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_SubMinigunFire(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        // Guna command backend flamethrower asal; hanya UI dipisahkan.
        if (StrEqual(info, "mgfire_0")) FakeClientCommand(client, "sm_mgfire o");
        else if (StrEqual(info, "mgfire_1")) FakeClientCommand(client, "sm_mgfire 1");
        else if (StrEqual(info, "mgfire_save_0")) FakeClientCommand(client, "sm_mgfire_save 0");
        else if (StrEqual(info, "mgfire_save_1")) FakeClientCommand(client, "sm_mgfire_save 1");
        else if (StrEqual(info, "mgfire_list")) FakeClientCommand(client, "sm_mgfire_list");
        else if (StrEqual(info, "mgfire_del")) FakeClientCommand(client, "sm_mgfire_del");
        else if (StrEqual(info, "mgfire_clear")) FakeClientCommand(client, "sm_mgfire_clear");
        else if (StrEqual(info, "mgfire_wipe")) FakeClientCommand(client, "sm_mgfire_wipe");

        Menu_SubMinigunFire(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_MountedWeaponsHub(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
}


// ============================================================================
// RESTORE CHECKPOINT SYSTEM (kirin better.vpk) - SOURCEMOD FRONTEND
// ============================================================================
// The VScript remains the only checkpoint backend. Kirin Menu only:
//   - reads/writes known rscp_settings.txt keys,
//   - reads the VScript restore library,
//   - asks the VScript to restore a selected Flow,
//   - toggles automatic restore state.
// No SourceMod position/HP/inventory checkpoint is created here.


void Menu_RSCPSettings(int client)
{
    bool loaded = RSCP_IsLoaded();

    if (!loaded)
    {
        RSCP_PrintIntegrationStatus(client);
        Menu_Maps(client);
        return;
    }

    if (loaded)
        RSCP_EnsureConfig(client);

    bool autoResume = loaded && RSCP_IsAutoResumeEnabled(client);

    Menu menu = new Menu(Handler_RSCPSettings);

    char title[160];
    Format(
        title,
        sizeof(title),
        "== RSCP ==\n%s | Auto:%s",
        loaded ? "READY" : "MISSING",
        autoResume ? "ON" : "OFF"
    );
    menu.SetTitle(title);

    char label[96];

    Format(
        label,
        sizeof(label),
        "Auto: [%s]",
        autoResume ? "ON" : "OFF"
    );
    menu.AddItem("auto", label, loaded ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    menu.AddItem("save_settings", "Save / Flow", loaded ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("restore_settings", "Restore", loaded ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("notify_settings", "Notify", loaded ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sync", "Sync Stocks", loaded ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("check", "Check");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_RSCPSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "auto"))
        {
            RSCP_SetAutoResume(client, !RSCP_IsAutoResumeEnabled(client));
            Menu_RSCPSettings(client);
        }
        else if (StrEqual(info, "save_settings"))
        {
            Menu_RSCPSaveSettings(client);
        }
        else if (StrEqual(info, "restore_settings"))
        {
            Menu_RSCPRestoreSettings(client);
        }
        else if (StrEqual(info, "notify_settings"))
        {
            Menu_RSCPNotifySettings(client);
        }
        else if (StrEqual(info, "sync"))
        {
            RSCP_SyncCurrentStocks(client, true);
            Menu_RSCPSettings(client);
        }
        else if (StrEqual(info, "check"))
        {
            RSCP_PrintIntegrationStatus(client);
            Menu_RSCPSettings(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void Menu_RSCPSaveSettings(int client)
{
    RSCP_EnsureConfig(client);

    int loadFlow = RSCP_GetIntSetting("loadIntervalFlow", 20);
    int stockFlow = RSCP_GetIntSetting("stockFlow", 5);
    float think = RSCP_GetFloatSetting("thinkInterval", 5.0);
    int horde = RSCP_GetIntSetting("hordeBehindFlow", 5);
    float panic = RSCP_GetFloatSetting("disablePanicDelay", 15.0);
    int refType = RSCP_GetIntSetting("getSurvFlowType", 1);
    bool incap = RSCP_GetBoolSetting("exclude_IncapSurv", false);
    bool dominated = RSCP_GetBoolSetting("exclude_DominatedSurv", false);
    bool noTank = RSCP_GetBoolSetting("noSave_DuringTankInPlay", true);
    int stopFlow = RSCP_GetIntSetting("noSave_AfterFlow", -1);

    Menu menu = new Menu(Handler_RSCPSaveSettings);

    char title[128];
    Format(
        title,
        sizeof(title),
        "== RSCP Save / Flow ==\nCheckpoint:%d%% | Stock:%d%%",
        loadFlow,
        stockFlow
    );
    menu.SetTitle(title);

    char label[96];

    Format(label, sizeof(label), "Checkpoint Flow: %d%%", loadFlow);
    menu.AddItem("load_flow", label);

    Format(label, sizeof(label), "Stock Flow: %d%%", stockFlow);
    menu.AddItem("stock_flow", label);

    Format(label, sizeof(label), "Think Interval: %.1fs", think);
    menu.AddItem("think", label);

    if (horde < 0)
        strcopy(label, sizeof(label), "Horde Fallback: OFF");
    else
        Format(label, sizeof(label), "Horde Fallback: %d%%", horde);
    menu.AddItem("horde", label);

    Format(label, sizeof(label), "Panic Delay: %.0fs", panic);
    menu.AddItem("panic", label);

    Format(label, sizeof(label), "Reference Survivor: %s", refType == 2 ? "BACK" : "FRONT");
    menu.AddItem("reference", label);

    Format(label, sizeof(label), "Exclude Incap: [%s]", incap ? "ON" : "OFF");
    menu.AddItem("incap", label);

    Format(label, sizeof(label), "Exclude Pinned: [%s]", dominated ? "ON" : "OFF");
    menu.AddItem("pinned", label);

    Format(label, sizeof(label), "No Save During Tank: [%s]", noTank ? "ON" : "OFF");
    menu.AddItem("tank", label);

    if (stopFlow < 0)
        strcopy(label, sizeof(label), "Stop Save After: OFF");
    else
        Format(label, sizeof(label), "Stop Save After: %d%%", stopFlow);
    menu.AddItem("stop_flow", label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_RSCPSaveSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "load_flow"))
        {
            int choices[8] = {5, 10, 15, 20, 25, 30, 40, 50};
            int next = RSCP_NextIntChoice(
                RSCP_GetIntSetting("loadIntervalFlow", 20),
                choices,
                sizeof(choices)
            );
            RSCP_WriteInt(client, "loadIntervalFlow", next);
        }
        else if (StrEqual(info, "stock_flow"))
        {
            int choices[7] = {1, 2, 3, 5, 10, 15, 20};
            int next = RSCP_NextIntChoice(
                RSCP_GetIntSetting("stockFlow", 5),
                choices,
                sizeof(choices)
            );
            RSCP_WriteInt(client, "stockFlow", next);
        }
        else if (StrEqual(info, "think"))
        {
            float choices[6] = {1.0, 2.0, 3.0, 5.0, 8.0, 10.0};
            float next = RSCP_NextFloatChoice(
                RSCP_GetFloatSetting("thinkInterval", 5.0),
                choices,
                sizeof(choices)
            );
            RSCP_WriteFloat(client, "thinkInterval", next);
        }
        else if (StrEqual(info, "horde"))
        {
            int choices[6] = {-1, 3, 5, 10, 15, 20};
            int next = RSCP_NextIntChoice(
                RSCP_GetIntSetting("hordeBehindFlow", 5),
                choices,
                sizeof(choices)
            );
            RSCP_WriteInt(client, "hordeBehindFlow", next);
        }
        else if (StrEqual(info, "panic"))
        {
            float choices[5] = {5.0, 10.0, 15.0, 20.0, 30.0};
            float next = RSCP_NextFloatChoice(
                RSCP_GetFloatSetting("disablePanicDelay", 15.0),
                choices,
                sizeof(choices)
            );
            RSCP_WriteFloat(client, "disablePanicDelay", next);
        }
        else if (StrEqual(info, "reference"))
        {
            int current = RSCP_GetIntSetting("getSurvFlowType", 1);
            RSCP_WriteInt(client, "getSurvFlowType", current == 2 ? 1 : 2);
        }
        else if (StrEqual(info, "incap"))
        {
            RSCP_ToggleBool(client, "exclude_IncapSurv", false);
        }
        else if (StrEqual(info, "pinned"))
        {
            RSCP_ToggleBool(client, "exclude_DominatedSurv", false);
        }
        else if (StrEqual(info, "tank"))
        {
            RSCP_ToggleBool(client, "noSave_DuringTankInPlay", true);
        }
        else if (StrEqual(info, "stop_flow"))
        {
            int choices[6] = {-1, 70, 80, 90, 95, 100};
            int next = RSCP_NextIntChoice(
                RSCP_GetIntSetting("noSave_AfterFlow", -1),
                choices,
                sizeof(choices)
            );
            RSCP_WriteInt(client, "noSave_AfterFlow", next);
        }

        Menu_RSCPSaveSettings(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_RSCPSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void Menu_RSCPRestoreSettings(int client)
{
    RSCP_EnsureConfig(client);

    int timing = RSCP_GetIntSetting("restoreTiming", 1);
    bool restoreHP = RSCP_GetBoolSetting("restoreHP", true);
    int hpAtLeast = RSCP_GetIntSetting("restoreHP_AtLeast", 80);
    int hpType = RSCP_GetIntSetting("restoreHP_Type", 0);
    int minWeapon = RSCP_GetIntSetting("giveWepapon_AtLeast", 2);
    float ammo = RSCP_GetFloatSetting("giveAmmo_Multiply", 1.0);
    bool fade = RSCP_GetBoolSetting("fadeOut_Restore", true);
    int behind = RSCP_GetIntSetting("prohibitBehindTime", 120);

    Menu menu = new Menu(Handler_RSCPRestoreSettings);
    menu.SetTitle("== RSCP Restore Settings ==");

    char label[96];

    Format(
        label,
        sizeof(label),
        "Restore Timing: %s",
        timing == 2 ? "LEAVE SAFEROOM" : "ROUND START"
    );
    menu.AddItem("timing", label);

    Format(label, sizeof(label), "Restore HP: [%s]", restoreHP ? "ON" : "OFF");
    menu.AddItem("hp", label);

    if (hpAtLeast < 0)
        strcopy(label, sizeof(label), "Minimum HP: OFF");
    else
        Format(label, sizeof(label), "Minimum HP: %d", hpAtLeast);
    menu.AddItem("hp_min", label);

    Format(label, sizeof(label), "HP Type: %d", hpType);
    menu.AddItem("hp_type", label);

    Format(label, sizeof(label), "Minimum Weapon: %d", minWeapon);
    menu.AddItem("weapon", label);

    if (ammo < 0.0)
        strcopy(label, sizeof(label), "Ammo Multiplier: KEEP");
    else
        Format(label, sizeof(label), "Ammo Multiplier: %.2fx", ammo);
    menu.AddItem("ammo", label);

    Format(label, sizeof(label), "Fade Restore: [%s]", fade ? "ON" : "OFF");
    menu.AddItem("fade", label);

    if (behind < 0)
        strcopy(label, sizeof(label), "Back-Spawn Protect: OFF");
    else
        Format(label, sizeof(label), "Back-Spawn Protect: %ds", behind);
    menu.AddItem("behind", label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_RSCPRestoreSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "timing"))
        {
            int current = RSCP_GetIntSetting("restoreTiming", 1);
            RSCP_WriteInt(client, "restoreTiming", current == 2 ? 1 : 2);
        }
        else if (StrEqual(info, "hp"))
        {
            RSCP_ToggleBool(client, "restoreHP", true);
        }
        else if (StrEqual(info, "hp_min"))
        {
            int choices[5] = {-1, 30, 50, 80, 100};
            int next = RSCP_NextIntChoice(
                RSCP_GetIntSetting("restoreHP_AtLeast", 80),
                choices,
                sizeof(choices)
            );
            RSCP_WriteInt(client, "restoreHP_AtLeast", next);
        }
        else if (StrEqual(info, "hp_type"))
        {
            int current = RSCP_GetIntSetting("restoreHP_Type", 0);
            RSCP_WriteInt(client, "restoreHP_Type", (current + 1) % 4);
        }
        else if (StrEqual(info, "weapon"))
        {
            int current = RSCP_GetIntSetting("giveWepapon_AtLeast", 2);
            RSCP_WriteInt(client, "giveWepapon_AtLeast", (current + 1) % 3);
        }
        else if (StrEqual(info, "ammo"))
        {
            float choices[6] = {-1.0, 0.0, 0.25, 0.50, 0.75, 1.0};
            float next = RSCP_NextFloatChoice(
                RSCP_GetFloatSetting("giveAmmo_Multiply", 1.0),
                choices,
                sizeof(choices)
            );
            RSCP_WriteFloat(client, "giveAmmo_Multiply", next);
        }
        else if (StrEqual(info, "fade"))
        {
            RSCP_ToggleBool(client, "fadeOut_Restore", true);
        }
        else if (StrEqual(info, "behind"))
        {
            int choices[6] = {-1, 30, 60, 120, 180, 300};
            int next = RSCP_NextIntChoice(
                RSCP_GetIntSetting("prohibitBehindTime", 120),
                choices,
                sizeof(choices)
            );
            RSCP_WriteInt(client, "prohibitBehindTime", next);
        }

        Menu_RSCPRestoreSettings(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_RSCPSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void Menu_RSCPNotifySettings(int client)
{
    RSCP_EnsureConfig(client);

    int announce = RSCP_GetIntSetting("saveAnnounce", 2);
    bool debug = RSCP_GetBoolSetting("debug", false);

    char saveSound[96];
    char restoreSound[96];

    if (!Everice_ReadFlatSetting(
        KIRIN_RSCP_CONFIG_FILE,
        "sndName_Notice",
        saveSound,
        sizeof(saveSound)
    ))
    {
        strcopy(saveSound, sizeof(saveSound), "\"EDIT_PLACE_PICK\"");
    }

    if (!Everice_ReadFlatSetting(
        KIRIN_RSCP_CONFIG_FILE,
        "sndName_Restore",
        restoreSound,
        sizeof(restoreSound)
    ))
    {
        strcopy(restoreSound, sizeof(restoreSound), "\"Event.LargeAreaRevealed\"");
    }

    Menu menu = new Menu(Handler_RSCPNotifySettings);

    char title[160];
    Format(
        title,
        sizeof(title),
        "== RSCP Notify ==\nSave:%s",
        announce == 0 ? "OFF" : (announce == 1 ? "CHAT" : "CHAT + SOUND")
    );
    menu.SetTitle(title);

    char label[128];

    Format(
        label,
        sizeof(label),
        "Save Announce: %s",
        announce == 0 ? "OFF" : (announce == 1 ? "CHAT" : "CHAT + SOUND")
    );
    menu.AddItem("announce", label);

    Format(label, sizeof(label), "Save Sound: %s", saveSound);
    menu.AddItem("save_sound", label, ITEMDRAW_DISABLED);

    Format(label, sizeof(label), "Restore Sound: %s", restoreSound);
    menu.AddItem("restore_sound", label, ITEMDRAW_DISABLED);

    Format(label, sizeof(label), "Debug: [%s]", debug ? "ON" : "OFF");
    menu.AddItem("debug", label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_RSCPNotifySettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "announce"))
        {
            int current = RSCP_GetIntSetting("saveAnnounce", 2);
            RSCP_WriteInt(client, "saveAnnounce", (current + 1) % 3);
        }
        else if (StrEqual(info, "debug"))
        {
            RSCP_ToggleBool(client, "debug", false);
        }

        Menu_RSCPNotifySettings(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_RSCPSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void Menu_RSCPCheckpointLibrary(int client)
{
    int flows[KIRIN_RSCP_MAX_LIBRARY];
    int count = RSCP_GetLibraryFlows(
        client,
        flows,
        sizeof(flows),
        true
    );

    int last = RSCP_GetLastRestoreFlow(client);

    Menu menu = new Menu(Handler_RSCPCheckpointLibrary);

    char title[128];
    Format(
        title,
        sizeof(title),
        "== RSCP Library ==\nCP:%d | Last:%d",
        count,
        last
    );
    menu.SetTitle(title);

    if (count <= 0)
    {
        menu.AddItem("_empty", "No restore point", ITEMDRAW_DISABLED);
    }
    else
    {
        for (int i = count - 1; i >= 0; i--)
        {
            char info[16];
            char label[80];

            IntToString(flows[i], info, sizeof(info));

            if (flows[i] == last)
                Format(label, sizeof(label), "%d%% [LAST]", flows[i]);
            else
                Format(label, sizeof(label), "%d%%", flows[i]);

            menu.AddItem(info, label);
        }
    }

    if (last >= 0)
        menu.AddItem("_previous", "Previous");
    else
        menu.AddItem("_previous", "Previous [NONE]", ITEMDRAW_DISABLED);

    menu.AddItem("_sync", "Sync Stocks");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_RSCPCheckpointLibrary(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "_previous"))
        {
            RSCP_RestorePrevious(client);
            Menu_RSCPCheckpointLibrary(client);
        }
        else if (StrEqual(info, "_sync"))
        {
            RSCP_SyncCurrentStocks(client, true);
            Menu_RSCPCheckpointLibrary(client);
        }
        else if (info[0] != '_')
        {
            g_iRscpSelectedFlow[client] = StringToInt(info);
            Menu_RSCPCheckpointDetail(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void Menu_RSCPCheckpointDetail(int client)
{
    int flow = g_iRscpSelectedFlow[client];

    Menu menu = new Menu(Handler_RSCPCheckpointDetail);

    char title[96];
    Format(title, sizeof(title), "== Restore Point ==\nFlow %d%%", flow);
    menu.SetTitle(title);

    menu.AddItem("restore", "Restore This Flow");
    menu.AddItem("previous", "Previous");
    menu.AddItem("info", "Flow Info");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_RSCPCheckpointDetail(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[24];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "restore"))
        {
            RSCP_RestoreFlow(client, g_iRscpSelectedFlow[client]);
            Menu_RSCPCheckpointDetail(client);
        }
        else if (StrEqual(info, "previous"))
        {
            RSCP_RestorePrevious(client);
            Menu_RSCPCheckpointDetail(client);
        }
        else if (StrEqual(info, "info"))
        {
            CPrintToChat(
                client,
                "{green}[Kirin RSCP] {default}Restore Library bucket: {olive}Flow %d%%{default}. Data posisi/HP/inventory datang dari VScript asal.",
                g_iRscpSelectedFlow[client]
            );
            Menu_RSCPCheckpointDetail(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_RSCPCheckpointLibrary(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

// -----------------------------------------------------------------------------
// 05. MAPS
// -----------------------------------------------------------------------------


void Menu_Maps(int client)
{
    Menu menu = new Menu(Handler_MapsMain);

    char current[64];
    GetCurrentMap(current, sizeof(current));

    bool rscpLoaded = RSCP_IsLoaded();

    int cpCount = 0;
    int latestFlow = -1;

    if (g_bMapUseRSCP)
    {
        int flows[KIRIN_RSCP_MAX_LIBRARY];

        if (rscpLoaded)
        {
            cpCount = RSCP_GetLibraryFlows(
                client,
                flows,
                sizeof(flows),
                true
            );

            if (cpCount > 0)
                latestFlow = flows[cpCount - 1];
        }
    }
    else
    {
        cpCount = g_iMapResumeCount;
    }

    char title[180];
    Format(
        title,
        sizeof(title),
        "== Maps ==\n%s | CP:%d",
        g_bMapUseRSCP ? "RSCP" : "MANUAL",
        cpCount
    );
    menu.SetTitle(title);

    char label[112];

    if (g_bMapUseRSCP && !rscpLoaded)
        Format(label, sizeof(label), "Backend: RSCP -> Manual");
    else if (!g_bMapUseRSCP && !rscpLoaded)
        Format(label, sizeof(label), "Backend: Manual");
    else
        Format(label, sizeof(label), "Backend: %s", g_bMapUseRSCP ? "RSCP" : "Manual");

    // Keep this selectable when RSCP disappears while active so one click can
    // safely return to Manual. Manual -> unavailable RSCP is blocked in handler.
    menu.AddItem("checkpoint_backend", label);

    if (g_bMapUseRSCP)
    {
        if (!rscpLoaded)
        {
            menu.AddItem(
                "resume_run",
                "Resume",
                ITEMDRAW_DISABLED
            );
        }
        else if (cpCount <= 0)
        {
            menu.AddItem(
                "resume_run",
                "Resume [NONE]",
                ITEMDRAW_DISABLED
            );
        }
        else
        {
            Format(
                label,
                sizeof(label),
                "Resume [Flow %d%%]",
                latestFlow
            );
            menu.AddItem("resume_run", label);
        }

        menu.AddItem(
            "manual_save",
            "Save CP [MANUAL ONLY]",
            ITEMDRAW_DISABLED
        );
    }
    else
    {
        if (g_iMapResumeCount > 0)
        {
            int checkpoint = MapResume_GetResumeRunIndex();

            if (checkpoint >= 0)
            {
                Format(
                    label,
                    sizeof(label),
                    "Resume [CP #%d]",
                    g_iMapResumeSerial[checkpoint]
                );
                menu.AddItem("resume_run", label);
            }
            else
            {
                menu.AddItem(
                    "resume_run",
                    "Resume [NONE]",
                    ITEMDRAW_DISABLED
                );
            }
        }
        else
        {
            menu.AddItem(
                "resume_run",
                "Resume [NONE]",
                ITEMDRAW_DISABLED
            );
        }

        menu.AddItem("manual_save", "Save CP");
    }

    if (g_bMapUseRSCP && !rscpLoaded)
    {
        menu.AddItem("checkpoint_library", "CP Library", ITEMDRAW_DISABLED);
        menu.AddItem("resume_settings", "CP Settings", ITEMDRAW_DISABLED);
    }
    else
    {
        menu.AddItem("checkpoint_library", "CP Library");
        menu.AddItem("resume_settings", "CP Settings");
    }
    menu.AddItem("current_map", "Current");
    menu.AddItem("campaigns", "Campaign");
    menu.AddItem("map_filter", "Filter");
    menu.AddItem("random_maps", "Random");
    menu.AddItem("recent_maps", "Recent");
    menu.AddItem("favorite_maps", "Favourite");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_MapsMain(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[40];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "checkpoint_backend"))
        {
            // RSCP -> Manual is always allowed. Manual -> missing RSCP is not.
            if (!g_bMapUseRSCP && !RSCP_IsLoaded())
            {
                RSCP_PrintIntegrationStatus(client);
                Menu_Maps(client);
                return 0;
            }

            g_bMapUseRSCP = !g_bMapUseRSCP;

            // MANUAL is the safe/default backend. Disable automatic RSCP restore
            // when leaving RSCP so both systems never restore the same wipe.
            if (!g_bMapUseRSCP && RSCP_IsLoaded())
                RSCP_SetAutoResume(client, false);

            if (!g_bMapUseRSCP && g_bMapResumePersist)
                MapResume_LoadPersistent();

            MapResume_SaveHistory();

            CPrintToChat(
                client,
                "{green}[Kirin CP] {default}Checkpoint backend: {olive}%s{default}.",
                g_bMapUseRSCP ? "RSCP" : "MANUAL"
            );

            Menu_Maps(client);
        }
        else if (StrEqual(info, "resume_run"))
        {
            if (g_bMapUseRSCP)
                RSCP_RestoreLatest(client);
            else
                MapResume_RestoreLatest(client);

            Menu_Maps(client);
        }
        else if (StrEqual(info, "manual_save"))
        {
            if (!g_bMapUseRSCP)
                MapResume_SaveCheckpoint(client, true);

            Menu_Maps(client);
        }
        else if (StrEqual(info, "checkpoint_library"))
        {
            if (g_bMapUseRSCP)
                Menu_RSCPCheckpointLibrary(client);
            else
                Menu_MapCheckpointLibrary(client);
        }
        else if (StrEqual(info, "resume_settings"))
        {
            if (g_bMapUseRSCP)
                Menu_RSCPSettings(client);
            else
                Menu_MapResumeSettings(client);
        }
        else if (StrEqual(info, "current_map"))
        {
            Menu_CurrentMap(client);
        }
        else if (StrEqual(info, "campaigns"))
        {
            Menu_MapCampaignCategories(client);
        }
        else if (StrEqual(info, "map_filter"))
        {
            Menu_MapFilter(client);
        }
        else if (StrEqual(info, "random_maps"))
        {
            Menu_MapRandom(client);
        }
        else if (StrEqual(info, "recent_maps"))
        {
            Menu_MapRecent(client);
        }
        else if (StrEqual(info, "favorite_maps"))
        {
            Menu_MapFavorites(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Command_SPMMain(client, 0);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void Menu_MapCampaignCategories(int client)
{
    Menu menu = new Menu(Handler_MapCampaignCategories);
    menu.SetTitle("== Campaigns ==");
    menu.AddItem("cat_l4d1", "Campaigns L4D1");
    menu.AddItem("cat_l4d2", "Campaigns L4D2");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_MapCampaignCategories(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[24];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "cat_l4d1"))
            Menu_SubL4D1(client);
        else if (StrEqual(info, "cat_l4d2"))
            Menu_SubL4D2(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void Menu_MapResumeSettings(int client)
{
    Menu menu = new Menu(Handler_MapResumeSettings);

    char title[160];
    char stepText[32];

    if (g_fMapResumeStep <= 0.0)
        Format(stepText, sizeof(stepText), "AUTO %.0f", MapResume_GetEffectiveAutoStep());
    else
        Format(stepText, sizeof(stepText), "%.0f", g_fMapResumeStep);

    Format(
        title,
        sizeof(title),
        "== CP Settings ==\n%s | CP:%d | Step:%s",
        g_sMapResumeModeNames[view_as<int>(g_eMapResumeMode)],
        g_iMapResumeCount,
        stepText
    );
    menu.SetTitle(title);

    char label[96];

    Format(label, sizeof(label), "Mode: %s", g_sMapResumeModeNames[view_as<int>(g_eMapResumeMode)]);
    menu.AddItem("mode", label);

    menu.AddItem("save_now", "Save Now");

    Format(label, sizeof(label), "Health: %s", g_bMapResumeRestoreHealth ? "ON" : "OFF");
    menu.AddItem("restore_health", label);

    Format(label, sizeof(label), "Inventory: %s", g_bMapResumeRestoreInventory ? "ON" : "OFF");
    menu.AddItem("restore_inventory", label);

    Format(label, sizeof(label), "Sound: %s", g_bMapResumeSound ? "ON" : "OFF");
    menu.AddItem("sound", label);

    Format(label, sizeof(label), "Persist: %s", g_bMapResumePersist ? "ON" : "OFF");
    menu.AddItem("persist", label);

    if (g_fMapResumeStep <= 0.0)
        Format(label, sizeof(label), "Step: Auto (%.0f)", MapResume_GetEffectiveAutoStep());
    else
        Format(label, sizeof(label), "Step: %.0f", g_fMapResumeStep);
    menu.AddItem("step", label);

    Format(label, sizeof(label), "Combat: %.0fs", g_fMapResumeCombatDelay);
    menu.AddItem("combat_delay", label);

    Format(label, sizeof(label), "SI Radius: %.0f", g_fMapResumeSafeRadius);
    menu.AddItem("safe_radius", label);

    Format(label, sizeof(label), "Max CP: %d", g_iMapResumeLimit);
    menu.AddItem("cp_limit", label);

    if (g_iMapResumeTargetSerial > 0)
    {
        Format(label, sizeof(label), "Target: CP #%d", g_iMapResumeTargetSerial);
        menu.AddItem("clear_target", label);
    }
    else
    {
        menu.AddItem("clear_target", "Target: Auto", ITEMDRAW_DISABLED);
    }

    menu.AddItem("clear_cp", "Clear CP");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_MapResumeSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "mode"))
        {
            g_eMapResumeMode = view_as<MapResumeMode>((view_as<int>(g_eMapResumeMode) + 1) % 5);
            MapResume_SaveHistory();
        }
        else if (StrEqual(info, "save_now"))
        {
            MapResume_SaveCheckpoint(client, true);
        }
        else if (StrEqual(info, "restore_health"))
        {
            g_bMapResumeRestoreHealth = !g_bMapResumeRestoreHealth;
            MapResume_SaveHistory();
        }
        else if (StrEqual(info, "restore_inventory"))
        {
            g_bMapResumeRestoreInventory = !g_bMapResumeRestoreInventory;
            MapResume_SaveHistory();
        }
        else if (StrEqual(info, "sound"))
        {
            g_bMapResumeSound = !g_bMapResumeSound;
            MapResume_SaveHistory();
        }
        else if (StrEqual(info, "persist"))
        {
            g_bMapResumePersist = !g_bMapResumePersist;
            MapResume_SaveHistory();

            if (g_bMapResumePersist && g_iMapResumeCount > 0)
                MapResume_SavePersistent();
        }
        else if (StrEqual(info, "step"))
        {
            Menu_MapResumeAutoStep(client);
            return 0;
        }
        else if (StrEqual(info, "combat_delay"))
        {
            if (g_fMapResumeCombatDelay < 4.0)
                g_fMapResumeCombatDelay = 5.0;
            else if (g_fMapResumeCombatDelay < 7.0)
                g_fMapResumeCombatDelay = 8.0;
            else if (g_fMapResumeCombatDelay < 10.0)
                g_fMapResumeCombatDelay = 12.0;
            else
                g_fMapResumeCombatDelay = 3.0;

            MapResume_SaveHistory();
        }
        else if (StrEqual(info, "safe_radius"))
        {
            if (g_fMapResumeSafeRadius < 600.0)
                g_fMapResumeSafeRadius = 700.0;
            else if (g_fMapResumeSafeRadius < 800.0)
                g_fMapResumeSafeRadius = 900.0;
            else if (g_fMapResumeSafeRadius < 1000.0)
                g_fMapResumeSafeRadius = 1200.0;
            else
                g_fMapResumeSafeRadius = 500.0;

            MapResume_SaveHistory();
        }
        else if (StrEqual(info, "cp_limit"))
        {
            if (g_iMapResumeLimit <= 4)
                g_iMapResumeLimit = 6;
            else if (g_iMapResumeLimit <= 6)
                g_iMapResumeLimit = 8;
            else if (g_iMapResumeLimit <= 8)
                g_iMapResumeLimit = 12;
            else
                g_iMapResumeLimit = 4;

            MapResume_TrimToLimit();
            MapResume_SaveHistory();
        }
        else if (StrEqual(info, "clear_target"))
        {
            g_iMapResumeTargetSerial = 0;

            if (g_bMapResumePersist && g_iMapResumeCount > 0)
                MapResume_SavePersistent();

            CPrintToChat(client, "{green}[Kirin CP] {default}Resume target kembali ke Auto Latest.");
        }
        else if (StrEqual(info, "clear_cp"))
        {
            MapResume_ClearCheckpoints(true);
            CPrintToChat(client, "{green}[Kirin CP] {default}Semua checkpoint map ini dibuang.");
        }

        Menu_MapResumeSettings(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void Menu_MapCheckpointLibrary(int client)
{
    Menu menu = new Menu(Handler_MapCheckpointLibrary);

    char current[64];
    GetCurrentMap(current, sizeof(current));

    char title[128];
    Format(title, sizeof(title), "== CP Library ==\n%s | %d saved", current, g_iMapResumeCount);
    menu.SetTitle(title);

    if (g_iMapResumeCount <= 0)
    {
        menu.AddItem("_none", "No CP", ITEMDRAW_DISABLED);
    }
    else
    {
        for (int i = g_iMapResumeCount - 1; i >= 0; i--)
        {
            char info[24], label[128];
            IntToString(i, info, sizeof(info));

            char targetMark[16];
            targetMark[0] = '\0';

            if (g_iMapResumeTargetSerial == g_iMapResumeSerial[i])
                strcopy(targetMark, sizeof(targetMark), " | TGT");

            if (g_fMapResumeFlowPct[i] >= 0.0)
            {
                Format(
                    label,
                    sizeof(label),
                    "#%d | %.0f%% | %s%s",
                    g_iMapResumeSerial[i],
                    g_fMapResumeFlowPct[i],
                    g_bMapResumeSafe[i] ? "SAFE" : "MANUAL",
                    targetMark
                );
            }
            else
            {
                Format(
                    label,
                    sizeof(label),
                    "#%d | R%.0f | %s%s",
                    g_iMapResumeSerial[i],
                    g_fMapResumeMetric[i],
                    g_bMapResumeSafe[i] ? "SAFE" : "MANUAL",
                    targetMark
                );
            }

            menu.AddItem(info, label);
        }
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_MapCheckpointLibrary(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[24];
        menu.GetItem(item, info, sizeof(info));

        int checkpoint = StringToInt(info);

        if (checkpoint >= 0 && checkpoint < g_iMapResumeCount)
        {
            g_iMapResumeMenuCheckpoint[client] = checkpoint + 1;
            Menu_MapCheckpointDetail(client);
        }
        else
        {
            Menu_MapCheckpointLibrary(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}


void Menu_MapCheckpointDetail(int client)
{
    int checkpoint = g_iMapResumeMenuCheckpoint[client] - 1;

    if (checkpoint < 0 || checkpoint >= g_iMapResumeCount)
    {
        g_iMapResumeMenuCheckpoint[client] = 0;
        Menu_MapCheckpointLibrary(client);
        return;
    }

    Menu menu = new Menu(Handler_MapCheckpointDetail);

    char title[192];
    int survivorCount = MapResume_CountCheckpointSurvivors(checkpoint);

    if (g_fMapResumeFlowPct[checkpoint] >= 0.0)
    {
        Format(
            title,
            sizeof(title),
            "== Checkpoint #%d ==\nFlow:%.0f%% | %s | Survivors:%d",
            g_iMapResumeSerial[checkpoint],
            g_fMapResumeFlowPct[checkpoint],
            g_bMapResumeSafe[checkpoint] ? "SAFE" : "MANUAL",
            survivorCount
        );
    }
    else
    {
        Format(
            title,
            sizeof(title),
            "== Checkpoint #%d ==\nRoute:%.0f | %s | Survivors:%d",
            g_iMapResumeSerial[checkpoint],
            g_fMapResumeMetric[checkpoint],
            g_bMapResumeSafe[checkpoint] ? "SAFE" : "MANUAL",
            survivorCount
        );
    }

    menu.SetTitle(title);
    menu.AddItem("restore", "Restore This Checkpoint");

    if (g_iMapResumeTargetSerial == g_iMapResumeSerial[checkpoint])
        menu.AddItem("target", "Resume Target [SELECTED]");
    else
        menu.AddItem("target", "Set As Resume Target");

    menu.AddItem("info", "Checkpoint Info");
    menu.AddItem("delete", "Delete Checkpoint");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_MapCheckpointDetail(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        int checkpoint = g_iMapResumeMenuCheckpoint[client] - 1;

        if (checkpoint < 0 || checkpoint >= g_iMapResumeCount)
        {
            g_iMapResumeMenuCheckpoint[client] = 0;
            Menu_MapCheckpointLibrary(client);
            return 0;
        }

        char info[24];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "restore"))
        {
            MapResume_RestoreCheckpoint(client, checkpoint);
            Menu_MapCheckpointDetail(client);
        }
        else if (StrEqual(info, "target"))
        {
            int serial = g_iMapResumeSerial[checkpoint];

            if (g_iMapResumeTargetSerial == serial)
            {
                g_iMapResumeTargetSerial = 0;
                CPrintToChat(client, "{green}[Kirin CP] {default}Resume target kembali ke Auto Latest.");
            }
            else
            {
                g_iMapResumeTargetSerial = serial;
                CPrintToChat(
                    client,
                    "{green}[Kirin CP] {default}Checkpoint {olive}#%d{default} dijadikan Resume Target.",
                    serial
                );
            }

            if (g_bMapResumePersist)
                MapResume_SavePersistent();

            Menu_MapCheckpointDetail(client);
        }
        else if (StrEqual(info, "info"))
        {
            MapResume_PrintCheckpointInfo(client, checkpoint);
            Menu_MapCheckpointDetail(client);
        }
        else if (StrEqual(info, "delete"))
        {
            int serial = g_iMapResumeSerial[checkpoint];

            if (MapResume_DeleteCheckpointAt(checkpoint, true))
            {
                CPrintToChat(
                    client,
                    "{green}[Kirin CP] {default}Checkpoint {olive}#%d{default} dibuang.",
                    serial
                );
            }

            g_iMapResumeMenuCheckpoint[client] = 0;
            Menu_MapCheckpointLibrary(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        g_iMapResumeMenuCheckpoint[client] = 0;
        Menu_MapCheckpointLibrary(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}


void Menu_MapResumeAutoStep(int client)
{
    Menu menu = new Menu(Handler_MapResumeAutoStep);

    char title[128];
    if (g_fMapResumeStep <= 0.0)
    {
        Format(
            title,
            sizeof(title),
            "== Auto Checkpoint Step ==\nAdaptive now: %.0f units",
            MapResume_GetEffectiveAutoStep()
        );
    }
    else
    {
        Format(title, sizeof(title), "== Auto Checkpoint Step ==\nCurrent: %.0f units", g_fMapResumeStep);
    }
    menu.SetTitle(title);

    menu.AddItem("0", "0 - Adaptive to map length");
    menu.AddItem("100", "100 units");
    menu.AddItem("200", "200 units");
    menu.AddItem("300", "300 units");
    menu.AddItem("400", "400 units");
    menu.AddItem("500", "500 units");
    menu.AddItem("750", "750 units");
    menu.AddItem("1000", "1000 units");
    menu.AddItem("1250", "1250 units");
    menu.AddItem("1500", "1500 units");
    menu.AddItem("1750", "1750 units");
    menu.AddItem("2000", "2000 units");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_MapResumeAutoStep(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[16];
        menu.GetItem(item, info, sizeof(info));

        g_fMapResumeStep = StringToFloat(info);

        if (g_fMapResumeStep < 0.0)
            g_fMapResumeStep = 0.0;
        else if (g_fMapResumeStep > 2000.0)
            g_fMapResumeStep = 2000.0;

        MapResume_SaveHistory();

        if (g_fMapResumeStep <= 0.0)
        {
            CPrintToChat(
                client,
                "{green}[Kirin CP] {default}Auto Step: {olive}Adaptive{default} | Current {blue}%.0f units{default}.",
                MapResume_GetEffectiveAutoStep()
            );
        }
        else
        {
            CPrintToChat(
                client,
                "{green}[Kirin CP] {default}Auto Step: {blue}%.0f units{default}.",
                g_fMapResumeStep
            );
        }

        Menu_MapResumeAutoStep(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_MapResumeSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void Menu_CurrentMap(int client)
{
    Menu menu = new Menu(Handler_CurrentMap);

    char current[64], display[96];
    GetCurrentMap(current, sizeof(current));
    Map_GetDisplayName(current, display, sizeof(display));

    char title[160];
    Format(title, sizeof(title), "== Current ==\n%s | %s", display, current);
    menu.SetTitle(title);

    menu.AddItem("info", "Info");
    menu.AddItem("restart", "Restart");

    char adjacent[64];

    if (Map_GetAdjacentChapter(current, -1, adjacent, sizeof(adjacent)))
        menu.AddItem("previous", "Previous");
    else
        menu.AddItem("previous", "Previous [NONE]", ITEMDRAW_DISABLED);

    if (Map_GetAdjacentChapter(current, 1, adjacent, sizeof(adjacent)))
        menu.AddItem("next", "Next");
    else
        menu.AddItem("next", "Next [NONE]", ITEMDRAW_DISABLED);

    menu.AddItem("save_cp", "Sync CP");

    char favLabel[96];
    Format(
        favLabel,
        sizeof(favLabel),
        "Favourite: %s",
        MapHistory_IsFavorite(current) ? "Remove" : "Add"
    );
    menu.AddItem("favorite", favLabel);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_CurrentMap(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[24], current[64], adjacent[64];
        menu.GetItem(item, info, sizeof(info));
        GetCurrentMap(current, sizeof(current));

        if (StrEqual(info, "info"))
        {
            char display[96];
            Map_GetDisplayName(current, display, sizeof(display));

            int flows[KIRIN_RSCP_MAX_LIBRARY];
            int count = RSCP_IsLoaded()
                ? RSCP_GetLibraryFlows(client, flows, sizeof(flows), true)
                : 0;

            CPrintToChat(
                client,
                "{green}[Kirin Map] {default}%s {olive}(%s){default} | RSCP:%s | Library:%d",
                display,
                current,
                RSCP_IsLoaded() ? (RSCP_IsAutoResumeEnabled(client) ? "AUTO" : "MANUAL") : "MISSING",
                count
            );
        }
        else if (StrEqual(info, "restart"))
        {
            Map_ChangeTo(current);
            return 0;
        }
        else if (StrEqual(info, "previous"))
        {
            if (Map_GetAdjacentChapter(current, -1, adjacent, sizeof(adjacent)))
            {
                Map_ChangeTo(adjacent);
                return 0;
            }
        }
        else if (StrEqual(info, "next"))
        {
            if (Map_GetAdjacentChapter(current, 1, adjacent, sizeof(adjacent)))
            {
                Map_ChangeTo(adjacent);
                return 0;
            }
        }
        else if (StrEqual(info, "save_cp"))
        {
            RSCP_SyncCurrentStocks(client, true);
        }
        else if (StrEqual(info, "favorite"))
        {
            MapHistory_ToggleFavorite(current);
        }

        Menu_CurrentMap(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void Menu_MapFilter(int client)
{
    Menu menu = new Menu(Handler_MapFilter);
    menu.SetTitle("== Filter ==");
    menu.AddItem("first", "First");
    menu.AddItem("middle", "Middle");
    menu.AddItem("finale", "Finale");
    menu.AddItem("l4d1", "L4D1");
    menu.AddItem("l4d2", "L4D2");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_MapFilter(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[16];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "first"))
            Menu_MapFilterList(client, 0, 0);
        else if (StrEqual(info, "middle"))
            Menu_MapFilterList(client, 1, 0);
        else if (StrEqual(info, "finale"))
            Menu_MapFilterList(client, 2, 0);
        else if (StrEqual(info, "l4d1"))
            Menu_MapFilterList(client, -1, 1);
        else if (StrEqual(info, "l4d2"))
            Menu_MapFilterList(client, -1, 2);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void Menu_MapFilterList(int client, int chapterType, int game)
{
    Menu menu = new Menu(Handler_MapDirectSelection);

    char title[96];

    if (chapterType == 0)
        strcopy(title, sizeof(title), "== First Chapters ==");
    else if (chapterType == 1)
        strcopy(title, sizeof(title), "== Middle Chapters ==");
    else if (chapterType == 2)
        strcopy(title, sizeof(title), "== Finale Maps ==");
    else if (game == 1)
        strcopy(title, sizeof(title), "== All L4D1 Maps ==");
    else
        strcopy(title, sizeof(title), "== All L4D2 Maps ==");

    menu.SetTitle(title);

    for (int i = 0; i < sizeof(g_sOfficialMapCodes); i++)
    {
        if (chapterType >= 0 && g_iOfficialMapType[i] != chapterType)
            continue;

        if (game > 0 && g_iOfficialMapGame[i] != game)
            continue;

        menu.AddItem(g_sOfficialMapCodes[i], g_sOfficialMapNames[i]);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_MapDirectSelection(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char map[64];
        menu.GetItem(item, map, sizeof(map));

        Map_ChangeTo(map);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_MapFilter(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void Menu_MapRandom(int client)
{
    Menu menu = new Menu(Handler_MapRandom);
    menu.SetTitle("== Random ==");
    menu.AddItem("all", "All");
    menu.AddItem("l4d1", "L4D1");
    menu.AddItem("l4d2", "L4D2");
    menu.AddItem("finale", "Finale");
    menu.AddItem("first", "First");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_MapRandom(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[16], map[64];
        menu.GetItem(item, info, sizeof(info));

        int type = -1;
        int game = 0;

        if (StrEqual(info, "l4d1"))
            game = 1;
        else if (StrEqual(info, "l4d2"))
            game = 2;
        else if (StrEqual(info, "finale"))
            type = 2;
        else if (StrEqual(info, "first"))
            type = 0;

        if (Map_GetRandomOfficial(type, game, map, sizeof(map)))
            Map_ChangeTo(map);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void Menu_MapRecent(int client)
{
    Menu menu = new Menu(Handler_MapRecent);
    menu.SetTitle("== Recent Maps ==");

    if (g_hMapRecent == null || g_hMapRecent.Length <= 0)
    {
        menu.AddItem("_none", "No recent maps", ITEMDRAW_DISABLED);
    }
    else
    {
        for (int i = g_hMapRecent.Length - 1; i >= 0; i--)
        {
            char map[64], display[96];
            g_hMapRecent.GetString(i, map, sizeof(map));
            Map_GetDisplayName(map, display, sizeof(display));
            menu.AddItem(map, display);
        }
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_MapRecent(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char map[64];
        menu.GetItem(item, map, sizeof(map));

        if (map[0] != '_')
            Map_ChangeTo(map);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void Menu_MapFavorites(int client)
{
    Menu menu = new Menu(Handler_MapFavorites);
    menu.SetTitle("== Favourite Maps ==");

    if (g_hMapFavorites == null || g_hMapFavorites.Length <= 0)
    {
        menu.AddItem("_none", "No favourite maps", ITEMDRAW_DISABLED);
    }
    else
    {
        for (int i = 0; i < g_hMapFavorites.Length; i++)
        {
            char map[64], display[96];
            g_hMapFavorites.GetString(i, map, sizeof(map));
            Map_GetDisplayName(map, display, sizeof(display));
            menu.AddItem(map, display);
        }
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_MapFavorites(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char map[64];
        menu.GetItem(item, map, sizeof(map));

        if (map[0] != '_')
            Map_ChangeTo(map);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}


void Menu_SubL4D2(int client) {
    g_iKirinCampaignMenuParent[client] = 2;
    Menu menu = new Menu(Handler_L4D2Campaigns); 
    menu.SetTitle("== Select Maps (L4D2) ==");

    menu.AddItem("map_dc", "Dead Center");
    menu.AddItem("map_tp", "The Passing");
    menu.AddItem("map_dcarn", "Dark Carnival");
    menu.AddItem("map_sf", "Swamp Fever");
    menu.AddItem("map_hr", "Hard Rain");
    menu.AddItem("map_pr", "The Parish");
    menu.AddItem("map_cs", "Cold Steam");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SubL4D1(int client) {
    g_iKirinCampaignMenuParent[client] = 1;
    Menu menu = new Menu(Handler_L4D1Campaigns); 
    menu.SetTitle("== Select Maps (L4D1) ==");

    menu.AddItem("map_nm", "No Mercy");
    menu.AddItem("map_cc", "Crash Course");
    menu.AddItem("map_dt", "Death Toll");
    menu.AddItem("map_da", "Dead Air");
    menu.AddItem("map_bh", "Blood Harvest");
    menu.AddItem("map_ts", "The Sacrifice");
    menu.AddItem("map_tls", "The Last Stand");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapDeadCenter(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== Dead Center ==");
    menu.AddItem("c1m1_hotel", "Hotel");
    menu.AddItem("c1m2_streets", "Streets");
    menu.AddItem("c1m3_mall", "Mall");
    menu.AddItem("c1m4_atrium", "Atrium (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapThePassing(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== The Passing ==");
    menu.AddItem("c6m1_riverbank", "Riverbank");
    menu.AddItem("c6m2_bedlam", "Underground");
    menu.AddItem("c6m3_port", "Port (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapDarkCarnival(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== Dark Carnival ==");
    menu.AddItem("c2m1_highway", "Highway");
    menu.AddItem("c2m2_fairgrounds", "Fairgrounds");
    menu.AddItem("c2m3_coaster", "Coaster");
    menu.AddItem("c2m4_barns", "Barns");
    menu.AddItem("c2m5_concert", "Concert (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapSwampFever(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== Swamp Fever ==");
    menu.AddItem("c3m1_plankcountry", "Plank Country");
    menu.AddItem("c3m2_swamp", "Swamp");
    menu.AddItem("c3m3_shantytown", "Shanty Town");
    menu.AddItem("c3m4_plantation", "Plantation (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapHardRain(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== Hard Rain ==");
    menu.AddItem("c4m1_milltown_a", "Milltown");
    menu.AddItem("c4m2_sugarmill_a", "Sugar Mill");
    menu.AddItem("c4m3_sugarmill_b", "Mill Escape");
    menu.AddItem("c4m4_milltown_b", "Return to Town");
    menu.AddItem("c4m5_milltown_escape", "Town Escape (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapTheParish(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== The Parish ==");
    menu.AddItem("c5m1_waterfront", "Waterfront");
    menu.AddItem("c5m2_park", "Park");
    menu.AddItem("c5m3_cemetery", "Cemetery");
    menu.AddItem("c5m4_quarter", "Quarter");
    menu.AddItem("c5m5_bridge", "Bridge (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapColdSteam(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== Cold Steam ==");
    menu.AddItem("c13m1_alpinecreek", "Alpine Creek");
    menu.AddItem("c13m2_southpinedraw", "South Pine Draw");
    menu.AddItem("c13m3_memorialbridge", "Memorial Bridge");
    menu.AddItem("c13m4_cutthroatcreek", "Cutthroat (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_L4D2Campaigns(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        // Semak mana satu kempen yang diklik
        if (StrEqual(info, "map_dc"))        Menu_MapDeadCenter(client);
        else if (StrEqual(info, "map_tp"))   Menu_MapThePassing(client);
        else if (StrEqual(info, "map_dcarn")) Menu_MapDarkCarnival(client);
        else if (StrEqual(info, "map_sf"))    Menu_MapSwampFever(client);
        else if (StrEqual(info, "map_hr"))    Menu_MapHardRain(client);
        else if (StrEqual(info, "map_pr"))    Menu_MapTheParish(client);
        else if (StrEqual(info, "map_cs"))    Menu_MapColdSteam(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_MapCampaignCategories(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
}

void Menu_MapNoMercy(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== No Mercy ==");
    menu.AddItem("c8m1_apartment", "Apartments");
    menu.AddItem("c8m2_subway", "Subway");
    menu.AddItem("c8m3_sewers", "Sewers");
    menu.AddItem("c8m4_interior", "Hospital");
    menu.AddItem("c8m5_rooftop", "Rooftop (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapCrashCourse(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== Crash Course ==");
    menu.AddItem("c9m1_alleys", "The Alleys");
    menu.AddItem("c9m2_lots", "Truck Depot (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapDeathToll(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== Death Toll ==");
    menu.AddItem("c10m1_caves", "The Caves");
    menu.AddItem("c10m2_drainage", "The Drainage");
    menu.AddItem("c10m3_ranchhouse", "The Church");
    menu.AddItem("c10m4_mainstreet", "The Town");
    menu.AddItem("c10m5_houseboat", "Boathouse (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapDeadAir(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== Dead Air ==");
    menu.AddItem("c11m1_greenhouse", "Greenhouse");
    menu.AddItem("c11m2_offices", "The Crane");
    menu.AddItem("c11m3_garage", "Construction");
    menu.AddItem("c11m4_terminal", "Terminal");
    menu.AddItem("c11m5_runway", "Runway (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapBloodHarvest(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== Blood Harvest ==");
    menu.AddItem("c12m1_hilltop", "Hilltop");
    menu.AddItem("c12m2_traintunnel", "Train Tunnel");
    menu.AddItem("c12m3_bridge", "Bridge");
    menu.AddItem("c12m4_barn", "The Station");
    menu.AddItem("c12m5_cornfield", "Farmhouse (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapTheSacrifice(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== The Sacrifice ==");
    menu.AddItem("c7m1_docks", "The Docks");
    menu.AddItem("c7m2_barge", "The Barge");
    menu.AddItem("c7m3_port", "The Port (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapTheLastStand(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== The Last Stand ==");
    menu.AddItem("c14m1_junkyard", "The Junkyard");
    menu.AddItem("c14m2_lighthouse", "Lighthouse (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_L4D1Campaigns(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "map_nm")) Menu_MapNoMercy(client);
        else if (StrEqual(info, "map_cc")) Menu_MapCrashCourse(client);
        else if (StrEqual(info, "map_dt")) Menu_MapDeathToll(client);
        else if (StrEqual(info, "map_da")) Menu_MapDeadAir(client);
        else if (StrEqual(info, "map_bh")) Menu_MapBloodHarvest(client);
        else if (StrEqual(info, "map_ts")) Menu_MapTheSacrifice(client);
        else if (StrEqual(info, "map_tls")) Menu_MapTheLastStand(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_MapCampaignCategories(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
}

public int Handler_MapsAction(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char map[64];
        menu.GetItem(item, map, sizeof(map));
        
        Map_ChangeTo(map);
    } 
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        // Patah balik ke menu kategori map (L4D1/L4D2)
        if (g_iKirinCampaignMenuParent[client] == 1)
            Menu_SubL4D1(client);
        else if (g_iKirinCampaignMenuParent[client] == 2)
            Menu_SubL4D2(client);
        else
            Menu_MapCampaignCategories(client); 
    } 
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
}


