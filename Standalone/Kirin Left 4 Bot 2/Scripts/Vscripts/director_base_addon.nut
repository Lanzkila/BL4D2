// Left 4 Lib must initialize its shared hook hub before Left 4 Bots 2 starts.
if ("L4LSecondRun" in getroottable())
{
	printl("[L4L] Second Run");

	if ("HooksHub" in getroottable())
	{
		::HooksHub.Init();
		::HooksHub.DbgPrintFuncs();

		delete ::L4LSecondRun;
	}
}
else
{
	printl("[L4L] First Run");
	::L4LSecondRun <- 1;
}

// Start Left 4 Bots 2 after the bundled Left 4 Lib bootstrap is ready.
IncludeScript("left4bots");

//if (!("ShouldAvoidItem" in DirectorScript.GetDirectorOptions()))
{
	DirectorScript.GetDirectorOptions().ShouldAvoidItem <- function (classname)
	{
		foreach (item in Left4Bots.ItemsToAvoid)
		{
			if (classname.find(item) != null)
				return !Left4Bots.Settings.items_not_to_avoid;
		}
		
		return Left4Bots.Settings.items_not_to_avoid;
	}
}

if (Left4Bots.Settings.should_hurry)
	DirectorScript.GetDirectorOptions().cm_ShouldHurry <- 1;
