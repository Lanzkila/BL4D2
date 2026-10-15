// ============================================================================
// Crazy Boomer - Config / Health Director
// Version 3.1.0
// Inspired by Everice SuperTank config behaviour, adapted only for Boomer.
//
// Human Boomer:
//   Uses editable Human_Health_<type> values from ems/crazy_boomer_config.txt.
// Bot Boomer:
//   Ignores Human_Health_<type>; uses the embedded VPK type HP multiplied by
//   Bot_Health_Multiply. This keeps bot balance tied to the tested VPK values.
// ============================================================================

if ("CrazyBoomerConfig" in getroottable())
    delete ::CrazyBoomerConfig;

::CrazyBoomerConfig <-
{
    VERSION = "3.2.0",
    FILE = "crazy_boomer_config.txt",
    Enable = true,
    Announce_Type = true,
    Human_Health_Multiply = 1.00,
    Bot_Health_Multiply = 1.20,
    Glow_Enable = true,
    Particle_Enable = true,
    FX_Cooldown = 0.35,
    Ability_Damage_Multiply = 1.00,
    Human_Damage_Taken_Multiply = 1.00,
    Bot_Damage_Taken_Multiply = 1.00,
    Preserve_Health_Ratio_On_Control_Change = true,
    TierWeights = {},
    TierLimits = {},
    HumanHealth = {},
    GlowType = {},
    GlowFlashing = {},
    GlowRange = {},
    FXLevel = {},
    Saved = false,
    TierHealth = {}, TierPower = {},
    Elite_Phases_Enable = true, Elite_Shield_Enable = true,
    Elite_Rage_Health = 0.50, Elite_Final_Health = 0.20,
    Elite_Cooldown_Multiply = 0.70, Ability_LineOfSight = true,
    Claw_Ability_Enable = true, Claw_Ability_Cooldown = 0.75,
    Vomit_Ability_Range = 300.0, Vomit_Puddle_Enable = true,
    Vomit_Puddle_Duration = 6.0, Vomit_Puddle_Radius = 64.0, Vomit_Puddle_Interval = 0.75,
    SuperTank_Abilities_Enable = true,
    SuperTank_Shield_Multiplier = 1.0,
    SuperTank_Reflect_Multiplier = 0.20,
    SuperTank_Skyfall_Damage = 1.0,
    Loaded = false
};

::CrazyBoomerConfig.ResetVisualDefaults <- function()
{
    ::CrazyBoomerConfig.GlowType =
    {
        Common = 2, Rare = 2, SR = 3, SSR = 3, SSS = 3,
        Variant = 2, Overload = 3, Hidden = 3
    };
    ::CrazyBoomerConfig.GlowFlashing =
    {
        Common = false, Rare = false, SR = false, SSR = true, SSS = true,
        Variant = false, Overload = true, Hidden = true
    };
    ::CrazyBoomerConfig.GlowRange =
    {
        Common = 1200, Rare = 1800, SR = 2800, SSR = 4200, SSS = 6000,
        Variant = 2500, Overload = 5200, Hidden = 7000
    };
    // 0 = glow/skin only, 1 = one particle burst, 2 = enhanced burst.
    ::CrazyBoomerConfig.FXLevel =
    {
        Common = 1, Rare = 1, SR = 1, SSR = 2, SSS = 2,
        Variant = 1, Overload = 2, Hidden = 2
    };
    // Weighted Director. Values are relative weights, not required to total 100.
    ::CrazyBoomerConfig.TierWeights =
    {
        Common = 50, Rare = 20, SR = 10, SSR = 7, SSS = 4,
        Variant = 5, Overload = 3, Hidden = 1
    };
    // 0 = unlimited. Limits apply to random rolls only; ForceNextType bypasses them.
    ::CrazyBoomerConfig.TierLimits =
    {
        Common = 0, Rare = 0, SR = 0, SSR = 0, SSS = 1,
        Variant = 0, Overload = 1, Hidden = 1
    };
};
::CrazyBoomerConfig.ResetVisualDefaults();

