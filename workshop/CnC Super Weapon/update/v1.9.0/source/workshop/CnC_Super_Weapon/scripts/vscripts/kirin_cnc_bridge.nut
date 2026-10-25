// Laluan panggilan lama dikekalkan. Fail ini hanya menghantar pilihan weapon.
::KirinCnCBridgeVersion <- 7;
::KirinCnCLaunch <- function(player,weaponId)
{
    if (!("KirinCnCExt" in getroottable())) return "not_ready_launch";
    if (::KirinCnCExt.Settings==null) return "not_ready_settings";
    return ::KirinCnCExt.Launch(player,weaponId);
};
