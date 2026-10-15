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
    NativeHurts = {}, PendingHits = {}
};

::CrazySIDamage.RegisterModule <- function(name, callback)
{
    if (name == null || callback == null) return false;
    ::CrazySIDamage.Modules[name.tostring()] <- callback;
    return true;
};

// Each native hurt carries its own target/life. Do not use VSLib's shared
// _lastHurt/_hurtIntent: queued inputs from several victims overwrite it.
::CrazySIDamage.PrunePending <- function(clear = false)
{
    local now = Time();
    foreach (idx, list in clone ::CrazySIDamage.PendingHits)
    {
        for (local i = list.len()-1; i >= 0; i--)
        {
            if (!clear && list[i].until > now && list[i].epoch == ::CrazyBoomer.RoundSerial)
                continue;
            if (!clear) ::CrazySIDamage.Blocked++;
            list.remove(i);
        }
        if (list.len() == 0) delete ::CrazySIDamage.PendingHits[idx];
    }
};
// A real engine player_hurt confirms that TakeDamage affected the survivor.
// Pending hits are keyed to victim/life and original attacker, not a global
// VSLib _lastHurt variable that other addons can overwrite.
::CrazySIDamage.ConfirmHurt <- function(victim, attacker, params)
{
    if (victim == null) return false;
    local idx = victim.GetIndex();
    if (!(idx in ::CrazySIDamage.PendingHits)) return false;
    local list = ::CrazySIDamage.PendingHits[idx], now = Time();
    local ent = victim.GetBaseEntity();
    local owner = null;
    try { if (attacker != null) owner = attacker.GetBaseEntity(); } catch (e) {}
    for (local i = 0; i < list.len(); i++)
    {
        local hit = list[i];
        if (hit.epoch != ::CrazyBoomer.RoundSerial ||
            hit.until <= now || hit.entity != ent ||
            ::CrazySIEvents.GetLife(victim) != hit.life) continue;
        // For a living Boomer, only damage credited to that Boomer counts.
        if (hit.attacker != null && owner != hit.attacker) continue;
        if ("type" in params)
        {
            local engineType = params.type.tointeger();
            if (engineType != 0 && hit.damageType != 0 &&
                (engineType & hit.damageType) == 0) continue;
        }
        list.remove(i);
        if (list.len() == 0) delete ::CrazySIDamage.PendingHits[idx];
        ::CrazySIDamage.Applied++;
        ::CrazySIDamage.LastVictim = idx;
        return true;
    }
    return false;
};

::CrazySIDamage.Prune <- function(clear = false)
{
    ::CrazySIDamage.PrunePending(clear);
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
// Apply *ability* damage to exactly the survivor that was hit by vomit,
// puddle, aura, death cloud or claw bonus. TakeDamage is an engine hit and
// raises player_hurt; the old point_hurt (radius with no DamageTarget)
// could miss the victim or damage another player while waiting for hooks.
::CrazySIDamage.Hurt <- function(victim, damage, damageType = DMG_GENERIC, attacker = null, radius = 64.0, multiplier = 1.0, weapon = "", origin = null)
{
    if (victim == null || !::CrazyBoomer.ENABLED || !::CrazyBoomer.RoundActive) return false;
    local amount = (damage.tofloat() * multiplier.tofloat()).tointeger();
    if (amount <= 0) return false;
    local v = ::CrazySI.SafePlayer(victim);
    if (!::CrazyBoomer.IsSurvivor(v)) return false;
    local entity = null, owner = null, idx = -1;
    try
    {
        entity = v.GetBaseEntity();
        idx = v.GetIndex();
        if (entity == null || !entity.IsValid()) return false;
        if (attacker != null && ::CrazyBoomer.IsBoomer(attacker))
            owner = attacker.GetBaseEntity();
    }
    catch (e) { ::CrazySIDamage.Failed++; return false; }
    ::CrazySIDamage.PrunePending();
    if (!(idx in ::CrazySIDamage.PendingHits)) ::CrazySIDamage.PendingHits[idx] <- [];
    if (::CrazySIDamage.PendingHits[idx].len() >= 24)
    {
        ::CrazySIDamage.PendingHits[idx].remove(0);
        ::CrazySIDamage.Blocked++;
    }
    local hit = { entity=entity, life=::CrazySIEvents.GetLife(v),
        attacker=owner, damageType=damageType.tointeger(),
        epoch=::CrazyBoomer.RoundSerial, until=Time()+1.0 };
    ::CrazySIDamage.PendingHits[idx].append(hit);
    ::CrazySIDamage.Queued++;
    ::CrazySIDamage.CustomDepth++;
    try
    {
        // Direct TakeDamage is supported by L4D2's native VScript engine.
        // The normal game hooks decide whether it is allowed; no forced HP.
        entity.TakeDamage(amount, damageType.tointeger(), owner);
        ::CrazySIDamage.CustomDepth--;
        return true; // queued: ConfirmHurt only increments on real player_hurt.
    }
    catch (e)
    {
        ::CrazySIDamage.CustomDepth--;
        ::CrazySIDamage.Failed++;
        local list = ::CrazySIDamage.PendingHits[idx];
        for (local i=list.len()-1; i>=0; i--)
            if (list[i] == hit) list.remove(i);
        if (list.len() == 0) delete ::CrazySIDamage.PendingHits[idx];
        ::CrazySI.Error("Boomer ability TakeDamage: " + e);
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
