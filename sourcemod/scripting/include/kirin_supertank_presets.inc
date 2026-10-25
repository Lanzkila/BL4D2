#if defined _kirin_supertank_presets_included
    #endinput
#endif
#define _kirin_supertank_presets_included
#pragma semicolon 1

int g_iSTXSnapshotSerial;

void STX_PresetRoot(char[] path, int maxlen)
{
    BuildPath(Path_SM, path, maxlen, "data/kirin_supertank_presets");
}

void STX_PresetPath(int slot, char[] path, int maxlen)
{
    char root[PLATFORM_MAX_PATH]; STX_PresetRoot(root, sizeof(root));
    if (slot == 0) Format(path, maxlen, "%s/original", root);
    else Format(path, maxlen, "%s/preset_%02d", root, slot);
}

void STX_ConfigPath(int index, char[] path, int maxlen)
{
    if (index == 0) strcopy(path, maxlen, EVERICE_ST_GENERAL_CONFIG);
    else if (index == 1) strcopy(path, maxlen, EVERICE_ST_TANK_CONFIG);
    else if (index == 2) strcopy(path, maxlen, EVERICE_ST_POWER_CONFIG);
    else Everice_GetCustomConfigPath(index - 2, path, maxlen);
}

bool STX_FileHash(const char[] path, int &size, int &hash)
{
    size = FileSize(path);
    hash = 0x811C9DC5;
    if (size < 0 || size > 2097152) return false;
    File input = OpenFile(path, "rb");
    if (input == null) return false;
    int buffer[256], remaining = size;
    while (remaining > 0)
    {
        int read = input.Read(buffer, remaining > sizeof(buffer) ? sizeof(buffer) : remaining, 1);
        if (read <= 0) { delete input; return false; }
        for (int i = 0; i < read; i++) hash = (hash ^ (buffer[i] & 255)) * 16777619;
        remaining -= read;
    }
    delete input;
    return true;
}

bool STX_CopyFile(const char[] source, const char[] destination)
{
    int size = FileSize(source);
    if (size < 0 || size > 2097152) return false;
    File input = OpenFile(source, "rb");
    if (input == null) return false;
    File output = OpenFile(destination, "wb");
    if (output == null) { delete input; return false; }
    int buffer[256], remaining = size;
    bool ok = true;
    while (remaining > 0)
    {
        int read = input.Read(buffer, remaining > sizeof(buffer) ? sizeof(buffer) : remaining, 1);
        if (read <= 0 || !output.Write(buffer, read, 1)) { ok = false; break; }
        remaining -= read;
    }
    if (!output.Flush()) ok = false;
    delete output; delete input;
    if (!ok) DeleteFile(destination);
    return ok;
}

bool STX_SaveSnapshot(const char[] directory, const char[] name)
{
    char root[PLATFORM_MAX_PATH], manifest[PLATFORM_MAX_PATH];
    STX_PresetRoot(root, sizeof(root));
    char dataDirectory[PLATFORM_MAX_PATH]; BuildPath(Path_SM, dataDirectory, sizeof(dataDirectory), "data");
    if (!DirExists(dataDirectory) && !CreateDirectory(dataDirectory, 511)) return false;
    if ((!DirExists(root) && !CreateDirectory(root, 511))
        || (!DirExists(directory) && !CreateDirectory(directory, 511))) return false;
    Format(manifest, sizeof(manifest), "%s/manifest.txt", directory);
    if (FileExists(manifest) || !STX_ConfigFilesExist()) return false;

    KeyValues kv = new KeyValues("KirinSuperTankPreset");
    kv.SetNum("schema", 1);
    kv.SetNum("created", GetTime());
    kv.SetString("name", name);
    char token[48]; Format(token, sizeof(token), "%d-%d-%d", GetTime(), GetGameTickCount(), ++g_iSTXSnapshotSerial);
    kv.SetString("token", token);
    kv.JumpToKey("files", true);
    bool ok = true;
    for (int index = 0; index < STX_CONFIG_FILES; index++)
    {
        char key[8], source[PLATFORM_MAX_PATH], target[PLATFORM_MAX_PATH];
        IntToString(index, key, sizeof(key));
        STX_ConfigPath(index, source, sizeof(source));
        kv.JumpToKey(key, true);
        bool present = FileExists(source);
        kv.SetNum("present", present ? 1 : 0);
        if (present)
        {
            int size, hash, copySize, copyHash;
            Format(target, sizeof(target), "%s/file_%02d.txt", directory, index);
            if (!STX_FileHash(source, size, hash) || !STX_CopyFile(source, target)
                || !STX_FileHash(target, copySize, copyHash) || size != copySize || hash != copyHash)
                ok = false;
            else { kv.SetNum("size", size); kv.SetNum("hash", hash); }
        }
        kv.GoBack();
        if (!ok) break;
    }
    kv.Rewind();
    // A completed manifest is published last. A partial snapshot cannot load.
    if (ok)
    {
        char temporary[PLATFORM_MAX_PATH]; Format(temporary, sizeof(temporary), "%s/manifest.new", directory);
        ok = kv.ExportToFile(temporary) && RenameFile(manifest, temporary);
        if (!ok) DeleteFile(temporary);
    }
    delete kv;
    return ok;
}