// Raw per-type HP remains editable; tier factors provide the 3.0 strength profile.
::CrazyBoomerConfig.ResetBalanceDefaults <- function()
{
    ::CrazyBoomerConfig.TierHealth = { Common=1.00, Rare=1.00, SR=1.00, SSR=1.00, SSS=1.00, Variant=1.00, Overload=1.00, Hidden=1.00 };
    ::CrazyBoomerConfig.TierPower = { Common=1.00, Rare=1.00, SR=1.00, SSR=1.00, SSS=1.00, Variant=1.00, Overload=1.00, Hidden=1.00 };
};
::CrazyBoomerConfig.ResetBalanceDefaults();
::CrazyBoomerConfig.GetTierHealth <- function(tier) { return (tier in ::CrazyBoomerConfig.TierHealth) ? ::CrazyBoomerConfig.TierHealth[tier] : 1.0; };
::CrazyBoomerConfig.GetTierPower <- function(tier) { return (tier in ::CrazyBoomerConfig.TierPower) ? ::CrazyBoomerConfig.TierPower[tier] : 1.0; };
::CrazyBoomerConfig.HasKey <- function(contents, key)
{
    foreach (line in split(contents, "\n"))
    {
        local eq = line.find("=");
        if (eq != null && strip(line.slice(0,eq)) == key) return true;
    }
    return false;
};
::CrazyBoomerConfig.ToBool <- function(v, fallback = false)
{
    if (v == null) return fallback;
    local s = v.tostring().tolower();
    if (s == "1" || s == "true" || s == "yes" || s == "on") return true;
    if (s == "0" || s == "false" || s == "no" || s == "off") return false;
    return fallback;
};

::CrazyBoomerConfig.ToFloat <- function(v, fallback)
{
    try { return v.tofloat(); } catch (e) { return fallback; }
};

::CrazyBoomerConfig.ToInt <- function(v, fallback)
{
    try { return v.tointeger(); } catch (e) { return fallback; }
};

::CrazyBoomerConfig.ClampInt <- function(v, lo, hi)
{
    if (v < lo) return lo;
    if (v > hi) return hi;
    return v;
};

