// Kirin Menu / arahan ringkas sahaja. Semua efek, timer, Think dan config berada
// dalam fail event masing-masing, seperti tiga event asal.
::KirinCrashBridge <-
{
    Version = 3
    Definitions = [
        {id="tanker",name="Tanker Rupture",table="g_TankerRupture"},
        {id="pileup",name="Vehicle Pileup",table="g_VehiclePileup"},
        {id="cargo",name="Falling Cargo",table="g_FallingCargo"},
        {id="collapse",name="Building Collapse",table="g_BuildingCollapse"},
        {id="generator",name="Generator Overload",table="g_GeneratorOverload"},
        {id="steam",name="Steam Main Burst",table="g_SteamMainBurst"},
        {id="pipeline",name="Gas Pipeline Rupture",table="g_GasPipelineRupture"},
        {id="depot",name="Fuel Depot Chain Reaction",table="g_FuelDepotChainReaction"},
        {id="quake",name="Earthquake",table="g_Earthquake"},
        {id="storm",name="Lightning Storm",table="g_LightningStorm"},
        {id="airstrike",name="Jet Airstrike",table="g_JetAirstrike"},
        {id="toxic",name="Toxic Spill",table="g_ToxicSpill"}
    ]

    FindRuntime = function(id)
    {
        foreach (def in ::KirinCrashBridge.Definitions)
            if (def.id==id && getroottable().rawin(def.table)) return getroottable()[def.table];
        return null;
    }

    IsReady = function()
    {
        foreach (def in ::KirinCrashBridge.Definitions)
        {
            local runtime=::KirinCrashBridge.FindRuntime(def.id);
            if (runtime==null || !runtime.RuntimeLoaded) return false;
        }
        return true;
    }

    ReloadSettings = function(id=null)
    {
        foreach (def in ::KirinCrashBridge.Definitions)
        {
            if (id!=null && id!=def.id) continue;
            local runtime=::KirinCrashBridge.FindRuntime(def.id);
            if (runtime!=null) runtime.ParseConfigFile();
        }
    }

    PickForPlayer = function(player)
    {
        if (!player || !player.IsValid()) return null;
        local trace={}; VSLU.Player.TraceLine(player,trace,2500.0);
        if (!trace.hit || trace.startsolid) return null;
        local choices=[];
        foreach (def in ::KirinCrashBridge.Definitions)
        {
            local runtime=::KirinCrashBridge.FindRuntime(def.id);
            if (runtime==null || !runtime.Settings.Allow) continue;
            local ground=runtime.Ground(trace.pos,player);
            if (ground!=null && runtime.IsLocationValid(ground)) choices.push(def.id);
        }
        return choices.len()>0 ? choices[RandomInt(0,choices.len()-1)] : null;
    }

    StartForPlayer = function(player,id,trusted=false)
    {
        if (!player || !player.IsValid() || (!trusted && !VSLU.Player.IsHost(player))) return "host";
        if (id=="random") id=::KirinCrashBridge.PickForPlayer(player);
        if (id==null) return "site";
        local runtime=::KirinCrashBridge.FindRuntime(id);
        if (runtime==null) return "unknown";
        return runtime.Initialize(player,runtime.tDestDir.Forward,trusted);
    }

    MarkForPlayer = function(player,id,trusted=false)
    {
        if (!player || !player.IsValid() || (!trusted && !VSLU.Player.IsHost(player))) return "host";
        if (id=="random") id=::KirinCrashBridge.PickForPlayer(player);
        if (id==null) return "site";
        local runtime=::KirinCrashBridge.FindRuntime(id);
        return runtime==null ? "unknown" : runtime.MarkForPlayer(player,trusted);
    }

    Clear = function(id="all")
    {
        local count=0;
        foreach (def in ::KirinCrashBridge.Definitions)
        {
            if (id!="all" && def.id!=id) continue;
            local runtime=::KirinCrashBridge.FindRuntime(def.id);
            if (runtime!=null) count+=runtime.ClearAll();
        }
        return count;
    }

    ClearPoints = function()
    {
        foreach (def in ::KirinCrashBridge.Definitions)
        {
            local runtime=::KirinCrashBridge.FindRuntime(def.id);
            if (runtime!=null) runtime.ClearMapPoints();
        }
    }

    Command = function(player,args)
    {
        if (!VSLU.Player.IsHost(player)) return;
        local id=args!=null && args.len()>0 ? args[0].tolower() : "list";
        if (id=="list")
        {
            foreach (def in ::KirinCrashBridge.Definitions)
                VSLU.SendMessage(player,"[Kirin Crash] !"+def.id+" / !crash "+def.id+" = "+def.name);
            return;
        }
        VSLU.SendMessage(player,"[Kirin Crash] "+id+": "+::KirinCrashBridge.StartForPlayer(player,id));
    }

    ClearCommand = function(player,args)
    {
        if (!VSLU.Player.IsHost(player)) return;
        local id=args!=null && args.len()>0 ? args[0].tolower() : "all";
        VSLU.SendMessage(player,"[Kirin Crash] Event dibersihkan: "+::KirinCrashBridge.Clear(id));
    }

    MarkCommand = function(player,args)
    {
        if (!VSLU.Player.IsHost(player)) return;
        local id=args!=null && args.len()>0 ? args[0].tolower() : "random";
        VSLU.SendMessage(player,"[Kirin Crash] Titik auto: "+::KirinCrashBridge.MarkForPlayer(player,id));
    }

    UnmarkCommand = function(player,args)
    {
        if (!VSLU.Player.IsHost(player)) return;
        ::KirinCrashBridge.ClearPoints();
        VSLU.SendMessage(player,"[Kirin Crash] Titik auto tambahan map ini dibuang.");
    }

    RegisterCommands = function()
    {
        foreach (prefix in ["!",""])
        {
            VSLU.RegisterChatCommand(prefix+"crash",::KirinCrashBridge.Command);
            VSLU.RegisterChatCommand(prefix+"crashclear",::KirinCrashBridge.ClearCommand);
            VSLU.RegisterChatCommand(prefix+"crashmark",::KirinCrashBridge.MarkCommand);
            VSLU.RegisterChatCommand(prefix+"crashunmark",::KirinCrashBridge.UnmarkCommand);
        }
    }

    UnregisterCommands = function()
    {
        foreach (prefix in ["!",""]) foreach (cmd in ["crash","crashclear","crashmark","crashunmark"])
            VSLU.RemoveChatCommand(prefix+cmd);
    }
};
