// Generated from G/Gift Invasion.sp at df3f78187cd4f9f3399bcb9cb703f50257f3a2af
// Kirin Menu Part 2: all module symbols prefixed to avoid cross-module conflicts.






#define KMGI_PLUGIN_VERSION "0.13.1"
#define KMGI_CONFIG_FOLDER "data/gift_invasion"
#define KMGI_LEGACY_CONFIG_FOLDER "configs/gift_invasion"
#define KMGI_MAX_DONATORS 128
#define KMGI_MAX_GIFTS 64
#define KMGI_MAX_QUEUE 64
#define KMGI_MAX_SPAWNS_PER_GIFT 100
#define KMGI_MAX_EFFECTS_PER_GIFT 8
#define KMGI_MAX_COMBO 10
#define KMGI_DONATOR_NAME_LENGTH 64
#define KMGI_GIFT_NAME_LENGTH 64
#define KMGI_INFECTED_NAME_LENGTH 32
#define KMGI_SPAWN_MODE_LENGTH 32

enum struct KMGI_DonatorInfo
{
    char name[KMGI_DONATOR_NAME_LENGTH];
    bool enabled;
}

enum struct KMGI_GiftInfo
{
    char name[KMGI_GIFT_NAME_LENGTH];
    char infected[KMGI_INFECTED_NAME_LENGTH];
    char spawnMode[KMGI_SPAWN_MODE_LENGTH];
    float chance;
    int count;
    int effectCount;
    int totalCount;
    float spawnDelayOverride;
}

enum struct KMGI_GiftEffect
{
    char infected[KMGI_INFECTED_NAME_LENGTH];
    int count;
}

enum struct KMGI_GiftQueueItem
{
    int giftIndex;
    int clientUserId;
    char donor[KMGI_DONATOR_NAME_LENGTH];
    int combo;
}

KMGI_DonatorInfo KMGI_g_Donators[KMGI_MAX_DONATORS];
KMGI_GiftInfo KMGI_g_Gifts[KMGI_MAX_GIFTS];
KMGI_GiftEffect KMGI_g_Effects[KMGI_MAX_GIFTS][KMGI_MAX_EFFECTS_PER_GIFT];
int KMGI_g_DonatorStats[KMGI_MAX_DONATORS];
KMGI_GiftQueueItem KMGI_g_Queue[KMGI_MAX_QUEUE];

int KMGI_g_DonatorCount;
int KMGI_g_GiftCount;
int KMGI_g_QueueCount;
int KMGI_g_ActiveGift = -1;
int KMGI_g_ActiveClientUserId;
int KMGI_g_ActiveTargetCount;
int KMGI_g_ActiveEffect;
int KMGI_g_ActiveCombo;
int KMGI_g_ActiveFailed;
int KMGI_g_VerifyPass;
int KMGI_g_ActiveCompleted;
int KMGI_g_ActiveSucceeded;
int KMGI_g_RetryCount;
int KMGI_g_SpawnCountBefore;

float KMGI_g_DelayMin = 10.0;
float KMGI_g_DelayMax = 30.0;
float KMGI_g_SpawnDelay = 0.6;
float KMGI_g_VerifyDelay = 0.75;
float KMGI_g_VerifyGrace = 0.6;
float KMGI_g_ManualCooldown = 2.0;
float KMGI_g_NextManualGiftTime;
int KMGI_g_RetryMax = 0;
int KMGI_g_MaxSpecial = 8;
int KMGI_g_MaxTank = 2;
int KMGI_g_MaxWitch = 2;
int KMGI_g_MaxCommon = 35;
int KMGI_g_ComboLimit = KMGI_MAX_COMBO;
int KMGI_g_QueueLimit = 32;
bool KMGI_g_Enabled = true;
bool KMGI_g_AutoEnabled = true;
bool KMGI_g_ManualAdminOnly = true;
bool KMGI_g_Debug;
bool KMGI_g_MissingSpawnCommandWarned;
bool KMGI_g_WaitingVerification;
bool KMGI_g_SpawnObserved;

Handle KMGI_g_AutoTimer = null;
Handle KMGI_g_NextSpawnTimer = null;
Handle KMGI_g_VerifyTimer = null;



public void KMGI_OnPluginStart()
{
    if (GetEngineVersion() != Engine_Left4Dead2)
        SetFailState("[Gift] Gift Invasion only supports Left 4 Dead 2.");
    RegConsoleCmd("sm_gift", KMGI_Command_Gift, "Send gift by name (admin by default).");
    RegAdminCmd("sm_gift_reload", KMGI_Command_Reload, ADMFLAG_GENERIC, "Reload Gift Invasion CFG.");
    RegAdminCmd("sm_gift_list", KMGI_Command_List, ADMFLAG_GENERIC, "List Gift Invasion CFG entries.");
    RegAdminCmd("sm_gift_from", KMGI_Command_From, ADMFLAG_GENERIC, "sm_gift_from <donator> <gift> [combo]");
    RegAdminCmd("sm_gift_stats", KMGI_Command_Stats, ADMFLAG_GENERIC, "Display simulated donator gift totals.");
    RegAdminCmd("sm_gift_status", KMGI_Command_Status, ADMFLAG_GENERIC, "Display spawn and queue status.");
    RegAdminCmd("sm_gift_check", KMGI_Command_Check, ADMFLAG_GENERIC, "Validate CFG and spawn command availability.");
    RegAdminCmd("sm_gift_test", KMGI_Command_Test, ADMFLAG_GENERIC, "sm_gift_test <gift> (test command from console).");
    HookEvent("round_end", KMGI_Event_RoundEnd, EventHookMode_PostNoCopy);
    HookEvent("round_start", KMGI_Event_RoundStart, EventHookMode_PostNoCopy);
    HookEvent("player_spawn", KMGI_Event_PlayerSpawn, EventHookMode_Post);

    KMGI_EnsureConfigFiles();
    KMGI_LoadAllConfig();
    KMGI_StartAutoTimer();
    PrintToServer("[Gift] Gift Invasion %s loaded; CFG: addons/sourcemod/%s/", KMGI_PLUGIN_VERSION, KMGI_CONFIG_FOLDER);
}

public void KMGI_OnMapStart()
{
    KMGI_PrecacheModels();
    KMGI_StopAllTimers();
    KMGI_ClearQueue();
    KMGI_g_NextManualGiftTime = 0.0;
    KMGI_g_MissingSpawnCommandWarned = false;
    KMGI_StartAutoTimer();
}

public void KMGI_OnMapEnd()
{
    KMGI_StopAllTimers();
    KMGI_ClearQueue();
    KMGI_SaveStats();
}

public void KMGI_OnPluginEnd()
{
    KMGI_StopAllTimers();
    KMGI_ClearQueue();
    KMGI_SaveStats();
}

public void KMGI_Event_RoundEnd(Event event, const char[] name, bool dontBroadcast)
{
    KMGI_StopAllTimers();
    KMGI_ClearQueue();
    KMGI_SaveStats();
}

public void KMGI_Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
    KMGI_StopAllTimers();
    KMGI_ClearQueue();
    KMGI_g_NextManualGiftTime = 0.0;
    KMGI_StartAutoTimer();
}

void KMGI_StopAllTimers()
{
    delete KMGI_g_AutoTimer;
    delete KMGI_g_NextSpawnTimer;
    delete KMGI_g_VerifyTimer;
    KMGI_g_AutoTimer = null;
    KMGI_g_NextSpawnTimer = null;
    KMGI_g_VerifyTimer = null;
}

void KMGI_ClearQueue()
{
    KMGI_g_QueueCount = 0;
    KMGI_g_ActiveGift = -1;
    KMGI_g_ActiveClientUserId = 0;
    KMGI_g_ActiveTargetCount = 0;
    KMGI_g_ActiveEffect = 0;
    KMGI_g_ActiveCombo = 1;
    KMGI_g_ActiveFailed = 0;
    KMGI_g_VerifyPass = 0;
    KMGI_g_ActiveCompleted = 0;
    KMGI_g_ActiveSucceeded = 0;
    KMGI_g_RetryCount = 0;
    KMGI_g_SpawnCountBefore = 0;
    KMGI_g_WaitingVerification = false;
    KMGI_g_SpawnObserved = false;
}

