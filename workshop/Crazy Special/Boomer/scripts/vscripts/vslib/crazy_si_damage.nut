// ============================================================================
// CrazySI Damage Adapter
// Version 2.0 / CrazyBoomer 3.0.0
// Damage logic is intentionally built on FULL VSLib:
//   Entity.Hurt / Damage / HurtAround / HurtTime
//   VSLib.EasyLogic.OnTakeDamage
// This file only routes per-SI modifiers; it does not replace VSLib damage.
// ============================================================================

if (!("VSLib" in getroottable()) || !("CrazySIVSLib" in getroottable()))
    throw "CrazySI Damage requires FULL VSLib";

if ("CrazySIDamage" in getroottable()) delete ::CrazySIDamage;
::CrazySIDamage <- { VERSION = "2.0", Modules = {}, HookReady = false };

::CrazySIDamage.RegisterModule <- function(name, callback)
{
    if (name == null || callback == null) return false;
    ::CrazySIDamage.Modules[name.tostring()] <- callback;
    return true;
};

::CrazySIDamage.Hurt <- function(victim, damage, damageType = DMG_GENERIC, attacker = null, radius = 64.0, multiplier = 1.0, weapon = "")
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
        printl("[CrazySI Damage] VSLib Hurt failed: " + e);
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
    foreach (name, callback in ::CrazySIDamage.Modules)
    {
        try
        {
            local result = callback(damageTable);
            if (result == false) return false;
        }
        catch (e)
        {
            printl("[CrazySI Damage] " + name + ": " + e);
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

        if ("CrazySI_Modifiers" in ::VSLib.EasyLogic.OnTakeDamage)
            delete ::VSLib.EasyLogic.OnTakeDamage.CrazySI_Modifiers;

        ::VSLib.EasyLogic.OnTakeDamage.CrazySI_Modifiers <- function(damageTable)
        {
            return ::CrazySIDamage.Dispatch(damageTable);
        };

        ::CrazySIDamage.HookReady = true;
        return true;
    }
    catch (e)
    {
        printl("[CrazySI Damage] VSLib OnTakeDamage hook failed: " + e);
        return false;
    }
};

::CrazySIDamage.InstallHook();