bool STX_ValidateSnapshot(const char[] directory, bool present[STX_CONFIG_FILES])
{
    char manifest[PLATFORM_MAX_PATH]; Format(manifest, sizeof(manifest), "%s/manifest.txt", directory);
    KeyValues kv = new KeyValues("KirinSuperTankPreset");
    bool ok = kv.ImportFromFile(manifest) && kv.GetNum("schema") == 1 && kv.JumpToKey("files");
    if (!ok) { delete kv; return false; }
    for (int index = 0; index < STX_CONFIG_FILES; index++)
    {
        char key[8]; IntToString(index, key, sizeof(key));
        if (!kv.JumpToKey(key)) { ok = false; break; }
        int exists = kv.GetNum("present", -1);
        if ((exists != 0 && exists != 1) || (index < 3 && exists != 1)) { ok = false; break; }
        present[index] = exists == 1;
        if (present[index])
        {
            char path[PLATFORM_MAX_PATH]; Format(path, sizeof(path), "%s/file_%02d.txt", directory, index);
            int size, hash;
            if (!STX_FileHash(path, size, hash) || kv.GetNum("size", -1) != size || kv.GetNum("hash") != hash)
                ok = false;
        }
        kv.GoBack();
        if (!ok) break;
    }
    delete kv;
    return ok;
}

bool STX_EnsureOriginal()
{
    char directory[PLATFORM_MAX_PATH], manifest[PLATFORM_MAX_PATH];
    STX_PresetPath(0, directory, sizeof(directory));
    Format(manifest, sizeof(manifest), "%s/manifest.txt", directory);
    if (!FileExists(manifest) && !STX_SaveSnapshot(directory, "Original - before first menu edit")) return false;
    bool present[STX_CONFIG_FILES];
    return STX_ValidateSnapshot(directory, present);
}

bool STX_RollbackFiles(const bool oldMoved[STX_CONFIG_FILES], const bool newMoved[STX_CONFIG_FILES])
{
    bool ok = true;
    for (int index = 0; index < STX_CONFIG_FILES; index++)
    {
        char path[PLATFORM_MAX_PATH], old[PLATFORM_MAX_PATH], staged[PLATFORM_MAX_PATH];
        STX_ConfigPath(index, path, sizeof(path));
        Format(old, sizeof(old), "%s.kirin-st-old", path);
        Format(staged, sizeof(staged), "%s.kirin-st-new", path);
        if (newMoved[index] && !DeleteFile(path)) ok = false;
        if (oldMoved[index] && !RenameFile(path, old)) ok = false;
        if (FileExists(staged)) DeleteFile(staged);
    }
    return ok;
}

