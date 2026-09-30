// ============================================================================
// CrazySI Damage Adapter
// Version 2.0 / CrazyBoomer 3.1.0
// FULL VSLib spawns native point_hurt entities for Boomer powers. Each hurt
// records its own survivor/life; engine callbacks confirm damage and preserve
// existing SuperTank/mode hooks. Upstream VSLib modules remain unchanged.
// ============================================================================

if (!("VSLib" in getroottable()) || !("CrazySIVSLib" in getroottable()))
    throw "CrazySI Damage requires FULL VSLib";

if ("CrazySIDamage" in getroottable()) delete ::CrazySIDamage;
::CrazySIDamage <- {
    VERSION = "3.1.0", Modules = {}, HookReady = false, CustomDepth = 0,
    PreviousPlayerHook = null, PreviousModeHook = null,
    BaseModeHook = null, ModeDepth = 0,
    PlayerHook = null, ModeHook = null, ModifierHook = null,
    Calls = 0, Applied = 0, Queued = 0, Blocked = 0, Failed = 0, LastVictim = -1,
    NativeHurts = {}
};

::CrazySIDamage.RegisterModule <- function(name, callback)
{
    if (name == null || callback == null) return false;
    ::CrazySIDamage.Modules[name.tostring()] <- callback;
    return true;
};

// Each native hurt carries its own target/life. Do not use VSLib's shared
// _lastHurt/_hurtIntent: queued inputs from several victims overwrite it.
::CrazySIDamage.Prune <- function(clear = false)
{
    foreach (idx, item in clone ::CrazySIDamage.NativeHurts)
    {
        if (!clear && item.until > Time() && item.hurt.IsEntityValid()) continue;
        try { if (item.hurt.IsEntityValid()) item.hurt.GetBaseEntity().Kill(); } catch (e) {}
        delete ::CrazySIDamage.NativeHurts[idx];
    }
};
::CrazySIDamage.GetNativeHurt <- function(data)
{
    foreach (key in ["Inflictor", "Attacker"])
    {
        if (!(key in data) || data[key] == null) continue;
        try
        {
            local idx = data[key].GetEntityIndex();
            if (idx in ::CrazySIDamage.NativeHurts &&
                ::CrazySIDamage.NativeHurts[idx].hurt.GetBaseEntity() == data[key])
                return ::CrazySIDamage.NativeHurts[idx];
        }
        catch (e) {}
    }
    return null;
};
::CrazySIDamage.NativeAllowed <- function(data, item)
{
    local victim = ::CrazySI.SafePlayer(data.Victim);
    return ::CrazyBoomer.ENABLED && ::CrazyBoomer.RoundActive &&
        item.epoch == ::CrazyBoomer.RoundSerial && item.until > Time() &&
        data.Victim == item.victim && ::CrazyBoomer.IsSurvivor(victim) &&
        ::CrazySIEvents.GetLife(victim) == item.life;
};
::CrazySIDamage.Hurt <- function(victim, damage, damageType = DMG_GENERIC, attacker = null, radius = 64.0, multiplier = 1.0, weapon = "", origin = null)
{
    if (victim == null) return false;
    local amount = (damage.tofloat() * multiplier.tofloat()).tointeger();
    if (amount <= 0) return false;
    try
    {
        if (!::CrazyBoomer.IsSurvivor(victim) || !::CrazyBoomer.RoundActive || !::CrazyBoomer.ENABLED) return false;
        if (!::CrazySIDamage.IsHookReady() && !::CrazySIDamage.InstallHook()) throw "native damage hook unavailable";
        ::CrazySIDamage.Prune();
        if (::CrazySIDamage.NativeHurts.len() >= 128) throw "native hurt entity limit";
        // SuperTank uses a native radial point_hurt. Keep world attribution;
        // the per-entity callback below accepts only this selected survivor.
        // No player renaming, self-damage activator or shared VSLib intent.
        local hurt = ::VSLib.Utils.SpawnEntity("point_hurt", "crazy_cb_hurt_"+UniqueString(),
            (origin == null ? victim.GetLocation() : origin)+Vector(0,0,24), QAngle(0,0,0),
            { Damage=amount, DamageType=damageType, DamageRadius=radius+128.0,
              DamageDelay=0.5, spawnflags=0 });
        if (hurt == null) throw "point_hurt unavailable";
        ::CrazySIDamage.NativeHurts[hurt.GetIndex()] <- {
            hurt=hurt, victim=victim.GetBaseEntity(), life=::CrazySIEvents.GetLife(victim),
            epoch=::CrazyBoomer.RoundSerial, amount=amount, until=Time()+0.4,
            attacker=attacker==null?null:attacker.GetBaseEntity(), confirmed=false
        };
        hurt.Input("Hurt", "", 0);
        hurt.KillDelayed(0.2);
        ::CrazySIDamage.Queued++;
        return true;
    }
    catch (e)
    {
        ::CrazySIDamage.Failed++;
        ::CrazySI.Error("native point_hurt: " + e);
        return false;
    }
};