void KMGI_BuildConfigFilePath(char[] path, int maxlen, const char[] filename, bool legacy = false)
{
    BuildPath(Path_SM, path, maxlen, "%s/%s", legacy ? KMGI_LEGACY_CONFIG_FOLDER : KMGI_CONFIG_FOLDER, filename);
}

void KMGI_EnsureConfigFiles()
{
    char folder[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, folder, sizeof(folder), KMGI_CONFIG_FOLDER);
    if (!DirExists(folder) && !CreateDirectory(folder, 511))
    {
        LogError("[Gift] Cannot create data folder: %s", folder);
        return;
    }

    KMGI_EnsureConfigFile("settings.cfg");
    KMGI_EnsureConfigFile("donators.cfg");
    KMGI_EnsureConfigFile("gifts.cfg");
    KMGI_EnsureConfigFile("stats.cfg");
}

void KMGI_EnsureConfigFile(const char[] filename)
{
    char path[PLATFORM_MAX_PATH];
    KMGI_BuildConfigFilePath(path, sizeof(path), filename);
    if (FileExists(path))
        return;

    // Pulihkan konfigurasi versi lama jika ada, sebelum menjana contoh baharu.
    char oldPath[PLATFORM_MAX_PATH];
    KMGI_BuildConfigFilePath(oldPath, sizeof(oldPath), filename, true);
    if (FileExists(oldPath))
    {
        File src = OpenFile(oldPath, "r");
        File dst = OpenFile(path, "w");
        if (src != null && dst != null)
        {
            char line[1024];
            while (src.ReadLine(line, sizeof(line)))
                dst.WriteString(line, false);
            delete src;
            delete dst;
            PrintToServer("[Gift] Legacy config copied to data: %s", filename);
            return;
        }
        delete src;
        delete dst;
        // Jangan guna fail separuh siap selepas kegagalan salin.
        if (FileExists(path))
            DeleteFile(path);
    }

    KeyValues kv;
    if (StrEqual(filename, "settings.cfg"))
    {
        kv = new KeyValues("Settings");
        kv.SetNum("enabled", 1);
        kv.SetNum("auto_enabled", 1);
        kv.SetFloat("delay_min", 10.0);
        kv.SetFloat("delay_max", 30.0);
        kv.SetFloat("spawn_delay", 0.6);
        kv.SetNum("spawn_retry_max", 0);
        kv.SetFloat("spawn_verify_delay", 0.75);
        kv.SetFloat("spawn_verify_grace", 0.6);
        kv.SetNum("max_special_alive", 8);
        kv.SetNum("max_tanks_alive", 2);
        kv.SetNum("max_witches_alive", 2);
        kv.SetNum("max_common_alive", 35);
        kv.SetNum("max_combo", 10);
        kv.SetNum("queue_limit", 32);
        kv.SetFloat("gift_cooldown", 2.0);
        kv.SetNum("manual_admin_only", 1);
        kv.SetNum("debug", 0);
    }
    else if (StrEqual(filename, "donators.cfg"))
    {
        kv = new KeyValues("Donators");
        // Hanya digunakan apabila donators.cfg belum wujud.
        // Senarai contoh, bukan akaun penderma TikTok sebenar.
        KMGI_CreateDefaultDonator(kv, "Penonton");
        KMGI_CreateDefaultDonator(kv, "KirinFans");
        KMGI_CreateDefaultDonator(kv, "LanzSupport");
        KMGI_CreateDefaultDonator(kv, "AnakBorneo");
        KMGI_CreateDefaultDonator(kv, "BudakSabah");
        KMGI_CreateDefaultDonator(kv, "OrangSarawak");
        KMGI_CreateDefaultDonator(kv, "SiKucing");
        KMGI_CreateDefaultDonator(kv, "KopiO");
        KMGI_CreateDefaultDonator(kv, "TehTarik");
        KMGI_CreateDefaultDonator(kv, "MiloAis");
        KMGI_CreateDefaultDonator(kv, "NasiLemak");
        KMGI_CreateDefaultDonator(kv, "RotiCanai");
        KMGI_CreateDefaultDonator(kv, "SiSantai");
        KMGI_CreateDefaultDonator(kv, "SiRajin");
        KMGI_CreateDefaultDonator(kv, "SiMisteri");
        KMGI_CreateDefaultDonator(kv, "PeminatKirin");
        KMGI_CreateDefaultDonator(kv, "TeamKirin");
        KMGI_CreateDefaultDonator(kv, "GengLive");
        KMGI_CreateDefaultDonator(kv, "LiveSupporter");
        KMGI_CreateDefaultDonator(kv, "RajaRose");
        KMGI_CreateDefaultDonator(kv, "RatuRose");
        KMGI_CreateDefaultDonator(kv, "RoseHunter");
        KMGI_CreateDefaultDonator(kv, "BintangLive");
        KMGI_CreateDefaultDonator(kv, "LangitMalam");
        KMGI_CreateDefaultDonator(kv, "BulanPurnama");
        KMGI_CreateDefaultDonator(kv, "BintangKecil");
        KMGI_CreateDefaultDonator(kv, "Matahari");
        KMGI_CreateDefaultDonator(kv, "Pelangi");
        KMGI_CreateDefaultDonator(kv, "AwanBiru");
        KMGI_CreateDefaultDonator(kv, "HujanPetang");
        KMGI_CreateDefaultDonator(kv, "KucingOren");
        KMGI_CreateDefaultDonator(kv, "PandaComel");
        KMGI_CreateDefaultDonator(kv, "RubahMalam");
        KMGI_CreateDefaultDonator(kv, "HarimauMalaya");
        KMGI_CreateDefaultDonator(kv, "NagaBorneo");
        KMGI_CreateDefaultDonator(kv, "BurungHantu");
        KMGI_CreateDefaultDonator(kv, "GamerSantai");
        KMGI_CreateDefaultDonator(kv, "GamerMalam");
        KMGI_CreateDefaultDonator(kv, "MainL4D2");
        KMGI_CreateDefaultDonator(kv, "TankHunter");
        KMGI_CreateDefaultDonator(kv, "WitchWatcher");
        KMGI_CreateDefaultDonator(kv, "BoomerFan");
        KMGI_CreateDefaultDonator(kv, "SmokerSquad");
        KMGI_CreateDefaultDonator(kv, "JockeyJump");
        KMGI_CreateDefaultDonator(kv, "ChargerRush");
        KMGI_CreateDefaultDonator(kv, "HunterLeap");
        KMGI_CreateDefaultDonator(kv, "SurvivorTeam");
        KMGI_CreateDefaultDonator(kv, "SafeRoom");
        KMGI_CreateDefaultDonator(kv, "LastStand");
        KMGI_CreateDefaultDonator(kv, "NoMercy");
        KMGI_CreateDefaultDonator(kv, "DarkCarnival");
        KMGI_CreateDefaultDonator(kv, "DeadCenter");
        KMGI_CreateDefaultDonator(kv, "HardRain");
        KMGI_CreateDefaultDonator(kv, "ParishCrew");
        KMGI_CreateDefaultDonator(kv, "Supporter01");
        KMGI_CreateDefaultDonator(kv, "Supporter02");
        KMGI_CreateDefaultDonator(kv, "Supporter03");
        KMGI_CreateDefaultDonator(kv, "Supporter04");
        KMGI_CreateDefaultDonator(kv, "Supporter05");
        KMGI_CreateDefaultDonator(kv, "Supporter06");
    }
    else if (StrEqual(filename, "gifts.cfg"))
    {
        kv = new KeyValues("Gifts");
        // Ini nama gift TikTok LIVE; infected ialah kesan apabila gift dipilih.
        KMGI_CreateDefaultGift(kv, "Rose", "common", 25.0, 1);
        KMGI_CreateDefaultGift(kv, "TikTok", "common", 15.0, 2);
        KMGI_CreateDefaultGift(kv, "Ice Cream Cone", "common", 12.0, 3);
        KMGI_CreateDefaultGift(kv, "Finger Heart", "smoker", 12.0, 1);
        KMGI_CreateDefaultGift(kv, "Perfume", "boomer", 10.0, 1);
        KMGI_CreateDefaultGift(kv, "Doughnut", "hunter", 8.0, 1);
        KMGI_CreateDefaultGift(kv, "Cap", "spitter", 6.0, 1);
        KMGI_CreateDefaultGift(kv, "Hand Hearts", "jockey", 5.0, 1);
        KMGI_CreateDefaultGift(kv, "Money Gun", "charger", 3.0, 1);
        KMGI_CreateDefaultGift(kv, "Galaxy", "witch", 2.0, 1);
        kv.JumpToKey("Galaxy");
        kv.JumpToKey("effects", true);
        kv.JumpToKey("witch", true);
        kv.SetNum("count", 1);
        kv.GoBack();
        kv.JumpToKey("hunter", true);
        kv.SetNum("count", 2);
        kv.Rewind();
        KMGI_CreateDefaultGift(kv, "Lion", "tank", 1.5, 1);
        KMGI_CreateDefaultGift(kv, "TikTok Universe", "tank", 0.5, 2);
        kv.JumpToKey("TikTok Universe");
        kv.JumpToKey("effects", true);
        kv.JumpToKey("tank", true);
        kv.SetNum("count", 1);
        kv.GoBack();
        kv.JumpToKey("charger", true);
        kv.SetNum("count", 2);
        kv.Rewind();
    }
    else if (StrEqual(filename, "stats.cfg"))
        kv = new KeyValues("Stats");
    else
        return;

    if (!kv.ExportToFile(path))
        LogError("[Gift] Failed to create config: %s", path);
    else
        PrintToServer("[Gift] Auto-created missing config: %s", path);
    delete kv;
}

