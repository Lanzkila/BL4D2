// Dispatcher Think/timer daripada VSLU asal, sebelum bahagian ConVars.
function VSLU_Think()
{
	local idx = 0;
	local length = VSLU.aTimers.len();

	VSLU.ProcessHooks_Think();

	// Functions called per tick
	for (local i = 0; i < VSLU.aOnTickFunctions.len(); ++i)
	{
		try
		{
			VSLU.aOnTickFunctions[i].GetCallingFunction().acall(VSLU.aOnTickFunctions[i].GetArguments());
		}
		catch (e)
		{
			errorl("[VSLU::OnTickFunction Watchdog] " + e);
			errorl("[VSLU::OnTickFunction Watchdog] An error has occurred, on tick function has been removed");

			VSLU.aOnTickFunctions.remove(i);
			--i;
		}
	}

	// Timers
	while (idx < length)
	{
		if (VSLU.aTimers[idx].GetCallTime() <= Time())
		{
			try
			{
				VSLU.aTimers[idx].GetCallingFunction().acall(VSLU.aTimers[idx].GetArguments());
			}
			catch (e)
			{
				errorl("[VSLU::Timer Watchdog] " + e);
				errorl("[VSLU::Timer Watchdog] An error has occurred, a calling task has been removed");
			}

			VSLU.aTimers.remove(idx);
			--length;

			continue;
		}

		++idx;
	}

}