::CrazyBoomerConfig.Parse <- function(contents, types)
{
    if (contents == null) return false;
    local lines = split(contents, "\n");
    foreach (raw in lines)
    {
        local line = strip(raw.tostring());
        if (line.len() == 0) continue;
        if (line.slice(0,1) == "#") continue;
        local hash = line.find("#");
        if (hash != null) line = strip(line.slice(0, hash));
        local eq = line.find("=");
        if (eq == null) continue;
        local key = strip(line.slice(0, eq));
        local val = strip(line.slice(eq + 1));
        if (key.len() == 0) continue;

        switch (key)
        {
            case "Enable": ::CrazyBoomerConfig.Enable = ::CrazyBoomerConfig.ToBool(val, true); break;
            case "Announce_Type": ::CrazyBoomerConfig.Announce_Type = ::CrazyBoomerConfig.ToBool(val, true); break;
            case "Human_Health_Multiply": ::CrazyBoomerConfig.Human_Health_Multiply = ::CrazyBoomerConfig.ToFloat(val, 1.0); break;
            case "Bot_Health_Multiply": ::CrazyBoomerConfig.Bot_Health_Multiply = ::CrazyBoomerConfig.ToFloat(val, 1.2); break;
            case "Glow_Enable": ::CrazyBoomerConfig.Glow_Enable = ::CrazyBoomerConfig.ToBool(val, true); break;
            case "Particle_Enable": ::CrazyBoomerConfig.Particle_Enable = ::CrazyBoomerConfig.ToBool(val, true); break;
            case "FX_Cooldown": ::CrazyBoomerConfig.FX_Cooldown = ::CrazyBoomerConfig.ToFloat(val, 0.35); break;
            case "Ability_Damage_Multiply": ::CrazyBoomerConfig.Ability_Damage_Multiply = ::CrazyBoomerConfig.ToFloat(val, 1.0); break;
            case "Human_Damage_Taken_Multiply": ::CrazyBoomerConfig.Human_Damage_Taken_Multiply = ::CrazyBoomerConfig.ToFloat(val, 1.0); break;
            case "Bot_Damage_Taken_Multiply": ::CrazyBoomerConfig.Bot_Damage_Taken_Multiply = ::CrazyBoomerConfig.ToFloat(val, 1.0); break;
            case "Preserve_Health_Ratio_On_Control_Change": ::CrazyBoomerConfig.Preserve_Health_Ratio_On_Control_Change = ::CrazyBoomerConfig.ToBool(val, true); break;
            case "Elite_Phases_Enable": ::CrazyBoomerConfig.Elite_Phases_Enable = ::CrazyBoomerConfig.ToBool(val,true); break;
            case "Elite_Shield_Enable": ::CrazyBoomerConfig.Elite_Shield_Enable = ::CrazyBoomerConfig.ToBool(val,true); break;
            case "Ability_LineOfSight": ::CrazyBoomerConfig.Ability_LineOfSight = ::CrazyBoomerConfig.ToBool(val,true); break;
            case "SuperTank_Abilities_Enable": ::CrazyBoomerConfig.SuperTank_Abilities_Enable = ::CrazyBoomerConfig.ToBool(val,true); break;
            case "SuperTank_Shield_Multiplier":
                ::CrazyBoomerConfig.SuperTank_Shield_Multiplier = ::CrazyBoomerConfig.ToFloat(val,1.0);
                if (::CrazyBoomerConfig.SuperTank_Shield_Multiplier < 0.1) ::CrazyBoomerConfig.SuperTank_Shield_Multiplier = 0.1;
                if (::CrazyBoomerConfig.SuperTank_Shield_Multiplier > 3.0) ::CrazyBoomerConfig.SuperTank_Shield_Multiplier = 3.0;
                break;
            case "SuperTank_Reflect_Multiplier":
                ::CrazyBoomerConfig.SuperTank_Reflect_Multiplier = ::CrazyBoomerConfig.ToFloat(val,0.20);
                if (::CrazyBoomerConfig.SuperTank_Reflect_Multiplier < 0.0) ::CrazyBoomerConfig.SuperTank_Reflect_Multiplier = 0.0;
                if (::CrazyBoomerConfig.SuperTank_Reflect_Multiplier > 1.0) ::CrazyBoomerConfig.SuperTank_Reflect_Multiplier = 1.0;
                break;
            case "SuperTank_Skyfall_Damage":
                ::CrazyBoomerConfig.SuperTank_Skyfall_Damage = ::CrazyBoomerConfig.ToFloat(val,1.0);
                if (::CrazyBoomerConfig.SuperTank_Skyfall_Damage < 0.0) ::CrazyBoomerConfig.SuperTank_Skyfall_Damage = 0.0;
                if (::CrazyBoomerConfig.SuperTank_Skyfall_Damage > 2.5) ::CrazyBoomerConfig.SuperTank_Skyfall_Damage = 2.5;
                break;
            case "Claw_Ability_Enable": ::CrazyBoomerConfig.Claw_Ability_Enable = ::CrazyBoomerConfig.ToBool(val,true); break;
            case "Claw_Ability_Cooldown": ::CrazyBoomerConfig.Claw_Ability_Cooldown = ::CrazyBoomerConfig.ToFloat(val,0.75); break;
            case "Vomit_Ability_Range": ::CrazyBoomerConfig.Vomit_Ability_Range = ::CrazyBoomerConfig.ToFloat(val,300.0); break;
            case "Vomit_Puddle_Enable": ::CrazyBoomerConfig.Vomit_Puddle_Enable = ::CrazyBoomerConfig.ToBool(val,true); break;
            case "Vomit_Puddle_Duration": ::CrazyBoomerConfig.Vomit_Puddle_Duration = ::CrazyBoomerConfig.ToFloat(val,6.0); break;
            case "Vomit_Puddle_Radius": ::CrazyBoomerConfig.Vomit_Puddle_Radius = ::CrazyBoomerConfig.ToFloat(val,64.0); break;
            case "Vomit_Puddle_Interval": ::CrazyBoomerConfig.Vomit_Puddle_Interval = ::CrazyBoomerConfig.ToFloat(val,0.75); break;
            case "Elite_Rage_Health": ::CrazyBoomerConfig.Elite_Rage_Health = ::CrazyBoomerConfig.ToFloat(val,0.50); break;
            case "Elite_Final_Health": ::CrazyBoomerConfig.Elite_Final_Health = ::CrazyBoomerConfig.ToFloat(val,0.20); break;
            case "Elite_Cooldown_Multiply": ::CrazyBoomerConfig.Elite_Cooldown_Multiply = ::CrazyBoomerConfig.ToFloat(val,0.70); break;
            default:
                if (key.find("Tier_Health_") == 0 || key.find("Tier_Power_") == 0)
                {
                    local table = (key.find("Tier_Health_") == 0) ? ::CrazyBoomerConfig.TierHealth : ::CrazyBoomerConfig.TierPower;
                    local tier = key.slice((key.find("Tier_Health_") == 0) ? 12 : 11);
                    if (tier in table)
                    {
                        local amount = ::CrazyBoomerConfig.ToFloat(val,table[tier]);
                        if (amount < 0.10) amount = 0.10;
                        if (amount > 20.0) amount = 20.0;
                        table[tier] = amount;
                    }
                    break;
                }
                if (key.find("Human_Health_") == 0)
                {
                    local id = ::CrazyBoomerConfig.ToInt(key.slice(13), 0);
                    if (id > 0 && id in types)
                        ::CrazyBoomerConfig.HumanHealth[id] <- ::CrazyBoomerConfig.ClampInt(::CrazyBoomerConfig.ToInt(val, types[id].hp), 1, 50000);
                    break;
                }
                if (key.find("Glow_Type_") == 0)
                {
                    local tier = key.slice(10);
                    if (tier in ::CrazyBoomerConfig.GlowType)
                        ::CrazyBoomerConfig.GlowType[tier] = ::CrazyBoomerConfig.ClampInt(::CrazyBoomerConfig.ToInt(val, ::CrazyBoomerConfig.GlowType[tier]), 0, 3);
                    break;
                }
                if (key.find("Glow_Flashing_") == 0)
                {
                    local tier = key.slice(14);
                    if (tier in ::CrazyBoomerConfig.GlowFlashing)
                        ::CrazyBoomerConfig.GlowFlashing[tier] = ::CrazyBoomerConfig.ToBool(val, ::CrazyBoomerConfig.GlowFlashing[tier]);
                    break;
                }
                if (key.find("Glow_Range_") == 0)
                {
                    local tier = key.slice(11);
                    if (tier in ::CrazyBoomerConfig.GlowRange)
                        ::CrazyBoomerConfig.GlowRange[tier] = ::CrazyBoomerConfig.ClampInt(::CrazyBoomerConfig.ToInt(val, ::CrazyBoomerConfig.GlowRange[tier]), 0, 99999);
                    break;
                }
                if (key.find("FX_Level_") == 0)
                {
                    local tier = key.slice(9);
                    if (tier in ::CrazyBoomerConfig.FXLevel)
                        ::CrazyBoomerConfig.FXLevel[tier] = ::CrazyBoomerConfig.ClampInt(::CrazyBoomerConfig.ToInt(val, ::CrazyBoomerConfig.FXLevel[tier]), 0, 2);
                    break;
                }
                if (key.find("Weight_") == 0)
                {
                    local tier = key.slice(7);
                    if (tier in ::CrazyBoomerConfig.TierWeights)
                        ::CrazyBoomerConfig.TierWeights[tier] = ::CrazyBoomerConfig.ClampInt(::CrazyBoomerConfig.ToInt(val, ::CrazyBoomerConfig.TierWeights[tier]), 0, 100000);
                    break;
                }
                if (key.find("Limit_") == 0)
                {
                    local tier = key.slice(6);
                    if (tier in ::CrazyBoomerConfig.TierLimits)
                        ::CrazyBoomerConfig.TierLimits[tier] = ::CrazyBoomerConfig.ClampInt(::CrazyBoomerConfig.ToInt(val, ::CrazyBoomerConfig.TierLimits[tier]), 0, 128);
                    break;
                }
                break;
        }
    }

    if (::CrazyBoomerConfig.Human_Health_Multiply < 0.05) ::CrazyBoomerConfig.Human_Health_Multiply = 0.05;
    if (::CrazyBoomerConfig.Bot_Health_Multiply < 0.05) ::CrazyBoomerConfig.Bot_Health_Multiply = 0.05;
    if (::CrazyBoomerConfig.FX_Cooldown < 0.10) ::CrazyBoomerConfig.FX_Cooldown = 0.10;
    if (::CrazyBoomerConfig.Claw_Ability_Cooldown < 0.25) ::CrazyBoomerConfig.Claw_Ability_Cooldown = 0.25;
    if (::CrazyBoomerConfig.Ability_Damage_Multiply < 0.0) ::CrazyBoomerConfig.Ability_Damage_Multiply = 0.0;
    if (::CrazyBoomerConfig.Human_Damage_Taken_Multiply < 0.0) ::CrazyBoomerConfig.Human_Damage_Taken_Multiply = 0.0;
    if (::CrazyBoomerConfig.Bot_Damage_Taken_Multiply < 0.0) ::CrazyBoomerConfig.Bot_Damage_Taken_Multiply = 0.0;
    if (::CrazyBoomerConfig.Elite_Rage_Health < 0.10) ::CrazyBoomerConfig.Elite_Rage_Health = 0.10;
    if (::CrazyBoomerConfig.Elite_Rage_Health > 0.90) ::CrazyBoomerConfig.Elite_Rage_Health = 0.90;
    if (::CrazyBoomerConfig.Elite_Final_Health < 0.05) ::CrazyBoomerConfig.Elite_Final_Health = 0.05;
    if (::CrazyBoomerConfig.Elite_Final_Health >= ::CrazyBoomerConfig.Elite_Rage_Health) ::CrazyBoomerConfig.Elite_Final_Health = ::CrazyBoomerConfig.Elite_Rage_Health * 0.5;
    if (::CrazyBoomerConfig.Elite_Cooldown_Multiply < 0.35) ::CrazyBoomerConfig.Elite_Cooldown_Multiply = 0.35;
    if (::CrazyBoomerConfig.Elite_Cooldown_Multiply > 1.0) ::CrazyBoomerConfig.Elite_Cooldown_Multiply = 1.0;
    ::CrazyBoomerConfig.Vomit_Ability_Range = ::CrazyBoomerConfig.ClampInt(::CrazyBoomerConfig.Vomit_Ability_Range,100,600).tofloat();
    ::CrazyBoomerConfig.Vomit_Puddle_Radius = ::CrazyBoomerConfig.ClampInt(::CrazyBoomerConfig.Vomit_Puddle_Radius,24,100).tofloat();
    if (::CrazyBoomerConfig.Vomit_Puddle_Duration<1.0) ::CrazyBoomerConfig.Vomit_Puddle_Duration=1.0;
    if (::CrazyBoomerConfig.Vomit_Puddle_Duration>15.0) ::CrazyBoomerConfig.Vomit_Puddle_Duration=15.0;
    if (::CrazyBoomerConfig.Vomit_Puddle_Interval<0.4) ::CrazyBoomerConfig.Vomit_Puddle_Interval=0.4;
    if (::CrazyBoomerConfig.Vomit_Puddle_Interval>3.0) ::CrazyBoomerConfig.Vomit_Puddle_Interval=3.0;
    return true;
};