void KMGI_CreateDefaultDonator(KeyValues kv, const char[] name)
{
    kv.JumpToKey(name, true);
    kv.SetNum("enabled", 1);
    kv.Rewind();
}

void KMGI_CreateDefaultGift(KeyValues kv, const char[] name, const char[] infected, float weight, int count)
{
    kv.JumpToKey(name, true);
    kv.SetString("infected", infected);
    kv.SetString("spawn_mode", "normal");
    kv.SetFloat("chance", weight);
    kv.SetNum("count", count);
    kv.Rewind();
}

void KMGI_LoadAllConfig()
{
    // Pulihkan default dahulu supaya reload tanpa key tidak mengekalkan nilai lama.
    KMGI_g_Enabled = true;
    KMGI_g_AutoEnabled = true;
    KMGI_g_DelayMin = 10.0;
    KMGI_g_DelayMax = 30.0;
    KMGI_g_SpawnDelay = 0.6;
    KMGI_g_RetryMax = 0;
    KMGI_g_VerifyDelay = 0.75;
    KMGI_g_VerifyGrace = 0.6;
    KMGI_g_MaxSpecial = 8;
    KMGI_g_MaxTank = 2;
    KMGI_g_MaxWitch = 2;
    KMGI_g_MaxCommon = 35;
    KMGI_g_ComboLimit = KMGI_MAX_COMBO;
    KMGI_g_QueueLimit = 32;
    KMGI_g_ManualCooldown = 2.0;
    KMGI_g_ManualAdminOnly = true;
    KMGI_g_Debug = false;
    KMGI_g_DonatorCount = 0;
    KMGI_g_GiftCount = 0;
    for (int i = 0; i < KMGI_MAX_DONATORS; i++) KMGI_g_DonatorStats[i] = 0;

    KMGI_LoadSettings();
    KMGI_LoadDonators();
    KMGI_LoadStats();
    KMGI_LoadGifts();

    PrintToServer("[Gift] Config: enabled=%d donors=%d gifts=%d delay=%.1f-%.1f queue=%d", KMGI_g_Enabled, KMGI_g_DonatorCount, KMGI_g_GiftCount, KMGI_g_DelayMin, KMGI_g_DelayMax, KMGI_g_QueueLimit);
}

void KMGI_LoadSettings()
{
    char path[PLATFORM_MAX_PATH];
    KMGI_BuildConfigFilePath(path, sizeof(path), "settings.cfg");
    KeyValues kv = new KeyValues("Settings");
    if (!kv.ImportFromFile(path))
    {
        LogError("[Gift] Invalid or missing settings.cfg: %s", path);
        delete kv;
        return;
    }

    KMGI_g_Enabled = kv.GetNum("enabled", 1) != 0;
    KMGI_g_AutoEnabled = kv.GetNum("auto_enabled", 1) != 0;
    KMGI_g_DelayMin = kv.GetFloat("delay_min", 10.0);
    KMGI_g_DelayMax = kv.GetFloat("delay_max", 30.0);
    KMGI_g_SpawnDelay = kv.GetFloat("spawn_delay", 0.6);
    KMGI_g_RetryMax = kv.GetNum("spawn_retry_max", 0);
    KMGI_g_VerifyDelay = kv.GetFloat("spawn_verify_delay", 0.75);
    KMGI_g_VerifyGrace = kv.GetFloat("spawn_verify_grace", 0.6);
    KMGI_g_MaxSpecial = kv.GetNum("max_special_alive", 8);
    KMGI_g_MaxTank = kv.GetNum("max_tanks_alive", 2);
    KMGI_g_MaxWitch = kv.GetNum("max_witches_alive", 2);
    KMGI_g_MaxCommon = kv.GetNum("max_common_alive", 35);
    KMGI_g_ComboLimit = kv.GetNum("max_combo", KMGI_MAX_COMBO);
    KMGI_g_QueueLimit = kv.GetNum("queue_limit", 32);
    KMGI_g_ManualCooldown = kv.GetFloat("gift_cooldown", 2.0);
    KMGI_g_ManualAdminOnly = kv.GetNum("manual_admin_only", 1) != 0;
    KMGI_g_Debug = kv.GetNum("debug", 0) != 0;
    delete kv;

    if (KMGI_g_DelayMin < 1.0) KMGI_g_DelayMin = 1.0;
    if (KMGI_g_DelayMin > 3600.0) KMGI_g_DelayMin = 3600.0;
    if (KMGI_g_DelayMax < KMGI_g_DelayMin) KMGI_g_DelayMax = KMGI_g_DelayMin;
    if (KMGI_g_DelayMax > 3600.0) KMGI_g_DelayMax = 3600.0;
    if (KMGI_g_SpawnDelay < 0.05) KMGI_g_SpawnDelay = 0.05;
    if (KMGI_g_SpawnDelay > 60.0) KMGI_g_SpawnDelay = 60.0;
    if (KMGI_g_RetryMax < 0) KMGI_g_RetryMax = 0;
    if (KMGI_g_RetryMax > 3) KMGI_g_RetryMax = 3;
    if (KMGI_g_VerifyDelay < 0.20) KMGI_g_VerifyDelay = 0.20;
    if (KMGI_g_VerifyDelay > 5.0) KMGI_g_VerifyDelay = 5.0;
    if (KMGI_g_VerifyGrace < 0.2) KMGI_g_VerifyGrace = 0.2;
    if (KMGI_g_VerifyGrace > 5.0) KMGI_g_VerifyGrace = 5.0;
    if (KMGI_g_MaxSpecial < 0) KMGI_g_MaxSpecial = 0;
    if (KMGI_g_MaxSpecial > 32) KMGI_g_MaxSpecial = 32;
    if (KMGI_g_MaxTank < 0) KMGI_g_MaxTank = 0;
    if (KMGI_g_MaxTank > 16) KMGI_g_MaxTank = 16;
    if (KMGI_g_MaxWitch < 0) KMGI_g_MaxWitch = 0;
    if (KMGI_g_MaxWitch > 32) KMGI_g_MaxWitch = 32;
    if (KMGI_g_MaxCommon < 0) KMGI_g_MaxCommon = 0;
    if (KMGI_g_MaxCommon > 128) KMGI_g_MaxCommon = 128;
    if (KMGI_g_ComboLimit < 1) KMGI_g_ComboLimit = 1;
    if (KMGI_g_ComboLimit > KMGI_MAX_COMBO) KMGI_g_ComboLimit = KMGI_MAX_COMBO;
    if (KMGI_g_QueueLimit < 1) KMGI_g_QueueLimit = 1;
    if (KMGI_g_QueueLimit > KMGI_MAX_QUEUE) KMGI_g_QueueLimit = KMGI_MAX_QUEUE;
    if (KMGI_g_ManualCooldown < 0.0) KMGI_g_ManualCooldown = 0.0;
}

