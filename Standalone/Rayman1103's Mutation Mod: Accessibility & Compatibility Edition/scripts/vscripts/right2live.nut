//-----------------------------------------------------
Msg("Activating Right 2 Live\n");
Msg("Made by Rayman1103\n");


MutationOptions <-
{
	ActiveChallenge = 1

	cm_DominatorLimit = 2
	cm_MaxSpecials = 2
	TankHitDamageModifierCoop = 0.5
}

if ( Director.IsSinglePlayerGame() )
{
	function OnGameplayStart()
	{
		if ( Director.IsSessionStartMap() && Director.GetMissionWipes() == 0 )
			SendToServerConsole( "sb_add" );
	}
}