::CrazyBoomerConfig.UpgradeIfNeeded <- function(contents)
{
    if (contents == null) return contents;
    local need = (contents.find("Ability_Damage_Multiply") == null) ||
                 (contents.find("Weight_Common") == null) ||
                 (contents.find("Limit_SSS") == null) ||
                 (contents.find("Preserve_Health_Ratio_On_Control_Change") == null);
    local extra = {
        Elite_Phases_Enable = "true", Elite_Shield_Enable = "true",
        Elite_Rage_Health = "0.50", Elite_Final_Health = "0.20",
        Elite_Cooldown_Multiply = "0.70", Ability_LineOfSight = "true",
        Claw_Ability_Enable = "true", Claw_Ability_Cooldown = "0.75",
        Vomit_Ability_Range = "300.0", Vomit_Puddle_Enable = "true",
        Vomit_Puddle_Duration = "6.0", Vomit_Puddle_Radius = "64.0", Vomit_Puddle_Interval = "0.75",
        SuperTank_Abilities_Enable = "true", SuperTank_Shield_Multiplier = "1.0",
        SuperTank_Reflect_Multiplier = "0.20", SuperTank_Skyfall_Damage = "1.0"
    };
    foreach (tier, value in ::CrazyBoomerConfig.TierHealth) extra["Tier_Health_" + tier] <- value.tostring();
    foreach (tier, value in ::CrazyBoomerConfig.TierPower) extra["Tier_Power_" + tier] <- value.tostring();
    foreach (key, value in extra) if (!::CrazyBoomerConfig.HasKey(contents,key)) need = true;
    for (local i = 76; i <= 83; i++)
        if (!::CrazyBoomerConfig.HasKey(contents,"Human_Health_"+i)) need = true;
    if (!need) return contents;

    local out = contents;
    if (out.len() > 0 && out.slice(out.len()-1) != "\n") out += "\n";
    out += "\n# ---- Crazy Boomer v3.2.0 auto-added core settings ----\n";
    if (contents.find("Ability_Damage_Multiply") == null) out += "Ability_Damage_Multiply = 1.00\n";
    if (contents.find("Human_Damage_Taken_Multiply") == null) out += "Human_Damage_Taken_Multiply = 1.00\n";
    if (contents.find("Bot_Damage_Taken_Multiply") == null) out += "Bot_Damage_Taken_Multiply = 1.00\n";
    if (contents.find("Preserve_Health_Ratio_On_Control_Change") == null) out += "Preserve_Health_Ratio_On_Control_Change = true\n";
    local tiers = ["Common", "Rare", "SR", "SSR", "SSS", "Variant", "Overload", "Hidden"];
    foreach (tier in tiers)
    {
        local wk = "Weight_" + tier;
        local lk = "Limit_" + tier;
        if (contents.find(wk) == null) out += wk + " = " + ::CrazyBoomerConfig.TierWeights[tier] + "\n";
        if (contents.find(lk) == null) out += lk + " = " + ::CrazyBoomerConfig.TierLimits[tier] + "\n";
    }
    out += "\n# Tier_Health = final HP factor after human/bot base HP. Tier_Power = ability power/force.\n";
    out += "# Elite phases: SSR/SSS/Overload/Hidden enrage below Rage_Health, then Final_Health.\n";
    out += "# Shield reduces incoming damage in phase 2/3. Cooldown factor shortens elite aura delay.\n";
    out += "# LineOfSight prevents force/aura damage passing through solid walls.\n";
    out += "# Claw_Ability: natural Boomer claw applies its type's bile power; generated damage never re-procs.\n";
    out += "# Vomit powers use forward contact plus ground pools; particle toggles never disable damage.\n";
    foreach (key, value in extra) if (!::CrazyBoomerConfig.HasKey(contents,key)) out += key + " = " + value + "\n";
    for (local i = 76; i <= 83; i++)
        if (!::CrazyBoomerConfig.HasKey(contents,"Human_Health_"+i) && (i in ::CrazyBoomer.Types))
            out += "Human_Health_"+i+" = "+::CrazyBoomer.Types[i].hp+" # [SuperTank] "+::CrazyBoomer.Types[i].name+"\n";
    try
    {
        ::CrazyBoomerConfig.Saved = StringToFile(::CrazyBoomerConfig.FILE, out);
        printl("[Crazy Boomer] Config upgraded to 3.1.0; old values preserved.");
        return out;
    }
    catch (e) { printl("[Crazy Boomer] Config upgrade skipped: " + e); }
    return contents;
};

