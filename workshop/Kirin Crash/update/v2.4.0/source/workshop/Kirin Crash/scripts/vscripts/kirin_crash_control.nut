// ============================================================================
// Kirin Crash - Master Controls
// Controls three original events and twelve additional world events.
// ============================================================================

class CPluginKirinCrashControl extends VSLU.IScriptPlugin
{
    function Load()
    {
        // IMPORTANT: do not touch EMS files here. VSLU plugin Load() can run
        // before the other Kirin Crash configs have initialized their folder.
        // Settings are loaded lazily on the first round/command check instead.

        // Control commands are intentionally ALWAYS registered so the other
        // command group can be enabled again after being switched off.
        VSLU.RegisterChatCommand("!crashauto", KirinCrashControl.ToggleAuto);
        VSLU.RegisterChatCommand("crashauto", KirinCrashControl.ToggleAuto);

        VSLU.RegisterChatCommand("!crashcmd", KirinCrashControl.ToggleCommands);
        VSLU.RegisterChatCommand("crashcmd", KirinCrashControl.ToggleCommands);

        VSLU.RegisterChatCommand("!crashstatus", KirinCrashControl.Status);
        VSLU.RegisterChatCommand("crashstatus", KirinCrashControl.Status);
        if ("KirinCrashBridge" in getroottable()) KirinCrashBridge.RegisterCommands();

        printl("[Kirin Crash Control] Loaded. Persistent settings will initialize after addon startup.");
    }

    function Unload()
    {
        VSLU.RemoveChatCommand("!crashauto");
        VSLU.RemoveChatCommand("crashauto");

        VSLU.RemoveChatCommand("!crashcmd");
        VSLU.RemoveChatCommand("crashcmd");

        VSLU.RemoveChatCommand("!crashstatus");
        VSLU.RemoveChatCommand("crashstatus");
        if ("KirinCrashBridge" in getroottable()) KirinCrashBridge.UnregisterCommands();
    }

    function OnRoundStartPost() {}
    function OnRoundEnd() {}

    function GetClassName() { return m_sClassName; }
    function GetScriptPluginName() { return m_sScriptPluginName; }
    function GetInterfaceVersion() { return m_InterfaceVersion; }

    static m_InterfaceVersion = 1;
    static m_sClassName = "CPluginKirinCrashControl";
    static m_sScriptPluginName = "Kirin Crash Control";
}

g_PluginKirinCrashControl <- CPluginKirinCrashControl();

KirinCrashControl <-
{
    // Both default ON to preserve the original addon behavior.
    AutoMapEventsEnabled = true
    ManualCommandsEnabled = true

    SettingsPath = "kirin crash/control_settings.nut"
    SettingsLoaded = false

    EnsureSettingsLoaded = function()
    {
        if (!KirinCrashControl.SettingsLoaded)
            KirinCrashControl.LoadSettings();
    }

    SaveSettings = function()
    {
        local sData = "{";
        sData += "\n\tAutoEvents = " + KirinCrashControl.AutoMapEventsEnabled;
        sData += "\n\tCommands = " + KirinCrashControl.ManualCommandsEnabled;
        sData += "\n}";

        StringToFile(KirinCrashControl.SettingsPath, sData);
    }

    LoadSettings = function()
    {
        // Mark first to prevent accidental recursive file access from callbacks.
        KirinCrashControl.SettingsLoaded = true;

        // Defaults preserve original addon behavior.
        KirinCrashControl.AutoMapEventsEnabled = true;
        KirinCrashControl.ManualCommandsEnabled = true;

        local sData = FileToString(KirinCrashControl.SettingsPath);

        if (sData)
        {
            try
            {
                local tData = compilestring("return " + sData)();

                if (tData.rawin("AutoEvents"))
                    KirinCrashControl.AutoMapEventsEnabled = tData.AutoEvents ? true : false;

                if (tData.rawin("Commands"))
                    KirinCrashControl.ManualCommandsEnabled = tData.Commands ? true : false;
            }
            catch (exception)
            {
                error("[Kirin Crash Control] " + exception + "\n");
                error("[Kirin Crash Control] Failed to parse control_settings.nut; resetting defaults\n");
                KirinCrashControl.SaveSettings();
            }
        }
        else
        {
            KirinCrashControl.SaveSettings();
            printl("[Kirin Crash Control] Missing control_settings.nut, created a new one");
        }
    }

    ParseToggle = function(sArgs, currentValue)
    {
        // VSLU passes chat arguments as an array, or null when no argument.
        // No argument = work like a simple ON/OFF button.
        if (sArgs == null || sArgs.len() == 0)
            return !currentValue;

        local arg = sArgs[0].tostring().tolower();

        if (arg == "1" || arg == "on" || arg == "enable" || arg == "true")
            return true;

        if (arg == "0" || arg == "off" || arg == "disable" || arg == "false")
            return false;

        // Unknown argument = toggle, same as pressing the button.
        return !currentValue;
    }

    ToggleAuto = function(hPlayer, sArgs)
    {
        if (!VSLU.Player.IsHost(hPlayer))
            return;

        KirinCrashControl.EnsureSettingsLoaded();

        KirinCrashControl.AutoMapEventsEnabled = KirinCrashControl.ParseToggle(
            sArgs,
            KirinCrashControl.AutoMapEventsEnabled
        );

        KirinCrashControl.SaveSettings();

        VSLU.SendMessage(
            hPlayer,
            "[Kirin Crash] Auto map events: " + (KirinCrashControl.AutoMapEventsEnabled ? "ON" : "OFF")
        );
    }

    ToggleCommands = function(hPlayer, sArgs)
    {
        if (!VSLU.Player.IsHost(hPlayer))
            return;

        KirinCrashControl.EnsureSettingsLoaded();

        KirinCrashControl.ManualCommandsEnabled = KirinCrashControl.ParseToggle(
            sArgs,
            KirinCrashControl.ManualCommandsEnabled
        );

        KirinCrashControl.SaveSettings();

        VSLU.SendMessage(
            hPlayer,
            "[Kirin Crash] Manual event commands: " + (KirinCrashControl.ManualCommandsEnabled ? "ON" : "OFF")
        );
    }

    Status = function(hPlayer, sArgs)
    {
        if (!VSLU.Player.IsHost(hPlayer))
            return;

        KirinCrashControl.EnsureSettingsLoaded();

        VSLU.SendMessage(
            hPlayer,
            "[Kirin Crash] Auto: " + (KirinCrashControl.AutoMapEventsEnabled ? "ON" : "OFF")
            + " | Commands: " + (KirinCrashControl.ManualCommandsEnabled ? "ON" : "OFF")
        );
    }

    CanRunAutoMapEvents = function()
    {
        // First call happens from OnRoundStartPost, after the original
        // Bridge/Plane/Gas config loaders have initialized the EMS folder.
        KirinCrashControl.EnsureSettingsLoaded();
        return KirinCrashControl.AutoMapEventsEnabled;
    }

    CanUseManualCommands = function(hPlayer)
    {
        KirinCrashControl.EnsureSettingsLoaded();

        if (KirinCrashControl.ManualCommandsEnabled)
            return true;

        if (hPlayer != null && VSLU.Player.IsHost(hPlayer))
            VSLU.SendMessage(hPlayer, "[Kirin Crash] Manual event commands are OFF. Use crashcmd to enable them.");

        return false;
    }
}

VSLU.ScriptPluginsHelper.AddScriptPlugin(g_PluginKirinCrashControl);