void KMGI_LoadDonators()
{
    char path[PLATFORM_MAX_PATH];
    KMGI_BuildConfigFilePath(path, sizeof(path), "donators.cfg");
    KeyValues kv = new KeyValues("Donators");
    if (!kv.ImportFromFile(path))
    {
        LogError("[Gift] Invalid or missing donators.cfg: %s", path);
        delete kv;
        return;
    }
    if (kv.GotoFirstSubKey(true))
    {
        do
        {
            if (KMGI_g_DonatorCount >= KMGI_MAX_DONATORS) break;
            kv.GetSectionName(KMGI_g_Donators[KMGI_g_DonatorCount].name, KMGI_DONATOR_NAME_LENGTH);
            TrimString(KMGI_g_Donators[KMGI_g_DonatorCount].name);
            if (!KMGI_g_Donators[KMGI_g_DonatorCount].name[0]) continue;
            KMGI_g_Donators[KMGI_g_DonatorCount].enabled = kv.GetNum("enabled", 1) != 0;
            KMGI_g_DonatorCount++;
        } while (kv.GotoNextKey(true));
    }
    delete kv;
}

bool KMGI_IsSupportedInfected(const char[] name)
{
    return StrEqual(name, "smoker", false) || StrEqual(name, "boomer", false)
        || StrEqual(name, "hunter", false) || StrEqual(name, "spitter", false)
        || StrEqual(name, "jockey", false) || StrEqual(name, "charger", false)
        || StrEqual(name, "tank", false) || StrEqual(name, "witch", false)
        || StrEqual(name, "common", false); // "mob" can create an unbounded horde.
}

void KMGI_LoadStats()
{
    char path[PLATFORM_MAX_PATH];
    KMGI_BuildConfigFilePath(path, sizeof(path), "stats.cfg");
    KeyValues kv = new KeyValues("Stats");
    if (kv.ImportFromFile(path))
    {
        for (int i = 0; i < KMGI_g_DonatorCount; i++)
        {
            if (kv.JumpToKey(KMGI_g_Donators[i].name))
            {
                KMGI_g_DonatorStats[i] = kv.GetNum("gifts", 0);
                if (KMGI_g_DonatorStats[i] < 0) KMGI_g_DonatorStats[i] = 0;
                kv.GoBack();
            }
        }
    }
    delete kv;
}

void KMGI_SaveStats()
{
    if (KMGI_g_DonatorCount <= 0) return;
    char path[PLATFORM_MAX_PATH];
    KMGI_BuildConfigFilePath(path, sizeof(path), "stats.cfg");
    KeyValues kv = new KeyValues("Stats");
    // Kekalkan rekod lama untuk donator yang sementara dikeluarkan dari senarai.
    kv.ImportFromFile(path);
    kv.Rewind();
    for (int i = 0; i < KMGI_g_DonatorCount; i++)
    {
        kv.JumpToKey(KMGI_g_Donators[i].name, true);
        kv.SetNum("gifts", KMGI_g_DonatorStats[i]);
        kv.Rewind();
    }
    if (!kv.ExportToFile(path)) LogError("[Gift] Unable to save stats: %s", path);
    delete kv;
}

int KMGI_FindDonator(const char[] name)
{
    for (int i = 0; i < KMGI_g_DonatorCount; i++)
        if (StrEqual(KMGI_g_Donators[i].name, name, false)) return i;
    return -1;
}

bool KMGI_AddEffect(int giftIndex, const char[] type, int count)
{
    if (!KMGI_IsSupportedInfected(type) || count < 1) return false;
    if (KMGI_g_Gifts[giftIndex].effectCount >= KMGI_MAX_EFFECTS_PER_GIFT) return false;
    int allowed = KMGI_MAX_SPAWNS_PER_GIFT - KMGI_g_Gifts[giftIndex].totalCount;
    if (allowed <= 0) return false;
    if (count > allowed) count = allowed;
    int slot = KMGI_g_Gifts[giftIndex].effectCount++;
    strcopy(KMGI_g_Effects[giftIndex][slot].infected, KMGI_INFECTED_NAME_LENGTH, type);
    KMGI_g_Effects[giftIndex][slot].count = count;
    KMGI_g_Gifts[giftIndex].totalCount += count;
    return true;
}

void KMGI_LoadGifts()
{
    char path[PLATFORM_MAX_PATH];
    KMGI_BuildConfigFilePath(path, sizeof(path), "gifts.cfg");
    KeyValues kv = new KeyValues("Gifts");
    if (!kv.ImportFromFile(path))
    {
        LogError("[Gift] Invalid or missing gifts.cfg: %s", path);
        delete kv;
        return;
    }
    if (kv.GotoFirstSubKey(true))
    {
        do
        {
            if (KMGI_g_GiftCount >= KMGI_MAX_GIFTS) break;
            int i = KMGI_g_GiftCount;
            kv.GetSectionName(KMGI_g_Gifts[i].name, KMGI_GIFT_NAME_LENGTH);
            TrimString(KMGI_g_Gifts[i].name);
            if (!KMGI_g_Gifts[i].name[0]) continue;
            KMGI_g_Gifts[i].chance = kv.GetFloat("chance", 0.0);
            if (KMGI_g_Gifts[i].chance < 0.0) KMGI_g_Gifts[i].chance = 0.0;
            kv.GetString("infected", KMGI_g_Gifts[i].infected, KMGI_INFECTED_NAME_LENGTH, "hunter");
            kv.GetString("spawn_mode", KMGI_g_Gifts[i].spawnMode, KMGI_SPAWN_MODE_LENGTH, "normal");
            KMGI_g_Gifts[i].count = kv.GetNum("count", 1);
            KMGI_g_Gifts[i].effectCount = 0;
            KMGI_g_Gifts[i].totalCount = 0;
            KMGI_g_Gifts[i].spawnDelayOverride = kv.GetFloat("spawn_delay", 0.0);
            if (KMGI_g_Gifts[i].spawnDelayOverride < 0.05 || KMGI_g_Gifts[i].spawnDelayOverride > 60.0)
                KMGI_g_Gifts[i].spawnDelayOverride = 0.0;

            if (!StrEqual(KMGI_g_Gifts[i].spawnMode, "normal", false))
                LogError("[Gift] Unsupported spawn_mode on %s (using normal).", KMGI_g_Gifts[i].name);

            // Kunci 'effects' ialah opsyen baharu; jika tiada, CFG lama tetap disokong.
            if (kv.JumpToKey("effects"))
            {
                if (kv.GotoFirstSubKey(true))
                {
                    do
                    {
                        char type[KMGI_INFECTED_NAME_LENGTH];
                        kv.GetSectionName(type, sizeof(type));
                        TrimString(type);
                        int count = kv.GetNum("count", 1);
                        if (count > KMGI_MAX_SPAWNS_PER_GIFT) count = KMGI_MAX_SPAWNS_PER_GIFT;
                        if (!KMGI_AddEffect(i, type, count))
                            LogError("[Gift] Invalid or excess effect '%s' in %s.", type, KMGI_g_Gifts[i].name);
                    } while (kv.GotoNextKey(true));
                    kv.GoBack(); // effects
                }
                kv.GoBack(); // gift
            }
            else
            {
                if (KMGI_g_Gifts[i].count > KMGI_MAX_SPAWNS_PER_GIFT)
                    KMGI_g_Gifts[i].count = KMGI_MAX_SPAWNS_PER_GIFT;
                KMGI_AddEffect(i, KMGI_g_Gifts[i].infected, KMGI_g_Gifts[i].count);
            }

            if (KMGI_g_Gifts[i].effectCount == 0)
            {
                LogError("[Gift] Skipping %s: no valid infected effects.", KMGI_g_Gifts[i].name);
                continue;
            }
            KMGI_g_GiftCount++;
        } while (kv.GotoNextKey(true));
    }
    delete kv;
}