::CrazyBoomerConfig.SaveDefaults <- function(types)
{
    local out = "";
    out += "# Crazy Boomer v3.2.0 configuration\n";
    out += "# Auto-created in left4dead2/ems/crazy_boomer_config.txt\n";
    out += "# Human Boomers use Human_Health_<type>. Bot Boomers ignore those values\n";
    out += "# and use the embedded VPK type HP multiplied by Bot_Health_Multiply.\n";
    out += "# Glow/particle defaults are SuperTank-style visuals adapted for Boomer.\n\n";
    out += "Enable = true\n";
    out += "Announce_Type = true\n";
    out += "Human_Health_Multiply = 1.00\n";
    out += "Bot_Health_Multiply = 1.20\n";
    out += "Glow_Enable = true\n";
    out += "Particle_Enable = true\n";
    out += "FX_Cooldown = 0.35\n";
    out += "Ability_Damage_Multiply = 1.00\n";
    out += "Human_Damage_Taken_Multiply = 1.00\n";
    out += "Bot_Damage_Taken_Multiply = 1.00\n";
    out += "Preserve_Health_Ratio_On_Control_Change = true\n";
    out += "# SuperTank-style Boomer powers for types 76-83.\n";
    out += "SuperTank_Abilities_Enable = true\n";
    out += "SuperTank_Shield_Multiplier = 1.0\n";
    out += "SuperTank_Reflect_Multiplier = 0.20\n";
    out += "SuperTank_Skyfall_Damage = 1.0\n\n";

    out += "# Random rarity weights and active limits. 0 limit = unlimited.\n";
    local weightTiers = ["Common", "Rare", "SR", "SSR", "SSS", "Variant", "Overload", "Hidden"];
    foreach (tier in weightTiers)
    {
        out += "Weight_" + tier + " = " + ::CrazyBoomerConfig.TierWeights[tier] + "\n";
        out += "Limit_" + tier + " = " + ::CrazyBoomerConfig.TierLimits[tier] + "\n";
    }
    out += "\n";

    local tiers = ["Common", "Rare", "SR", "SSR", "SSS", "Variant", "Overload", "Hidden"];
    out += "# Glow type: 0=off, 2=visible style, 3=always style.\n";
    foreach (tier in tiers)
    {
        out += "Glow_Type_" + tier + " = " + ::CrazyBoomerConfig.GlowType[tier] + "\n";
        out += "Glow_Flashing_" + tier + " = " + (::CrazyBoomerConfig.GlowFlashing[tier] ? "true" : "false") + "\n";
        out += "Glow_Range_" + tier + " = " + ::CrazyBoomerConfig.GlowRange[tier] + "\n";
        out += "FX_Level_" + tier + " = " + ::CrazyBoomerConfig.FXLevel[tier] + "\n\n";
    }

    out += "# Human Boomer custom health per ability type.\n";
    for (local i = 1; i <= 83; i++)
    {
        if (!(i in types)) continue;
        out += "Human_Health_" + i + " = " + types[i].hp + " # [" + types[i].tier + "] " + types[i].name + "\n";
    }
    try { return StringToFile(::CrazyBoomerConfig.FILE, out); }
    catch (e) { printl("[Crazy Boomer] Could not write config: " + e); }
    return false;
};

