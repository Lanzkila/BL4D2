#if defined _kirin_layered_si_healthbar_included
    #endinput
#endif
#define _kirin_layered_si_healthbar_included

/**
 * Override the display maximum for one living entity.
 *
 * Use this after another plugin changes custom maximum health without changing
 * m_iMaxHealth or the standard class health ConVar. The override is discarded
 * automatically when the entity/client slot is reused or respawned.
 *
 * @param entity       SI client or Witch entity index.
 * @param maxHealth    New display maximum (must be at least 1).
 * @return             True when accepted.
 */
native bool KirinLHB_SetDisplayMaxHealth(int entity, int maxHealth);

/**
 * Remove an external override and return an entity to automatic detection.
 *
 * @param entity       SI client or Witch entity index.
 * @return             True when accepted.
 */
native bool KirinLHB_ResetDisplayMaxHealth(int entity);

public SharedPlugin __pl_kirin_layered_si_healthbar =
{
    name = "kirin_layered_si_healthbar",
    file = "kirin_layered_si_healthbar.smx",
#if defined REQUIRE_PLUGIN
    required = 1,
#else
    required = 0,
#endif
};

#if !defined REQUIRE_PLUGIN
public void __pl_kirin_layered_si_healthbar_SetNTVOptional()
{
    MarkNativeAsOptional("KirinLHB_SetDisplayMaxHealth");
    MarkNativeAsOptional("KirinLHB_ResetDisplayMaxHealth");
}
#endif