void KMGI_StartAutoTimer()
{
    delete KMGI_g_AutoTimer;
    KMGI_g_AutoTimer = null;
    if (!KMGI_g_Enabled || !KMGI_g_AutoEnabled || KMGI_g_GiftCount == 0) return;
    KMGI_g_AutoTimer = CreateTimer(GetRandomFloat(KMGI_g_DelayMin, KMGI_g_DelayMax), KMGI_Timer_AutoGift, _, TIMER_FLAG_NO_MAPCHANGE);
}

public Action KMGI_Timer_AutoGift(Handle timer)
{
    KMGI_g_AutoTimer = null;
    if (KMGI_g_Enabled)
    {
        int client = KMGI_GetSurvivorClient();
        int giftIndex = KMGI_SelectGiftByChance();
        if (client != 0 && giftIndex != -1)
            KMGI_AddGiftToQueue(client, giftIndex, "", 1);
    }
    KMGI_StartAutoTimer();
    return Plugin_Stop;
}

int KMGI_SelectGiftByChance()
{
    float total = 0.0;
    for (int i = 0; i < KMGI_g_GiftCount; i++)
        total += KMGI_g_Gifts[i].chance;
    if (total <= 0.0) return -1;

    float roll = GetRandomFloat(0.0, total);
    float running = 0.0;
    for (int i = 0; i < KMGI_g_GiftCount; i++)
    {
        if (KMGI_g_Gifts[i].chance <= 0.0) continue;
        running += KMGI_g_Gifts[i].chance;
        if (roll <= running) return i;
    }
    return -1;
}

bool KMGI_GetRandomDonator(char[] buffer, int maxlen)
{
    int eligible = 0;
    for (int i = 0; i < KMGI_g_DonatorCount; i++)
        if (KMGI_g_Donators[i].enabled) eligible++;
    if (eligible == 0) return false;

    int chosen = GetRandomInt(1, eligible);
    for (int i = 0; i < KMGI_g_DonatorCount; i++)
    {
        if (!KMGI_g_Donators[i].enabled) continue;
        if (--chosen == 0)
        {
            strcopy(buffer, maxlen, KMGI_g_Donators[i].name);
            return true;
        }
    }
    return false;
}

bool KMGI_IsAliveSurvivor(int client)
{
    return client > 0 && client <= MaxClients && IsClientInGame(client)
        && GetClientTeam(client) == 2 && IsPlayerAlive(client);
}

int KMGI_GetSurvivorClient()
{
    for (int i = 1; i <= MaxClients; i++)
        if (KMGI_IsAliveSurvivor(i) && !IsFakeClient(i)) return i;
    for (int i = 1; i <= MaxClients; i++)
        if (KMGI_IsAliveSurvivor(i)) return i;
    return 0;
}

bool KMGI_AddGiftToQueue(int client, int giftIndex, const char[] forcedDonor, int combo)
{
    if (!KMGI_g_Enabled || giftIndex < 0 || giftIndex >= KMGI_g_GiftCount) return false;
    if (!KMGI_IsAliveSurvivor(client) || KMGI_g_QueueCount >= KMGI_g_QueueLimit) return false;
    if (combo < 1 || combo > KMGI_g_ComboLimit) return false;
    if (KMGI_g_Gifts[giftIndex].totalCount * combo > KMGI_MAX_SPAWNS_PER_GIFT) return false;

    char donor[KMGI_DONATOR_NAME_LENGTH];
    if (forcedDonor[0])
    {
        int donorIndex = KMGI_FindDonator(forcedDonor);
        if (donorIndex == -1 || !KMGI_g_Donators[donorIndex].enabled) return false;
        strcopy(donor, sizeof(donor), KMGI_g_Donators[donorIndex].name);
    }
    else if (!KMGI_GetRandomDonator(donor, sizeof(donor))) return false;

    int slot = KMGI_g_QueueCount++;
    KMGI_g_Queue[slot].giftIndex = giftIndex;
    KMGI_g_Queue[slot].clientUserId = GetClientUserId(client);
    KMGI_g_Queue[slot].combo = combo;
    strcopy(KMGI_g_Queue[slot].donor, KMGI_DONATOR_NAME_LENGTH, donor);

    int donorIndex = KMGI_FindDonator(donor);
    if (donorIndex != -1)
    {
        KMGI_g_DonatorStats[donorIndex] += combo;
        KMGI_SaveStats();
    }
    if (KMGI_g_Debug)
        PrintToServer("[Gift DEBUG] queued=%s from=%s combo=%d waiting=%d", KMGI_g_Gifts[giftIndex].name, donor, combo, KMGI_g_QueueCount);
    if (KMGI_g_ActiveGift == -1) KMGI_ProcessNextGift();
    return true;
}

void KMGI_ProcessNextGift()
{
    // Shift queue BEFORE processing; no recursion regardless of failures.
    while (KMGI_g_QueueCount > 0)
    {
        int giftIndex = KMGI_g_Queue[0].giftIndex;
        int clientUserId = KMGI_g_Queue[0].clientUserId;
        int combo = KMGI_g_Queue[0].combo;
        char donor[KMGI_DONATOR_NAME_LENGTH];
        strcopy(donor, sizeof(donor), KMGI_g_Queue[0].donor);
        for (int i = 1; i < KMGI_g_QueueCount; i++)
        {
            KMGI_g_Queue[i - 1].giftIndex = KMGI_g_Queue[i].giftIndex;
            KMGI_g_Queue[i - 1].clientUserId = KMGI_g_Queue[i].clientUserId;
            KMGI_g_Queue[i - 1].combo = KMGI_g_Queue[i].combo;
            strcopy(KMGI_g_Queue[i - 1].donor, KMGI_DONATOR_NAME_LENGTH, KMGI_g_Queue[i].donor);
        }
        KMGI_g_QueueCount--;
        if (!KMGI_g_Enabled || giftIndex < 0 || giftIndex >= KMGI_g_GiftCount) continue;
        int client = GetClientOfUserId(clientUserId);
        if (!KMGI_IsAliveSurvivor(client)) client = KMGI_GetSurvivorClient();
        if (client == 0) continue;

        KMGI_g_ActiveGift = giftIndex;
        KMGI_g_ActiveClientUserId = GetClientUserId(client);
        KMGI_g_ActiveCombo = combo;
        KMGI_g_ActiveEffect = 0;
        KMGI_g_ActiveCompleted = 0;
        KMGI_g_ActiveSucceeded = 0;
        KMGI_g_ActiveFailed = 0;
        KMGI_g_RetryCount = 0;
        KMGI_g_VerifyPass = 0;
        PrintToChatAll("\x04[Gift]\x01 \x03%s\x01 sent \x05%s\x01 x%d!", donor, KMGI_g_Gifts[giftIndex].name, combo);
        KMGI_BeginActiveEffect();
        return;
    }
    KMGI_g_ActiveGift = -1;
    KMGI_g_ActiveClientUserId = 0;
}

void KMGI_BeginActiveEffect()
{
    if (KMGI_g_ActiveGift < 0) return;
    if (KMGI_g_ActiveEffect >= KMGI_g_Gifts[KMGI_g_ActiveGift].effectCount)
    {
        KMGI_FinishCurrentGift();
        return;
    }
    KMGI_g_ActiveCompleted = 0;
    KMGI_g_WaitingVerification = false;
    KMGI_g_SpawnObserved = false;
    KMGI_g_ActiveTargetCount = KMGI_g_Effects[KMGI_g_ActiveGift][KMGI_g_ActiveEffect].count * KMGI_g_ActiveCombo;
    KMGI_g_RetryCount = 0;
    KMGI_ScheduleNextSpawn(0.05);
}

