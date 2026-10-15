// CrazyBoomer 3.0: Boomer-only spawn, vomit, death and control-transfer logic.
if (!("CrazyBoomer" in getroottable()) || !::CrazyBoomer.AbilitiesReady)
    throw "CrazyBoomer abilities must load before events";
::CrazyBoomerEventModule <-
{
    OnNewLife = function(player,params)
    {
        if (player == null) return;
        local idx = player.GetIndex();
        ::CrazyBoomer.ClearBoomer(idx);
        ::CrazyBoomer.ClearVictim(idx);
        if (idx in ::CrazyBoomer.RecentlyDead) delete ::CrazyBoomer.RecentlyDead[idx];
    },
    OnSpawn = function(player,params)
    {
        if (!::CrazyBoomer.ENABLED || !::CrazyBoomer.RoundActive || !::CrazyBoomer.IsBoomer(player)) return;
        local idx = player.GetIndex();
        if (idx in ::CrazyBoomer.Active && !::CrazyBoomer.SameLife(player,::CrazyBoomer.Active[idx])) ::CrazyBoomer.ClearBoomer(idx);
        if (!(idx in ::CrazyBoomer.Active)) ::CrazyBoomer.ApplyType(player);
    },
    OnPostSpawn = function(player,params)
    {
        if (!::CrazyBoomer.RoundActive || !::CrazyBoomer.IsBoomer(player)) return;
        ::CrazyBoomerEventModule.OnSpawn(player,params);
        local idx = player.GetIndex();
        if (idx in ::CrazyBoomer.Active)
        {
            local st = ::CrazyBoomer.Active[idx];
            if (player.GetMaxHealth() != ::CrazyBoomerConfig.GetHealth(player,st.def))
                ::CrazyBoomer.ApplyStats(player,st.def,true);
        }
    },
    OnPlayerVomited = function(victim,attacker,params)
    {
        if (::CrazyBoomer.IsSurvivor(victim) && attacker != null) ::CrazyBoomer.Triggers.bile++;
        if (attacker!=null && ::CrazyBoomer.IsBoomer(attacker) && !(attacker.GetIndex() in ::CrazyBoomer.Active))
            ::CrazyBoomerEventModule.OnSpawn(attacker,params);
        ::CrazyBoomerVomit.Hit(victim,attacker);
    },
    OnHurt = function(victim,attacker,params)
    {
        if (!::CrazyBoomer.ENABLED || !::CrazyBoomer.RoundActive || victim == null) return;
        ::CrazyBoomer.Triggers.hurt++;
        // Confirm only engine-real ability damage; natural claw remains bonus.
        ::CrazySIDamage.ConfirmHurt(victim,attacker,params);
        // React after real damage has been applied, so HP-based elite phases
        // and the element's visual respond immediately to a survivor hit.
        if (::CrazyBoomer.IsBoomer(victim))
        {
            local idx = victim.GetIndex();
            if (!(idx in ::CrazyBoomer.Active)) ::CrazyBoomerEventModule.OnSpawn(victim,params);
            if (idx in ::CrazyBoomer.Active)
            {
                local st = ::CrazyBoomer.Active[idx];
                if (!::CrazyBoomer.SameLife(victim,st)) return;
                ::CrazyBoomer.UpdateElite(victim,st,Time());
                ::CrazyBoomerFX.Emit(victim,st.def,"hurt",null,st);
            }
            return;
        }
        if (!::CrazyBoomerConfig.Claw_Ability_Enable || !::CrazyBoomer.IsSurvivor(victim) ||
            !::CrazyBoomer.IsBoomer(attacker) || ::CrazySIDamage.CustomDepth > 0) return;
        local weapon = ("weapon" in params) ? params.weapon.tostring().tolower() : "";
        local kind = ("type" in params) ? params.type.tointeger() : 0;
        // Only a natural claw hit may proc. Poison/fire/shock from our own
        // ability must never recursively trigger another hit ability.
        if (weapon != "zombie_claw" && weapon != "boomer_claw" &&
            !((weapon == "" || weapon == "boomer") && (kind & DMG_CLUB) != 0)) return;
        local idx = attacker.GetIndex();
        if (!(idx in ::CrazyBoomer.Active)) ::CrazyBoomerEventModule.OnSpawn(attacker,params);
        if (!(idx in ::CrazyBoomer.Active)) return;
        local st = ::CrazyBoomer.Active[idx];
        if (!::CrazyBoomer.SameLife(attacker,st) || Time() < st.nextClaw) return;
        st.nextClaw = Time()+::CrazyBoomerConfig.Claw_Ability_Cooldown;
        ::CrazyBoomer.Triggers.claw++;
        ::CrazyBoomer.DoVomitAbility(victim,attacker);
    },
    OnAbilityUsed = function(player,ability,params)
    {
        if (!::CrazyBoomer.IsBoomer(player)) return;
        if (ability != "" && ability != "ability_vomit" && ability != "vomit") return;
        local idx = player.GetIndex();
        if (!(idx in ::CrazyBoomer.Active)) ::CrazyBoomerEventModule.OnSpawn(player,params);
        if (!(idx in ::CrazyBoomer.Active)) return;
        local st = ::CrazyBoomer.Active[idx];
        ::CrazyBoomer.Triggers.casts++;
        ::CrazyBoomerVomit.Begin(player);
        ::CrazyBoomerFX.Emit(player,st.def,"cast",null,st);
        local kind = (st.def.vomit == "mirror") ? st.mirrorVomit : st.def.vomit;
        if (kind == "boost" || kind == "combo")
        {
            st.boostUntil = Time()+2.0+0.3*st.def.power;
            ::CrazyBoomer.Hop(player,145.0+20.0*st.def.power,1.08);
        }
    },
    OnDeath = function(victim,attacker,params)
    {
        if (victim == null) return;
        local idx = victim.GetIndex();
        ::CrazyBoomer.ClearVictim(idx);
        if (!(idx in ::CrazyBoomer.Active)) return;
        local st = ::CrazyBoomer.Active[idx];
        if (!::CrazyBoomer.SameLife(victim,st)) { ::CrazyBoomer.ClearBoomer(idx); return; }
        try { st.lastPos = victim.GetLocation(); } catch (e) {}
        ::CrazyBoomer.DoDeathAbility(idx,attacker);
        st.deadUntil <- Time()+1.5;
        ::CrazyBoomer.RecentlyDead[idx] <- st;
        ::CrazyBoomer.ClearBoomer(idx);
    },
    OnPlayerLeft = function(player,name,steamID,params)
    {
        if (player == null) return; // Next discovery/think pass removes invalid handles.
        local idx = player.GetIndex();
        ::CrazyBoomer.ClearBoomer(idx);
        ::CrazyBoomer.ClearVictim(idx);
        if (idx in ::CrazyBoomer.RecentlyDead) delete ::CrazyBoomer.RecentlyDead[idx];
    },
    OnPlayerReplacedBot = function(player,bot,params) { ::CrazyBoomer.QueueControlTransfer(bot,player); },
    OnBotReplacedPlayer = function(player,bot,params) { ::CrazyBoomer.QueueControlTransfer(player,bot); },
    OnRespawning = function(player,params)
    {
        if (player == null) return;
        if (player.GetIndex() in ::CrazyBoomer.Active) ::CrazyBoomer.ClearBoomer(player.GetIndex());
    },
    OnRoundStart = function() { ::CrazyBoomer.ResetRound(true); },
    OnPostNav = function() { ::CrazyBoomer.RoundActive = true; ::CrazyBoomer.Rescan(); },
    OnRoundEnd = function(winner,reason,message,time,params) { ::CrazyBoomer.ResetRound(false); },
    OnMapEnd = function() { ::CrazyBoomer.ResetRound(false); }
};
::CrazySIEvents.RegisterModule("CrazyBoomer",::CrazyBoomerEventModule);
::CrazySIDamage.RegisterModule("CrazyBoomer",function(damageTable)
{
    if (damageTable == null || !("Victim" in damageTable)) return true;
    local player = ::CrazySI.SafePlayer(damageTable.Victim);
    if (!::CrazyBoomer.IsBoomer(player)) return true;
    local idx = player.GetIndex();
    if (!(idx in ::CrazyBoomer.Active)) return true;
    local st = ::CrazyBoomer.Active[idx];
    if (st.detonating) return true; // Kamikaze uses its own death/explosion path.
    local mult = ::CrazyBoomerConfig.IsBot(player) ? ::CrazyBoomerConfig.Bot_Damage_Taken_Multiply : ::CrazyBoomerConfig.Human_Damage_Taken_Multiply;
    if (::CrazyBoomerConfig.Elite_Shield_Enable && st.phase > 1)
        mult *= (st.phase == 3) ? 0.72 : 0.85;
    damageTable.DamageDone = damageTable.DamageDone.tofloat()*mult;
    return damageTable.DamageDone > 0.0;
});
::CrazySI.RegisterModule("CrazyBoomer",{Think=function(params) { return ::CrazyBoomer.Think(params); }});
::CrazyBoomer.EventsReady = true;
::CrazyBoomer.Ready = ::CrazyBoomer.IsModuleReady();
printl("[Crazy Boomer] Boomer lifecycle ready");