bool STX_LoadSnapshot(int client, const char[] directory)
{
    if (!STX_CanEdit(client)) return false;
    bool present[STX_CONFIG_FILES];
    if (!STX_ValidateSnapshot(directory, present))
    {
        CPrintToChat(client, "{olive}[SuperTank]{default} {red}Preset tidak lengkap atau checksum tidak sepadan; config tidak diubah.");
        return false;
    }
    // Never overwrite evidence of an interrupted operation.
    for (int index = 0; index < STX_CONFIG_FILES; index++)
    {
        char path[PLATFORM_MAX_PATH], old[PLATFORM_MAX_PATH], staged[PLATFORM_MAX_PATH];
        STX_ConfigPath(index, path, sizeof(path));
        Format(old, sizeof(old), "%s.kirin-st-old", path);
        Format(staged, sizeof(staged), "%s.kirin-st-new", path);
        if (FileExists(old) || FileExists(staged))
        {
            CPrintToChat(client, "{olive}[SuperTank]{default} {red}Ada operasi config terganggu (.kirin-st-old/new); pulihkan fail itu dahulu.");
            return false;
        }
    }
    char root[PLATFORM_MAX_PATH], backup[PLATFORM_MAX_PATH];
    STX_PresetRoot(root, sizeof(root));
    Format(backup, sizeof(backup), "%s/before_load_%d_%d", root, GetTime(), ++g_iSTXSnapshotSerial);
    if (!STX_SaveSnapshot(backup, "Automatic backup before preset load"))
    {
        CPrintToChat(client, "{olive}[SuperTank]{default} {red}Backup sebelum load gagal; config tidak diubah.");
        return false;
    }

    g_bSTXRestoring = true;
    bool oldMoved[STX_CONFIG_FILES], newMoved[STX_CONFIG_FILES];
    bool ok = true;
    for (int index = 0; index < STX_CONFIG_FILES; index++)
    {
        if (!present[index]) continue;
        char path[PLATFORM_MAX_PATH], staged[PLATFORM_MAX_PATH], source[PLATFORM_MAX_PATH];
        STX_ConfigPath(index, path, sizeof(path));
        Format(staged, sizeof(staged), "%s.kirin-st-new", path);
        Format(source, sizeof(source), "%s/file_%02d.txt", directory, index);
        int a, b, c, d;
        if (!STX_CopyFile(source, staged) || !STX_FileHash(source, a, b)
            || !STX_FileHash(staged, c, d) || a != c || b != d) { ok = false; break; }
    }
    if (ok)
    {
        for (int index = 0; index < STX_CONFIG_FILES; index++)
        {
            char path[PLATFORM_MAX_PATH], old[PLATFORM_MAX_PATH], staged[PLATFORM_MAX_PATH];
            STX_ConfigPath(index, path, sizeof(path));
            Format(old, sizeof(old), "%s.kirin-st-old", path);
            Format(staged, sizeof(staged), "%s.kirin-st-new", path);
            if (FileExists(path))
            {
                if (!RenameFile(old, path)) { ok = false; break; }
                oldMoved[index] = true;
            }
            if (present[index])
            {
                if (!RenameFile(path, staged)) { ok = false; break; }
                newMoved[index] = true;
            }
        }
    }
    if (ok) ok = STX_Reload(client, false);
    if (!ok)
    {
        bool rolledBack = STX_RollbackFiles(oldMoved, newMoved);
        if (rolledBack) STX_Reload(client, false);
        CPrintToChat(client, "{olive}[SuperTank]{default} {red}%s", rolledBack ? "Load preset gagal; fail config sebelum load telah dipulihkan." : "Load/rollback gagal. Pulihkan backup before_load; semak server log.");
        if (!rolledBack) LogError("[SuperTank preset] Rollback incomplete. Backup: %s", backup);
    }
    else
    {
        for (int index = 0; index < STX_CONFIG_FILES; index++)
        {
            char path[PLATFORM_MAX_PATH], old[PLATFORM_MAX_PATH];
            STX_ConfigPath(index, path, sizeof(path)); Format(old, sizeof(old), "%s.kirin-st-old", path);
            if (oldMoved[index] && !DeleteFile(old)) LogError("[SuperTank preset] Could not remove committed backup: %s", old);
        }
        CPrintToChat(client, "{olive}[SuperTank]{default} Preset dimuatkan. Tetapan kelas/HP digunakan untuk spawn seterusnya.");
        LogMessage("[SuperTank preset] Loaded %s; previous config backup: %s", directory, backup);
    }
    g_bSTXRestoring = false;
    return ok;
}