void KMGI_ScheduleNextSpawn(float delay)
{
    delete KMGI_g_NextSpawnTimer;
    KMGI_g_NextSpawnTimer = CreateTimer(delay < 0.05 ? 0.05 : delay, KMGI_Timer_NextSpawn, _, TIMER_FLAG_NO_MAPCHANGE);
}

public Action KMGI_Timer_NextSpawn(Handle timer)
{
    KMGI_g_NextSpawnTimer = null;
    KMGI_SpawnNextFromGift();
    return Plugin_Stop;
}

int KMGI_CountSpecialInfected()
{
    int count = 0;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || GetClientTeam(i) != 3 || !IsPlayerAlive(i)) continue;
        if (HasEntProp(i, Prop_Send, "m_isGhost") && GetEntProp(i, Prop_Send, "m_isGhost") != 0) continue;
        count++;
    }
    return count;
}

bool KMGI_IsOverSpawnLimit(const char[] infected)
{
    if (StrEqual(infected, "tank", false))
        return KMGI_g_MaxTank == 0 || KMGI_CountInfectedType("tank") >= KMGI_g_MaxTank || KMGI_g_MaxSpecial == 0 || KMGI_CountSpecialInfected() >= KMGI_g_MaxSpecial;
    if (StrEqual(infected, "witch", false))
        return KMGI_g_MaxWitch == 0 || KMGI_CountInfectedType("witch") >= KMGI_g_MaxWitch;
    if (StrEqual(infected, "common", false) || StrEqual(infected, "mob", false))
        return KMGI_g_MaxCommon == 0 || KMGI_CountInfectedType("common") >= KMGI_g_MaxCommon;
    return KMGI_g_MaxSpecial == 0 || KMGI_CountSpecialInfected() >= KMGI_g_MaxSpecial;
}

void KMGI_SpawnNextFromGift()
{
    if (KMGI_g_ActiveGift < 0 || KMGI_g_ActiveGift >= KMGI_g_GiftCount) return;
    if (KMGI_g_ActiveCompleted >= KMGI_g_ActiveTargetCount)
    {
        KMGI_g_ActiveEffect++;
        KMGI_BeginActiveEffect();
        return;
    }
    int client = GetClientOfUserId(KMGI_g_ActiveClientUserId);
    if (!KMGI_IsAliveSurvivor(client)) client = KMGI_GetSurvivorClient();
    if (client == 0)
    {
        KMGI_FinishCurrentGift();
        return;
    }
    KMGI_g_ActiveClientUserId = GetClientUserId(client);
    char infected[KMGI_INFECTED_NAME_LENGTH];
    strcopy(infected, sizeof(infected), KMGI_g_Effects[KMGI_g_ActiveGift][KMGI_g_ActiveEffect].infected);
    // Had selamat dinilai bagi SETIAP spawn, bukan hanya ketika gift masuk queue.
    if (KMGI_IsOverSpawnLimit(infected))
    {
        if (KMGI_g_Debug) PrintToServer("[Gift DEBUG] skipped %s: maximum infected already alive.", infected);
        // Skip the rest of this effect immediately: the cap is already reached.
        // A full combo should not block later queued gifts for dozens of timers.
        KMGI_SkipRemainingEffect();
        return;
    }
    KMGI_g_SpawnCountBefore = KMGI_CountInfectedType(infected);
    KMGI_g_SpawnObserved = false;
    KMGI_g_WaitingVerification = true; // Entity/player hooks may fire DURING FakeClientCommand.
    if (!KMGI_SpawnNormal(client, infected))
    {
        KMGI_g_WaitingVerification = false;
        KMGI_SkipRemainingEffect(); // Missing spawn command cannot recover by retrying.
        return;
    }
    KMGI_g_VerifyPass = 0;
    delete KMGI_g_VerifyTimer;
    KMGI_g_VerifyTimer = CreateTimer(KMGI_g_VerifyDelay, KMGI_Timer_VerifySpawn, _, TIMER_FLAG_NO_MAPCHANGE);
}

int KMGI_ZombieClassFromName(const char[] type)
{
    if (StrEqual(type, "smoker", false)) return 1;
    if (StrEqual(type, "boomer", false)) return 2;
    if (StrEqual(type, "hunter", false)) return 3;
    if (StrEqual(type, "spitter", false)) return 4;
    if (StrEqual(type, "jockey", false)) return 5;
    if (StrEqual(type, "charger", false)) return 6;
    if (StrEqual(type, "tank", false)) return 8;
    return -1;
}

int KMGI_CountInfectedType(const char[] infected)
{
    bool isWitch = StrEqual(infected, "witch", false);
    bool isCommon = StrEqual(infected, "common", false) || StrEqual(infected, "mob", false);
    int count = 0;
    if (isWitch || isCommon)
    {
        int ent = -1;
        char classname[16];
        if (isWitch) strcopy(classname, sizeof(classname), "witch");
        else strcopy(classname, sizeof(classname), "infected");
        while ((ent = FindEntityByClassname(ent, classname)) != -1)
            count++;
        return count;
    }

    int zombieClass = KMGI_ZombieClassFromName(infected);
    if (zombieClass == -1) return 0;
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || GetClientTeam(client) != 3 || !IsPlayerAlive(client)) continue;
        if (GetEntProp(client, Prop_Send, "m_zombieClass") == zombieClass)
        {
            if (HasEntProp(client, Prop_Send, "m_isGhost") && GetEntProp(client, Prop_Send, "m_isGhost") != 0) continue;
            count++;
        }
    }
    return count;
}

bool KMGI_SpawnNormal(int client, const char[] infected)
{
    char command[24] = "z_spawn_old";
    int flags = GetCommandFlags(command);
    if (flags == -1)
    {
        strcopy(command, sizeof(command), "z_spawn");
        flags = GetCommandFlags(command);
    }
    if (flags == -1)
    {
        if (!KMGI_g_MissingSpawnCommandWarned)
            LogError("[Gift] Both z_spawn_old and z_spawn are missing; cannot create infected.");
        KMGI_g_MissingSpawnCommandWarned = true;
        return false;
    }
    SetCommandFlags(command, flags & ~FCVAR_CHEAT);
    FakeClientCommand(client, "%s %s auto", command, infected);
    SetCommandFlags(command, flags);
    return true; // command executed; entity creation must be verified separately.
}

// Standard SDKHooks forward: record short-lived common/Witch spawns immediately.
// The count-only fallback cannot see an infected killed before the verify timer.
public void KMGI_OnEntityCreated(int entity, const char[] classname)
{
    if (!KMGI_g_WaitingVerification || KMGI_g_ActiveGift < 0 ||
        KMGI_g_ActiveEffect >= KMGI_g_Gifts[KMGI_g_ActiveGift].effectCount)
        return;
    char expected[KMGI_INFECTED_NAME_LENGTH];
    strcopy(expected, sizeof(expected), KMGI_g_Effects[KMGI_g_ActiveGift][KMGI_g_ActiveEffect].infected);
    if ((StrEqual(expected, "witch", false) && StrEqual(classname, "witch")) ||
        (StrEqual(expected, "common", false) && StrEqual(classname, "infected")))
        KMGI_g_SpawnObserved = true;
}

public void KMGI_Event_PlayerSpawn(Event event, const char[] name, bool dontBroadcast)
{
    if (!KMGI_g_WaitingVerification || KMGI_g_ActiveGift < 0 ||
        KMGI_g_ActiveEffect >= KMGI_g_Gifts[KMGI_g_ActiveGift].effectCount)
        return;
    int spawned = GetClientOfUserId(event.GetInt("userid"));
    if (spawned <= 0 || !IsClientInGame(spawned) || GetClientTeam(spawned) != 3)
        return;
    char expected[KMGI_INFECTED_NAME_LENGTH];
    strcopy(expected, sizeof(expected), KMGI_g_Effects[KMGI_g_ActiveGift][KMGI_g_ActiveEffect].infected);
    int zombieClass = KMGI_ZombieClassFromName(expected);
    if (zombieClass != -1 && HasEntProp(spawned, Prop_Send, "m_zombieClass") &&
        GetEntProp(spawned, Prop_Send, "m_zombieClass") == zombieClass)
        KMGI_g_SpawnObserved = true;
}

