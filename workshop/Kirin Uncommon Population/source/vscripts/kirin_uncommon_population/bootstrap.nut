// Kirin Uncommon Population RareSafe v2.1 CrashSafe - explicit bridge bootstrap.
// No global director_base_addon.nut or mapspawn_addon.nut is required.

if (!("nanas_uncommon_arsonist" in getroottable()))
    IncludeScript("kirin_uncommon_population/modules/arsonist.nut", getroottable());
if (!("nanas_uncommon_cultist" in getroottable()))
    IncludeScript("kirin_uncommon_population/modules/cultist.nut", getroottable());
if (!("nanas_corpse_eater" in getroottable()))
    IncludeScript("kirin_uncommon_population/modules/corpse_eater.nut", getroottable());
if (!("nanas_kamikaze" in getroottable()))
    IncludeScript("kirin_uncommon_population/modules/kamikaze.nut", getroottable());
if (!("nanas_paramedic" in getroottable()))
    IncludeScript("kirin_uncommon_population/modules/paramedic.nut", getroottable());
if (!("nanas_park_ranger" in getroottable()))
    IncludeScript("kirin_uncommon_population/modules/park_ranger.nut", getroottable());
if (!("nanas_prisoner" in getroottable()))
    IncludeScript("kirin_uncommon_population/modules/prisoner.nut", getroottable());
if (!("nanas_scientist" in getroottable()))
    IncludeScript("kirin_uncommon_population/modules/scientist.nut", getroottable());
if (!("nanas_sewer_worker" in getroottable()))
    IncludeScript("kirin_uncommon_population/modules/sewer_worker.nut", getroottable());
if (!("nanas_uncommon_soldier" in getroottable()))
    IncludeScript("kirin_uncommon_population/modules/soldier.nut", getroottable());

if (!("KirinUncommonController" in getroottable()))
    IncludeScript("kirin_uncommon_population/controller.nut", getroottable());

if ("KirinUncommonRareSafeLoaded" in getroottable()) KirinUncommonRareSafeLoaded = true;
else KirinUncommonRareSafeLoaded <- true;

::KirinUncommonController.ReloadSettings(true);
::KirinUncommonController.Start();
printl("[Kirin Uncommon] RareSafe v2.1 CrashSafe bootstrap ready.");
