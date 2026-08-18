IncludeScript("hard_strike");
IncludeScript("spmainfile");
IncludeScript("spgameevents");
// IncludeScript("gnome_vs_zombies");

::ExceptionMaps <- [ ]

if( ExceptionMaps.find( Director.GetMapName().tolower() ) != null ){
	return
}

::BLLB <- {}
IncludeScript("BLLB/BLLB_utils", BLLB)
IncludeScript("BLLB/BLLB_itemdata", BLLB)
IncludeScript("BLLB/BLLB_main", BLLB)