::CrazySIDamage.Damage <- function(victim, damage, damageType = DMG_GENERIC, attacker = null, multiplier = 1.0)
{
    if (victim == null) return false;
    local amount = (damage.tofloat() * multiplier.tofloat()).tointeger();
    if (amount <= 0) return false;
    try
    {
        victim.Damage(amount, damageType, attacker);
        return true;
    }
    catch (e)
    {
        printl("[CrazySI Damage] VSLib Damage failed: " + e);
        return false;
    }
};

::CrazySIDamage.HurtAround <- function(source, damage, damageType = DMG_GENERIC, attacker = null, radius = 128.0, multiplier = 1.0)
{
    if (source == null) return false;
    local amount = (damage.tofloat() * multiplier.tofloat()).tointeger();
    if (amount <= 0) return false;
    try
    {
        source.HurtAround(amount, damageType, "", attacker, radius.tofloat());
        return true;
    }
    catch (e)
    {
        printl("[CrazySI Damage] VSLib HurtAround failed: " + e);
        return false;
    }
};

::CrazySIDamage.HurtTime <- function(victim, damage, damageType, interval, duration, attacker = null, radius = 64.0)
{
    if (victim == null || damage <= 0 || interval <= 0 || duration <= 0) return false;
    try
    {
        victim.HurtTime(damage.tointeger(), damageType, interval.tofloat(), duration.tofloat(), "", attacker, radius.tofloat());
        return true;
    }
    catch (e)
    {
        printl("[CrazySI Damage] VSLib HurtTime failed: " + e);
        return false;
    }
};

::CrazySIDamage.Dispatch <- function(damageTable)
{
    if (damageTable == null) return true;
    // OnDamage.player, OnTakeDamage and the engine scope can all see this same
    // table. Apply our factors once while preserving every existing callback.
    if ("CrazySI_DamageHandled" in damageTable) return damageTable.CrazySI_DamageHandled;
    damageTable.CrazySI_DamageHandled <- true;
    ::CrazySIDamage.Calls++;
    foreach (name, callback in ::CrazySIDamage.Modules)
    {
        try
        {
            local result = callback(damageTable);
            if (result == false) { damageTable.CrazySI_DamageHandled = false; return false; }
        }
        catch (e)
        {
            ::CrazySI.Error("damage " + name + ": " + e);
        }
    }
    return true;
};