::CrazyBoomerConfig.Init <- function(types)
{
    ::CrazyBoomerConfig.ResetVisualDefaults();
    ::CrazyBoomerConfig.ResetBalanceDefaults();
    ::CrazyBoomerConfig.HumanHealth.clear();
    for (local i = 1; i <= 75; i++)
        if (i in types) ::CrazyBoomerConfig.HumanHealth[i] <- types[i].hp;

    local data = null;
    try { data = FileToString(::CrazyBoomerConfig.FILE); } catch (e) { data = null; }
    if (data == null)
    {
        ::CrazyBoomerConfig.SaveDefaults(types);
        try { data = FileToString(::CrazyBoomerConfig.FILE); } catch (e2) { data = null; }
    }
    ::CrazyBoomerConfig.Saved = (data != null);
    if (data != null)
    {
        data = ::CrazyBoomerConfig.UpgradeIfNeeded(data);
        ::CrazyBoomerConfig.Parse(data, types);
    }
    ::CrazyBoomerConfig.Loaded = true;
    printl("[Crazy Boomer] Config ready: ems/" + ::CrazyBoomerConfig.FILE + " | bot hp x" + ::CrazyBoomerConfig.Bot_Health_Multiply);
    return true;
};

::CrazyBoomerConfig.IsBot <- function(player)
{
    if (player == null) return true;

    // Full VSLib already exposes IsBot() on Entity/Player.  Use this first.
    // GetEntityHandle() is only an EHANDLE value and must not be passed to
    // NetProps/entity APIs as if it were the base entity.
    try { return player.IsBot(); } catch (e) {}
    try
    {
        local ent = player.GetBaseEntity();
        if (ent != null && ent.IsValid()) return IsPlayerABot(ent);
    }
    catch (e2) {}
    return true;
};