void KMGI_SkipRemainingEffect()
{
    if (KMGI_g_ActiveGift < 0) return;
    int skipped = KMGI_g_ActiveTargetCount - KMGI_g_ActiveCompleted;
    if (skipped > 0) KMGI_g_ActiveFailed += skipped;
    KMGI_g_ActiveCompleted = KMGI_g_ActiveTargetCount;
    KMGI_g_WaitingVerification = false;
    KMGI_g_SpawnObserved = false;
    KMGI_g_ActiveEffect++;
    KMGI_BeginActiveEffect();
}

public Action KMGI_Timer_VerifySpawn(Handle timer)
{
    KMGI_g_VerifyTimer = null;
    if (KMGI_g_ActiveGift < 0 || KMGI_g_ActiveGift >= KMGI_g_GiftCount) return Plugin_Stop;
    char infected[KMGI_INFECTED_NAME_LENGTH];
    strcopy(infected, sizeof(infected), KMGI_g_Effects[KMGI_g_ActiveGift][KMGI_g_ActiveEffect].infected);
    int count = KMGI_CountInfectedType(infected);
    if (KMGI_g_Debug)
        PrintToServer("[Gift DEBUG] %s before=%d after=%d verify=%d retry=%d", infected, KMGI_g_SpawnCountBefore, count, KMGI_g_VerifyPass, KMGI_g_RetryCount);
    if (KMGI_g_SpawnObserved || count > KMGI_g_SpawnCountBefore)
    {
        KMGI_CompleteSpawnSlot(true);
        return Plugin_Stop;
    }
    if (KMGI_g_VerifyPass == 0)
    {
        // Grace period reduces false negatives caused by late game spawning.
        KMGI_g_VerifyPass = 1;
        KMGI_g_VerifyTimer = CreateTimer(KMGI_g_VerifyGrace, KMGI_Timer_VerifySpawn, _, TIMER_FLAG_NO_MAPCHANGE);
        return Plugin_Stop;
    }
    // Backward-compatible spawn_retry_max: extra READ-ONLY verification passes.
    // Never send another z_spawn command for the same slot: late spawns may
    // otherwise produce duplicate Tanks/Witches or exceed the alive limit.
    if (KMGI_g_RetryCount < KMGI_g_RetryMax)
    {
        KMGI_g_RetryCount++;
        KMGI_g_VerifyTimer = CreateTimer(KMGI_g_VerifyGrace, KMGI_Timer_VerifySpawn, _, TIMER_FLAG_NO_MAPCHANGE);
        return Plugin_Stop;
    }
    // Unknown outcome: skip, never let a rejected gift block the rest of the queue.
    KMGI_CompleteSpawnSlot(false);
    return Plugin_Stop;
}

void KMGI_CompleteSpawnSlot(bool success)
{
    KMGI_g_WaitingVerification = false;
    KMGI_g_SpawnObserved = false;
    if (success) KMGI_g_ActiveSucceeded++;
    else KMGI_g_ActiveFailed++;
    KMGI_g_ActiveCompleted++;
    KMGI_g_RetryCount = 0;
    KMGI_g_VerifyPass = 0;
    if (KMGI_g_ActiveCompleted >= KMGI_g_ActiveTargetCount)
    {
        KMGI_g_ActiveEffect++;
        KMGI_BeginActiveEffect();
    }
    else
    {
        float delay = KMGI_g_SpawnDelay;
        if (KMGI_g_Gifts[KMGI_g_ActiveGift].spawnDelayOverride > 0.0) delay = KMGI_g_Gifts[KMGI_g_ActiveGift].spawnDelayOverride;
        KMGI_ScheduleNextSpawn(delay);
    }
}

void KMGI_FinishCurrentGift()
{
    if (KMGI_g_ActiveGift >= 0 && KMGI_g_Debug)
        PrintToServer("[Gift DEBUG] finished %s: verified=%d failed/unknown=%d", KMGI_g_Gifts[KMGI_g_ActiveGift].name, KMGI_g_ActiveSucceeded, KMGI_g_ActiveFailed);    KMGI_g_ActiveGift = -1;
    KMGI_g_ActiveClientUserId = 0;
    KMGI_g_WaitingVerification = false;
    KMGI_g_SpawnObserved = false;
    KMGI_g_RetryCount = 0;
    KMGI_ProcessNextGift();
}

int KMGI_FindGift(const char[] name)
{
    for (int i = 0; i < KMGI_g_GiftCount; i++)
        if (StrEqual(KMGI_g_Gifts[i].name, name, false)) return i;
    return -1;
}

void KMGI_ReadGiftArgs(int firstArg, int lastArg, char[] buffer, int maxlen)
{
    buffer[0] = '\0';
    for (int i = firstArg; i <= lastArg; i++)
    {
        char part[KMGI_GIFT_NAME_LENGTH];
        GetCmdArg(i, part, sizeof(part));
        if (i != firstArg) StrCat(buffer, maxlen, " ");
        StrCat(buffer, maxlen, part);
    }
}

bool KMGI_GetManualGiftArgs(int firstArg, int args, char[] name, int maxlen, int &combo)
{
    if (args < firstArg) return false;
    combo = 1;
    int last = args;
    if (args > firstArg)
    {
        char end[16];
        GetCmdArg(args, end, sizeof(end));
        bool digits = end[0] != '\0';
        for (int i = 0; end[i]; i++)
            if (end[i] < '0' || end[i] > '9') digits = false;
        if (digits)
        {
            combo = StringToInt(end);
            last--;
        }
    }
    KMGI_ReadGiftArgs(firstArg, last, name, maxlen);
    TrimString(name);
    return name[0] != '\0' && combo >= 1 && combo <= KMGI_g_ComboLimit;
}

public Action KMGI_Command_Gift(int client, int args)
{
    if (client > 0 && KMGI_g_ManualAdminOnly && !CheckCommandAccess(client, "sm_gift", ADMFLAG_GENERIC, true))
    {
        ReplyToCommand(client, "[Gift] Hanya admin boleh gunakan gift manual.");
        return Plugin_Handled;
    }
    if (!KMGI_g_Enabled)
    {
        ReplyToCommand(client, "[Gift] Gift dimatikan dalam settings.cfg.");
        return Plugin_Handled;
    }
    char name[KMGI_GIFT_NAME_LENGTH];
    int combo;
    if (!KMGI_GetManualGiftArgs(1, args, name, sizeof(name), combo))
    {
        ReplyToCommand(client, "[Gift] Guna: !gift <nama gift> [combo 1-%d]", KMGI_g_ComboLimit);
        return Plugin_Handled;
    }
    int index = KMGI_FindGift(name);
    if (index == -1)
    {
        ReplyToCommand(client, "[Gift] Tiada gift '%s'.", name);
        return Plugin_Handled;
    }
    float now = GetGameTime();
    if (now < KMGI_g_NextManualGiftTime)
    {
        ReplyToCommand(client, "[Gift] Cooldown %.1f saat lagi.", KMGI_g_NextManualGiftTime - now);
        return Plugin_Handled;
    }
    int target = KMGI_IsAliveSurvivor(client) ? client : KMGI_GetSurvivorClient();
    if (target == 0 || !KMGI_AddGiftToQueue(target, index, "", combo))
    {
        ReplyToCommand(client, "[Gift] Gagal: survivor tiada, queue penuh, atau combo melebihi had.");
        return Plugin_Handled;
    }
    KMGI_g_NextManualGiftTime = now + KMGI_g_ManualCooldown;
    ReplyToCommand(client, "[Gift] %s x%d masuk queue.", KMGI_g_Gifts[index].name, combo);
    return Plugin_Handled;
}

