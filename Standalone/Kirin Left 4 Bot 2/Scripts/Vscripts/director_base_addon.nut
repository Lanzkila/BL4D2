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

::ExceptionMaps <- [ ]

if( ExceptionMaps.find( Director.GetMapName().tolower() ) != null ){
	return
}

::BLLB <- {}
IncludeScript("BLLB/BLLB_utils", BLLB)
IncludeScript("BLLB/BLLB_itemdata", BLLB)
IncludeScript("BLLB/BLLB_main", BLLB)