::CrazyBoomerConfig.GetHealth <- function(player, def)
{
    local hp = def.hp.tointeger();
    if (::CrazyBoomerConfig.IsBot(player))
        hp = ((def.hp.tofloat() * ::CrazyBoomerConfig.Bot_Health_Multiply) + 0.5).tointeger();
    else
    {
        local baseHealth = def.hp;
        if (def.id in ::CrazyBoomerConfig.HumanHealth) baseHealth = ::CrazyBoomerConfig.HumanHealth[def.id];
        hp = ((baseHealth.tofloat() * ::CrazyBoomerConfig.Human_Health_Multiply) + 0.5).tointeger();
    }
    hp = ((hp.tofloat() * ::CrazyBoomerConfig.GetTierHealth(def.tier)) + 0.5).tointeger();
    if (hp < 1) hp = 1;
    if (hp > 50000) hp = 50000;
    return hp;
};

::CrazyBoomerConfig.GetGlowType <- function(tier)
{
    return (tier in ::CrazyBoomerConfig.GlowType) ? ::CrazyBoomerConfig.GlowType[tier] : 2;
};
::CrazyBoomerConfig.GetGlowRange <- function(tier)
{
    return (tier in ::CrazyBoomerConfig.GlowRange) ? ::CrazyBoomerConfig.GlowRange[tier] : 1600;
};
::CrazyBoomerConfig.GetGlowFlashing <- function(tier)
{
    return (tier in ::CrazyBoomerConfig.GlowFlashing) ? ::CrazyBoomerConfig.GlowFlashing[tier] : false;
};
::CrazyBoomerConfig.GetFXLevel <- function(tier)
{
    return (tier in ::CrazyBoomerConfig.FXLevel) ? ::CrazyBoomerConfig.FXLevel[tier] : 0;
};