bool STX_PresetMeta(int slot, char[] name, int nameLen, char[] token, int tokenLen)
{
    name[0] = '\0'; token[0] = '\0';
    if (slot < 0 || slot > STX_PRESET_SLOTS) return false;
    char path[PLATFORM_MAX_PATH], manifest[PLATFORM_MAX_PATH];
    STX_PresetPath(slot, path, sizeof(path)); Format(manifest, sizeof(manifest), "%s/manifest.txt", path);
    KeyValues kv = new KeyValues("KirinSuperTankPreset");
    bool ok = kv.ImportFromFile(manifest) && kv.GetNum("schema") == 1;
    if (ok) { kv.GetString("name", name, nameLen); kv.GetString("token", token, tokenLen); }
    delete kv;
    return ok && name[0] != '\0' && token[0] != '\0';
}

bool STX_PresetSelectionValid(int client)
{
    char name[64], token[48];
    return STX_PresetMeta(g_iSTXPreset[client], name, sizeof(name), token, sizeof(token))
        && StrEqual(token, g_sSTXPresetToken[client]);
}

bool STX_NameAvailable(const char[] wanted, int exceptSlot)
{
    for (int slot = 1; slot <= STX_PRESET_SLOTS; slot++)
    {
        char name[64], token[48];
        if (slot != exceptSlot && STX_PresetMeta(slot, name, sizeof(name), token, sizeof(token)) && StrEqual(wanted, name, false))
            return false;
    }
    return true;
}

bool STX_RenamePreset(int slot, const char[] name)
{
    char path[PLATFORM_MAX_PATH], manifest[PLATFORM_MAX_PATH], staged[PLATFORM_MAX_PATH], old[PLATFORM_MAX_PATH];
    STX_PresetPath(slot, path, sizeof(path));
    Format(manifest, sizeof(manifest), "%s/manifest.txt", path);
    Format(staged, sizeof(staged), "%s/manifest.new", path);
    Format(old, sizeof(old), "%s/manifest.old", path);
    if (FileExists(old) || FileExists(staged)) return false;
    KeyValues kv = new KeyValues("KirinSuperTankPreset");
    bool ok = kv.ImportFromFile(manifest);
    if (ok) { kv.SetString("name", name); ok = kv.ExportToFile(staged); }
    delete kv;
    if (!ok || !RenameFile(old, manifest)) { DeleteFile(staged); return false; }
    if (!RenameFile(manifest, staged)) { RenameFile(manifest, old); DeleteFile(staged); return false; }
    DeleteFile(old);
    return true;
}

bool STX_DeletePreset(int slot)
{
    if (slot < 1 || slot > STX_PRESET_SLOTS) return false;
    char path[PLATFORM_MAX_PATH], file[PLATFORM_MAX_PATH];
    STX_PresetPath(slot, path, sizeof(path));
    bool ok = true;
    for (int index = 0; index < STX_CONFIG_FILES; index++)
    {
        Format(file, sizeof(file), "%s/file_%02d.txt", path, index);
        if (FileExists(file) && !DeleteFile(file)) ok = false;
    }
    // If a delete is incomplete the manifest remains, so the slot is not reused.
    if (ok)
    {
        Format(file, sizeof(file), "%s/manifest.txt", path);
        ok = DeleteFile(file);
        if (ok) RemoveDir(path);
    }
    return ok;
}

