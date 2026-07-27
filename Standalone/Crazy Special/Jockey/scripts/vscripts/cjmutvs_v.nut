IncludeScript("crazyjockeys_v", getroottable());
IncludeScript("double_jump2", getroottable());
IncludeScript("tank_jump", getroottable());



MutationOptions <-
{
	// Infected Limits
	CommonLimit = 40,
	JockeyLimit = 5,
	TankLimit = 1,
	WitchLimit = -1,

	SmokerLimit = 0,
	BoomerLimit = 0,
	HunterLimit = 0,
	SpitterLimit = 0,
	ChargerLimit = 0,

	// Director Behavior
	MaxSpecials = 6, // Should align with Jockey+Tank limits
	MegaMobSize = 40,
}


DirectorOptions <-
{
	ActiveChallenge = 1

	BileMobSize = 10

	function ConvertZombieClass( iClass )
	{
		// Force all special infected to spawn as Jockeys
		return 5; // 5 = ZOMBIE_CLASS_JOCKEY
	}

}