public Action KMGI_Command_From(int client, int args)
{
    if (args < 2 || args > 3)
    {
        ReplyToCommand(client, "[Gift] sm_gift_from <donator> <gift> [combo]. Nama dengan ruang guna petikan.");
        return Plugin_Handled;
    }
    if (!KMGI_g_Enabled) return Plugin_Handled;
    char donor[KMGI_DONATOR_NAME_LENGTH], name[KMGI_GIFT_NAME_LENGTH], str[16];
    GetCmdArg(1, donor, sizeof(donor));
    GetCmdArg(2, name, sizeof(name));
    int combo = 1;
    if (args == 3)
    {
        GetCmdArg(3, str, sizeof(str));
        combo = StringToInt(str);
    }
    int id = KMGI_FindDonator(donor), index = KMGI_FindGift(name);
    if (id < 0 || !KMGI_g_Donators[id].enabled || index < 0 || combo < 1 || combo > KMGI_g_ComboLimit)
    {
        ReplyToCommand(client, "[Gift] Donator/gift/combo tidak sah (atau donator dimatikan).");
        return Plugin_Handled;
    }
    int target = KMGI_GetSurvivorClient();
    if (target == 0 || !KMGI_AddGiftToQueue(target, index, donor, combo))
        ReplyToCommand(client, "[Gift] Gagal masuk queue (had spawn/queue atau survivor tiada).");
    else ReplyToCommand(client, "[Gift] %s menghantar %s x%d.", donor, name, combo);
    return Plugin_Handled;
}

public Action KMGI_Command_Test(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, "[Gift] sm_gift_test <gift name>");
        return Plugin_Handled;
    }
    char gift[KMGI_GIFT_NAME_LENGTH];
    KMGI_ReadGiftArgs(1, args, gift, sizeof(gift));
    int index = KMGI_FindGift(gift);
    int target = KMGI_GetSurvivorClient();
    if (index < 0 || target == 0 || !KMGI_AddGiftToQueue(target, index, "", 1))
        ReplyToCommand(client, "[Gift] Test gagal: periksa nama gift/queue/donator/survivor.");
    else ReplyToCommand(client, "[Gift] Test %s dihantar ke queue.", gift);
    return Plugin_Handled;
}

public Action KMGI_Command_Stats(int client, int args)
{
    int limit = 10;
    if (args > 0)
    {
        char num[12];
        GetCmdArg(1, num, sizeof(num));
        limit = StringToInt(num);
    }
    if (limit < 1) limit = 1;
    if (limit > KMGI_g_DonatorCount) limit = KMGI_g_DonatorCount;
    bool printed[KMGI_MAX_DONATORS];
    ReplyToCommand(client, "[Gift] Top %d donator simulasi, dikira semasa gift diterima queue:", limit);
    for (int rank = 0; rank < limit; rank++)
    {
        int best = -1;
        for (int i = 0; i < KMGI_g_DonatorCount; i++)
            if (!printed[i] && (best == -1 || KMGI_g_DonatorStats[i] > KMGI_g_DonatorStats[best])) best = i;
        if (best == -1) break;
        printed[best] = true;
        ReplyToCommand(client, "%d. %s | %d gift", rank + 1, KMGI_g_Donators[best].name, KMGI_g_DonatorStats[best]);
    }
    return Plugin_Handled;
}

public Action KMGI_Command_Check(int client, int args)
{
    char cfgFiles[][] = { "settings.cfg", "gifts.cfg", "donators.cfg", "stats.cfg" };
    char path[PLATFORM_MAX_PATH];
    int missing = 0;
    for (int i = 0; i < sizeof(cfgFiles); i++)
    {
        KMGI_BuildConfigFilePath(path, sizeof(path), cfgFiles[i]);
        if (!FileExists(path))
        {
            ReplyToCommand(client, "[Gift CHECK] Missing %s", cfgFiles[i]);
            missing++;
        }
    }
    int enabledDonors = 0;
    for (int i = 0; i < KMGI_g_DonatorCount; i++)
        if (KMGI_g_Donators[i].enabled) enabledDonors++;
    bool commandAvailable = GetCommandFlags("z_spawn_old") != -1 || GetCommandFlags("z_spawn") != -1;
    int survivor = KMGI_GetSurvivorClient();
    ReplyToCommand(client, "[Gift CHECK] CFG %d/4 | enabled donors %d | gifts %d | spawn cmd %s | alive survivor %s",
        4 - missing, enabledDonors, KMGI_g_GiftCount, commandAvailable ? "YES" : "NO", survivor != 0 ? "YES" : "NO");
    if (missing > 0 || enabledDonors == 0 || KMGI_g_GiftCount == 0 || !commandAvailable)
        ReplyToCommand(client, "[Gift CHECK] NOT READY: inspect CFG/server setup. Try sm_gift_reload.");
    else
        ReplyToCommand(client, "[Gift CHECK] Config/commands ready. Use sm_gift_test Rose to test real spawning.");
    return Plugin_Handled;
}

public Action KMGI_Command_Status(int client, int args)
{
    ReplyToCommand(client, "[Gift] v%s enabled=%d auto=%d donors=%d gifts=%d queue=%d/%d active=%d", KMGI_PLUGIN_VERSION, KMGI_g_Enabled, KMGI_g_AutoEnabled, KMGI_g_DonatorCount, KMGI_g_GiftCount, KMGI_g_QueueCount, KMGI_g_QueueLimit, KMGI_g_ActiveGift != -1);
    ReplyToCommand(client, "[Gift] Alive SI=%d/%d Tank=%d/%d Witch=%d/%d Common=%d/%d", KMGI_CountSpecialInfected(), KMGI_g_MaxSpecial, KMGI_CountInfectedType("tank"), KMGI_g_MaxTank, KMGI_CountInfectedType("witch"), KMGI_g_MaxWitch, KMGI_CountInfectedType("common"), KMGI_g_MaxCommon);
    return Plugin_Handled;
}

public Action KMGI_Command_Reload(int client, int args)
{
    KMGI_SaveStats();
    KMGI_StopAllTimers();
    KMGI_ClearQueue();
    KMGI_EnsureConfigFiles();
    KMGI_LoadAllConfig();
    KMGI_g_NextManualGiftTime = 0.0;
    KMGI_StartAutoTimer();
    ReplyToCommand(client, "[Gift] Config telah dimuat semula dari data/gift_invasion.");
    return Plugin_Handled;
}

public Action KMGI_Command_List(int client, int args)
{
    ReplyToCommand(client, "[Gift] enabled=%d | donors=%d | gifts=%d | waiting=%d/%d | processing=%d", KMGI_g_Enabled, KMGI_g_DonatorCount, KMGI_g_GiftCount, KMGI_g_QueueCount, KMGI_g_QueueLimit, KMGI_g_ActiveGift != -1);
    for (int i = 0; i < KMGI_g_DonatorCount; i++)
        ReplyToCommand(client, "Donator: %s | enabled=%d", KMGI_g_Donators[i].name, KMGI_g_Donators[i].enabled);
    for (int i = 0; i < KMGI_g_GiftCount; i++)
    {
        ReplyToCommand(client, "Gift: %s | chance=%.2f | effects=%d | total=%d", KMGI_g_Gifts[i].name, KMGI_g_Gifts[i].chance, KMGI_g_Gifts[i].effectCount, KMGI_g_Gifts[i].totalCount);
        for (int e = 0; e < KMGI_g_Gifts[i].effectCount; e++)
            ReplyToCommand(client, "   -> %s x%d", KMGI_g_Effects[i][e].infected, KMGI_g_Effects[i][e].count);
    }
    return Plugin_Handled;
}

void KMGI_PrecacheModels()
{
    PrecacheModel("models/infected/smoker.mdl", true);
    PrecacheModel("models/infected/boomer.mdl", true);
    PrecacheModel("models/infected/hunter.mdl", true);
    PrecacheModel("models/infected/spitter.mdl", true);
    PrecacheModel("models/infected/jockey.mdl", true);
    PrecacheModel("models/infected/charger.mdl", true);
    PrecacheModel("models/infected/hulk.mdl", true);
    PrecacheModel("models/infected/witch.mdl", true);
}