void STX_MenuPresets(int client)
{
    g_iSTXInput[client] = 0;
    Menu menu = new Menu(STX_HandlerPresets);
    menu.SetTitle("Settings > Presets\n20 named slots");
    int access = STX_ConfigFilesExist() && STX_Ready() ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED;
    menu.AddItem("save", "Save Current Settings...", access);
    menu.AddItem("browse", "Saved Presets");
    char directory[PLATFORM_MAX_PATH], manifest[PLATFORM_MAX_PATH];
    STX_PresetPath(0, directory, sizeof(directory)); Format(manifest, sizeof(manifest), "%s/manifest.txt", directory);
    menu.AddItem("original", "Restore Original Settings", FileExists(manifest) ? access : ITEMDRAW_DISABLED);
    STX_Display(client, menu);
}

public int STX_HandlerPresets(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_EvericeConfig(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        RememberMenuPage(client, menu, item);
        char info[24]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "browse")) { STX_MenuPresetList(client); return 0; }
        if (StrEqual(info, "save"))
        {
            if (!STX_CanEdit(client)) { STX_MenuPresets(client); return 0; }
            g_iSTXInput[client] = STX_INPUT_SAVE;
            g_fSTXInputExpiry[client] = GetGameTime() + 60.0;
            CPrintToChat(client, "{olive}[SuperTank]{default} Taip nama preset dalam chat (1 - 48 bait), atau cancel. Masa: 60 saat.");
        }
        else if (StrEqual(info, "original"))
        {
            char name[64];
            g_iSTXPreset[client] = 0;
            if (STX_PresetMeta(0, name, sizeof(name), g_sSTXPresetToken[client], sizeof(g_sSTXPresetToken[])))
                STX_MenuPresetConfirm(client, false);
            else STX_MenuPresets(client);
        }
    }
    return 0;
}

void STX_MenuPresetList(int client)
{
    Menu menu = new Menu(STX_HandlerPresetList);
    menu.SetTitle("Presets > Saved Presets");
    int count;
    for (int slot = 1; slot <= STX_PRESET_SLOTS; slot++)
    {
        char name[64], token[48], info[64];
        if (!STX_PresetMeta(slot, name, sizeof(name), token, sizeof(token))) continue;
        Format(info, sizeof(info), "%d|%s", slot, token);
        menu.AddItem(info, name);
        count++;
    }
    if (!count) menu.AddItem("none", "(No Saved Presets)", ITEMDRAW_DISABLED);
    STX_Display(client, menu);
}

public int STX_HandlerPresetList(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) STX_MenuPresets(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        RememberMenuPage(client, menu, item);
        char info[64], parts[2][48]; menu.GetItem(item, info, sizeof(info));
        if (ExplodeString(info, "|", parts, 2, 48) != 2) { STX_MenuPresetList(client); return 0; }
        g_iSTXPreset[client] = StringToInt(parts[0]);
        strcopy(g_sSTXPresetToken[client], sizeof(g_sSTXPresetToken[]), parts[1]);
        STX_MenuPresetDetail(client);
    }
    return 0;
}

void STX_MenuPresetDetail(int client)
{
    if (!STX_PresetSelectionValid(client)) { STX_MenuPresetList(client); return; }
    char name[64], token[48]; STX_PresetMeta(g_iSTXPreset[client], name, sizeof(name), token, sizeof(token));
    Menu menu = new Menu(STX_HandlerPresetDetail);
    menu.SetTitle("Preset > %s", name);
    menu.AddItem("load", "Load Preset");
    menu.AddItem("rename", "Rename...");
    menu.AddItem("delete", "Delete Preset");
    STX_Display(client, menu);
}

public int STX_HandlerPresetDetail(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) STX_MenuPresetList(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        if (!STX_PresetSelectionValid(client)) { STX_MenuPresetList(client); return 0; }
        char info[24]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "load")) STX_MenuPresetConfirm(client, false);
        else if (StrEqual(info, "delete")) STX_MenuPresetConfirm(client, true);
        else if (StrEqual(info, "rename"))
        {
            g_iSTXInput[client] = STX_INPUT_RENAME;
            g_fSTXInputExpiry[client] = GetGameTime() + 60.0;
            CPrintToChat(client, "{olive}[SuperTank]{default} Taip nama baharu dalam chat (1 - 48 bait), atau cancel. Masa: 60 saat.");
        }
    }
    return 0;
}

