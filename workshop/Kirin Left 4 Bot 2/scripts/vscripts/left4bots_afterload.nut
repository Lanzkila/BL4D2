// Loaded by Left4Bots after its stock modules and before event collection.
Msg("Including Kirin L4B2 extension...\n");

IncludeScript("kirin_l4b2/settings");
IncludeScript("kirin_l4b2/core");
IncludeScript("kirin_l4b2/coordination");
IncludeScript("kirin_l4b2/combat");
IncludeScript("kirin_l4b2/navigation");
IncludeScript("kirin_l4b2/tactics");
IncludeScript("kirin_l4b2/operations");
IncludeScript("kirin_l4b2/campaign");
IncludeScript("kirin_l4b2/commands");

::KirinL4B2.RegisterCommands();

// A campaign retry can reuse the same VScript VM. Restart Kirin after L4B2
// rebuilds its round hooks so its scheduler never remains stopped.
::KirinL4B2.OriginalRoundStart <- ::Left4Bots.Events.OnGameEvent_round_start.bindenv(::Left4Bots.Events);
::Left4Bots.Events.OnGameEvent_round_start <- function (params)
{
	::KirinL4B2.OriginalRoundStart(params);
	::KirinL4B2.ResetRoundState();
	::KirinL4B2.Start();
}

::KirinL4B2.OriginalFinaleWin <- ::Left4Bots.Events.OnGameEvent_finale_win.bindenv(::Left4Bots.Events);
::Left4Bots.Events.OnGameEvent_finale_win <- function (params)
{
	::KirinL4B2.StopCampaignTakeover("campaign completed");
	::KirinL4B2.OriginalFinaleWin(params);
}

::KirinL4B2.OriginalAddonStop <- ::Left4Bots.AddonStop.bindenv(::Left4Bots);
::Left4Bots.AddonStop <- function ()
{
	::KirinL4B2.Stop();
	::KirinL4B2.ResetRoundState();
	::KirinL4B2.OriginalAddonStop();
}