::CrazySIDamage.InstallHook <- function()
{
    try
    {
        if (!("EasyLogic" in ::VSLib) || !("OnTakeDamage" in ::VSLib.EasyLogic))
            return false;

        local logic = ::VSLib.EasyLogic;
        if (::CrazySIDamage.ModifierHook == null)
            ::CrazySIDamage.ModifierHook = function(data) { return ::CrazySIDamage.Dispatch(data); };
        logic.OnTakeDamage.CrazySI_Modifiers <- ::CrazySIDamage.ModifierHook;

        // FULL VSLib returns immediately after a class-specific OnDamage hook.
        // SuperTank installs OnDamage.player, so the generic hook alone misses
        // Boomer damage. Chain it; never replace or suppress Tank's callback.
        if (::CrazySIDamage.PlayerHook == null)
            ::CrazySIDamage.PlayerHook = function(victim, attacker, amount, data)
            {
                local previous = ::CrazySIDamage.PreviousPlayerHook;
                if (previous != null)
                {
                    local value = previous.acall([::VSLib.EasyLogic.OnDamage, victim, attacker, amount, data]);
                    if (value != null) data.DamageDone = value;
                }
                if (data.DamageDone <= 0 || !::CrazySIDamage.Dispatch(data)) return 0;
                return data.DamageDone;
            };
        if (!("player" in logic.OnDamage) || logic.OnDamage.player != ::CrazySIDamage.PlayerHook)
        {
            ::CrazySIDamage.PreviousPlayerHook = ("player" in logic.OnDamage) ? logic.OnDamage.player : null;
            logic.OnDamage.player <- ::CrazySIDamage.PlayerHook;
        }

        // A mode/addon can supply its own AllowTakeDamage. Keep that function
        // first, then guarantee the Boomer modifier reaches the real engine.
        if (::CrazySIDamage.ModeHook == null)
            ::CrazySIDamage.ModeHook = function(data)
            {
                local native = ::CrazySIDamage.GetNativeHurt(data);
                if (native != null && !::CrazySIDamage.NativeAllowed(data,native)) return false;
                if (native != null && !("CrazySI_NativePrepared" in data))
                {
                    data.CrazySI_NativePrepared <- true;
                    data.DamageDone = native.amount;
                }
                // Later VSLib loads may move this wrapper into ModeAllowTakeDamage,
                // or another addon may wrap our current function. Break that
                // cycle while still running the original engine/VSLib callback.
                if (::CrazySIDamage.ModeDepth > 0 && "CrazySI_DamageHandled" in data)
                    return data.CrazySI_DamageHandled;
                if (::CrazySIDamage.ModeDepth >= 2) return ::CrazySIDamage.Dispatch(data);
                local previous = (::CrazySIDamage.ModeDepth == 0) ? ::CrazySIDamage.PreviousModeHook : ::CrazySIDamage.BaseModeHook;
                ::CrazySIDamage.ModeDepth++;
                local savedHurt = ::VSLib.EntData._lastHurt;
                local nativeContext = native != null;
                // A legacy VSLib.Hurt from any addon can leave a stale attacker
                // filter. Our per-entity targeting must not inherit that filter.
                if (native != null) { ::VSLib.EntData._lastHurt = -1; ::CrazySIDamage.CustomDepth++; }
                try
                {
                    local allowed = previous == null || previous.acall([::g_ModeScript, data]) != false;
                    if (nativeContext) { ::VSLib.EntData._lastHurt = savedHurt; ::CrazySIDamage.CustomDepth--; nativeContext=false; }
                    ::CrazySIDamage.ModeDepth--;
                    allowed = allowed && ::CrazySIDamage.Dispatch(data);
                    if (native != null && !native.confirmed)
                    {
                        native.confirmed = true;
                        if (allowed && data.DamageDone > 0)
                        {
                            ::CrazySIDamage.Applied++;
                            ::CrazySIDamage.LastVictim = data.Victim.GetEntityIndex();
                        }
                        else ::CrazySIDamage.Blocked++;
                    }
                    return allowed;
                }
                catch (e)
                {
                    if (nativeContext) { ::VSLib.EntData._lastHurt = savedHurt; ::CrazySIDamage.CustomDepth--; }
                    ::CrazySIDamage.ModeDepth--; throw e;
                }
            };
        if (!("AllowTakeDamage" in ::g_ModeScript) || ::g_ModeScript.AllowTakeDamage != ::CrazySIDamage.ModeHook)
        {
            ::CrazySIDamage.PreviousModeHook = ("AllowTakeDamage" in ::g_ModeScript) ? ::g_ModeScript.AllowTakeDamage : null;
            if (::CrazySIDamage.BaseModeHook == null) ::CrazySIDamage.BaseModeHook = ::CrazySIDamage.PreviousModeHook;
            ::g_ModeScript.AllowTakeDamage <- ::CrazySIDamage.ModeHook;
        }
        ::CrazySIDamage.HookReady = ::CrazySIDamage.IsHookReady();
        return ::CrazySIDamage.HookReady;
    }
    catch (e)
    {
        printl("[CrazySI Damage] VSLib OnTakeDamage hook failed: " + e);
        return false;
    }
};

::CrazySIDamage.IsHookReady <- function()
{
    try { return ::g_ModeScript.AllowTakeDamage == ::CrazySIDamage.ModeHook &&
        ::VSLib.EasyLogic.OnDamage.player == ::CrazySIDamage.PlayerHook &&
        ::VSLib.EasyLogic.OnTakeDamage.CrazySI_Modifiers == ::CrazySIDamage.ModifierHook; }
    catch (e) { return false; }
};

::CrazySIDamage.InstallHook();