void STX_MenuPresetConfirm(int client, bool deleting)
{
    if (!STX_PresetSelectionValid(client)) { STX_MenuPresets(client); return; }
    char name[64], token[48]; STX_PresetMeta(g_iSTXPreset[client], name, sizeof(name), token, sizeof(token));
    Menu menu = new Menu(STX_HandlerPresetConfirm);
    menu.SetTitle("%s preset: %s?", deleting ? "Delete" : "Load", name);
    menu.AddItem(deleting ? "delete" : "load", deleting ? "Delete This Preset" : "Load These Settings");
    menu.AddItem("cancel", "Cancel");
    STX_Display(client, menu);
}

public int STX_HandlerPresetConfirm(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        if (g_iSTXPreset[client] > 0) STX_MenuPresetDetail(client);
        else STX_MenuPresets(client);
    }
    else if (action == MenuAction_Select && STX_Client(client))
    {
        if (!STX_PresetSelectionValid(client)) { STX_MenuPresets(client); return 0; }
        char info[24]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "cancel"))
        {
            if (g_iSTXPreset[client] > 0) STX_MenuPresetDetail(client);
            else STX_MenuPresets(client);
            return 0;
        }
        if (StrEqual(info, "delete") && g_iSTXPreset[client] > 0)
            CPrintToChat(client, "{olive}[SuperTank]{default} %s", STX_DeletePreset(g_iSTXPreset[client]) ? "Preset dibuang." : "Preset tidak dapat dibuang sepenuhnya.");
        else if (StrEqual(info, "load"))
        {
            char path[PLATFORM_MAX_PATH]; STX_PresetPath(g_iSTXPreset[client], path, sizeof(path));
            STX_LoadSnapshot(client, path);
        }
        STX_MenuPresets(client);
    }
    return 0;
}

bool STX_PresetChat(int client, const char[] value, int kind)
{
    int length = strlen(value);
    bool valid = length > 0 && length <= 48;
    for (int i = 0; i < length; i++)
        if ((value[i] > 0 && value[i] < 32) || value[i] == '{' || value[i] == '}' || value[i] == '|') valid = false;
    int exceptSlot = kind == STX_INPUT_RENAME ? g_iSTXPreset[client] : -1;
    if (!valid || !STX_NameAvailable(value, exceptSlot))
    {
        CPrintToChat(client, "{olive}[SuperTank]{default} Nama mesti unik, 1 - 48 bait, tanpa kurungan warna atau |. Taip nama lain atau cancel.");
        return true;
    }
    g_iSTXInput[client] = 0;
    if (kind == STX_INPUT_RENAME)
    {
        bool ok = g_iSTXPreset[client] > 0 && STX_PresetSelectionValid(client) && STX_RenamePreset(g_iSTXPreset[client], value);
        CPrintToChat(client, "{olive}[SuperTank]{default} %s", ok ? "Nama preset dikemas kini." : "Preset sudah berubah atau nama tidak dapat disimpan.");
        STX_MenuPresetList(client);
        return true;
    }
    if (!STX_CanEdit(client)) { STX_MenuPresets(client); return true; }
    int empty;
    for (int slot = 1; slot <= STX_PRESET_SLOTS; slot++)
    {
        char path[PLATFORM_MAX_PATH], manifest[PLATFORM_MAX_PATH];
        STX_PresetPath(slot, path, sizeof(path)); Format(manifest, sizeof(manifest), "%s/manifest.txt", path);
        if (!FileExists(manifest)) { empty = slot; break; }
    }
    if (!empty)
        CPrintToChat(client, "{olive}[SuperTank]{default} Semua 20 slot penuh; buang satu preset untuk menyimpan yang baharu.");
    else
    {
        char path[PLATFORM_MAX_PATH]; STX_PresetPath(empty, path, sizeof(path));
        bool ok = STX_SaveSnapshot(path, value);
        CPrintToChat(client, "{olive}[SuperTank]{default} %s", ok ? "Preset disimpan." : "Preset tidak berjaya disimpan.");
    }
    STX_MenuPresets(client);
    return true;
}
