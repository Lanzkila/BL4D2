// KIRIN NO-CVAR: Convars.SetValue("sv_consistency", 0);
// KIRIN NO-CVAR: Convars.SetValue("sv_pure_kick_clients", 0);

::AddTimerss <-
{
	TimersList = {}
	TimersID = {}
	ClockList = {}
	count = 0
}

::AddTimerByName <- function(strName, delay, repeat, func, paramTable = null, flags = 0, value = {}){
	::RemoveTimerByName(strName);
	::AddTimerss.TimersID[strName] <- ::AddTimer(delay, repeat, func, paramTable, flags, value);
	return strName;
}

::RemoveTimerByName <- function(strName){
	if (strName in ::AddTimerss.TimersID)
	{
		::AddTimerss.RemoveTimer(::AddTimerss.TimersID[strName]);
		delete ::AddTimerss.TimersID[strName];
	}
}

::itemExRemoveTimer <- function(idx){
	if (idx in ::AddTimerss.TimersList)
		delete ::AddTimerss.TimersList[idx];
}

::AddTimer <- function(delay, repeat, func, paramTable = null, flags = 0, value = {})
{
	local TIMER_FLAG_COUNTDOWN = (1 << 2);
	local TIMER_FLAG_DURATION = (1 << 3);
	local TIMER_FLAG_DURATION_VARIANT = (1 << 4);
	local countg = ::AddTimerss.count;
	
	delay = delay.tofloat();
	repeat = repeat.tointeger();
	
	local rep = (repeat > 0) ? true : false;
	
	if (paramTable == null)
		paramTable = {};
	
	if (typeof value != "table")
	{
		//printf("VSLib Timer Error: Illegal parameter: 'value' parameter needs to be a table.");
		return -1;
	}
	else if (flags & TIMER_FLAG_COUNTDOWN && !("countg" in value))
	{
		//printf("VSLib Timer Error: Could not create the countdown timer because the 'count' field is missing from 'value'.");
		return -1;
	}
	else if ((flags & TIMER_FLAG_DURATION || flags & TIMER_FLAG_DURATION_VARIANT) && !("duration" in value))
	{
		//printf("VSLib Timer Error: Could not create the duration timer because the 'duration' field is missing from 'value'.");
		return -1;
	}
	
	// Convert the flag into countdown
	if (flags & TIMER_FLAG_DURATION)
	{
		flags = flags & ~TIMER_FLAG_DURATION;
		flags = flags | TIMER_FLAG_COUNTDOWN;
		
		value["countg"] <- floor(value["duration"].tofloat() / delay);
	}
	
	++countg;
	::AddTimerss.TimersList[countg] <-
	{
		_delay = delay
		_func = func
		_params = paramTable
		_startTime = Time()
		_baseTime = Time()
		_repeat = rep
		_flags = flags
		_opval = value
	}
	
	::AddTimerss.count = countg;
	return countg;
}

::T_thinkFunc <- function()
{
	local TIMER_FLAG_COUNTDOWN = (1 << 2);
	local TIMER_FLAG_DURATION_VARIANT = (1 << 4);
	
	// current time
	local curtime = Time();
	
	// Execute timers as needed
	foreach (idx, timer in ::AddTimerss.TimersList)
	{
		if ((curtime - timer._startTime) >= timer._delay)
		{
			if (timer._flags & TIMER_FLAG_COUNTDOWN)
			{
				timer._params["TimerCount"] <- timer._opval["count"];
				
				if ((--timer._opval["count"]) <= 0)
					timer._repeat = false;
			}
			
			if (timer._flags & TIMER_FLAG_DURATION_VARIANT && (curtime - timer._baseTime) > timer._opval["duration"])
			{
				delete ::AddTimerss.TimersList[idx];
				continue;
			}
			
			try
			{
				if (timer._func(timer._params) == false)
					timer._repeat = false;
			}
			catch (id)
			{
				if(id == null)return;
				//printf("VSLib Timer caught exception; closing timer %d. Error was: %s", idx, id.tostring());
				local deadFunc = timer._func;
				local params = timer._params;
				delete ::AddTimerss.TimersList[idx];
				deadFunc(params); // this will most likely throw
				continue;
			}
			
			if (timer._repeat)
				timer._startTime = curtime;
			else
				if (idx in ::AddTimerss.TimersList) // recheck-- timer may have been removed by timer callback
					delete ::AddTimerss.TimersList[idx];
		}
	}
	foreach (idx, timer in ::AddTimerss.ClockList)
	{
		if ( Time() > timer._lastUpdateTime )
		{
			local newTime = Time() - timer._lastUpdateTime;
			
			if ( timer._command == 1 )
				timer._value += newTime;
			else if ( timer._command == 2 )
			{
				if ( timer._allowNegTimer )
					timer._value -= newTime;
				else
				{
					if ( timer._value > 0 )
						timer._value -= newTime;
				}
			}
			
			timer._lastUpdateTime <- Time();
		}
	}
}

/*
 * Create a think timer
 */
if (!("_thinkTimer" in ::AddTimerss))
{
	::AddTimerss._thinkTimer <- SpawnEntityFromTable("info_target", { targetname = "vslib_timer" });
	if (::AddTimerss._thinkTimer != null)
	{
		::AddTimerss._thinkTimer.ValidateScriptScope();
		local scrScope = ::AddTimerss._thinkTimer.GetScriptScope();
		scrScope["ThinkTimer"] <- ::T_thinkFunc;
		AddThinkToEnt(::AddTimerss._thinkTimer, "ThinkTimer");
	}
	else
		return;
}

::HpRegenYammy<-
{
	hpregen_enable = 1
	hpregen_threshold = 60
	hpregen_threshold_blackandwhite = 50
	hpregen_enable_blackandwhite = 1
	hpregen_interval = 5
	hpregen_interval_blackandwhite = 25
	hpregen_value = 2
	hpregen_value_blackandwhite = 1
	hpregen_enable_onfire = 0
	hpregen_enable_onvomit = 1
	hpregen_interval_float = 5.0
	hpregen_interval_blackandwhite_float = 25.0
	hpregen_enable_onsi = 0
	hpregen_enable_onlystop = 0
	hpregen_enable_onlystop_blackandwhite = 0
	hpregen_hurttime = 0
	hpregen_hurttime_float = 0.0
	hpregen_hurttime_blackandwhite = 0
	hpregen_hurttime_blackandwhite_float = 0.0
	hpregen_type = 1
	hpregen_type_blackandwhite = 1
	
	hpregen_pill_enable = 0
	hpregen_pill_type = 0
	hpregen_pill_threshold = 100
	hpregen_pill_value = 10
	hpregen_pill_interval = 1
	hpregen_pill_interval_float = 1.0
	hpregen_pill_onsi = 1
	hpregen_pill_onfire = 1
	hpregen_pill_hurttime_enable = 0
	hpregen_pill_value_original = 50
	hpregen_pill_maxtick = 5
	
	hpregen_adrenaline_enable = 0
	hpregen_adrenaline_type = 0
	hpregen_adrenaline_threshold = 100
	hpregen_adrenaline_value = 5
	hpregen_adrenaline_interval = 1
	hpregen_adrenaline_interval_float = 1.0
	hpregen_adrenaline_onsi = 1
	hpregen_adrenaline_onfire = 1
	hpregen_adrenaline_hurttime_enable = 0
	hpregen_adrenaline_value_original = 25
	hpregen_adrenaline_maxtick = 5
	
	NyanPas = 20.0
	NyanPas_BAW = 30.0
}

::HitCheckSur<-
{
	IsNickHit = 0
	IsCoachHit = 0
	IsRochelleHit = 0
	IsEllisHit = 0
	IsBillHit = 0
	IsZoeyHit = 0
	IsLouisHit = 0
	IsFrancisHit = 0
	
	IsNickPill = 0
	IsCoachPill = 0
	IsRochellePill = 0
	IsEllisPill = 0
	IsBillPill = 0
	IsZoeyPill = 0
	IsLouisPill = 0
	IsFrancisPill = 0
	
	IsNickPillused = 0
	IsCoachPillused = 0
	IsRochellePillused = 0
	IsEllisPillused = 0
	IsBillPillused = 0
	IsZoeyPillused = 0
	IsLouisPillused = 0
	IsFrancisPillused = 0
	
	IsNickAdrenaline = 0
	IsCoachAdrenaline = 0
	IsRochelleAdrenaline = 0
	IsEllisAdrenaline = 0
	IsBillAdrenaline = 0
	IsZoeyAdrenaline = 0
	IsLouisAdrenaline = 0
	IsFrancisAdrenaline = 0
	
	IsNickAdrenalineused = 0
	IsCoachAdrenalineused = 0
	IsRochelleAdrenalineused = 0
	IsEllisAdrenalineused = 0
	IsBillAdrenalineused = 0
	IsZoeyAdrenalineused = 0
	IsLouisAdrenalineused = 0
	IsFrancisAdrenalineused = 0
}


if (!Entities.FindByName(null, "hpregen12")) {SpawnEntityFromTable("logic_timer",{targetname="hpregen12",RefireTime = 1.0 , OnTimer = "!caller,runscriptcode,hpregen_origin()"});}
::on <- 1;
::ent <- null;
::hpregen_origin <-function()
{

	if(::HpRegenYammy.hpregen_interval_float != ::HpRegenYammy.NyanPas)
	{
		if(Entities.FindByName(null, "hpregen123"))
		{
			Entities.FindByName(null, "hpregen123").Kill();
		}
	}
	
	::HpRegenYammy.NyanPas = ::HpRegenYammy.hpregen_interval_float;
	
	
	if(::HpRegenYammy.hpregen_interval_blackandwhite_float != ::HpRegenYammy.NyanPas_BAW)
	{
		if(Entities.FindByName(null, "hpregen123_BAW"))
		{
			Entities.FindByName(null, "hpregen123_BAW").Kill();
		}
	}
	
	::HpRegenYammy.NyanPas_BAW = ::HpRegenYammy.hpregen_interval_blackandwhite_float;

	if (!Entities.FindByName(null, "hpregen123")) {SpawnEntityFromTable("logic_timer",{targetname="hpregen123",RefireTime = ::HpRegenYammy.hpregen_interval_float , OnTimer = "!caller,runscriptcode,hpregen_think()"});}
	::on <- 1;
	::ent <- null;
	::hpregen_think <-function()
	{
		while(ent = Entities.FindByClassname(ent,"player"))
		{
			if(ent != null && ent.IsValid())
			{
				if(!ent.IsDead() && !ent.IsDying() && ent.IsSurvivor())
				{
					if(!ent.IsIncapacitated() && !ent.IsHangingFromLedge() && !ent.IsGettingUp())
					{
						if(NetProps.GetPropInt(ent, "m_bIsOnThirdStrike") != 1)
						{
							if(::HpRegenYammy.hpregen_enable == 0)
							return;
							
							if(ent.IsOnFire())
							{
								if(::HpRegenYammy.hpregen_enable_onfire == 0)
								continue;
							}
			
							if(ent.IsIT())
							{
								if(::HpRegenYammy.hpregen_enable_onvomit == 0)
								continue;
							}
						
							if(NetProps.GetPropInt(ent, "m_pounceAttacker") > 0 || NetProps.GetPropInt(ent, "m_pummelAttacker") > 0 || NetProps.GetPropInt(ent, "m_carryAttacker") > 0 || NetProps.GetPropInt(ent, "m_jockeyAttacker") > 0 || NetProps.GetPropInt(ent, "m_tongueOwner") > 0)
							{
								if(::HpRegenYammy.hpregen_enable_onsi == 0)
								continue;
							}
						
							local CurrentVel = ent.GetVelocity().Length2D().tointeger();
							if(CurrentVel > 1)
							{
								if(::HpRegenYammy.hpregen_enable_onlystop == 2)
								continue;
							
								if(CurrentVel > 86)
								{
									if(::HpRegenYammy.hpregen_enable_onlystop == 1)
									continue;
								}
							}
						
							if(::HpRegenYammy.hpregen_hurttime != 0)
							{
								local Chara = ent.GetModelName();
								if(Chara == "models/survivors/survivor_gambler.mdl")
								{
									if(::HitCheckSur.IsNickHit == 1)
									continue;
								}
								if(Chara == "models/survivors/survivor_coach.mdl")
								{
									if(::HitCheckSur.IsCoachHit == 1)
									continue;
								}
								if(Chara == "models/survivors/survivor_producer.mdl")
								{
									if(::HitCheckSur.IsRochelleHit == 1)
									continue;
								}
								if(Chara == "models/survivors/survivor_mechanic.mdl")
								{
									if(::HitCheckSur.IsEllisHit == 1)
									continue;
								}
						
								if(Chara == "models/survivors/survivor_namvet.mdl")
								{
									if(::HitCheckSur.IsBillHit == 1)
									continue;
								}
								if(Chara == "models/survivors/survivor_teenangst.mdl")
								{
									if(::HitCheckSur.IsZoeyHit == 1)
									continue;
								}
								if(Chara == "models/survivors/survivor_manager.mdl")
								{
									if(::HitCheckSur.IsLouisHit == 1)
									continue;
								}
								if(Chara == "models/survivors/survivor_biker.mdl")
								{
									if(::HitCheckSur.IsFrancisHit == 1)
									continue;
								}
							}
							

							local RealHealth = ent.GetHealth().tofloat();
							local TempHealth = ent.GetHealthBuffer().tofloat();
							local ThresFloat = ::HpRegenYammy.hpregen_threshold.tofloat();
							local ValueFloat = ::HpRegenYammy.hpregen_value.tofloat();
				
							if(::HpRegenYammy.hpregen_type == 1)
							{
								if(RealHealth >= ThresFloat)
								continue;
				
								if(RealHealth < ThresFloat)
								{
									local NewRealHealth = RealHealth + ValueFloat;
					
									if(NewRealHealth > ThresFloat)
									{
										NewRealHealth = ThresFloat;
									}
					
									local TotalHealth = NewRealHealth + TempHealth;
									local NewTempHealth;
									if(TotalHealth > 100.0)
									{
										local TempHealthInt = TempHealth.tointeger(); // float - float = 0이 나오면 값이 가끔 이상해짐 
										local TotalHealthInt = TotalHealth.tointeger();
										local NewTempHealthInt = TempHealthInt - (TotalHealthInt - 100);
										NewTempHealth = NewTempHealthInt.tofloat();
									}
									if(TotalHealth <= 100.0)
									{
										NewTempHealth = TempHealth.tofloat();
									}
					
									local FinalHealth = NewRealHealth.tointeger();
									local FinalTempHealth = NewTempHealth.tofloat();
					
									if(RealHealth == FinalHealth || FinalHealth < 0)
									continue;
					
									//ent.SetHealth(FinalHealth);
									NetProps.SetPropInt(ent, "m_iHealth", FinalHealth);
					
									if(TempHealth == FinalTempHealth)
									continue;
									
									if(FinalTempHealth < 0.0)
									FinalTempHealth = 0.0;
					
									ent.SetHealthBuffer(FinalTempHealth);
								}
							}
							
							if(::HpRegenYammy.hpregen_type == 0)
							{
								if(RealHealth + TempHealth >= ThresFloat)
								continue;
				
								if(RealHealth + TempHealth < ThresFloat)
								{
									local NewTempHealth = TempHealth + ValueFloat;
									local TotalHealth = RealHealth + NewTempHealth;
									local FinalTempHealth;
									
									if(TotalHealth > ThresFloat)
									{
										FinalTempHealth = (NewTempHealth - (TotalHealth - ThresFloat)).tofloat();
									}
									if(TotalHealth <= ThresFloat)
									{
										FinalTempHealth = NewTempHealth.tofloat();
									}
									
									if(TempHealth == FinalTempHealth || FinalTempHealth < 0.0)
									continue;
					
									ent.SetHealthBuffer(FinalTempHealth);
								}
							}
						}
					}
				}
			}
		}
	}
	
	if (!Entities.FindByName(null, "hpregen123_BAW")) {SpawnEntityFromTable("logic_timer",{targetname="hpregen123_BAW",RefireTime = ::HpRegenYammy.hpregen_interval_blackandwhite_float , OnTimer = "!caller,runscriptcode,hpregen_think_BAW()"});}
	::on <- 1;
	::ent <- null;
	::hpregen_think_BAW <-function()
	{
		while(ent = Entities.FindByClassname(ent,"player"))
		{
			if(ent != null && ent.IsValid())
			{
				if(!ent.IsDead() && !ent.IsDying() && ent.IsSurvivor())
				{
					if(!ent.IsIncapacitated() && !ent.IsHangingFromLedge() && !ent.IsGettingUp())
					{
						if(NetProps.GetPropInt(ent, "m_bIsOnThirdStrike") == 1)
						{
							if(::HpRegenYammy.hpregen_enable == 0)
							return;
							
							if(::HpRegenYammy.hpregen_enable_blackandwhite == 0)
							continue;
							
							if(ent.IsOnFire())
							{
								if(::HpRegenYammy.hpregen_enable_onfire == 0)
								continue;
							}
			
							if(ent.IsIT())
							{
								if(::HpRegenYammy.hpregen_enable_onvomit == 0)
								continue;
							}
						
							if(NetProps.GetPropInt(ent, "m_pounceAttacker") > 0 || NetProps.GetPropInt(ent, "m_pummelAttacker") > 0 || NetProps.GetPropInt(ent, "m_carryAttacker") > 0 || NetProps.GetPropInt(ent, "m_jockeyAttacker") > 0 || NetProps.GetPropInt(ent, "m_tongueOwner") > 0)
							{
								if(::HpRegenYammy.hpregen_enable_onsi == 0)
								continue;
							}
						
							local CurrentVel = ent.GetVelocity().Length2D().tointeger();
							if(CurrentVel > 1)
							{
								if(::HpRegenYammy.hpregen_enable_onlystop_blackandwhite == 2)
								continue;
							
								if(CurrentVel > 86)
								{
									if(::HpRegenYammy.hpregen_enable_onlystop_blackandwhite == 1)
									continue;
								}
							}
						
							if(::HpRegenYammy.hpregen_hurttime_blackandwhite != 0)
							{
								local Chara = ent.GetModelName();
								if(Chara == "models/survivors/survivor_gambler.mdl")
								{
									if(::HitCheckSur.IsNickHit == 1)
									continue;
								}
								if(Chara == "models/survivors/survivor_coach.mdl")
								{
									if(::HitCheckSur.IsCoachHit == 1)
									continue;
								}
								if(Chara == "models/survivors/survivor_producer.mdl")
								{
									if(::HitCheckSur.IsRochelleHit == 1)
									continue;
								}
								if(Chara == "models/survivors/survivor_mechanic.mdl")
								{
									if(::HitCheckSur.IsEllisHit == 1)
									continue;
								}
						
								if(Chara == "models/survivors/survivor_namvet.mdl")
								{
									if(::HitCheckSur.IsBillHit == 1)
									continue;
								}
								if(Chara == "models/survivors/survivor_teenangst.mdl")
								{
									if(::HitCheckSur.IsZoeyHit == 1)
									continue;
								}
								if(Chara == "models/survivors/survivor_manager.mdl")
								{
									if(::HitCheckSur.IsLouisHit = 1)
									continue;
								}
								if(Chara == "models/survivors/survivor_biker.mdl")
								{
									if(::HitCheckSur.IsFrancisHit = 1)
									continue;
								}
							}
							

							local RealHealth = ent.GetHealth().tofloat();
							local TempHealth = ent.GetHealthBuffer();
							local ThresFloat = ::HpRegenYammy.hpregen_threshold_blackandwhite.tofloat();
							local ValueFloat = ::HpRegenYammy.hpregen_value_blackandwhite.tofloat();
							
							if(::HpRegenYammy.hpregen_type_blackandwhite == 1)
							{
								if(RealHealth >= ThresFloat)
								continue;
				
								if(RealHealth < ThresFloat)
								{
									local NewRealHealth = RealHealth + ValueFloat;
					
									if(NewRealHealth > ThresFloat)
									{
										NewRealHealth = ThresFloat;
									}
					
									local TotalHealth = NewRealHealth + TempHealth;
									local NewTempHealth;
									if(TotalHealth > 100.0)
									{
										local TempHealthInt = TempHealth.tointeger(); // float - float = 0이 나오면 값이 가끔 이상해짐 
										local TotalHealthInt = TotalHealth.tointeger();
										local NewTempHealthInt = TempHealthInt - (TotalHealthInt - 100);
										NewTempHealth = NewTempHealthInt.tofloat();
									}
									if(TotalHealth <= 100.0)
									{
										NewTempHealth = TempHealth.tofloat();
									}
					
									local FinalHealth = NewRealHealth.tointeger();
									local FinalTempHealth = NewTempHealth.tofloat();
					
									if(RealHealth == FinalHealth || FinalHealth < 0)
									continue;
					
									//ent.SetHealth(FinalHealth);
									NetProps.SetPropInt(ent, "m_iHealth", FinalHealth);
					
									if(TempHealth == FinalTempHealth)
									continue;
									
									if(FinalTempHealth < 0.0)
									FinalTempHealth = 0.0;
					
									ent.SetHealthBuffer(FinalTempHealth);
								}
							}
							
							if(::HpRegenYammy.hpregen_type_blackandwhite == 0)
							{
								if(RealHealth + TempHealth >= ThresFloat)
								continue;
				
								if(RealHealth + TempHealth < ThresFloat)
								{
									local NewTempHealth = TempHealth + ValueFloat;
									local TotalHealth = RealHealth + NewTempHealth;
									local FinalTempHealth;
									
									if(TotalHealth > ThresFloat)
									{
										FinalTempHealth = (NewTempHealth - (TotalHealth - ThresFloat)).tofloat();
									}
									if(TotalHealth <= ThresFloat)
									{
										FinalTempHealth = NewTempHealth.tofloat();
									}
									
									if(TempHealth == FinalTempHealth || FinalTempHealth < 0.0)
									continue;
					
									ent.SetHealthBuffer(FinalTempHealth);
								}
							}
						}
					}
				}
			}
		}
	}
}

::HpRegenYam<-
{
	function HealingFunc(ent)
	{
		if(::HpRegenYammy.hpregen_enable == 0)
		return;
							
		if(::HpRegenYammy.hpregen_pill_enable == 0)
		return;
							
		if(ent.IsOnFire())
		{
			if(::HpRegenYammy.hpregen_pill_onfire == 0)
			return;
		}
						
		if(NetProps.GetPropInt(ent, "m_pounceAttacker") > 0 || NetProps.GetPropInt(ent, "m_pummelAttacker") > 0 || NetProps.GetPropInt(ent, "m_carryAttacker") > 0 || NetProps.GetPropInt(ent, "m_jockeyAttacker") > 0 || NetProps.GetPropInt(ent, "m_tongueOwner") > 0)
		{
			if(::HpRegenYammy.hpregen_pill_onsi == 0)
			return;
		}
						
		if(::HpRegenYammy.hpregen_pill_hurttime_enable == 2)
		{
			local Chara = ent.GetModelName();
			if(Chara == "models/survivors/survivor_gambler.mdl")
			{
				if(::HitCheckSur.IsNickHit == 1)
				return;
			}
			if(Chara == "models/survivors/survivor_coach.mdl")
			{
				if(::HitCheckSur.IsCoachHit == 1)
				return;
			}
			if(Chara == "models/survivors/survivor_producer.mdl")
			{
				if(::HitCheckSur.IsRochelleHit == 1)
				return;
			}
			if(Chara == "models/survivors/survivor_mechanic.mdl")
			{
				if(::HitCheckSur.IsEllisHit == 1)
				return;
			}
						
			if(Chara == "models/survivors/survivor_namvet.mdl")
			{
				if(::HitCheckSur.IsBillHit == 1)
				return;
			}
			if(Chara == "models/survivors/survivor_teenangst.mdl")
			{
				if(::HitCheckSur.IsZoeyHit == 1)
				return;
			}
			if(Chara == "models/survivors/survivor_manager.mdl")
			{
				if(::HitCheckSur.IsLouisHit == 1)
				return;
			}
			if(Chara == "models/survivors/survivor_biker.mdl")
			{
				if(::HitCheckSur.IsFrancisHit == 1)
				return;
			}
		}
		
		if(::HpRegenYammy.hpregen_pill_hurttime_enable == 1)
		{
			local Chara = ent.GetModelName();
			if(Chara == "models/survivors/survivor_gambler.mdl")
			{
				if(::HitCheckSur.IsNickHit == 1)
				{
					::HitCheckSur.IsNickPill--;
					if(::HitCheckSur.IsNickPill < 0)
					::HitCheckSur.IsNickPill = 0;
					return;
				}
			}
			if(Chara == "models/survivors/survivor_coach.mdl")
			{
				if(::HitCheckSur.IsCoachHit == 1)
				{
					::HitCheckSur.IsCoachPill--;
					if(::HitCheckSur.IsCoachPill < 0)
					::HitCheckSur.IsCoachPill = 0;
					return;
				}
			}
			if(Chara == "models/survivors/survivor_producer.mdl")
			{
				if(::HitCheckSur.IsRochelleHit == 1)
				{
					::HitCheckSur.IsRochellePill--;
					if(::HitCheckSur.IsRochellePill < 0)
					::HitCheckSur.IsRochellePill = 0;
					return;
				}
			}
			if(Chara == "models/survivors/survivor_mechanic.mdl")
			{
				if(::HitCheckSur.IsEllisHit == 1)
				{
					::HitCheckSur.IsEllisPill--;
					if(::HitCheckSur.IsEllisPill < 0)
					::HitCheckSur.IsEllisPill = 0;
					return;
				}
			}
						
			if(Chara == "models/survivors/survivor_namvet.mdl")
			{
				if(::HitCheckSur.IsBillHit == 1)
				{
					::HitCheckSur.IsBillPill--;
					if(::HitCheckSur.IsBillPill < 0)
					::HitCheckSur.IsBillPill = 0;
					return;
				}
			}
			if(Chara == "models/survivors/survivor_teenangst.mdl")
			{
				if(::HitCheckSur.IsZoeyHit == 1)
				{
					::HitCheckSur.IsZoeyPill--;
					if(::HitCheckSur.IsZoeyPill < 0)
					::HitCheckSur.IsZoeyPill = 0;
					return;
				}
			}
			if(Chara == "models/survivors/survivor_manager.mdl")
			{
				if(::HitCheckSur.IsLouisHit == 1)
				{
					::HitCheckSur.IsLouisPill--;
					if(::HitCheckSur.IsLouisPill < 0)
					::HitCheckSur.IsLouisPill = 0;
					return;
				}
			}
			if(Chara == "models/survivors/survivor_biker.mdl")
			{
				if(::HitCheckSur.IsFrancisHit == 1)
				{
					::HitCheckSur.IsFrancisPill--;
					if(::HitCheckSur.IsFrancisPill < 0)
					::HitCheckSur.IsFrancisPill = 0;
					return;
				}
			}
		}
		
		if(ent.IsHangingFromLedge())
		{
			local Chara = ent.GetModelName();
			if(Chara == "models/survivors/survivor_gambler.mdl")
			{
				::HitCheckSur.IsNickPill--;
				if(::HitCheckSur.IsNickPill < 0)
				::HitCheckSur.IsNickPill = 0;
				return;
			}
			if(Chara == "models/survivors/survivor_coach.mdl")
			{
				::HitCheckSur.IsCoachPill--;
				if(::HitCheckSur.IsCoachPill < 0)
				::HitCheckSur.IsCoachPill = 0;
				return;
			}
			if(Chara == "models/survivors/survivor_producer.mdl")
			{
				::HitCheckSur.IsRochellePill--;
				if(::HitCheckSur.IsRochellePill < 0)
				::HitCheckSur.IsRochellePill = 0;
				return;
			}
			if(Chara == "models/survivors/survivor_mechanic.mdl")
			{
				::HitCheckSur.IsEllisPill--;
				if(::HitCheckSur.IsEllisPill < 0)
				::HitCheckSur.IsEllisPill = 0;
				return;
			}
						
			if(Chara == "models/survivors/survivor_namvet.mdl")
			{
				::HitCheckSur.IsBillPill--;
				if(::HitCheckSur.IsBillPill < 0)
				::HitCheckSur.IsBillPill = 0;
				return;
			}
			if(Chara == "models/survivors/survivor_teenangst.mdl")
			{
				::HitCheckSur.IsZoeyPill--;
				if(::HitCheckSur.IsZoeyPill < 0)
				::HitCheckSur.IsZoeyPill = 0;
				return;
			}
			if(Chara == "models/survivors/survivor_manager.mdl")
			{
				::HitCheckSur.IsLouisPill--;
				if(::HitCheckSur.IsLouisPill < 0)
				::HitCheckSur.IsLouisPill = 0;
				return;
			}
			if(Chara == "models/survivors/survivor_biker.mdl")
			{
				::HitCheckSur.IsFrancisPill--;
				if(::HitCheckSur.IsFrancisPill < 0)
				::HitCheckSur.IsFrancisPill = 0;
				return;
			}
		}
							
		local RealHealth = ent.GetHealth().tofloat();
		local TempHealth = ent.GetHealthBuffer();
		local ThresFloat = ::HpRegenYammy.hpregen_pill_threshold.tofloat();
		local ValueFloat = ::HpRegenYammy.hpregen_pill_value.tofloat();
							
		if(::HpRegenYammy.hpregen_pill_type == 1)
		{
			if(RealHealth >= ThresFloat)
			return;
				
			if(RealHealth < ThresFloat)
			{
				local NewRealHealth = RealHealth + ValueFloat;
					
				if(NewRealHealth > ThresFloat)
				{
					NewRealHealth = ThresFloat;
				}
					
				local TotalHealth = NewRealHealth + TempHealth;
				local NewTempHealth;
				if(TotalHealth > 100.0)
				{
					local TempHealthInt = TempHealth.tointeger(); // float - float = 0이 나오면 값이 가끔 이상해짐 
					local TotalHealthInt = TotalHealth.tointeger();
					local NewTempHealthInt = TempHealthInt - (TotalHealthInt - 100);
					NewTempHealth = NewTempHealthInt.tofloat();
				}
				if(TotalHealth <= 100.0)
				{
					NewTempHealth = TempHealth.tofloat();
				}
					
				local FinalHealth = NewRealHealth.tointeger();
				local FinalTempHealth = NewTempHealth.tofloat();
					
				if(RealHealth == FinalHealth || FinalHealth < 0)
				return;
					
				//ent.SetHealth(FinalHealth);
				NetProps.SetPropInt(ent, "m_iHealth", FinalHealth);
					
				if(TempHealth == FinalTempHealth)
				return;
									
				if(FinalTempHealth < 0.0)
				FinalTempHealth = 0.0;
					
				ent.SetHealthBuffer(FinalTempHealth);
			}
		}
							
		if(::HpRegenYammy.hpregen_pill_type == 0)
		{
			if(RealHealth + TempHealth >= ThresFloat)
			return;
				
			if(RealHealth + TempHealth < ThresFloat)
			{
				local NewTempHealth = TempHealth + ValueFloat;
				local TotalHealth = RealHealth + NewTempHealth;
				local FinalTempHealth;
									
				if(TotalHealth > ThresFloat)
				{
					FinalTempHealth = (NewTempHealth - (TotalHealth - ThresFloat)).tofloat();
				}
				if(TotalHealth <= ThresFloat)
				{
					FinalTempHealth = NewTempHealth.tofloat();
				}
									
				if(TempHealth == FinalTempHealth || FinalTempHealth < 0.0)
				return;
					
				ent.SetHealthBuffer(FinalTempHealth);
			}
		}
	}

	function HealingFunc_MapTransition(ent, Pill_Stack)
	{
		if(::HpRegenYammy.hpregen_enable == 0)
		return;
		
		if(::HpRegenYammy.hpregen_pill_enable == 0)
		return;
		
		local RealHealth = ent.GetHealth().tofloat();
		local TempHealth = ent.GetHealthBuffer();
		local ThresFloat = ::HpRegenYammy.hpregen_pill_threshold.tofloat();
		local ValueFloat = (::HpRegenYammy.hpregen_pill_value*Pill_Stack).tofloat();
							
		if(::HpRegenYammy.hpregen_pill_type == 1)
		{
			if(RealHealth >= ThresFloat)
			return;
				
			if(RealHealth < ThresFloat)
			{
				local NewRealHealth = RealHealth + ValueFloat;
					
				if(NewRealHealth > ThresFloat)
				{
					NewRealHealth = ThresFloat;
				}
					
				local TotalHealth = NewRealHealth + TempHealth;
				local NewTempHealth;
				if(TotalHealth > 100.0)
				{
					local TempHealthInt = TempHealth.tointeger(); // float - float = 0이 나오면 값이 가끔 이상해짐 
					local TotalHealthInt = TotalHealth.tointeger();
					local NewTempHealthInt = TempHealthInt - (TotalHealthInt - 100);
					NewTempHealth = NewTempHealthInt.tofloat();
				}
				if(TotalHealth <= 100.0)
				{
					NewTempHealth = TempHealth.tofloat();
				}
					
				local FinalHealth = NewRealHealth.tointeger();
				local FinalTempHealth = NewTempHealth.tofloat();
					
				if(RealHealth == FinalHealth || FinalHealth < 0)
				return;
					
				//ent.SetHealth(FinalHealth);
				NetProps.SetPropInt(ent, "m_iHealth", FinalHealth);
					
				if(TempHealth == FinalTempHealth)
				return;
									
				if(FinalTempHealth < 0.0)
				FinalTempHealth = 0.0;
					
				ent.SetHealthBuffer(FinalTempHealth);
			}
		}
							
		if(::HpRegenYammy.hpregen_pill_type == 0)
		{
			if(RealHealth + TempHealth >= ThresFloat)
			return;
				
			if(RealHealth + TempHealth < ThresFloat)
			{
				local NewTempHealth = TempHealth + ValueFloat;
				local TotalHealth = RealHealth + NewTempHealth;
				local FinalTempHealth;
									
				if(TotalHealth > ThresFloat)
				{
					FinalTempHealth = (NewTempHealth - (TotalHealth - ThresFloat)).tofloat();
				}
				if(TotalHealth <= ThresFloat)
				{
					FinalTempHealth = NewTempHealth.tofloat();
				}
									
				if(TempHealth == FinalTempHealth || FinalTempHealth < 0.0)
				return;
					
				ent.SetHealthBuffer(FinalTempHealth);
			}
		}
	}
	
	function HealingFunc_Adrenaline(ent)
	{
		if(::HpRegenYammy.hpregen_enable == 0)
		return;
		
		if(::HpRegenYammy.hpregen_adrenaline_enable == 0)
		return;
							
		if(ent.IsOnFire())
		{
			if(::HpRegenYammy.hpregen_adrenaline_onfire == 0)
			return;
		}
						
		if(NetProps.GetPropInt(ent, "m_pounceAttacker") > 0 || NetProps.GetPropInt(ent, "m_pummelAttacker") > 0 || NetProps.GetPropInt(ent, "m_carryAttacker") > 0 || NetProps.GetPropInt(ent, "m_jockeyAttacker") > 0 || NetProps.GetPropInt(ent, "m_tongueOwner") > 0)
		{
			if(::HpRegenYammy.hpregen_adrenaline_onsi == 0)
			return;
		}
						
		if(::HpRegenYammy.hpregen_adrenaline_hurttime_enable == 2)
		{
			local Chara = ent.GetModelName();
			if(Chara == "models/survivors/survivor_gambler.mdl")
			{
				if(::HitCheckSur.IsNickHit == 1)
				return;
			}
			if(Chara == "models/survivors/survivor_coach.mdl")
			{
				if(::HitCheckSur.IsCoachHit == 1)
				return;
			}
			if(Chara == "models/survivors/survivor_producer.mdl")
			{
				if(::HitCheckSur.IsRochelleHit == 1)
				return;
			}
			if(Chara == "models/survivors/survivor_mechanic.mdl")
			{
				if(::HitCheckSur.IsEllisHit == 1)
				return;
			}
						
			if(Chara == "models/survivors/survivor_namvet.mdl")
			{
				if(::HitCheckSur.IsBillHit == 1)
				return;
			}
			if(Chara == "models/survivors/survivor_teenangst.mdl")
			{
				if(::HitCheckSur.IsZoeyHit == 1)
				return;
			}
			if(Chara == "models/survivors/survivor_manager.mdl")
			{
				if(::HitCheckSur.IsLouisHit == 1)
				return;
			}
			if(Chara == "models/survivors/survivor_biker.mdl")
			{
				if(::HitCheckSur.IsFrancisHit == 1)
				return;
			}
		}
		
		if(::HpRegenYammy.hpregen_adrenaline_hurttime_enable == 1)
		{
			local Chara = ent.GetModelName();
			if(Chara == "models/survivors/survivor_gambler.mdl")
			{
				if(::HitCheckSur.IsNickHit == 1)
				{
					::HitCheckSur.IsNickAdrenaline--;
					if(::HitCheckSur.IsNickAdrenaline < 0)
					::HitCheckSur.IsNickAdrenaline = 0;
					return;
				}
			}
			if(Chara == "models/survivors/survivor_coach.mdl")
			{
				if(::HitCheckSur.IsCoachHit == 1)
				{
					::HitCheckSur.IsCoachAdrenaline--;
					if(::HitCheckSur.IsCoachAdrenaline < 0)
					::HitCheckSur.IsCoachAdrenaline = 0;
					return;
				}
			}
			if(Chara == "models/survivors/survivor_producer.mdl")
			{
				if(::HitCheckSur.IsRochelleHit == 1)
				{
					::HitCheckSur.IsRochelleAdrenaline--;
					if(::HitCheckSur.IsRochelleAdrenaline < 0)
					::HitCheckSur.IsRochelleAdrenaline = 0;
					return;
				}
			}
			if(Chara == "models/survivors/survivor_mechanic.mdl")
			{
				if(::HitCheckSur.IsEllisHit == 1)
				{
					::HitCheckSur.IsEllisAdrenaline--;
					if(::HitCheckSur.IsEllisAdrenaline < 0)
					::HitCheckSur.IsEllisAdrenaline = 0;
					return;
				}
			}
						
			if(Chara == "models/survivors/survivor_namvet.mdl")
			{
				if(::HitCheckSur.IsBillHit == 1)
				{
					::HitCheckSur.IsBillAdrenaline--;
					if(::HitCheckSur.IsBillAdrenaline < 0)
					::HitCheckSur.IsBillAdrenaline = 0;
					return;
				}
			}
			if(Chara == "models/survivors/survivor_teenangst.mdl")
			{
				if(::HitCheckSur.IsZoeyHit == 1)
				{
					::HitCheckSur.IsZoeyAdrenaline--;
					if(::HitCheckSur.IsZoeyAdrenaline < 0)
					::HitCheckSur.IsZoeyAdrenaline = 0;
					return;
				}
			}
			if(Chara == "models/survivors/survivor_manager.mdl")
			{
				if(::HitCheckSur.IsLouisHit == 1)
				{
					::HitCheckSur.IsLouisAdrenaline--;
					if(::HitCheckSur.IsLouisAdrenaline < 0)
					::HitCheckSur.IsLouisAdrenaline = 0;
					return;
				}
			}
			if(Chara == "models/survivors/survivor_biker.mdl")
			{
				if(::HitCheckSur.IsFrancisHit == 1)
				{
					::HitCheckSur.IsFrancisAdrenaline--;
					if(::HitCheckSur.IsFrancisAdrenaline < 0)
					::HitCheckSur.IsFrancisAdrenaline = 0;
					return;
				}
			}
		}
		
		if(ent.IsHangingFromLedge())
		{
			local Chara = ent.GetModelName();
			if(Chara == "models/survivors/survivor_gambler.mdl")
			{
				::HitCheckSur.IsNickAdrenaline--;
				if(::HitCheckSur.IsNickAdrenaline < 0)
				::HitCheckSur.IsNickAdrenaline = 0;
				return;
			}
			if(Chara == "models/survivors/survivor_coach.mdl")
			{
				::HitCheckSur.IsCoachAdrenaline--;
				if(::HitCheckSur.IsCoachAdrenaline < 0)
				::HitCheckSur.IsCoachAdrenaline = 0;
				return;
			}
			if(Chara == "models/survivors/survivor_producer.mdl")
			{
				::HitCheckSur.IsRochelleAdrenaline--;
				if(::HitCheckSur.IsRochelleAdrenaline < 0)
				::HitCheckSur.IsRochelleAdrenaline = 0;
				return;
			}
			if(Chara == "models/survivors/survivor_mechanic.mdl")
			{
				::HitCheckSur.IsEllisAdrenaline--;
				if(::HitCheckSur.IsEllisAdrenaline < 0)
				::HitCheckSur.IsEllisAdrenaline = 0;
				return;
			}
						
			if(Chara == "models/survivors/survivor_namvet.mdl")
			{
				::HitCheckSur.IsBillAdrenaline--;
				if(::HitCheckSur.IsBillAdrenaline < 0)
				::HitCheckSur.IsBillAdrenaline = 0;
				return;
			}
			if(Chara == "models/survivors/survivor_teenangst.mdl")
			{
				::HitCheckSur.IsZoeyAdrenaline--;
				if(::HitCheckSur.IsZoeyAdrenaline < 0)
				::HitCheckSur.IsZoeyAdrenaline = 0;
				return;
			}
			if(Chara == "models/survivors/survivor_manager.mdl")
			{
				::HitCheckSur.IsLouisAdrenaline--;
				if(::HitCheckSur.IsLouisAdrenaline < 0)
				::HitCheckSur.IsLouisAdrenaline = 0;
				return;
			}
			if(Chara == "models/survivors/survivor_biker.mdl")
			{
				::HitCheckSur.IsFrancisAdrenaline--;
				if(::HitCheckSur.IsFrancisAdrenaline < 0)
				::HitCheckSur.IsFrancisAdrenaline = 0;
				return;
			}
		}
							
		local RealHealth = ent.GetHealth().tofloat();
		local TempHealth = ent.GetHealthBuffer();
		local ThresFloat = ::HpRegenYammy.hpregen_adrenaline_threshold.tofloat();
		local ValueFloat = ::HpRegenYammy.hpregen_adrenaline_value.tofloat();
							
		if(::HpRegenYammy.hpregen_adrenaline_type == 1)
		{
			if(RealHealth >= ThresFloat)
			return;
				
			if(RealHealth < ThresFloat)
			{
				local NewRealHealth = RealHealth + ValueFloat;
					
				if(NewRealHealth > ThresFloat)
				{
					NewRealHealth = ThresFloat;
				}
					
				local TotalHealth = NewRealHealth + TempHealth;
				local NewTempHealth;
				if(TotalHealth > 100.0)
				{
					local TempHealthInt = TempHealth.tointeger(); // float - float = 0이 나오면 값이 가끔 이상해짐 
					local TotalHealthInt = TotalHealth.tointeger();
					local NewTempHealthInt = TempHealthInt - (TotalHealthInt - 100);
					NewTempHealth = NewTempHealthInt.tofloat();
				}
				if(TotalHealth <= 100.0)
				{
					NewTempHealth = TempHealth.tofloat();
				}
					
				local FinalHealth = NewRealHealth.tointeger();
				local FinalTempHealth = NewTempHealth.tofloat();
					
				if(RealHealth == FinalHealth || FinalHealth < 0)
				return;
					
				//ent.SetHealth(FinalHealth);
				NetProps.SetPropInt(ent, "m_iHealth", FinalHealth);
					
				if(TempHealth == FinalTempHealth)
				return;
									
				if(FinalTempHealth < 0.0)
				FinalTempHealth = 0.0;
					
				ent.SetHealthBuffer(FinalTempHealth);
			}
		}
							
		if(::HpRegenYammy.hpregen_adrenaline_type == 0)
		{
			if(RealHealth + TempHealth >= ThresFloat)
			return;
				
			if(RealHealth + TempHealth < ThresFloat)
			{
				local NewTempHealth = TempHealth + ValueFloat;
				local TotalHealth = RealHealth + NewTempHealth;
				local FinalTempHealth;
									
				if(TotalHealth > ThresFloat)
				{
					FinalTempHealth = (NewTempHealth - (TotalHealth - ThresFloat)).tofloat();
				}
				if(TotalHealth <= ThresFloat)
				{
					FinalTempHealth = NewTempHealth.tofloat();
				}
									
				if(TempHealth == FinalTempHealth || FinalTempHealth < 0.0)
				return;
					
				ent.SetHealthBuffer(FinalTempHealth);
			}
		}
	}

	function HealingFunc_MapTransition_Adrenaline(ent, Adrenaline_Stack)
	{	
		if(::HpRegenYammy.hpregen_enable == 0)
		return;

		if(::HpRegenYammy.hpregen_adrenaline_enable == 0)
		return;
		
		local RealHealth = ent.GetHealth().tofloat();
		local TempHealth = ent.GetHealthBuffer();
		local ThresFloat = ::HpRegenYammy.hpregen_adrenaline_threshold.tofloat();
		local ValueFloat = (::HpRegenYammy.hpregen_adrenaline_value*Adrenaline_Stack).tofloat();
							
		if(::HpRegenYammy.hpregen_adrenaline_type == 1)
		{
			if(RealHealth >= ThresFloat)
			return;
				
			if(RealHealth < ThresFloat)
			{
				local NewRealHealth = RealHealth + ValueFloat;
					
				if(NewRealHealth > ThresFloat)
				{
					NewRealHealth = ThresFloat;
				}
					
				local TotalHealth = NewRealHealth + TempHealth;
				local NewTempHealth;
				if(TotalHealth > 100.0)
				{
					local TempHealthInt = TempHealth.tointeger(); // float - float = 0이 나오면 값이 가끔 이상해짐 
					local TotalHealthInt = TotalHealth.tointeger();
					local NewTempHealthInt = TempHealthInt - (TotalHealthInt - 100);
					NewTempHealth = NewTempHealthInt.tofloat();
				}
				if(TotalHealth <= 100.0)
				{
					NewTempHealth = TempHealth.tofloat();
				}
					
				local FinalHealth = NewRealHealth.tointeger();
				local FinalTempHealth = NewTempHealth.tofloat();
					
				if(RealHealth == FinalHealth || FinalHealth < 0)
				return;
					
				//ent.SetHealth(FinalHealth);
				NetProps.SetPropInt(ent, "m_iHealth", FinalHealth);
					
				if(TempHealth == FinalTempHealth)
				return;
									
				if(FinalTempHealth < 0.0)
				FinalTempHealth = 0.0;
					
				ent.SetHealthBuffer(FinalTempHealth);
			}
		}
							
		if(::HpRegenYammy.hpregen_adrenaline_type == 0)
		{
			if(RealHealth + TempHealth >= ThresFloat)
			return;
				
			if(RealHealth + TempHealth < ThresFloat)
			{
				local NewTempHealth = TempHealth + ValueFloat;
				local TotalHealth = RealHealth + NewTempHealth;
				local FinalTempHealth;
									
				if(TotalHealth > ThresFloat)
				{
					FinalTempHealth = (NewTempHealth - (TotalHealth - ThresFloat)).tofloat();
				}
				if(TotalHealth <= ThresFloat)
				{
					FinalTempHealth = NewTempHealth.tofloat();
				}
									
				if(TempHealth == FinalTempHealth || FinalTempHealth < 0.0)
				return;
					
				ent.SetHealthBuffer(FinalTempHealth);
			}
		}
	}
	
	function OnGameEvent_pills_used(params)
	{	
		local ent = GetPlayerFromUserID(params.userid);
		if(ent != null && ent.IsValid())
		{
			if(!ent.IsDead() && !ent.IsDying() && ent.IsSurvivor())
			{	
				if(!ent.IsIncapacitated() && !ent.IsHangingFromLedge() && !ent.IsGettingUp())
				{
					local Chara = ent.GetModelName();
					
					if(Chara == "models/survivors/survivor_gambler.mdl")
					{
						::HitCheckSur.IsNickPill = 0;
						::HitCheckSur.IsNickPillused = 1;
						
						if(Entities.FindByName(null, "pill_Nick"))
						{
							Entities.FindByName(null, "pill_Nick").Kill();
						}
						
						if (!Entities.FindByName(null, "pill_Nick")) {SpawnEntityFromTable("logic_timer",{targetname="pill_Nick",RefireTime = ::HpRegenYammy.hpregen_pill_interval_float , OnTimer = "!caller,runscriptcode,pill_thinkNick()"});}
						::on <- 1;
						::ent <- null;
						::pill_thinkNick <-function()
						{
							if(ent.IsDead() || ent.IsDying() || (ent.IsIncapacitated() && !ent.IsHangingFromLedge()))
							{
								::HitCheckSur.IsNickPillused = 0;
								if(Entities.FindByName(null, "pill_Nick"))
								{
									Entities.FindByName(null, "pill_Nick").Kill();
								}
								return;
							}
							
							if(::HitCheckSur.IsNickPill >= ::HpRegenYammy.hpregen_pill_maxtick)
							{
								::HitCheckSur.IsNickPillused = 0;
								if(Entities.FindByName(null, "pill_Nick"))
								{
									Entities.FindByName(null, "pill_Nick").Kill();
								}
								return;
							}
							if(::HitCheckSur.IsNickPill < ::HpRegenYammy.hpregen_pill_maxtick)
							{
								::HitCheckSur.IsNickPill++;
				
								::HpRegenYam.HealingFunc(ent);
							}
						}
					}

					if(Chara == "models/survivors/survivor_coach.mdl")
					{
						::HitCheckSur.IsCoachPill = 0;
						::HitCheckSur.IsCoachPillused = 1;
						
						if(Entities.FindByName(null, "pill_Coach"))
						{
							Entities.FindByName(null, "pill_Coach").Kill();
						}
						
						if (!Entities.FindByName(null, "pill_Coach")) {SpawnEntityFromTable("logic_timer",{targetname="pill_Coach",RefireTime = ::HpRegenYammy.hpregen_pill_interval_float , OnTimer = "!caller,runscriptcode,pill_thinkCoach()"});}
						::on <- 1;
						::ent <- null;
						::pill_thinkCoach <-function()
						{
							if(ent.IsDead() || ent.IsDying() || (ent.IsIncapacitated() && !ent.IsHangingFromLedge()))
							{
								::HitCheckSur.IsCoachPillused = 0;
								if(Entities.FindByName(null, "pill_Coach"))
								{
									Entities.FindByName(null, "pill_Coach").Kill();
								}
								return;
							}
							
							if(::HitCheckSur.IsCoachPill >= ::HpRegenYammy.hpregen_pill_maxtick)
							{
								::HitCheckSur.IsCoachPillused = 0;
								if(Entities.FindByName(null, "pill_Coach"))
								{
									Entities.FindByName(null, "pill_Coach").Kill();
								}
								return;
							}
							if(::HitCheckSur.IsCoachPill < ::HpRegenYammy.hpregen_pill_maxtick)
							{
								::HitCheckSur.IsCoachPill++;
								
								::HpRegenYam.HealingFunc(ent);
							}
						}
					}
					
					if(Chara == "models/survivors/survivor_producer.mdl")
					{
						::HitCheckSur.IsRochellePill = 0;
						::HitCheckSur.IsRochellePillused = 1;
						
						if(Entities.FindByName(null, "pill_Rochelle"))
						{
							Entities.FindByName(null, "pill_Rochelle").Kill();
						}
						
						if (!Entities.FindByName(null, "pill_Rochelle")) {SpawnEntityFromTable("logic_timer",{targetname="pill_Rochelle",RefireTime = ::HpRegenYammy.hpregen_pill_interval_float , OnTimer = "!caller,runscriptcode,pill_thinkRochelle()"});}
						::on <- 1;
						::ent <- null;
						::pill_thinkRochelle <-function()
						{
							if(ent.IsDead() || ent.IsDying() || (ent.IsIncapacitated() && !ent.IsHangingFromLedge()))
							{
								::HitCheckSur.IsRochellePillused = 0;
								if(Entities.FindByName(null, "pill_Rochelle"))
								{
									Entities.FindByName(null, "pill_Rochelle").Kill();
								}
								return;
							}
							
							if(::HitCheckSur.IsRochellePill >= ::HpRegenYammy.hpregen_pill_maxtick)
							{
								::HitCheckSur.IsRochellePillused = 0;
								if(Entities.FindByName(null, "pill_Rochelle"))
								{
									Entities.FindByName(null, "pill_Rochelle").Kill();
								}
								return;
							}
							if(::HitCheckSur.IsRochellePill < ::HpRegenYammy.hpregen_pill_maxtick)
							{
								::HitCheckSur.IsRochellePill++;
								
								::HpRegenYam.HealingFunc(ent);
							}
						}
					}
					
					if(Chara == "models/survivors/survivor_mechanic.mdl")
					{
						::HitCheckSur.IsEllisPill = 0;
						::HitCheckSur.IsEllisPillused = 1;
						
						if(Entities.FindByName(null, "pill_Ellis"))
						{
							Entities.FindByName(null, "pill_Ellis").Kill();
						}
						
						if (!Entities.FindByName(null, "pill_Ellis")) {SpawnEntityFromTable("logic_timer",{targetname="pill_Ellis",RefireTime = ::HpRegenYammy.hpregen_pill_interval_float , OnTimer = "!caller,runscriptcode,pill_thinkEllis()"});}
						::on <- 1;
						::ent <- null;
						::pill_thinkEllis <-function()
						{
							if(ent.IsDead() || ent.IsDying() || (ent.IsIncapacitated() && !ent.IsHangingFromLedge()))
							{
								::HitCheckSur.IsEllisPillused = 0;
								if(Entities.FindByName(null, "pill_Ellis"))
								{
									Entities.FindByName(null, "pill_Ellis").Kill();
								}
								return;
							}
							
							if(::HitCheckSur.IsEllisPill >= ::HpRegenYammy.hpregen_pill_maxtick)
							{
								::HitCheckSur.IsEllisPillused = 0;
								if(Entities.FindByName(null, "pill_Ellis"))
								{
									Entities.FindByName(null, "pill_Ellis").Kill();
								}
								return;
							}
							if(::HitCheckSur.IsEllisPill < ::HpRegenYammy.hpregen_pill_maxtick)
							{
								::HitCheckSur.IsEllisPill++;
								
								::HpRegenYam.HealingFunc(ent)
							}
						}
					}
					
					if(Chara == "models/survivors/survivor_namvet.mdl")
					{
						::HitCheckSur.IsBillPill = 0;
						::HitCheckSur.IsBillPillused = 1;
						
						if(Entities.FindByName(null, "pill_Bill"))
						{
							Entities.FindByName(null, "pill_Bill").Kill();
						}
						
						if (!Entities.FindByName(null, "pill_Bill")) {SpawnEntityFromTable("logic_timer",{targetname="pill_Bill",RefireTime = ::HpRegenYammy.hpregen_pill_interval_float , OnTimer = "!caller,runscriptcode,pill_thinkBill()"});}
						::on <- 1;
						::ent <- null;
						::pill_thinkBill <-function()
						{
							if(ent.IsDead() || ent.IsDying() || (ent.IsIncapacitated() && !ent.IsHangingFromLedge()))
							{
								::HitCheckSur.IsBillPillused = 0;
								if(Entities.FindByName(null, "pill_Bill"))
								{
									Entities.FindByName(null, "pill_Bill").Kill();
								}
								return;
							}
							
							if(::HitCheckSur.IsBillPill >= ::HpRegenYammy.hpregen_pill_maxtick)
							{
								::HitCheckSur.IsBillPillused = 0;
								if(Entities.FindByName(null, "pill_Bill"))
								{
									Entities.FindByName(null, "pill_Bill").Kill();
								}
								return;
							}
							if(::HitCheckSur.IsBillPill < ::HpRegenYammy.hpregen_pill_maxtick)
							{
								::HitCheckSur.IsBillPill++;
								
								::HpRegenYam.HealingFunc(ent);
							}
						}
					}
					
					if(Chara == "models/survivors/survivor_teenangst.mdl")
					{
						::HitCheckSur.IsZoeyPill = 0;
						::HitCheckSur.IsZoeyPillused = 1;
						
						if(Entities.FindByName(null, "pill_Zoey"))
						{
							Entities.FindByName(null, "pill_Zoey").Kill();
						}
						
						if (!Entities.FindByName(null, "pill_Zoey")) {SpawnEntityFromTable("logic_timer",{targetname="pill_Zoey",RefireTime = ::HpRegenYammy.hpregen_pill_interval_float , OnTimer = "!caller,runscriptcode,pill_thinkZoey()"});}
						::on <- 1;
						::ent <- null;
						::pill_thinkZoey <-function()
						{
							if(ent.IsDead() || ent.IsDying() || (ent.IsIncapacitated() && !ent.IsHangingFromLedge()))
							{
								::HitCheckSur.IsZoeyPillused = 0;
								if(Entities.FindByName(null, "pill_Zoey"))
								{
									Entities.FindByName(null, "pill_Zoey").Kill();
								}
								return;
							}
							
							if(::HitCheckSur.IsZoeyPill >= ::HpRegenYammy.hpregen_pill_maxtick)
							{
								::HitCheckSur.IsZoeyPillused = 0;
								if(Entities.FindByName(null, "pill_Zoey"))
								{
									Entities.FindByName(null, "pill_Zoey").Kill();
								}
								return;
							}
							if(::HitCheckSur.IsZoeyPill < ::HpRegenYammy.hpregen_pill_maxtick)
							{
								::HitCheckSur.IsZoeyPill++;
								
								::HpRegenYam.HealingFunc(ent);
							}
						}
					}
					
					if(Chara == "models/survivors/survivor_manager.mdl")
					{
						::HitCheckSur.IsLouisPill = 0;
						::HitCheckSur.IsLouisPillused = 1;
						
						if(Entities.FindByName(null, "pill_Louis"))
						{
							Entities.FindByName(null, "pill_Louis").Kill();
						}
						
						if (!Entities.FindByName(null, "pill_Louis")) {SpawnEntityFromTable("logic_timer",{targetname="pill_Louis",RefireTime = ::HpRegenYammy.hpregen_pill_interval_float , OnTimer = "!caller,runscriptcode,pill_thinkLouis()"});}
						::on <- 1;
						::ent <- null;
						::pill_thinkLouis <-function()
						{
							if(ent.IsDead() || ent.IsDying() || (ent.IsIncapacitated() && !ent.IsHangingFromLedge()))
							{
								::HitCheckSur.IsLouisPillused = 0;
								if(Entities.FindByName(null, "pill_Louis"))
								{
									Entities.FindByName(null, "pill_Louis").Kill();
								}
								return;
							}
							
							if(::HitCheckSur.IsLouisPill >= ::HpRegenYammy.hpregen_pill_maxtick)
							{
								::HitCheckSur.IsLouisPillused = 0;
								if(Entities.FindByName(null, "pill_Louis"))
								{
									Entities.FindByName(null, "pill_Louis").Kill();
								}
								return;
							}
							if(::HitCheckSur.IsLouisPill < ::HpRegenYammy.hpregen_pill_maxtick)
							{
								::HitCheckSur.IsLouisPill++;
								
								::HpRegenYam.HealingFunc(ent);
							}
						}
					}
					
					if(Chara == "models/survivors/survivor_biker.mdl")
					{
						::HitCheckSur.IsFrancisPill = 0;
						::HitCheckSur.IsFrancisPillused = 1;
						
						if(Entities.FindByName(null, "pill_Francis"))
						{
							Entities.FindByName(null, "pill_Francis").Kill();
						}
						
						if (!Entities.FindByName(null, "pill_Francis")) {SpawnEntityFromTable("logic_timer",{targetname="pill_Francis",RefireTime = ::HpRegenYammy.hpregen_pill_interval_float , OnTimer = "!caller,runscriptcode,pill_thinkFrancis()"});}
						::on <- 1;
						::ent <- null;
						::pill_thinkFrancis <-function()
						{
							if(ent.IsDead() || ent.IsDying() || (ent.IsIncapacitated() && !ent.IsHangingFromLedge()))
							{
								::HitCheckSur.IsFrancisPillused = 0;
								if(Entities.FindByName(null, "pill_Francis"))
								{
									Entities.FindByName(null, "pill_Francis").Kill();
								}
								return;
							}
							
							if(::HitCheckSur.IsFrancisPill >= ::HpRegenYammy.hpregen_pill_maxtick)
							{
								::HitCheckSur.IsFrancisPillused = 0;
								if(Entities.FindByName(null, "pill_Francis"))
								{
									Entities.FindByName(null, "pill_Francis").Kill();
								}
								return;
							}
							if(::HitCheckSur.IsFrancisPill < ::HpRegenYammy.hpregen_pill_maxtick)
							{
								::HitCheckSur.IsFrancisPill++;
								
								::HpRegenYam.HealingFunc(ent);
							}
						}
					}
				}
			}
		}
	}
	
	function OnGameEvent_adrenaline_used(params)
	{	
		local ent = GetPlayerFromUserID(params.userid);
		if(ent != null && ent.IsValid())
		{
			if(!ent.IsDead() && !ent.IsDying() && ent.IsSurvivor())
			{	
				if(!ent.IsIncapacitated() && !ent.IsHangingFromLedge() && !ent.IsGettingUp())
				{
					local Chara = ent.GetModelName();
					
					if(Chara == "models/survivors/survivor_gambler.mdl")
					{
						::HitCheckSur.IsNickAdrenaline = 0;
						::HitCheckSur.IsNickAdrenalineused = 1;
						
						if(Entities.FindByName(null, "adrenaline_Nick"))
						{
							Entities.FindByName(null, "adrenaline_Nick").Kill();
						}
						
						if (!Entities.FindByName(null, "adrenaline_Nick")) {SpawnEntityFromTable("logic_timer",{targetname="adrenaline_Nick",RefireTime = ::HpRegenYammy.hpregen_adrenaline_interval_float , OnTimer = "!caller,runscriptcode,adrenaline_thinkNick()"});}
						::on <- 1;
						::ent <- null;
						::adrenaline_thinkNick <-function()
						{
							if(ent.IsDead() || ent.IsDying() || (ent.IsIncapacitated() && !ent.IsHangingFromLedge()))
							{
								::HitCheckSur.IsNickAdrenalineused = 0;
								if(Entities.FindByName(null, "adrenaline_Nick"))
								{
									Entities.FindByName(null, "adrenaline_Nick").Kill();
								}
								return;
							}
							
							if(::HitCheckSur.IsNickAdrenaline >= ::HpRegenYammy.hpregen_adrenaline_maxtick)
							{
								::HitCheckSur.IsNickAdrenalineused = 0;
								if(Entities.FindByName(null, "adrenaline_Nick"))
								{
									Entities.FindByName(null, "adrenaline_Nick").Kill();
								}
								return;
							}
							if(::HitCheckSur.IsNickAdrenaline < ::HpRegenYammy.hpregen_adrenaline_maxtick)
							{
								::HitCheckSur.IsNickAdrenaline++;
				
								::HpRegenYam.HealingFunc_Adrenaline(ent);
							}
						}
					}

					if(Chara == "models/survivors/survivor_coach.mdl")
					{
						::HitCheckSur.IsCoachAdrenaline = 0;
						::HitCheckSur.IsCoachAdrenalineused = 1;
						
						if(Entities.FindByName(null, "adrenaline_Coach"))
						{
							Entities.FindByName(null, "adrenaline_Coach").Kill();
						}
						
						if (!Entities.FindByName(null, "adrenaline_Coach")) {SpawnEntityFromTable("logic_timer",{targetname="adrenaline_Coach",RefireTime = ::HpRegenYammy.hpregen_adrenaline_interval_float , OnTimer = "!caller,runscriptcode,adrenaline_thinkCoach()"});}
						::on <- 1;
						::ent <- null;
						::adrenaline_thinkCoach <-function()
						{
							if(ent.IsDead() || ent.IsDying() || (ent.IsIncapacitated() && !ent.IsHangingFromLedge()))
							{
								::HitCheckSur.IsCoachAdrenalineused = 0;
								if(Entities.FindByName(null, "adrenaline_Coach"))
								{
									Entities.FindByName(null, "adrenaline_Coach").Kill();
								}
								return;
							}
							
							if(::HitCheckSur.IsCoachAdrenaline >= ::HpRegenYammy.hpregen_adrenaline_maxtick)
							{
								::HitCheckSur.IsCoachAdrenalineused = 0;
								if(Entities.FindByName(null, "adrenaline_Coach"))
								{
									Entities.FindByName(null, "adrenaline_Coach").Kill();
								}
								return;
							}
							if(::HitCheckSur.IsCoachAdrenaline < ::HpRegenYammy.hpregen_adrenaline_maxtick)
							{
								::HitCheckSur.IsCoachAdrenaline++;
								
								::HpRegenYam.HealingFunc_Adrenaline(ent);
							}
						}
					}
					
					if(Chara == "models/survivors/survivor_producer.mdl")
					{
						::HitCheckSur.IsRochelleAdrenaline = 0;
						::HitCheckSur.IsRochelleAdrenalineused = 1;
						
						if(Entities.FindByName(null, "adrenaline_Rochelle"))
						{
							Entities.FindByName(null, "adrenaline_Rochelle").Kill();
						}
						
						if (!Entities.FindByName(null, "adrenaline_Rochelle")) {SpawnEntityFromTable("logic_timer",{targetname="adrenaline_Rochelle",RefireTime = ::HpRegenYammy.hpregen_adrenaline_interval_float , OnTimer = "!caller,runscriptcode,adrenaline_thinkRochelle()"});}
						::on <- 1;
						::ent <- null;
						::adrenaline_thinkRochelle <-function()
						{
							if(ent.IsDead() || ent.IsDying() || (ent.IsIncapacitated() && !ent.IsHangingFromLedge()))
							{
								::HitCheckSur.IsRochelleAdrenalineused = 0;
								if(Entities.FindByName(null, "adrenaline_Rochelle"))
								{
									Entities.FindByName(null, "adrenaline_Rochelle").Kill();
								}
								return;
							}
							
							if(::HitCheckSur.IsRochelleAdrenaline >= ::HpRegenYammy.hpregen_adrenaline_maxtick)
							{
								::HitCheckSur.IsRochelleAdrenalineused = 0;
								if(Entities.FindByName(null, "adrenaline_Rochelle"))
								{
									Entities.FindByName(null, "adrenaline_Rochelle").Kill();
								}
								return;
							}
							if(::HitCheckSur.IsRochelleAdrenaline < ::HpRegenYammy.hpregen_adrenaline_maxtick)
							{
								::HitCheckSur.IsRochelleAdrenaline++;
								
								::HpRegenYam.HealingFunc_Adrenaline(ent);
							}
						}
					}
					
					if(Chara == "models/survivors/survivor_mechanic.mdl")
					{
						::HitCheckSur.IsEllisAdrenaline = 0;
						::HitCheckSur.IsEllisAdrenalineused = 1;
						
						if(Entities.FindByName(null, "adrenaline_Ellis"))
						{
							Entities.FindByName(null, "adrenaline_Ellis").Kill();
						}
						
						if (!Entities.FindByName(null, "adrenaline_Ellis")) {SpawnEntityFromTable("logic_timer",{targetname="adrenaline_Ellis",RefireTime = ::HpRegenYammy.hpregen_adrenaline_interval_float , OnTimer = "!caller,runscriptcode,adrenaline_thinkEllis()"});}
						::on <- 1;
						::ent <- null;
						::adrenaline_thinkEllis <-function()
						{
							if(ent.IsDead() || ent.IsDying() || (ent.IsIncapacitated() && !ent.IsHangingFromLedge()))
							{
								::HitCheckSur.IsEllisAdrenalineused = 0;
								if(Entities.FindByName(null, "adrenaline_Ellis"))
								{
									Entities.FindByName(null, "adrenaline_Ellis").Kill();
								}
								return;
							}
							
							if(::HitCheckSur.IsEllisAdrenaline >= ::HpRegenYammy.hpregen_adrenaline_maxtick)
							{
								::HitCheckSur.IsEllisAdrenalineused = 0;
								if(Entities.FindByName(null, "adrenaline_Ellis"))
								{
									Entities.FindByName(null, "adrenaline_Ellis").Kill();
								}
								return;
							}
							if(::HitCheckSur.IsEllisAdrenaline < ::HpRegenYammy.hpregen_adrenaline_maxtick)
							{
								::HitCheckSur.IsEllisAdrenaline++;
								
								::HpRegenYam.HealingFunc_Adrenaline(ent)
							}
						}
					}
					
					if(Chara == "models/survivors/survivor_namvet.mdl")
					{
						::HitCheckSur.IsBillAdrenaline = 0;
						::HitCheckSur.IsBillAdrenalineused = 1;
						
						if(Entities.FindByName(null, "adrenaline_Bill"))
						{
							Entities.FindByName(null, "adrenaline_Bill").Kill();
						}
						
						if (!Entities.FindByName(null, "adrenaline_Bill")) {SpawnEntityFromTable("logic_timer",{targetname="adrenaline_Bill",RefireTime = ::HpRegenYammy.hpregen_adrenaline_interval_float , OnTimer = "!caller,runscriptcode,adrenaline_thinkBill()"});}
						::on <- 1;
						::ent <- null;
						::adrenaline_thinkBill <-function()
						{
							if(ent.IsDead() || ent.IsDying() || (ent.IsIncapacitated() && !ent.IsHangingFromLedge()))
							{
								::HitCheckSur.IsBillAdrenalineused = 0;
								if(Entities.FindByName(null, "adrenaline_Bill"))
								{
									Entities.FindByName(null, "adrenaline_Bill").Kill();
								}
								return;
							}
							
							if(::HitCheckSur.IsBillAdrenaline >= ::HpRegenYammy.hpregen_adrenaline_maxtick)
							{
								::HitCheckSur.IsBillAdrenalineused = 0;
								if(Entities.FindByName(null, "adrenaline_Bill"))
								{
									Entities.FindByName(null, "adrenaline_Bill").Kill();
								}
								return;
							}
							if(::HitCheckSur.IsBillAdrenaline < ::HpRegenYammy.hpregen_adrenaline_maxtick)
							{
								::HitCheckSur.IsBillAdrenaline++;
								
								::HpRegenYam.HealingFunc_Adrenaline(ent);
							}
						}
					}
					
					if(Chara == "models/survivors/survivor_teenangst.mdl")
					{
						::HitCheckSur.IsZoeyAdrenaline = 0;
						::HitCheckSur.IsZoeyAdrenalineused = 1;
						
						if(Entities.FindByName(null, "adrenaline_Zoey"))
						{
							Entities.FindByName(null, "adrenaline_Zoey").Kill();
						}
						
						if (!Entities.FindByName(null, "adrenaline_Zoey")) {SpawnEntityFromTable("logic_timer",{targetname="adrenaline_Zoey",RefireTime = ::HpRegenYammy.hpregen_adrenaline_interval_float , OnTimer = "!caller,runscriptcode,adrenaline_thinkZoey()"});}
						::on <- 1;
						::ent <- null;
						::adrenaline_thinkZoey <-function()
						{
							if(ent.IsDead() || ent.IsDying() || (ent.IsIncapacitated() && !ent.IsHangingFromLedge()))
							{
								::HitCheckSur.IsZoeyAdrenalineused = 0;
								if(Entities.FindByName(null, "adrenaline_Zoey"))
								{
									Entities.FindByName(null, "adrenaline_Zoey").Kill();
								}
								return;
							}
							
							if(::HitCheckSur.IsZoeyAdrenaline >= ::HpRegenYammy.hpregen_adrenaline_maxtick)
							{
								::HitCheckSur.IsZoeyAdrenalineused = 0;
								if(Entities.FindByName(null, "adrenaline_Zoey"))
								{
									Entities.FindByName(null, "adrenaline_Zoey").Kill();
								}
								return;
							}
							if(::HitCheckSur.IsZoeyAdrenaline < ::HpRegenYammy.hpregen_adrenaline_maxtick)
							{
								::HitCheckSur.IsZoeyAdrenaline++;
								
								::HpRegenYam.HealingFunc_Adrenaline(ent);
							}
						}
					}
					
					if(Chara == "models/survivors/survivor_manager.mdl")
					{
						::HitCheckSur.IsLouisAdrenaline = 0;
						::HitCheckSur.IsLouisAdrenalineused = 1;
						
						if(Entities.FindByName(null, "adrenaline_Louis"))
						{
							Entities.FindByName(null, "adrenaline_Louis").Kill();
						}
						
						if (!Entities.FindByName(null, "adrenaline_Louis")) {SpawnEntityFromTable("logic_timer",{targetname="adrenaline_Louis",RefireTime = ::HpRegenYammy.hpregen_adrenaline_interval_float , OnTimer = "!caller,runscriptcode,adrenaline_thinkLouis()"});}
						::on <- 1;
						::ent <- null;
						::adrenaline_thinkLouis <-function()
						{
							if(ent.IsDead() || ent.IsDying() || (ent.IsIncapacitated() && !ent.IsHangingFromLedge()))
							{
								::HitCheckSur.IsLouisAdrenalineused = 0;
								if(Entities.FindByName(null, "adrenaline_Louis"))
								{
									Entities.FindByName(null, "adrenaline_Louis").Kill();
								}
								return;
							}
							
							if(::HitCheckSur.IsLouisAdrenaline >= ::HpRegenYammy.hpregen_adrenaline_maxtick)
							{
								::HitCheckSur.IsLouisAdrenalineused = 0;
								if(Entities.FindByName(null, "adrenaline_Louis"))
								{
									Entities.FindByName(null, "adrenaline_Louis").Kill();
								}
								return;
							}
							if(::HitCheckSur.IsLouisAdrenaline < ::HpRegenYammy.hpregen_adrenaline_maxtick)
							{
								::HitCheckSur.IsLouisAdrenaline++;
								
								::HpRegenYam.HealingFunc_Adrenaline(ent);
							}
						}
					}
					
					if(Chara == "models/survivors/survivor_biker.mdl")
					{
						::HitCheckSur.IsFrancisAdrenaline = 0;
						::HitCheckSur.IsFrancisAdrenalineused = 1;
						
						if(Entities.FindByName(null, "adrenaline_Francis"))
						{
							Entities.FindByName(null, "adrenaline_Francis").Kill();
						}
						
						if (!Entities.FindByName(null, "adrenaline_Francis")) {SpawnEntityFromTable("logic_timer",{targetname="adrenaline_Francis",RefireTime = ::HpRegenYammy.hpregen_adrenaline_interval_float , OnTimer = "!caller,runscriptcode,adrenaline_thinkFrancis()"});}
						::on <- 1;
						::ent <- null;
						::adrenaline_thinkFrancis <-function()
						{
							if(ent.IsDead() || ent.IsDying() || (ent.IsIncapacitated() && !ent.IsHangingFromLedge()))
							{
								::HitCheckSur.IsFrancisAdrenalineused = 0;
								if(Entities.FindByName(null, "adrenaline_Francis"))
								{
									Entities.FindByName(null, "adrenaline_Francis").Kill();
								}
								return;
							}
							
							if(::HitCheckSur.IsFrancisAdrenaline >= ::HpRegenYammy.hpregen_adrenaline_maxtick)
							{
								::HitCheckSur.IsFrancisAdrenalineused = 0;
								if(Entities.FindByName(null, "adrenaline_Francis"))
								{
									Entities.FindByName(null, "adrenaline_Francis").Kill();
								}
								return;
							}
							if(::HitCheckSur.IsFrancisAdrenaline < ::HpRegenYammy.hpregen_adrenaline_maxtick)
							{
								::HitCheckSur.IsFrancisAdrenaline++;
								
								::HpRegenYam.HealingFunc_Adrenaline(ent);
							}
						}
					}
				}
			}
		}
	}

	
	function OnGameEvent_player_hurt(params)
	{	
		if(!("attackerentid" in params))
		return;
		
		if(::HpRegenYammy.hpregen_enable == 0)
		return;
		
		//local attacker = Ent(params.attackerentid);
		local victim = GetPlayerFromUserID(params.userid);
		
		if(victim != null && victim.IsValid()) // attacker != null && attacker.IsValid()
		{
			if(!victim.IsDead() && !victim.IsDying() && victim.IsSurvivor())
			{
				if(!victim.IsIncapacitated() && !victim.IsHangingFromLedge() && !victim.IsGettingUp())
				{
					if(params.dmg_health != null && params.dmg_health >= 1)
					{
						local DMG_HEALTH = params.dmg_health.tointeger();
						if(DMG_HEALTH != null && DMG_HEALTH >= 1)
						{
							if(NetProps.GetPropInt(victim, "m_bIsOnThirdStrike") != 1)
							{
								if(::HpRegenYammy.hpregen_hurttime_float == 0.0 || ::HpRegenYammy.hpregen_hurttime == 0)
								return;
							
							
								local Chara = victim.GetModelName();
					
								if(Chara == "models/survivors/survivor_gambler.mdl")
								{
									::HitCheckSur.IsNickHit = 1;
							
									if(Entities.FindByName(null, "hitcheckerNick"))
									{
										Entities.FindByName(null, "hitcheckerNick").Kill()
									}
								
									if (!Entities.FindByName(null, "hitcheckerNick")) {SpawnEntityFromTable("logic_timer",{targetname="hitcheckerNick",RefireTime = ::HpRegenYammy.hpregen_hurttime_float , OnTimer = "!caller,runscriptcode,hitchecker_thinkNick()"});}
									::on <- 1;
									::ent <- null;
									::hitchecker_thinkNick <-function()
									{
										::HitCheckSur.IsNickHit = 0;
									}
								}
								if(Chara == "models/survivors/survivor_coach.mdl")
								{
									::HitCheckSur.IsCoachHit = 1;
							
									if(Entities.FindByName(null, "hitcheckerCoach"))
									{
										Entities.FindByName(null, "hitcheckerCoach").Kill()
									}
							
									if (!Entities.FindByName(null, "hitcheckerCoach")) {SpawnEntityFromTable("logic_timer",{targetname="hitcheckerCoach",RefireTime = ::HpRegenYammy.hpregen_hurttime_float , OnTimer = "!caller,runscriptcode,hitchecker_thinkCoach()"});}
									::on <- 1;
									::ent <- null;
									::hitchecker_thinkCoach <-function()
									{
										::HitCheckSur.IsCoachHit = 0;
									}
								}
								if(Chara == "models/survivors/survivor_producer.mdl")
								{
									::HitCheckSur.IsRochelleHit = 1;
							
									if(Entities.FindByName(null, "hitcheckerRochelle"))
									{
										Entities.FindByName(null, "hitcheckerRochelle").Kill()
									}
							
									if (!Entities.FindByName(null, "hitcheckerRochelle")) {SpawnEntityFromTable("logic_timer",{targetname="hitcheckerRochelle",RefireTime = ::HpRegenYammy.hpregen_hurttime_float , OnTimer = "!caller,runscriptcode,hitchecker_thinkRochelle()"});}
									::on <- 1;
									::ent <- null;
									::hitchecker_thinkRochelle <-function()
									{
										::HitCheckSur.IsRochelleHit = 0;
									}
								}
								if(Chara == "models/survivors/survivor_mechanic.mdl")
								{
									::HitCheckSur.IsEllisHit = 1;
							
									if(Entities.FindByName(null, "hitcheckerEllis"))
									{
										Entities.FindByName(null, "hitcheckerEllis").Kill()
									}
							
									if (!Entities.FindByName(null, "hitcheckerEllis")) {SpawnEntityFromTable("logic_timer",{targetname="hitcheckerEllis",RefireTime = ::HpRegenYammy.hpregen_hurttime_float , OnTimer = "!caller,runscriptcode,hitchecker_thinkEllis()"});}
									::on <- 1;
									::ent <- null;
									::hitchecker_thinkEllis <-function()
									{
										::HitCheckSur.IsEllisHit = 0;
									}
								}
						
								if(Chara == "models/survivors/survivor_namvet.mdl")
								{
									::HitCheckSur.IsBillHit = 1;
							
									if(Entities.FindByName(null, "hitcheckerBill"))
									{
										Entities.FindByName(null, "hitcheckerBill").Kill()
									}
							
									if (!Entities.FindByName(null, "hitcheckerBill")) {SpawnEntityFromTable("logic_timer",{targetname="hitcheckerBill",RefireTime = ::HpRegenYammy.hpregen_hurttime_float , OnTimer = "!caller,runscriptcode,hitchecker_thinkBill()"});}
									::on <- 1;
									::ent <- null;
									::hitchecker_thinkBill <-function()
									{
										::HitCheckSur.IsBillHit = 0;
									}
								}
								if(Chara == "models/survivors/survivor_teenangst.mdl")
								{
									::HitCheckSur.IsZoeyHit = 1;
							
									if(Entities.FindByName(null, "hitcheckerZoey"))
									{
										Entities.FindByName(null, "hitcheckerZoey").Kill()
									}
							
									if (!Entities.FindByName(null, "hitcheckerZoey")) {SpawnEntityFromTable("logic_timer",{targetname="hitcheckerZoey",RefireTime = ::HpRegenYammy.hpregen_hurttime_float , OnTimer = "!caller,runscriptcode,hitchecker_thinkZoey()"});}
									::on <- 1;
									::ent <- null;
									::hitchecker_thinkZoey <-function()
									{
										::HitCheckSur.IsZoeyHit = 0;
									}
								}
								if(Chara == "models/survivors/survivor_manager.mdl")
								{
									::HitCheckSur.IsLouisHit = 1;
							
									if(Entities.FindByName(null, "hitcheckerLouis"))
									{
										Entities.FindByName(null, "hitcheckerLouis").Kill()
									}
							
									if (!Entities.FindByName(null, "hitcheckerLouis")) {SpawnEntityFromTable("logic_timer",{targetname="hitcheckerLouis",RefireTime = ::HpRegenYammy.hpregen_hurttime_float , OnTimer = "!caller,runscriptcode,hitchecker_thinkLouis()"});}
									::on <- 1;
									::ent <- null;
									::hitchecker_thinkLouis <-function()
									{
										::HitCheckSur.IsLouisHit = 0;
									}
								}
								if(Chara == "models/survivors/survivor_biker.mdl")
								{
									::HitCheckSur.IsFrancisHit = 1;
							
									if(Entities.FindByName(null, "hitcheckerFrancis"))
									{
										Entities.FindByName(null, "hitcheckerFrancis").Kill()
									}
							
									if (!Entities.FindByName(null, "hitcheckerFrancis")) {SpawnEntityFromTable("logic_timer",{targetname="hitcheckerFrancis",RefireTime = ::HpRegenYammy.hpregen_hurttime_float , OnTimer = "!caller,runscriptcode,hitchecker_thinkFrancis()"});}
									::on <- 1;
									::ent <- null;
									::hitchecker_thinkFrancis <-function()
									{
										::HitCheckSur.IsFrancisHit = 0;
									}
								}
							}
							
							
							if(NetProps.GetPropInt(victim, "m_bIsOnThirdStrike") == 1)
							{
								if(::HpRegenYammy.hpregen_hurttime_blackandwhite_float == 0.0 || ::HpRegenYammy.hpregen_hurttime_blackandwhite == 0)
								return;
							
							
								local Chara = victim.GetModelName();
					
								if(Chara == "models/survivors/survivor_gambler.mdl")
								{
									::HitCheckSur.IsNickHit = 1;
							
									if(Entities.FindByName(null, "hitcheckerNick"))
									{
										Entities.FindByName(null, "hitcheckerNick").Kill()
									}
								
									if (!Entities.FindByName(null, "hitcheckerNick")) {SpawnEntityFromTable("logic_timer",{targetname="hitcheckerNick",RefireTime = ::HpRegenYammy.hpregen_hurttime_blackandwhite_float , OnTimer = "!caller,runscriptcode,hitchecker_thinkNick()"});}
									::on <- 1;
									::ent <- null;
									::hitchecker_thinkNick <-function()
									{
										::HitCheckSur.IsNickHit = 0;
									}
								}
								if(Chara == "models/survivors/survivor_coach.mdl")
								{
									::HitCheckSur.IsCoachHit = 1;
							
									if(Entities.FindByName(null, "hitcheckerCoach"))
									{
										Entities.FindByName(null, "hitcheckerCoach").Kill()
									}
							
									if (!Entities.FindByName(null, "hitcheckerCoach")) {SpawnEntityFromTable("logic_timer",{targetname="hitcheckerCoach",RefireTime = ::HpRegenYammy.hpregen_hurttime_blackandwhite_float , OnTimer = "!caller,runscriptcode,hitchecker_thinkCoach()"});}
									::on <- 1;
									::ent <- null;
									::hitchecker_thinkCoach <-function()
									{
										::HitCheckSur.IsCoachHit = 0;
									}
								}
								if(Chara == "models/survivors/survivor_producer.mdl")
								{
									::HitCheckSur.IsRochelleHit = 1;
							
									if(Entities.FindByName(null, "hitcheckerRochelle"))
									{
										Entities.FindByName(null, "hitcheckerRochelle").Kill()
									}
							
									if (!Entities.FindByName(null, "hitcheckerRochelle")) {SpawnEntityFromTable("logic_timer",{targetname="hitcheckerRochelle",RefireTime = ::HpRegenYammy.hpregen_hurttime_blackandwhite_float , OnTimer = "!caller,runscriptcode,hitchecker_thinkRochelle()"});}
									::on <- 1;
									::ent <- null;
									::hitchecker_thinkRochelle <-function()
									{
										::HitCheckSur.IsRochelleHit = 0;
									}
								}
								if(Chara == "models/survivors/survivor_mechanic.mdl")
								{
									::HitCheckSur.IsEllisHit = 1;
							
									if(Entities.FindByName(null, "hitcheckerEllis"))
									{
										Entities.FindByName(null, "hitcheckerEllis").Kill()
									}
							
									if (!Entities.FindByName(null, "hitcheckerEllis")) {SpawnEntityFromTable("logic_timer",{targetname="hitcheckerEllis",RefireTime = ::HpRegenYammy.hpregen_hurttime_blackandwhite_float , OnTimer = "!caller,runscriptcode,hitchecker_thinkEllis()"});}
									::on <- 1;
									::ent <- null;
									::hitchecker_thinkEllis <-function()
									{
										::HitCheckSur.IsEllisHit = 0;
									}
								}
						
								if(Chara == "models/survivors/survivor_namvet.mdl")
								{
									::HitCheckSur.IsBillHit = 1;
							
									if(Entities.FindByName(null, "hitcheckerBill"))
									{
										Entities.FindByName(null, "hitcheckerBill").Kill()
									}
							
									if (!Entities.FindByName(null, "hitcheckerBill")) {SpawnEntityFromTable("logic_timer",{targetname="hitcheckerBill",RefireTime = ::HpRegenYammy.hpregen_hurttime_blackandwhite_float , OnTimer = "!caller,runscriptcode,hitchecker_thinkBill()"});}
									::on <- 1;
									::ent <- null;
									::hitchecker_thinkBill <-function()
									{
										::HitCheckSur.IsBillHit = 0;
									}
								}
								if(Chara == "models/survivors/survivor_teenangst.mdl")
								{
									::HitCheckSur.IsZoeyHit = 1;
							
									if(Entities.FindByName(null, "hitcheckerZoey"))
									{
										Entities.FindByName(null, "hitcheckerZoey").Kill()
									}
							
									if (!Entities.FindByName(null, "hitcheckerZoey")) {SpawnEntityFromTable("logic_timer",{targetname="hitcheckerZoey",RefireTime = ::HpRegenYammy.hpregen_hurttime_blackandwhite_float , OnTimer = "!caller,runscriptcode,hitchecker_thinkZoey()"});}
									::on <- 1;
									::ent <- null;
									::hitchecker_thinkZoey <-function()
									{
										::HitCheckSur.IsZoeyHit = 0;
									}
								}
								if(Chara == "models/survivors/survivor_manager.mdl")
								{
									::HitCheckSur.IsLouisHit = 1;
							
									if(Entities.FindByName(null, "hitcheckerLouis"))
									{
										Entities.FindByName(null, "hitcheckerLouis").Kill()
									}
							
									if (!Entities.FindByName(null, "hitcheckerLouis")) {SpawnEntityFromTable("logic_timer",{targetname="hitcheckerLouis",RefireTime = ::HpRegenYammy.hpregen_hurttime_blackandwhite_float , OnTimer = "!caller,runscriptcode,hitchecker_thinkLouis()"});}
									::on <- 1;
									::ent <- null;
									::hitchecker_thinkLouis <-function()
									{
										::HitCheckSur.IsLouisHit = 0;
									}
								}
								if(Chara == "models/survivors/survivor_biker.mdl")
								{
									::HitCheckSur.IsFrancisHit = 1;
							
									if(Entities.FindByName(null, "hitcheckerFrancis"))
									{
										Entities.FindByName(null, "hitcheckerFrancis").Kill()
									}
							
									if (!Entities.FindByName(null, "hitcheckerFrancis")) {SpawnEntityFromTable("logic_timer",{targetname="hitcheckerFrancis",RefireTime = ::HpRegenYammy.hpregen_hurttime_blackandwhite_float , OnTimer = "!caller,runscriptcode,hitchecker_thinkFrancis()"});}
									::on <- 1;
									::ent <- null;
									::hitchecker_thinkFrancis <-function()
									{
										::HitCheckSur.IsFrancisHit = 0;
									}
								}
							}
						}
					}
				}
			}
		}
	}
	
	
	function OnGameEvent_player_say(params)
	{
		local Sayer = GetPlayerFromUserID(params.userid);
		local chat = params.text.tolower(); // params.text.tolower
	
		if(Sayer == GetListenServerHost())
		{

			local arr = split(chat, " "); 
	
			// Build an argument array
			local args = {};
			local idx = -1;
			foreach (k, v in arr)
			{
				if (k != -1 && v != null && v != "")
				{
					args[idx] <- v;
					idx++;
				}
			}
	
			// Store it.
			LastArgs <- args;
				
			local Command = LastArgs[-1];
			
			switch ( Command )
			{
				case "!hpregen_enable":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Enable HexToMax's Customizable HP Regen Script (current value: " + ::HpRegenYammy.hpregen_enable + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_enable VALUE[1:Enable / 0:Disable]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 1)
						{
							ClientPrint(Sayer,3,format("HP regen mod is now enabled"));
							
							::HpRegenYammy.hpregen_enable = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_enable.txt", "1");
							return;
						}
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("HP regen mod is now disabled"));
							
							::HpRegenYammy.hpregen_enable = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_enable.txt", "0");
							return;
						}
						else
						{
						
							ClientPrint(Sayer,3,format("Incorrect value. It must be 1 or 0"));
							return;
						}
					}
				}

				case "!hpregen_threshold":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set maximum HP to which survivors can heal up (current value: " + ::HpRegenYammy.hpregen_threshold + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_threshold VALUE[1 ~ 100]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt >= 1 && CommandValueInt <= 100)
						{
							ClientPrint(Sayer,3,format("HP regen threshold changed from " + ::HpRegenYammy.hpregen_threshold + " to " +  CommandValueInt ));
							
							::HpRegenYammy.hpregen_threshold = CommandValueInt;
							local CommandValueString = CommandValueInt.tostring();
							StringToFile("hpregen_hextomax/hpregen_threshold.txt", CommandValueString);
							return;
						}
						else 
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and between 1 and 100"));
							return;
						}
					}
				}

				case "!hpregen_threshold_blackandwhite":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set maximum HP to which survivors in black and white can heal up (current value: " + ::HpRegenYammy.hpregen_threshold_blackandwhite + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_threshold_blackandwhite VALUE[1 ~ 100]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt >= 1 && CommandValueInt <= 100)
						{
							ClientPrint(Sayer,3,format("HP regen threshold for black and white changed from " + ::HpRegenYammy.hpregen_threshold_blackandwhite + " to " +  CommandValueInt ));
							
							::HpRegenYammy.hpregen_threshold_blackandwhite = CommandValueInt;
							local CommandValueString = CommandValueInt.tostring();
							StringToFile("hpregen_hextomax/hpregen_threshold_blackandwhite.txt", CommandValueString);
							return;
						}
						else 
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and between 1 and 100"));
							return;
						}
					}
				}

				case "!hpregen_enable_blackandwhite":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("If enabled(1) HP regen will continue when the survivor is in black and white (current value: " + ::HpRegenYammy.hpregen_enable_blackandwhite + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_enable_blackandwhite VALUE[1:Continue / 0:Stop]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 1)
						{
							ClientPrint(Sayer,3,format("HP regen will continue when the survivor is in black and white"));
							
							::HpRegenYammy.hpregen_enable_blackandwhite = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_enable_blackandwhite.txt", "1");
							return;
						}
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("HP regen will stop when the survivor is in black and white"));
							
							::HpRegenYammy.hpregen_enable_blackandwhite = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_enable_blackandwhite.txt", "0");
							return;
						}
						else
						{
						
							ClientPrint(Sayer,3,format("Incorrect value. It must be 1 or 0"));
							return;
						}
					}
				}
				
				case "!hpregen_interval":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set HP regen interval(second)  (current value: " + ::HpRegenYammy.hpregen_interval + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_interval VALUE[1 ~ 1000]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt >= 1 && CommandValueInt <= 1000)
						{
							ClientPrint(Sayer,3,format("HP regen interval changed from " + ::HpRegenYammy.hpregen_interval + " to " +  CommandValueInt ));
							
							::HpRegenYammy.hpregen_interval = CommandValueInt;
							::HpRegenYammy.hpregen_interval_float = ::HpRegenYammy.hpregen_interval.tofloat();
							local CommandValueString = CommandValueInt.tostring();
							StringToFile("hpregen_hextomax/hpregen_interval.txt", CommandValueString);
							return;
						}
						else 
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and between 1 and 1000"));
							return;
						}
					}
				}
				
				case "!hpregen_interval_blackandwhite":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set HP regen interval(second) for black and white  (current value: " + ::HpRegenYammy.hpregen_interval_blackandwhite + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_interval_blackandwhite VALUE[1 ~ 1000]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt >= 1 && CommandValueInt <= 1000)
						{
							ClientPrint(Sayer,3,format("HP regen interval for black and white changed from " + ::HpRegenYammy.hpregen_interval_blackandwhite + " to " +  CommandValueInt ));
							
							::HpRegenYammy.hpregen_interval_blackandwhite = CommandValueInt;
							::HpRegenYammy.hpregen_interval_blackandwhite_float = ::HpRegenYammy.hpregen_interval_blackandwhite.tofloat();
							local CommandValueString = CommandValueInt.tostring();
							StringToFile("hpregen_hextomax/hpregen_interval_blackandwhite.txt", CommandValueString);
							return;
						}
						else 
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and between 1 and 1000"));
							return;
						}
					}
				}
				
				case "!hpregen_value":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set amount of HP to regen every interval (max HP can't exceed 100) (current value: " + ::HpRegenYammy.hpregen_value + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_value VALUE[0 ~ 100]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt >= 0 && CommandValueInt <= 100)
						{
							ClientPrint(Sayer,3,format("HP regen value changed from " + ::HpRegenYammy.hpregen_value + " to " +  CommandValueInt ));
							
							::HpRegenYammy.hpregen_value = CommandValueInt;
							local CommandValueString = CommandValueInt.tostring();
							StringToFile("hpregen_hextomax/hpregen_value.txt", CommandValueString);
							return;
						}
						else 
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and between 0 and 100"));
							return;
						}
					}
				}
				
				case "!hpregen_value_blackandwhite":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set amount of HP to regen every interval for black and white (max HP can't exceed 100) (current value: " + ::HpRegenYammy.hpregen_value_blackandwhite + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_value_blackandwhite VALUE[0 ~ 100]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt >= 0 && CommandValueInt <= 100)
						{
							ClientPrint(Sayer,3,format("HP regen value for black and white changed from " + ::HpRegenYammy.hpregen_value_blackandwhite + " to " +  CommandValueInt ));
							
							::HpRegenYammy.hpregen_value_blackandwhite = CommandValueInt;
							local CommandValueString = CommandValueInt.tostring();
							StringToFile("hpregen_hextomax/hpregen_value_blackandwhite.txt", CommandValueString);
							return;
						}
						else 
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and between 0 and 100"));
							return;
						}
					}
				}

				case "!hpregen_enable_onfire":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("If enabled(1) HP regen will continue when the survivor is on fire (current value: " + ::HpRegenYammy.hpregen_enable_onfire + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_enable_onfire VALUE[1:Continue / 0:Stop]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 1)
						{
							ClientPrint(Sayer,3,format("HP regen will continue when the survivor is on fire"));
							
							::HpRegenYammy.hpregen_enable_onfire = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_enable_onfire.txt", "1");
							return;
						}
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("HP regen will stop when the survivor is on fire"));
							
							::HpRegenYammy.hpregen_enable_onfire = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_enable_onfire.txt", "0");
							return;
						}
						else
						{
						
							ClientPrint(Sayer,3,format("Incorrect value. It must be 1 or 0"));
							return;
						}
					}
				}
				
				case "!hpregen_enable_onvomit":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("If enabled(1) HP regen will continue when the survivor is covered by vomit (current value: " + ::HpRegenYammy.hpregen_enable_onvomit + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_enable_onvomit VALUE[1:Continue / 0:Stop]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 1)
						{
							ClientPrint(Sayer,3,format("HP regen will continue when the survivor is covered by vomit"));
							
							::HpRegenYammy.hpregen_enable_onvomit = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_enable_onvomit.txt", "1");
							return;
						}
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("HP regen will stop when the survivor is covered by vomit"));
							
							::HpRegenYammy.hpregen_enable_onvomit = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_enable_onvomit.txt", "0");
							return;
						}
						else
						{
						
							ClientPrint(Sayer,3,format("Incorrect value. It must be 1 or 0"));
							return;
						}
					}
				}
				
				case "!hpregen_enable_onsi":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("If enabled(1) HP regen will continue when the survivor is seized by special infected (current value: " + ::HpRegenYammy.hpregen_enable_onsi + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_enable_onsi VALUE[1:Continue / 0:Stop]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 1)
						{
							ClientPrint(Sayer,3,format("HP regen will continue when the survivor is seized by special infected"));
							
							::HpRegenYammy.hpregen_enable_onsi = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_enable_onsi.txt", "1");
							return;
						}
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("HP regen will stop when the survivor is seized by special infected"));
							
							::HpRegenYammy.hpregen_enable_onsi = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_enable_onsi.txt", "0");
							return;
						}
						else
						{
						
							ClientPrint(Sayer,3,format("Incorrect value. It must be 1 or 0"));
							return;
						}
					}
				}
				
				case "!hpregen_enable_onlystop":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("If the value is 2 HP regen will continue only when the survivor is standing still"));
						ClientPrint(Sayer,3,format("If the value is 1 HP regen will continue only when the survivor is standing still or walking or crouching"));
						ClientPrint(Sayer,3,format("If the value is 0 HP regen will continue regardless of survivor's posture"));
						ClientPrint(Sayer,3,format("(current value: " + ::HpRegenYammy.hpregen_enable_onlystop + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_enable_onlystop VALUE[2/1/0]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 2)
						{
							ClientPrint(Sayer,3,format("HP regen will continue only when the survivor is standing still"));
							
							::HpRegenYammy.hpregen_enable_onlystop = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_enable_onlystop.txt", "2");
							return;
						}
						if(CommandValueInt == 1)
						{
							ClientPrint(Sayer,3,format("HP regen will continue only when the survivor is standing still or walking or crouching"));
							
							::HpRegenYammy.hpregen_enable_onlystop = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_enable_onlystop.txt", "1");
							return;
						}
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("HP regen will continue regardless of survivor's posture"));
							
							::HpRegenYammy.hpregen_enable_onlystop = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_enable_onlystop.txt", "0");
							return;
						}
						else
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be 2 or 1 or 0"));
							return;
						}
					}
				}
				
				case "!hpregen_enable_onlystop_blackandwhite":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("If the value is 2 HP regen will continue only when the survivor in black and white is standing still"));
						ClientPrint(Sayer,3,format("If the value is 1 HP regen will continue only when the survivor in black and white is standing still or walking or crouching"));
						ClientPrint(Sayer,3,format("If the value is 0 HP regen will continue regardless of survivor's posture"));
						ClientPrint(Sayer,3,format("(current value: " + ::HpRegenYammy.hpregen_enable_onlystop_blackandwhite + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_enable_onlystop_blackandwhite VALUE[2/1/0]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 2)
						{
							ClientPrint(Sayer,3,format("HP regen will continue only when the survivor in black and white is standing still"));
							
							::HpRegenYammy.hpregen_enable_onlystop_blackandwhite = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_enable_onlystop_blackandwhite.txt", "2");
							return;
						}
						if(CommandValueInt == 1)
						{
							ClientPrint(Sayer,3,format("HP regen will continue only when the survivor in black and white is standing still or walking or crouching"));
							
							::HpRegenYammy.hpregen_enable_onlystop_blackandwhite = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_enable_onlystop_blackandwhite.txt", "1");
							return;
						}
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("HP regen will continue regardless of survivor's posture"));
							
							::HpRegenYammy.hpregen_enable_onlystop_blackandwhite = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_enable_onlystop_blackandwhite.txt", "0");
							return;
						}
						else
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be 2 or 1 or 0"));
							return;
						}
					}
				}
				
				case "!hpregen_hurttime":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set delay time(second) for which survivors can't heal after receive damage"));
						ClientPrint(Sayer,3,format("(current value: " + ::HpRegenYammy.hpregen_hurttime + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_hurttime VALUE[0 ~ 60](0: Disable)"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("Delay time is now disabled"));
							
							::HpRegenYammy.hpregen_hurttime = CommandValueInt;
							::HpRegenYammy.hpregen_hurttime_float = ::HpRegenYammy.hpregen_hurttime.tofloat();
							StringToFile("hpregen_hextomax/hpregen_hurttime.txt", "0");
							return;
						}
						if(CommandValueInt >= 1 && CommandValueInt <= 60)
						{
							ClientPrint(Sayer,3,format("Delay time changed from " + ::HpRegenYammy.hpregen_hurttime + " to " +  CommandValueInt ));
							
							::HpRegenYammy.hpregen_hurttime = CommandValueInt;
							::HpRegenYammy.hpregen_hurttime_float = ::HpRegenYammy.hpregen_hurttime.tofloat();
							local CommandValueString = CommandValueInt.tostring();
							StringToFile("hpregen_hextomax/hpregen_hurttime.txt", CommandValueString);
							return;
						}
						else
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and between 0 and 60"));
							return;
						}
					}
				}
				
				case "!hpregen_hurttime_blackandwhite":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set delay time(second) for which survivors in black and white can't heal after receive damage"));
						ClientPrint(Sayer,3,format("(current value: " + ::HpRegenYammy.hpregen_hurttime_blackandwhite + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_hurttime_blackandwhite VALUE[0 ~ 60](0: Disable)"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("Delay time for black and white is now disabled"));
							
							::HpRegenYammy.hpregen_hurttime_blackandwhite = CommandValueInt;
							::HpRegenYammy.hpregen_hurttime_blackandwhite_float = ::HpRegenYammy.hpregen_hurttime_blackandwhite.tofloat();
							StringToFile("hpregen_hextomax/hpregen_hurttime_blackandwhite.txt", "0");
							return;
						}
						if(CommandValueInt >= 1 && CommandValueInt <= 60)
						{
							ClientPrint(Sayer,3,format("Delay time for black and white changed from " + ::HpRegenYammy.hpregen_hurttime_blackandwhite + " to " +  CommandValueInt ));
							
							::HpRegenYammy.hpregen_hurttime_blackandwhite = CommandValueInt;
							::HpRegenYammy.hpregen_hurttime_blackandwhite_float = ::HpRegenYammy.hpregen_hurttime_blackandwhite.tofloat();
							local CommandValueString = CommandValueInt.tostring();
							StringToFile("hpregen_hextomax/hpregen_hurttime_blackandwhite.txt", CommandValueString);
							return;
						}
						else
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and between 0 and 60"));
							return;
						}
					}
				}
				
				case "!hpregen_type":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set HP type to regen (current value: " + ::HpRegenYammy.hpregen_type + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_type VALUE[1:Permanent/ 0:Temporary]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 1)
						{
							ClientPrint(Sayer,3,format("HP type to regen is now permanent"));
							
							::HpRegenYammy.hpregen_type = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_type.txt", "1");
							return;
						}
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("HP type to regen is now temporary"));
							
							::HpRegenYammy.hpregen_type = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_type.txt", "0");
							return;
						}
						else
						{
						
							ClientPrint(Sayer,3,format("Incorrect value. It must be 1(permanent) or 0(temporary)"));
							return;
						}
					}
				}
				
				case "!hpregen_type_blackandwhite":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set HP type to regen for survivors in black and white (current value: " + ::HpRegenYammy.hpregen_type_blackandwhite + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_type_blackandwhite VALUE[1:Permanent/ 0:Temporary]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 1)
						{
							ClientPrint(Sayer,3,format("HP type to regen for survivors in black and white is now permanent"));
							
							::HpRegenYammy.hpregen_type_blackandwhite = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_type_blackandwhite.txt", "1");
							return;
						}
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("HP type to regen for survivors in black and white is now temporary"));
							
							::HpRegenYammy.hpregen_type_blackandwhite = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_type_blackandwhite.txt", "0");
							return;
						}
						else
						{
						
							ClientPrint(Sayer,3,format("Incorrect value. It must be 1(permanent) or 0(temporary)"));
							return;
						}
					}
				}
				
				case "!hpregen_pill_value_original":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("When pain pills are used the survivor will get this amount of temporary HP instantly (default: 50)(current value: " + ::HpRegenYammy.hpregen_pill_value_original + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_pill_value_original VALUE[0~100]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt >= 0 && CommandValueInt <= 100)
						{
							ClientPrint(Sayer,3,format("Original temporary HP of pain pills changed from " + ::HpRegenYammy.hpregen_pill_value_original + " to " +  CommandValueInt ));
							
							::HpRegenYammy.hpregen_pill_value_original = CommandValueInt;
							// KIRIN NO-CVAR: Convars.SetValue("pain_pills_health_value", CommandValueInt);
							local CommandValueString = CommandValueInt.tostring();
							StringToFile("hpregen_hextomax/hpregen_pill_value_original.txt", CommandValueString);
							return;
						}
						else
						{
						
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and between 0 and 100"));
							return;
						}
					}
				}
				
				case "!hpregen_pill_enable":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Enable extra HP regen of pain pills (current value: " + ::HpRegenYammy.hpregen_pill_enable + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_pill_enable VALUE[1:Enable / 0:Disable]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 1)
						{
							ClientPrint(Sayer,3,format("Extra HP regen of pain pills is enabled"));
							
							::HpRegenYammy.hpregen_pill_enable = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_pill_enable.txt", "1");
							return;
						}
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("Extra HP regen of pain pills is disabled"));
							
							::HpRegenYammy.hpregen_pill_enable = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_pill_enable.txt", "0");
							return;
						}
						else
						{
						
							ClientPrint(Sayer,3,format("Incorrect value. It must be 1 or 0"));
							return;
						}
					}
				}
				
				case "!hpregen_pill_type":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set HP type of extra regen of pain pills (current value: " + ::HpRegenYammy.hpregen_pill_type + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_pill_type VALUE[1:Permanent/ 0:Temporary]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 1)
						{
							ClientPrint(Sayer,3,format("HP type of extra regen of pain pills is now permanent"));
							
							::HpRegenYammy.hpregen_pill_type = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_pill_type.txt", "1");
							return;
						}
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("HP type of extra regen of pain pills is now temporary"));
							
							::HpRegenYammy.hpregen_pill_type = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_pill_type.txt", "0");
							return;
						}
						else
						{
						
							ClientPrint(Sayer,3,format("Incorrect value. It must be 1(permanent) or 0(temporary)"));
							return;
						}
					}
				}
				
				case "!hpregen_pill_threshold":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set maximum HP of extra regen of pain pills (current value: " + ::HpRegenYammy.hpregen_pill_threshold + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_pill_threshold VALUE[1 ~ 100]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt >= 1 && CommandValueInt <= 100)
						{
							ClientPrint(Sayer,3,format("Maximum HP of extra regen of pain pills changed from " + ::HpRegenYammy.hpregen_pill_threshold + " to " +  CommandValueInt ));
							
							::HpRegenYammy.hpregen_pill_threshold = CommandValueInt;
							local CommandValueString = CommandValueInt.tostring();
							StringToFile("hpregen_hextomax/hpregen_pill_threshold.txt", CommandValueString);
							return;
						}
						else 
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and between 1 and 100"));
							return;
						}
					}
				}
				
				case "!hpregen_pill_value":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set amount of HP to regen every tick (max HP can't exceed 100) (current value: " + ::HpRegenYammy.hpregen_pill_value + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_pill_value VALUE[0 ~ 100]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt >= 0 && CommandValueInt <= 100)
						{
							ClientPrint(Sayer,3,format("HP regen value changed from " + ::HpRegenYammy.hpregen_pill_value + " to " +  CommandValueInt ));
							
							::HpRegenYammy.hpregen_pill_value = CommandValueInt;
							local CommandValueString = CommandValueInt.tostring();
							StringToFile("hpregen_hextomax/hpregen_pill_value.txt", CommandValueString);
							return;
						}
						else 
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and between 0 and 100"));
							return;
						}
					}
				}
				
				case "!hpregen_pill_interval":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set HP extra regen interval(second) between ticks  (current value: " + ::HpRegenYammy.hpregen_pill_interval + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_pill_interval VALUE[1 ~ 10]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt >= 1 && CommandValueInt <= 10)
						{
							ClientPrint(Sayer,3,format("HP extra regen interval changed from " + ::HpRegenYammy.hpregen_pill_interval + " to " +  CommandValueInt ));
							
							::HpRegenYammy.hpregen_pill_interval = CommandValueInt;
							::HpRegenYammy.hpregen_pill_interval_float = ::HpRegenYammy.hpregen_pill_interval.tofloat();
							local CommandValueString = CommandValueInt.tostring();
							StringToFile("hpregen_hextomax/hpregen_pill_interval.txt", CommandValueString);
							return;
						}
						else 
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and between 1 and 10"));
							return;
						}
					}
				}
				
				case "!hpregen_pill_onsi":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("If enabled(1) Extra HP regen of pain pills will continue when the survivor is seized by special infected (current value: " + ::HpRegenYammy.hpregen_pill_onsi + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_pill_onsi VALUE[1:Continue / 0:Stop]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 1)
						{
							ClientPrint(Sayer,3,format("Extra HP regen of pain pills will continue when the survivor is seized by special infected"));
							
							::HpRegenYammy.hpregen_pill_onsi = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_pill_onsi.txt", "1");
							return;
						}
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("Extra HP regen of pain pills will stop when the survivor is seized by special infected"));
							
							::HpRegenYammy.hpregen_pill_onsi = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_pill_onsi.txt", "0");
							return;
						}
						else
						{
						
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and 1(on) or 0(off)"));
							return;
						}
					}
				}
				
				case "!hpregen_pill_onfire":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("If enabled(1) Extra HP regen of pain pills will continue when the survivor is on fire (current value: " + ::HpRegenYammy.hpregen_pill_onfire + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_pill_onfire VALUE[1:Continue / 0:Stop]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 1)
						{
							ClientPrint(Sayer,3,format("Extra HP regen of pain pills will continue when the survivor is on fire"));
							
							::HpRegenYammy.hpregen_pill_onfire = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_pill_onfire.txt", "1");
							return;
						}
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("Extra HP regen of pain pills will stop when the survivor is on fire"));
							
							::HpRegenYammy.hpregen_pill_onfire = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_pill_onfire.txt", "0");
							return;
						}
						else
						{
						
							ClientPrint(Sayer,3,format("Incorrect value. It must be 1 or 0"));
							return;
						}
					}
				}
				
				case "!hpregen_pill_hurttime_enable":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("If the value is 2 extra HP regen of pain pills will stop and current tick value go up to the next when delay time is enabled"));
						ClientPrint(Sayer,3,format("If the value is 1 extra HP regen of pain pills will stop and current tick value be kept when delay time is enabled"));
						ClientPrint(Sayer,3,format("If the value is 0 extra HP regen of pain pills will continue when delay time is enabled"));
						ClientPrint(Sayer,3,format("(current value: " + ::HpRegenYammy.hpregen_pill_hurttime_enable + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_pill_hurttime_enable VALUE[2/1/0]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 2)
						{
							ClientPrint(Sayer,3,format("Extra HP regen of pain pills will stop and current tick value go up to the next when delay time is enabled"));
							
							::HpRegenYammy.hpregen_pill_hurttime_enable = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_pill_hurttime_enable.txt", "2");
							return;
						}
						if(CommandValueInt == 1)
						{
							ClientPrint(Sayer,3,format("Extra HP regen of pain pills will stop and current tick value be kept when delay time is enabled"));
							
							::HpRegenYammy.hpregen_pill_hurttime_enable = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_pill_hurttime_enable.txt", "1");
							return;
						}
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("Extra HP regen of pain pills will continue when delay time is enabled"));
							
							::HpRegenYammy.hpregen_pill_hurttime_enable = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_pill_hurttime_enable.txt", "0");
							return;
						}
						else
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be 2 or 1 or 0"));
							return;
						}
					}
				}
				
				case "!hpregen_pill_maxtick":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set maximum tick value (the tick value always starts with 0 and 1 will added to it every tick)  (current value: " + ::HpRegenYammy.hpregen_pill_maxtick + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_pill_maxtick VALUE[1 ~ 10]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt >= 1 && CommandValueInt <= 10)
						{
							ClientPrint(Sayer,3,format("Maximum tick value changed from " + ::HpRegenYammy.hpregen_pill_maxtick + " to " +  CommandValueInt ));
							
							::HpRegenYammy.hpregen_pill_maxtick = CommandValueInt;
							local CommandValueString = CommandValueInt.tostring();
							StringToFile("hpregen_hextomax/hpregen_pill_maxtick.txt", CommandValueString);
							return;
						}
						else 
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and between 1 and 10"));
							return;
						}
					}
				}
				
				case "!hpregen_adrenaline_value_original":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("When adrenaline is used the survivor will get this amount of temporary HP instantly (default: 25)(current value: " + ::HpRegenYammy.hpregen_adrenaline_value_original + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_adrenaline_value_original VALUE[0~100]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt >= 0 && CommandValueInt <= 100)
						{
							ClientPrint(Sayer,3,format("Original temporary HP of adrenaline changed from " + ::HpRegenYammy.hpregen_adrenaline_value_original + " to " +  CommandValueInt ));
							
							::HpRegenYammy.hpregen_adrenaline_value_original = CommandValueInt;
							// KIRIN NO-CVAR: Convars.SetValue("adrenaline_health_buffer", CommandValueInt);
							local CommandValueString = CommandValueInt.tostring();
							StringToFile("hpregen_hextomax/hpregen_adrenaline_value_original.txt", CommandValueString);
							return;
						}
						else
						{
						
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and between 0 and 100"));
							return;
						}
					}
				}
				
				case "!hpregen_adrenaline_enable":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Enable extra HP regen of adrenaline (current value: " + ::HpRegenYammy.hpregen_adrenaline_enable + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_adrenaline_enable VALUE[1:Enable / 0:Disable]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 1)
						{
							ClientPrint(Sayer,3,format("Extra HP regen of adrenaline is enabled"));
							
							::HpRegenYammy.hpregen_adrenaline_enable = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_adrenaline_enable.txt", "1");
							return;
						}
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("Extra HP regen of adrenaline is disabled"));
							
							::HpRegenYammy.hpregen_adrenaline_enable = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_adrenaline_enable.txt", "0");
							return;
						}
						else
						{
						
							ClientPrint(Sayer,3,format("Incorrect value. It must be 1 or 0"));
							return;
						}
					}
				}
				
				case "!hpregen_adrenaline_type":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set HP type of extra regen of adrenaline (current value: " + ::HpRegenYammy.hpregen_adrenaline_type + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_adrenaline_type VALUE[1:Permanent/ 0:Temporary]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 1)
						{
							ClientPrint(Sayer,3,format("HP type of extra regen of adrenaline is now permanent"));
							
							::HpRegenYammy.hpregen_adrenaline_type = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_adrenaline_type.txt", "1");
							return;
						}
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("HP type of extra regen of adrenaline is now temporary"));
							
							::HpRegenYammy.hpregen_adrenaline_type = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_adrenaline_type.txt", "0");
							return;
						}
						else
						{
						
							ClientPrint(Sayer,3,format("Incorrect value. It must be 1(permanent) or 0(temporary)"));
							return;
						}
					}
				}
				
				case "!hpregen_adrenaline_threshold":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set maximum HP of extra regen of adrenaline (current value: " + ::HpRegenYammy.hpregen_adrenaline_threshold + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_adrenaline_threshold VALUE[1 ~ 100]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt >= 1 && CommandValueInt <= 100)
						{
							ClientPrint(Sayer,3,format("Maximum HP of extra regen of adrenaline changed from " + ::HpRegenYammy.hpregen_adrenaline_threshold + " to " +  CommandValueInt ));
							
							::HpRegenYammy.hpregen_adrenaline_threshold = CommandValueInt;
							local CommandValueString = CommandValueInt.tostring();
							StringToFile("hpregen_hextomax/hpregen_adrenaline_threshold.txt", CommandValueString);
							return;
						}
						else 
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and between 1 and 100"));
							return;
						}
					}
				}
				
				case "!hpregen_adrenaline_value":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set amount of HP to regen every tick (max HP can't exceed 100) (current value: " + ::HpRegenYammy.hpregen_adrenaline_value + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_adrenaline_value VALUE[0 ~ 100]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt >= 0 && CommandValueInt <= 100)
						{
							ClientPrint(Sayer,3,format("HP regen value changed from " + ::HpRegenYammy.hpregen_adrenaline_value + " to " +  CommandValueInt ));
							
							::HpRegenYammy.hpregen_adrenaline_value = CommandValueInt;
							local CommandValueString = CommandValueInt.tostring();
							StringToFile("hpregen_hextomax/hpregen_adrenaline_value.txt", CommandValueString);
							return;
						}
						else 
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and between 0 and 100"));
							return;
						}
					}
				}
				
				case "!hpregen_adrenaline_interval":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set HP extra regen interval(second) between ticks  (current value: " + ::HpRegenYammy.hpregen_adrenaline_interval + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_adrenaline_interval VALUE[1 ~ 10]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt >= 1 && CommandValueInt <= 10)
						{
							ClientPrint(Sayer,3,format("HP extra regen interval changed from " + ::HpRegenYammy.hpregen_adrenaline_interval + " to " +  CommandValueInt ));
							
							::HpRegenYammy.hpregen_adrenaline_interval = CommandValueInt;
							::HpRegenYammy.hpregen_adrenaline_interval_float = ::HpRegenYammy.hpregen_adrenaline_interval.tofloat();
							local CommandValueString = CommandValueInt.tostring();
							StringToFile("hpregen_hextomax/hpregen_adrenaline_interval.txt", CommandValueString);
							return;
						}
						else 
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and between 1 and 10"));
							return;
						}
					}
				}
				
				case "!hpregen_adrenaline_onsi":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("If enabled(1) Extra HP regen of adrenaline will continue when the survivor is seized by special infected (current value: " + ::HpRegenYammy.hpregen_adrenaline_onsi + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_adrenaline_onsi VALUE[1:Continue / 0:Stop]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 1)
						{
							ClientPrint(Sayer,3,format("Extra HP regen of adrenaline will continue when the survivor is seized by special infected"));
							
							::HpRegenYammy.hpregen_adrenaline_onsi = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_adrenaline_onsi.txt", "1");
							return;
						}
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("Extra HP regen of adrenaline will stop when the survivor is seized by special infected"));
							
							::HpRegenYammy.hpregen_adrenaline_onsi = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_adrenaline_onsi.txt", "0");
							return;
						}
						else
						{
						
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and 1(on) or 0(off)"));
							return;
						}
					}
				}
				
				case "!hpregen_adrenaline_onfire":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("If enabled(1) Extra HP regen of adrenaline will continue when the survivor is on fire (current value: " + ::HpRegenYammy.hpregen_adrenaline_onfire + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_adrenaline_onfire VALUE[1:Continue / 0:Stop]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 1)
						{
							ClientPrint(Sayer,3,format("Extra HP regen of adrenaline will continue when the survivor is on fire"));
							
							::HpRegenYammy.hpregen_adrenaline_onfire = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_adrenaline_onfire.txt", "1");
							return;
						}
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("Extra HP regen of adrenaline will stop when the survivor is on fire"));
							
							::HpRegenYammy.hpregen_adrenaline_onfire = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_adrenaline_onfire.txt", "0");
							return;
						}
						else
						{
						
							ClientPrint(Sayer,3,format("Incorrect value. It must be 1 or 0"));
							return;
						}
					}
				}
				
				case "!hpregen_adrenaline_hurttime_enable":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("If the value is 2 extra HP regen of adrenaline will stop and current tick value go up to the next when delay time is enabled"));
						ClientPrint(Sayer,3,format("If the value is 1 extra HP regen of adrenaline will stop and current tick value be kept when delay time is enabled"));
						ClientPrint(Sayer,3,format("If the value is 0 extra HP regen of adrenaline will continue when delay time is enabled"));
						ClientPrint(Sayer,3,format("(current value: " + ::HpRegenYammy.hpregen_adrenaline_hurttime_enable + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_adrenaline_hurttime_enable VALUE[2/1/0]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt == 2)
						{
							ClientPrint(Sayer,3,format("Extra HP regen of adrenaline will stop and current tick value go up to the next when delay time is enabled"));
							
							::HpRegenYammy.hpregen_adrenaline_hurttime_enable = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_adrenaline_hurttime_enable.txt", "2");
							return;
						}
						if(CommandValueInt == 1)
						{
							ClientPrint(Sayer,3,format("Extra HP regen of adrenaline will stop and current tick value be kept when delay time is enabled"));
							
							::HpRegenYammy.hpregen_adrenaline_hurttime_enable = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_adrenaline_hurttime_enable.txt", "1");
							return;
						}
						if(CommandValueInt == 0)
						{
							ClientPrint(Sayer,3,format("Extra HP regen of adrenaline will continue when delay time is enabled"));
							
							::HpRegenYammy.hpregen_adrenaline_hurttime_enable = CommandValueInt;
							StringToFile("hpregen_hextomax/hpregen_adrenaline_hurttime_enable.txt", "0");
							return;
						}
						else
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be 2 or 1 or 0"));
							return;
						}
					}
				}
				
				case "!hpregen_adrenaline_maxtick":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("Set maximum tick value (the tick value always starts with 0 and 1 will added to it every tick)  (current value: " + ::HpRegenYammy.hpregen_adrenaline_maxtick + ")"));
						ClientPrint(Sayer,3,format("[Usage] !hpregen_adrenaline_maxtick VALUE[1 ~ 10]"));
						return;
					}
					
					if (LastArgs[0])
					{
						local CommandValue = LastArgs[0];
						local CommandValueInt = CommandValue.tointeger();
					
						if(CommandValueInt >= 1 && CommandValueInt <= 10)
						{
							ClientPrint(Sayer,3,format("Maximum tick value changed from " + ::HpRegenYammy.hpregen_adrenaline_maxtick + " to " +  CommandValueInt ));
							
							::HpRegenYammy.hpregen_adrenaline_maxtick = CommandValueInt;
							local CommandValueString = CommandValueInt.tostring();
							StringToFile("hpregen_hextomax/hpregen_adrenaline_maxtick.txt", CommandValueString);
							return;
						}
						else 
						{
							ClientPrint(Sayer,3,format("Incorrect value. It must be integer and between 1 and 10"));
							return;
						}
					}
				}
				
				case "!hpregen_preset":
				{
					if(!(0 in LastArgs))
					{
						ClientPrint(Sayer,3,format("[Preset default] Default set (command: !hpregen_preset_default)"));
						ClientPrint(Sayer,3,format("[Preset 1] Modern Warfare like (command: !hpregen_preset_1)"));
						ClientPrint(Sayer,3,format("[Preset 2] No HP regen, delayed healing for pain pills and adrenaline (command: !hpregen_preset_2)"));
						ClientPrint(Sayer,3,format("[Preset 3] No HP regen, only to prevent very slow move when HP is 1 (command: !hpregen_preset_3)"));
						ClientPrint(Sayer,3,format("[Preset 4] Slow HP regen when don't move (command: !hpregen_preset_4)"));
						ClientPrint(Sayer,3,format("[Preset 5] Good thing I'm indestructible (command: !hpregen_preset_5)"));
						return;
					}
				}
				
				case "!hpregen_preset_default":
				{
					if(!(0 in LastArgs))
					{
						::HpRegenYammy.hpregen_enable = 1;
						StringToFile("hpregen_hextomax/hpregen_enable.txt", "1");
						
						::HpRegenYammy.hpregen_threshold = 40;
						StringToFile("hpregen_hextomax/hpregen_threshold.txt", "40");
						
						::HpRegenYammy.hpregen_threshold_blackandwhite = 40;
						StringToFile("hpregen_hextomax/hpregen_threshold_blackandwhite.txt", "40");
						
						::HpRegenYammy.hpregen_enable_blackandwhite = 1;
						StringToFile("hpregen_hextomax/hpregen_enable_blackandwhite.txt", "1");
						
						::HpRegenYammy.hpregen_interval = 20;
						::HpRegenYammy.hpregen_interval_float = 20.0;
						StringToFile("hpregen_hextomax/hpregen_interval.txt", "20");
						
						::HpRegenYammy.hpregen_interval_blackandwhite = 25;
						::HpRegenYammy.hpregen_interval_blackandwhite_float = 25.0;
						StringToFile("hpregen_hextomax/hpregen_interval_blackandwhite.txt", "25");
						
						::HpRegenYammy.hpregen_value = 1;
						StringToFile("hpregen_hextomax/hpregen_value.txt", "1");
						
						::HpRegenYammy.hpregen_value_blackandwhite = 1;
						StringToFile("hpregen_hextomax/hpregen_value_blackandwhite.txt", "1");
						
						::HpRegenYammy.hpregen_enable_onfire = 0;
						StringToFile("hpregen_hextomax/hpregen_enable_onfire.txt", "0");
						
						::HpRegenYammy.hpregen_enable_onvomit = 1;
						StringToFile("hpregen_hextomax/hpregen_enable_onvomit.txt", "1");
						
						::HpRegenYammy.hpregen_enable_onsi = 0;
						StringToFile("hpregen_hextomax/hpregen_enable_onsi.txt", "0");
						
						::HpRegenYammy.hpregen_enable_onlystop = 0;
						StringToFile("hpregen_hextomax/hpregen_enable_onlystop.txt", "0");
						
						::HpRegenYammy.hpregen_enable_onlystop_blackandwhite = 0;
						StringToFile("hpregen_hextomax/hpregen_enable_onlystop_blackandwhite.txt", "0");
						
						::HpRegenYammy.hpregen_hurttime = 0;
						::HpRegenYammy.hpregen_hurttime_float = 0.0;
						StringToFile("hpregen_hextomax/hpregen_hurttime.txt", "0");
						
						::HpRegenYammy.hpregen_hurttime_blackandwhite = 0;
						::HpRegenYammy.hpregen_hurttime_blackandwhite_float = 0.0;
						StringToFile("hpregen_hextomax/hpregen_hurttime_blackandwhite.txt", "0");
						
						::HpRegenYammy.hpregen_type = 1;
						StringToFile("hpregen_hextomax/hpregen_type.txt", "1");
						
						::HpRegenYammy.hpregen_type_blackandwhite = 1;
						StringToFile("hpregen_hextomax/hpregen_type_blackandwhite.txt", "1");
					
						::HpRegenYammy.hpregen_pill_enable = 0;
						StringToFile("hpregen_hextomax/hpregen_pill_enable.txt", "0");
						
						::HpRegenYammy.hpregen_pill_type = 0;
						StringToFile("hpregen_hextomax/hpregen_pill_type.txt", "0");
						
						::HpRegenYammy.hpregen_pill_threshold = 100;
						StringToFile("hpregen_hextomax/hpregen_pill_threshold.txt", "100");
						
						::HpRegenYammy.hpregen_pill_value = 10;
						StringToFile("hpregen_hextomax/hpregen_pill_value.txt", "10");
						
						::HpRegenYammy.hpregen_pill_interval = 1;
						::HpRegenYammy.hpregen_pill_interval_float = 1.0;
						StringToFile("hpregen_hextomax/hpregen_pill_interval.txt", "1");
							
						::HpRegenYammy.hpregen_pill_onsi = 1;
						StringToFile("hpregen_hextomax/hpregen_pill_onsi.txt", "1");
						
						::HpRegenYammy.hpregen_pill_onfire = 1;
						StringToFile("hpregen_hextomax/hpregen_pill_onfire.txt", "1");
						
						::HpRegenYammy.hpregen_pill_hurttime_enable = 0;
						StringToFile("hpregen_hextomax/hpregen_pill_hurttime_enable.txt", "0");
						
						::HpRegenYammy.hpregen_pill_value_original = 50;
						// KIRIN NO-CVAR: Convars.SetValue("pain_pills_health_value", 50);
						StringToFile("hpregen_hextomax/hpregen_pill_value_original.txt", "50");
						
						::HpRegenYammy.hpregen_pill_maxtick = 5;
						StringToFile("hpregen_hextomax/hpregen_pill_maxtick.txt", "5");
					
						::HpRegenYammy.hpregen_adrenaline_enable = 0;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_enable.txt", "0");
						
						::HpRegenYammy.hpregen_adrenaline_type = 0;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_type.txt", "0");
						
						::HpRegenYammy.hpregen_adrenaline_threshold = 100;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_threshold.txt", "100");
						
						::HpRegenYammy.hpregen_adrenaline_value = 5;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_value.txt", "5");
						
						::HpRegenYammy.hpregen_adrenaline_interval = 1;
						::HpRegenYammy.hpregen_adrenaline_interval_float = 1.0;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_interval.txt", "1");
						
						::HpRegenYammy.hpregen_adrenaline_onsi = 1;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_onsi.txt", "1");
						
						::HpRegenYammy.hpregen_adrenaline_onfire = 1;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_onfire.txt", "1");
						
						::HpRegenYammy.hpregen_adrenaline_hurttime_enable = 0;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_hurttime_enable.txt", "0");
						
						::HpRegenYammy.hpregen_adrenaline_value_original = 25;
						// KIRIN NO-CVAR: Convars.SetValue("adrenaline_health_buffer", 25);
						StringToFile("hpregen_hextomax/hpregen_adrenaline_value_original.txt", "25");
						
						::HpRegenYammy.hpregen_adrenaline_maxtick = 5;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_maxtick.txt", "5");
						
						ClientPrint(Sayer,3,format("All values were set to default"));
						return;
					}
				}
				
				case "!hpregen_preset_1":
				{
					if(!(0 in LastArgs))
					{
						::HpRegenYammy.hpregen_enable = 1;
						StringToFile("hpregen_hextomax/hpregen_enable.txt", "1");
						
						::HpRegenYammy.hpregen_threshold = 70;
						StringToFile("hpregen_hextomax/hpregen_threshold.txt", "70");
						
						::HpRegenYammy.hpregen_threshold_blackandwhite = 40;
						StringToFile("hpregen_hextomax/hpregen_threshold_blackandwhite.txt", "40");
						
						::HpRegenYammy.hpregen_enable_blackandwhite = 1;
						StringToFile("hpregen_hextomax/hpregen_enable_blackandwhite.txt", "1");
						
						::HpRegenYammy.hpregen_interval = 3;
						::HpRegenYammy.hpregen_interval_float = 3.0;
						StringToFile("hpregen_hextomax/hpregen_interval.txt", "3");
						
						::HpRegenYammy.hpregen_interval_blackandwhite = 3;
						::HpRegenYammy.hpregen_interval_blackandwhite_float = 3.0;
						StringToFile("hpregen_hextomax/hpregen_interval_blackandwhite.txt", "3");
						
						::HpRegenYammy.hpregen_value = 10;
						StringToFile("hpregen_hextomax/hpregen_value.txt", "10");
						
						::HpRegenYammy.hpregen_value_blackandwhite = 10;
						StringToFile("hpregen_hextomax/hpregen_value_blackandwhite.txt", "10");
						
						::HpRegenYammy.hpregen_enable_onfire = 0;
						StringToFile("hpregen_hextomax/hpregen_enable_onfire.txt", "0");
						
						::HpRegenYammy.hpregen_enable_onvomit = 1;
						StringToFile("hpregen_hextomax/hpregen_enable_onvomit.txt", "1");
						
						::HpRegenYammy.hpregen_enable_onsi = 0;
						StringToFile("hpregen_hextomax/hpregen_enable_onsi.txt", "0");
						
						::HpRegenYammy.hpregen_enable_onlystop = 0;
						StringToFile("hpregen_hextomax/hpregen_enable_onlystop.txt", "0");
						
						::HpRegenYammy.hpregen_enable_onlystop_blackandwhite = 0;
						StringToFile("hpregen_hextomax/hpregen_enable_onlystop_blackandwhite.txt", "0");
						
						::HpRegenYammy.hpregen_hurttime = 10;
						::HpRegenYammy.hpregen_hurttime_float = 10.0;
						StringToFile("hpregen_hextomax/hpregen_hurttime.txt", "10");
						
						::HpRegenYammy.hpregen_hurttime_blackandwhite = 15;
						::HpRegenYammy.hpregen_hurttime_blackandwhite_float = 15.0;
						StringToFile("hpregen_hextomax/hpregen_hurttime_blackandwhite.txt", "15");
						
						::HpRegenYammy.hpregen_type = 1;
						StringToFile("hpregen_hextomax/hpregen_type.txt", "1");
						
						::HpRegenYammy.hpregen_type_blackandwhite = 1;
						StringToFile("hpregen_hextomax/hpregen_type_blackandwhite.txt", "1");
					
						::HpRegenYammy.hpregen_pill_enable = 0;
						StringToFile("hpregen_hextomax/hpregen_pill_enable.txt", "0");
					
						::HpRegenYammy.hpregen_adrenaline_enable = 0;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_enable.txt", "0");

						ClientPrint(Sayer,3,format("Preset 1(Modern Warfare like) was applied"));
						return;						
					}
				}
				
				case "!hpregen_preset_2":
				{
					if(!(0 in LastArgs))
					{
						::HpRegenYammy.hpregen_enable = 1;
						StringToFile("hpregen_hextomax/hpregen_enable.txt", "1");
						
						::HpRegenYammy.hpregen_value = 0;
						StringToFile("hpregen_hextomax/hpregen_value.txt", "0");
						
						::HpRegenYammy.hpregen_value_blackandwhite = 0;
						StringToFile("hpregen_hextomax/hpregen_value_blackandwhite.txt", "0");
					
						::HpRegenYammy.hpregen_pill_enable = 1;
						StringToFile("hpregen_hextomax/hpregen_pill_enable.txt", "1");
						
						::HpRegenYammy.hpregen_pill_type = 0;
						StringToFile("hpregen_hextomax/hpregen_pill_type.txt", "0");
						
						::HpRegenYammy.hpregen_pill_threshold = 100;
						StringToFile("hpregen_hextomax/hpregen_pill_threshold.txt", "100");
						
						::HpRegenYammy.hpregen_pill_value = 10;
						StringToFile("hpregen_hextomax/hpregen_pill_value.txt", "10");
						
						::HpRegenYammy.hpregen_pill_interval = 1;
						::HpRegenYammy.hpregen_pill_interval_float = 1.0;
						StringToFile("hpregen_hextomax/hpregen_pill_interval.txt", "1");
							
						::HpRegenYammy.hpregen_pill_onsi = 1;
						StringToFile("hpregen_hextomax/hpregen_pill_onsi.txt", "1");
						
						::HpRegenYammy.hpregen_pill_onfire = 1;
						StringToFile("hpregen_hextomax/hpregen_pill_onfire.txt", "1");
						
						::HpRegenYammy.hpregen_pill_hurttime_enable = 0;
						StringToFile("hpregen_hextomax/hpregen_pill_hurttime_enable.txt", "0");
						
						::HpRegenYammy.hpregen_pill_value_original = 10;
						// KIRIN NO-CVAR: Convars.SetValue("pain_pills_health_value", 10);
						StringToFile("hpregen_hextomax/hpregen_pill_value_original.txt", "10");
						
						::HpRegenYammy.hpregen_pill_maxtick = 4;
						StringToFile("hpregen_hextomax/hpregen_pill_maxtick.txt", "4");
					
						::HpRegenYammy.hpregen_adrenaline_enable = 1;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_enable.txt", "1");
						
						::HpRegenYammy.hpregen_adrenaline_type = 0;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_type.txt", "0");
						
						::HpRegenYammy.hpregen_adrenaline_threshold = 100;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_threshold.txt", "100");
						
						::HpRegenYammy.hpregen_adrenaline_value = 5;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_value.txt", "5");
						
						::HpRegenYammy.hpregen_adrenaline_interval = 1;
						::HpRegenYammy.hpregen_adrenaline_interval_float = 1.0;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_interval.txt", "1");
						
						::HpRegenYammy.hpregen_adrenaline_onsi = 1;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_onsi.txt", "1");
						
						::HpRegenYammy.hpregen_adrenaline_onfire = 1;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_onfire.txt", "1");
						
						::HpRegenYammy.hpregen_adrenaline_hurttime_enable = 0;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_hurttime_enable.txt", "0");
						
						::HpRegenYammy.hpregen_adrenaline_value_original = 5;
						// KIRIN NO-CVAR: Convars.SetValue("adrenaline_health_buffer", 5);
						StringToFile("hpregen_hextomax/hpregen_adrenaline_value_original.txt", "5");
						
						::HpRegenYammy.hpregen_adrenaline_maxtick = 4;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_maxtick.txt", "4");
						
						ClientPrint(Sayer,3,format("Preset 2(No HP regen, delayed healing for pain pills and adrenaline) was applied"));
						return;	
					}
				}
				
				case "!hpregen_preset_3":
				{
					if(!(0 in LastArgs))
					{
						::HpRegenYammy.hpregen_enable = 1;
						StringToFile("hpregen_hextomax/hpregen_enable.txt", "1");
						
						::HpRegenYammy.hpregen_threshold = 2;
						StringToFile("hpregen_hextomax/hpregen_threshold.txt", "2");
						
						::HpRegenYammy.hpregen_threshold_blackandwhite = 2;
						StringToFile("hpregen_hextomax/hpregen_threshold_blackandwhite.txt", "2");
						
						::HpRegenYammy.hpregen_enable_blackandwhite = 1;
						StringToFile("hpregen_hextomax/hpregen_enable_blackandwhite.txt", "1");
						
						::HpRegenYammy.hpregen_interval = 3;
						::HpRegenYammy.hpregen_interval_float = 3.0;
						StringToFile("hpregen_hextomax/hpregen_interval.txt", "3");
						
						::HpRegenYammy.hpregen_interval_blackandwhite = 3;
						::HpRegenYammy.hpregen_interval_blackandwhite_float = 3.0;
						StringToFile("hpregen_hextomax/hpregen_interval_blackandwhite.txt", "3");
						
						::HpRegenYammy.hpregen_value = 1;
						StringToFile("hpregen_hextomax/hpregen_value.txt", "1");
						
						::HpRegenYammy.hpregen_value_blackandwhite = 1;
						StringToFile("hpregen_hextomax/hpregen_value_blackandwhite.txt", "1");
						
						::HpRegenYammy.hpregen_enable_onfire = 0;
						StringToFile("hpregen_hextomax/hpregen_enable_onfire.txt", "0");
						
						::HpRegenYammy.hpregen_enable_onvomit = 1;
						StringToFile("hpregen_hextomax/hpregen_enable_onvomit.txt", "1");
						
						::HpRegenYammy.hpregen_enable_onsi = 0;
						StringToFile("hpregen_hextomax/hpregen_enable_onsi.txt", "0");
						
						::HpRegenYammy.hpregen_enable_onlystop = 0;
						StringToFile("hpregen_hextomax/hpregen_enable_onlystop.txt", "0");
						
						::HpRegenYammy.hpregen_enable_onlystop_blackandwhite = 0;
						StringToFile("hpregen_hextomax/hpregen_enable_onlystop_blackandwhite.txt", "0");
						
						::HpRegenYammy.hpregen_hurttime = 5;
						::HpRegenYammy.hpregen_hurttime_float = 5.0;
						StringToFile("hpregen_hextomax/hpregen_hurttime.txt", "5");
						
						::HpRegenYammy.hpregen_hurttime_blackandwhite = 5;
						::HpRegenYammy.hpregen_hurttime_blackandwhite_float = 5.0;
						StringToFile("hpregen_hextomax/hpregen_hurttime_blackandwhite.txt", "5");
						
						::HpRegenYammy.hpregen_type = 1;
						StringToFile("hpregen_hextomax/hpregen_type.txt", "1");
						
						::HpRegenYammy.hpregen_type_blackandwhite = 1;
						StringToFile("hpregen_hextomax/hpregen_type_blackandwhite.txt", "1");
					
						::HpRegenYammy.hpregen_pill_enable = 0;
						StringToFile("hpregen_hextomax/hpregen_pill_enable.txt", "0");
					
						::HpRegenYammy.hpregen_adrenaline_enable = 0;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_enable.txt", "0");

						ClientPrint(Sayer,3,format("Preset 3(No HP regen, only to prevent very slow move when HP is 1) was applied"));
						return;						
					}
				}
				
				case "!hpregen_preset_4":
				{
					if(!(0 in LastArgs))
					{
						::HpRegenYammy.hpregen_enable = 1;
						StringToFile("hpregen_hextomax/hpregen_enable.txt", "1");
						
						::HpRegenYammy.hpregen_threshold = 100;
						StringToFile("hpregen_hextomax/hpregen_threshold.txt", "100");
						
						::HpRegenYammy.hpregen_threshold_blackandwhite = 100;
						StringToFile("hpregen_hextomax/hpregen_threshold_blackandwhite.txt", "100");
						
						::HpRegenYammy.hpregen_enable_blackandwhite = 1;
						StringToFile("hpregen_hextomax/hpregen_enable_blackandwhite.txt", "1");
						
						::HpRegenYammy.hpregen_interval = 4;
						::HpRegenYammy.hpregen_interval_float = 4.0;
						StringToFile("hpregen_hextomax/hpregen_interval.txt", "4");
						
						::HpRegenYammy.hpregen_interval_blackandwhite = 4;
						::HpRegenYammy.hpregen_interval_blackandwhite_float = 4.0;
						StringToFile("hpregen_hextomax/hpregen_interval_blackandwhite.txt", "4");
						
						::HpRegenYammy.hpregen_value = 5;
						StringToFile("hpregen_hextomax/hpregen_value.txt", "5");
						
						::HpRegenYammy.hpregen_value_blackandwhite = 5;
						StringToFile("hpregen_hextomax/hpregen_value_blackandwhite.txt", "5");
						
						::HpRegenYammy.hpregen_enable_onfire = 0;
						StringToFile("hpregen_hextomax/hpregen_enable_onfire.txt", "0");
						
						::HpRegenYammy.hpregen_enable_onvomit = 1;
						StringToFile("hpregen_hextomax/hpregen_enable_onvomit.txt", "1");
						
						::HpRegenYammy.hpregen_enable_onsi = 0;
						StringToFile("hpregen_hextomax/hpregen_enable_onsi.txt", "0");
						
						::HpRegenYammy.hpregen_enable_onlystop = 2;
						StringToFile("hpregen_hextomax/hpregen_enable_onlystop.txt", "2");
						
						::HpRegenYammy.hpregen_enable_onlystop_blackandwhite = 2;
						StringToFile("hpregen_hextomax/hpregen_enable_onlystop_blackandwhite.txt", "2");
						
						::HpRegenYammy.hpregen_hurttime = 4;
						::HpRegenYammy.hpregen_hurttime_float = 4.0;
						StringToFile("hpregen_hextomax/hpregen_hurttime.txt", "4");
						
						::HpRegenYammy.hpregen_hurttime_blackandwhite = 4;
						::HpRegenYammy.hpregen_hurttime_blackandwhite_float = 4.0;
						StringToFile("hpregen_hextomax/hpregen_hurttime_blackandwhite.txt", "4");
						
						::HpRegenYammy.hpregen_type = 1;
						StringToFile("hpregen_hextomax/hpregen_type.txt", "1");

						::HpRegenYammy.hpregen_type_blackandwhite = 1;
						StringToFile("hpregen_hextomax/hpregen_type_blackandwhite.txt", "1");
					
						::HpRegenYammy.hpregen_pill_enable = 0;
						StringToFile("hpregen_hextomax/hpregen_pill_enable.txt", "0");
					
						::HpRegenYammy.hpregen_adrenaline_enable = 0;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_enable.txt", "0");

						ClientPrint(Sayer,3,format("Preset 4(Slow HP regen when don't move) was applied"));
						return;								
					}
				}

				case "!hpregen_preset_5":
				{
					if(!(0 in LastArgs))
					{
						::HpRegenYammy.hpregen_enable = 1;
						StringToFile("hpregen_hextomax/hpregen_enable.txt", "1");
						
						::HpRegenYammy.hpregen_threshold = 100;
						StringToFile("hpregen_hextomax/hpregen_threshold.txt", "100");
						
						::HpRegenYammy.hpregen_threshold_blackandwhite = 100;
						StringToFile("hpregen_hextomax/hpregen_threshold_blackandwhite.txt", "100");
						
						::HpRegenYammy.hpregen_enable_blackandwhite = 1;
						StringToFile("hpregen_hextomax/hpregen_enable_blackandwhite.txt", "1");
						
						::HpRegenYammy.hpregen_interval = 1;
						::HpRegenYammy.hpregen_interval_float = 1.0;
						StringToFile("hpregen_hextomax/hpregen_interval.txt", "1");
						
						::HpRegenYammy.hpregen_interval_blackandwhite = 1;
						::HpRegenYammy.hpregen_interval_blackandwhite_float = 1.0;
						StringToFile("hpregen_hextomax/hpregen_interval_blackandwhite.txt", "1");
						
						::HpRegenYammy.hpregen_value = 100;
						StringToFile("hpregen_hextomax/hpregen_value.txt", "100");
						
						::HpRegenYammy.hpregen_value_blackandwhite = 100;
						StringToFile("hpregen_hextomax/hpregen_value_blackandwhite.txt", "100");
						
						::HpRegenYammy.hpregen_enable_onfire = 1;
						StringToFile("hpregen_hextomax/hpregen_enable_onfire.txt", "1");
						
						::HpRegenYammy.hpregen_enable_onvomit = 1;
						StringToFile("hpregen_hextomax/hpregen_enable_onvomit.txt", "1");
						
						::HpRegenYammy.hpregen_enable_onsi = 1;
						StringToFile("hpregen_hextomax/hpregen_enable_onsi.txt", "1");
						
						::HpRegenYammy.hpregen_enable_onlystop = 0;
						StringToFile("hpregen_hextomax/hpregen_enable_onlystop.txt", "0");
						
						::HpRegenYammy.hpregen_enable_onlystop_blackandwhite = 0;
						StringToFile("hpregen_hextomax/hpregen_enable_onlystop_blackandwhite.txt", "0");
						
						::HpRegenYammy.hpregen_hurttime = 0;
						::HpRegenYammy.hpregen_hurttime_float = 0.0;
						StringToFile("hpregen_hextomax/hpregen_hurttime.txt", "0");
						
						::HpRegenYammy.hpregen_hurttime_blackandwhite = 0;
						::HpRegenYammy.hpregen_hurttime_blackandwhite_float = 0.0;
						StringToFile("hpregen_hextomax/hpregen_hurttime_blackandwhite.txt", "0");
						
						::HpRegenYammy.hpregen_type = 1;
						StringToFile("hpregen_hextomax/hpregen_type.txt", "1");
						
						::HpRegenYammy.hpregen_type_blackandwhite = 1;
						StringToFile("hpregen_hextomax/hpregen_type_blackandwhite.txt", "1");
					
						::HpRegenYammy.hpregen_pill_enable = 0;
						StringToFile("hpregen_hextomax/hpregen_pill_enable.txt", "0");
				
						::HpRegenYammy.hpregen_adrenaline_enable = 0;
						StringToFile("hpregen_hextomax/hpregen_adrenaline_enable.txt", "0");
						
						ClientPrint(Sayer,3,format("Preset 5(Good thing I'm indestructible) was applied"));
						return;	
					}
				}	
			}
		}
	}
	
	function OnGameEvent_round_start_post_nav(params)
	{
	
		local hpregen_enable_temp = FileToString("hpregen_hextomax/hpregen_enable.txt");
		if(hpregen_enable_temp != null)
		{
			local hpregen_enable_temp_int = hpregen_enable_temp.tointeger();
			if(hpregen_enable_temp_int == 1 || hpregen_enable_temp_int == 0)
			{
				::HpRegenYammy.hpregen_enable = hpregen_enable_temp_int;
			}
		}
		

		local hpregen_threshold_temp = FileToString("hpregen_hextomax/hpregen_threshold.txt");
		if(hpregen_threshold_temp != null)
		{
			local hpregen_threshold_temp_int = hpregen_threshold_temp.tointeger();
			if(hpregen_threshold_temp_int >= 1 && hpregen_threshold_temp_int <= 100)
			{
				::HpRegenYammy.hpregen_threshold = hpregen_threshold_temp_int;
			}
		}


		local hpregen_threshold_blackandwhite_temp = FileToString("hpregen_hextomax/hpregen_threshold_blackandwhite.txt");
		if(hpregen_threshold_blackandwhite_temp != null)
		{
			local hpregen_threshold_blackandwhite_temp_int = hpregen_threshold_blackandwhite_temp.tointeger();
			if(hpregen_threshold_blackandwhite_temp_int >= 1 && hpregen_threshold_blackandwhite_temp_int <= 100)
			{
				::HpRegenYammy.hpregen_threshold_blackandwhite = hpregen_threshold_blackandwhite_temp_int;
			}
		}


		local hpregen_enable_blackandwhite_temp = FileToString("hpregen_hextomax/hpregen_enable_blackandwhite.txt");
		if(hpregen_enable_blackandwhite_temp != null)
		{
			local hpregen_enable_blackandwhite_temp_int = hpregen_enable_blackandwhite_temp.tointeger();
			if(hpregen_enable_blackandwhite_temp_int == 1 || hpregen_enable_blackandwhite_temp_int == 0)
			{
				::HpRegenYammy.hpregen_enable_blackandwhite = hpregen_enable_blackandwhite_temp_int;
			}
		}
		
		
		local hpregen_interval_temp = FileToString("hpregen_hextomax/hpregen_interval.txt");
		if(hpregen_interval_temp != null)
		{
			local hpregen_interval_temp_int = hpregen_interval_temp.tointeger();
			if(hpregen_interval_temp_int >= 1 && hpregen_interval_temp_int <= 1000)
			{
				::HpRegenYammy.hpregen_interval = hpregen_interval_temp_int;
				::HpRegenYammy.hpregen_interval_float = ::HpRegenYammy.hpregen_interval.tofloat();
			}
		}
			
		
		local hpregen_interval_blackandwhite_temp = FileToString("hpregen_hextomax/hpregen_interval_blackandwhite.txt");
		if(hpregen_interval_blackandwhite_temp != null)
		{
			local hpregen_interval_blackandwhite_temp_int = hpregen_interval_blackandwhite_temp.tointeger();
			if(hpregen_interval_blackandwhite_temp_int >= 1 && hpregen_interval_blackandwhite_temp_int <= 1000)
			{
				::HpRegenYammy.hpregen_interval_blackandwhite = hpregen_interval_blackandwhite_temp_int;
				::HpRegenYammy.hpregen_interval_blackandwhite_float = ::HpRegenYammy.hpregen_interval_blackandwhite.tofloat();
			}
		}
		
		
		local hpregen_value_temp = FileToString("hpregen_hextomax/hpregen_value.txt");
		if(hpregen_value_temp != null)
		{
			local hpregen_value_temp_int = hpregen_value_temp.tointeger();
			if(hpregen_value_temp_int >= 0 && hpregen_value_temp_int <= 100)
			{
				::HpRegenYammy.hpregen_value = hpregen_value_temp_int;
			}
		}

		
		local hpregen_value_blackandwhite_temp = FileToString("hpregen_hextomax/hpregen_value_blackandwhite.txt");
		if(hpregen_value_blackandwhite_temp != null)
		{
			local hpregen_value_blackandwhite_temp_int = hpregen_value_blackandwhite_temp.tointeger();
			if(hpregen_value_blackandwhite_temp_int >= 0 && hpregen_value_blackandwhite_temp_int <= 100)
			{
				::HpRegenYammy.hpregen_value_blackandwhite = hpregen_value_blackandwhite_temp_int;
			}
		}
		
		
		local hpregen_enable_onfire_temp = FileToString("hpregen_hextomax/hpregen_enable_onfire.txt");
		if(hpregen_enable_onfire_temp != null)
		{
			local hpregen_enable_onfire_temp_int = hpregen_enable_onfire_temp.tointeger();
			if(hpregen_enable_onfire_temp_int == 1 || hpregen_enable_onfire_temp_int == 0)
			{
				::HpRegenYammy.hpregen_enable_onfire = hpregen_enable_onfire_temp_int;
			}
		}
		
		
		local hpregen_enable_onvomit_temp = FileToString("hpregen_hextomax/hpregen_enable_onvomit.txt");
		if(hpregen_enable_onvomit_temp != null)
		{
			local hpregen_enable_onvomit_temp_int = hpregen_enable_onvomit_temp.tointeger();
			if(hpregen_enable_onvomit_temp_int == 1 || hpregen_enable_onvomit_temp_int == 0)
			{
				::HpRegenYammy.hpregen_enable_onvomit = hpregen_enable_onvomit_temp_int;
			}
		}
		
		
		local hpregen_enable_onsi_temp = FileToString("hpregen_hextomax/hpregen_enable_onsi.txt");
		if(hpregen_enable_onsi_temp != null)
		{
			local hpregen_enable_onsi_temp_int = hpregen_enable_onsi_temp.tointeger();
			if(hpregen_enable_onsi_temp_int == 1 || hpregen_enable_onsi_temp_int == 0)
			{
				::HpRegenYammy.hpregen_enable_onsi = hpregen_enable_onsi_temp_int;
			}
		}
		
		local hpregen_enable_onlystop_temp = FileToString("hpregen_hextomax/hpregen_enable_onlystop.txt");
		if(hpregen_enable_onlystop_temp != null)
		{
			local hpregen_enable_onlystop_temp_int = hpregen_enable_onlystop_temp.tointeger();
			if(hpregen_enable_onlystop_temp_int == 2 || hpregen_enable_onlystop_temp_int == 1 || hpregen_enable_onlystop_temp_int == 0)
			{
				::HpRegenYammy.hpregen_enable_onlystop = hpregen_enable_onlystop_temp_int;
			}
		}
		
		local hpregen_enable_onlystop_blackandwhite_temp = FileToString("hpregen_hextomax/hpregen_enable_onlystop_blackandwhite.txt");
		if(hpregen_enable_onlystop_blackandwhite_temp != null)
		{
			local hpregen_enable_onlystop_blackandwhite_temp_int = hpregen_enable_onlystop_blackandwhite_temp.tointeger();
			if(hpregen_enable_onlystop_blackandwhite_temp_int == 2 || hpregen_enable_onlystop_blackandwhite_temp_int == 1 || hpregen_enable_onlystop_blackandwhite_temp_int == 0)
			{
				::HpRegenYammy.hpregen_enable_onlystop_blackandwhite = hpregen_enable_onlystop_blackandwhite_temp_int;
			}
		}
		
		local hpregen_hurttime_temp = FileToString("hpregen_hextomax/hpregen_hurttime.txt");
		if(hpregen_hurttime_temp != null)
		{
			local hpregen_hurttime_temp_int = hpregen_hurttime_temp.tointeger();
			if(hpregen_hurttime_temp_int >= 0 && hpregen_hurttime_temp_int <= 60)
			{
				::HpRegenYammy.hpregen_hurttime = hpregen_hurttime_temp_int;
				::HpRegenYammy.hpregen_hurttime_float = ::HpRegenYammy.hpregen_hurttime.tofloat();
			}
		}
		
		local hpregen_hurttime_blackandwhite_temp = FileToString("hpregen_hextomax/hpregen_hurttime_blackandwhite.txt");
		if(hpregen_hurttime_blackandwhite_temp != null)
		{
			local hpregen_hurttime_blackandwhite_temp_int = hpregen_hurttime_blackandwhite_temp.tointeger();
			if(hpregen_hurttime_blackandwhite_temp_int >= 0 && hpregen_hurttime_blackandwhite_temp_int <= 60)
			{
				::HpRegenYammy.hpregen_hurttime_blackandwhite = hpregen_hurttime_blackandwhite_temp_int;
				::HpRegenYammy.hpregen_hurttime_blackandwhite_float = ::HpRegenYammy.hpregen_hurttime_blackandwhite.tofloat();
			}
		}
		
		local hpregen_type_temp = FileToString("hpregen_hextomax/hpregen_type.txt");
		if(hpregen_type_temp != null)
		{
			local hpregen_type_temp_int = hpregen_type_temp.tointeger();
			if(hpregen_type_temp_int == 1 || hpregen_type_temp_int == 0)
			{
				::HpRegenYammy.hpregen_type = hpregen_type_temp_int;
			}
		}
		
		local hpregen_type_blackandwhite_temp = FileToString("hpregen_hextomax/hpregen_type_blackandwhite.txt");
		if(hpregen_type_blackandwhite_temp != null)
		{
			local hpregen_type_blackandwhite_temp_int = hpregen_type_blackandwhite_temp.tointeger();
			if(hpregen_type_blackandwhite_temp_int == 1 || hpregen_type_blackandwhite_temp_int == 0)
			{
				::HpRegenYammy.hpregen_type_blackandwhite = hpregen_type_blackandwhite_temp_int;
			}
		}
		
		local hpregen_pill_value_original_temp = FileToString("hpregen_hextomax/hpregen_pill_value_original.txt");
		if(hpregen_pill_value_original_temp != null)
		{
			local hpregen_pill_value_original_temp_int = hpregen_pill_value_original_temp.tointeger();
			if(hpregen_pill_value_original_temp_int >= 0 && hpregen_pill_value_original_temp_int <= 100)
			{
				::HpRegenYammy.hpregen_pill_value_original = hpregen_pill_value_original_temp_int;
				// KIRIN NO-CVAR: Convars.SetValue("pain_pills_health_value", hpregen_pill_value_original_temp_int);
			}
		}
		
		local hpregen_pill_enable_temp = FileToString("hpregen_hextomax/hpregen_pill_enable.txt");
		if(hpregen_pill_enable_temp != null)
		{
			local hpregen_pill_enable_temp_int = hpregen_pill_enable_temp.tointeger();
			if(hpregen_pill_enable_temp_int == 1 || hpregen_pill_enable_temp_int == 0)
			{
				::HpRegenYammy.hpregen_pill_enable = hpregen_pill_enable_temp_int;
			}
		}
		
		local hpregen_pill_type_temp = FileToString("hpregen_hextomax/hpregen_pill_type.txt");
		if(hpregen_pill_type_temp != null)
		{
			local hpregen_pill_type_temp_int = hpregen_pill_type_temp.tointeger();
			if(hpregen_pill_type_temp_int == 1 || hpregen_pill_type_temp_int == 0)
			{
				::HpRegenYammy.hpregen_pill_type = hpregen_pill_type_temp_int;
			}
		}
		
		local hpregen_pill_threshold_temp = FileToString("hpregen_hextomax/hpregen_pill_threshold.txt");
		if(hpregen_pill_threshold_temp != null)
		{
			local hpregen_pill_threshold_temp_int = hpregen_pill_threshold_temp.tointeger();
			if(hpregen_pill_threshold_temp_int >= 1 && hpregen_pill_threshold_temp_int <= 100)
			{
				::HpRegenYammy.hpregen_pill_threshold = hpregen_pill_threshold_temp_int;
			}
		}
		
		local hpregen_pill_value_temp = FileToString("hpregen_hextomax/hpregen_pill_value.txt");
		if(hpregen_pill_value_temp != null)
		{
			local hpregen_pill_value_temp_int = hpregen_pill_value_temp.tointeger();
			if(hpregen_pill_value_temp_int >= 0 && hpregen_pill_value_temp_int <= 100)
			{
				::HpRegenYammy.hpregen_pill_value = hpregen_pill_value_temp_int;
			}
		}
		
		local hpregen_pill_interval_temp = FileToString("hpregen_hextomax/hpregen_pill_interval.txt");
		if(hpregen_pill_interval_temp != null)
		{
			local hpregen_pill_interval_temp_int = hpregen_pill_interval_temp.tointeger();
			if(hpregen_pill_interval_temp_int >= 1 && hpregen_pill_interval_temp_int <= 10)
			{
				::HpRegenYammy.hpregen_pill_interval = hpregen_pill_interval_temp_int;
				::HpRegenYammy.hpregen_pill_interval_float = ::HpRegenYammy.hpregen_pill_interval.tofloat();
			}
		}
		
		local hpregen_pill_onsi_temp = FileToString("hpregen_hextomax/hpregen_pill_onsi.txt");
		if(hpregen_pill_onsi_temp != null)
		{
			local hpregen_pill_onsi_temp_int = hpregen_pill_onsi_temp.tointeger();
			if(hpregen_pill_onsi_temp_int == 1 || hpregen_pill_onsi_temp_int == 0)
			{
				::HpRegenYammy.hpregen_pill_onsi = hpregen_pill_onsi_temp_int;
			}
		}
		
		local hpregen_pill_onfire_temp = FileToString("hpregen_hextomax/hpregen_pill_onfire.txt");
		if(hpregen_pill_onfire_temp != null)
		{
			local hpregen_pill_onfire_temp_int = hpregen_pill_onfire_temp.tointeger();
			if(hpregen_pill_onfire_temp_int == 1 || hpregen_pill_onfire_temp_int == 0)
			{
				::HpRegenYammy.hpregen_pill_onfire = hpregen_pill_onfire_temp_int;
			}
		}
		
		local hpregen_pill_hurttime_enable_temp = FileToString("hpregen_hextomax/hpregen_pill_hurttime_enable.txt");
		if(hpregen_pill_hurttime_enable_temp != null)
		{
			local hpregen_pill_hurttime_enable_temp_int = hpregen_pill_hurttime_enable_temp.tointeger();
			if(hpregen_pill_hurttime_enable_temp_int == 2 || hpregen_pill_hurttime_enable_temp_int == 1 || hpregen_pill_hurttime_enable_temp_int == 0)
			{
				::HpRegenYammy.hpregen_pill_hurttime_enable = hpregen_pill_hurttime_enable_temp_int;
			}
		}
		
		local hpregen_pill_maxtick_temp = FileToString("hpregen_hextomax/hpregen_pill_maxtick.txt");
		if(hpregen_pill_maxtick_temp != null)
		{
			local hpregen_pill_maxtick_temp_int = hpregen_pill_maxtick_temp.tointeger();
			if(hpregen_pill_maxtick_temp_int >= 1 && hpregen_pill_maxtick_temp_int <= 10)
			{
				::HpRegenYammy.hpregen_pill_maxtick = hpregen_pill_maxtick_temp_int;
			}
		}
		
		local hpregen_adrenaline_value_original_temp = FileToString("hpregen_hextomax/hpregen_adrenaline_value_original.txt");
		if(hpregen_adrenaline_value_original_temp != null)
		{
			local hpregen_adrenaline_value_original_temp_int = hpregen_adrenaline_value_original_temp.tointeger();
			if(hpregen_adrenaline_value_original_temp_int >= 0 && hpregen_adrenaline_value_original_temp_int <= 100)
			{
				::HpRegenYammy.hpregen_adrenaline_value_original = hpregen_adrenaline_value_original_temp_int;
				// KIRIN NO-CVAR: Convars.SetValue("adrenaline_health_buffer", hpregen_adrenaline_value_original_temp_int);
			}
		}
		
		local hpregen_adrenaline_enable_temp = FileToString("hpregen_hextomax/hpregen_adrenaline_enable.txt");
		if(hpregen_adrenaline_enable_temp != null)
		{
			local hpregen_adrenaline_enable_temp_int = hpregen_adrenaline_enable_temp.tointeger();
			if(hpregen_adrenaline_enable_temp_int == 1 || hpregen_adrenaline_enable_temp_int == 0)
			{
				::HpRegenYammy.hpregen_adrenaline_enable = hpregen_adrenaline_enable_temp_int;
			}
		}
		
		local hpregen_adrenaline_type_temp = FileToString("hpregen_hextomax/hpregen_adrenaline_type.txt");
		if(hpregen_adrenaline_type_temp != null)
		{
			local hpregen_adrenaline_type_temp_int = hpregen_adrenaline_type_temp.tointeger();
			if(hpregen_adrenaline_type_temp_int == 1 || hpregen_adrenaline_type_temp_int == 0)
			{
				::HpRegenYammy.hpregen_adrenaline_type = hpregen_adrenaline_type_temp_int;
			}
		}
		
		local hpregen_adrenaline_threshold_temp = FileToString("hpregen_hextomax/hpregen_adrenaline_threshold.txt");
		if(hpregen_adrenaline_threshold_temp != null)
		{
			local hpregen_adrenaline_threshold_temp_int = hpregen_adrenaline_threshold_temp.tointeger();
			if(hpregen_adrenaline_threshold_temp_int >= 1 && hpregen_adrenaline_threshold_temp_int <= 100)
			{
				::HpRegenYammy.hpregen_adrenaline_threshold = hpregen_adrenaline_threshold_temp_int;
			}
		}
		
		local hpregen_adrenaline_value_temp = FileToString("hpregen_hextomax/hpregen_adrenaline_value.txt");
		if(hpregen_adrenaline_value_temp != null)
		{
			local hpregen_adrenaline_value_temp_int = hpregen_adrenaline_value_temp.tointeger();
			if(hpregen_adrenaline_value_temp_int >= 0 && hpregen_adrenaline_value_temp_int <= 100)
			{
				::HpRegenYammy.hpregen_adrenaline_value = hpregen_adrenaline_value_temp_int;
			}
		}
		
		local hpregen_adrenaline_interval_temp = FileToString("hpregen_hextomax/hpregen_adrenaline_interval.txt");
		if(hpregen_adrenaline_interval_temp != null)
		{
			local hpregen_adrenaline_interval_temp_int = hpregen_adrenaline_interval_temp.tointeger();
			if(hpregen_adrenaline_interval_temp_int >= 1 && hpregen_adrenaline_interval_temp_int <= 10)
			{
				::HpRegenYammy.hpregen_adrenaline_interval = hpregen_adrenaline_interval_temp_int;
				::HpRegenYammy.hpregen_adrenaline_interval_float = ::HpRegenYammy.hpregen_adrenaline_interval.tofloat();
			}
		}
		
		local hpregen_adrenaline_onsi_temp = FileToString("hpregen_hextomax/hpregen_adrenaline_onsi.txt");
		if(hpregen_adrenaline_onsi_temp != null)
		{
			local hpregen_adrenaline_onsi_temp_int = hpregen_adrenaline_onsi_temp.tointeger();
			if(hpregen_adrenaline_onsi_temp_int == 1 || hpregen_adrenaline_onsi_temp_int == 0)
			{
				::HpRegenYammy.hpregen_adrenaline_onsi = hpregen_adrenaline_onsi_temp_int;
			}
		}
		
		local hpregen_adrenaline_onfire_temp = FileToString("hpregen_hextomax/hpregen_adrenaline_onfire.txt");
		if(hpregen_adrenaline_onfire_temp != null)
		{
			local hpregen_adrenaline_onfire_temp_int = hpregen_adrenaline_onfire_temp.tointeger();
			if(hpregen_adrenaline_onfire_temp_int == 1 || hpregen_adrenaline_onfire_temp_int == 0)
			{
				::HpRegenYammy.hpregen_adrenaline_onfire = hpregen_adrenaline_onfire_temp_int;
			}
		}
		
		local hpregen_adrenaline_hurttime_enable_temp = FileToString("hpregen_hextomax/hpregen_adrenaline_hurttime_enable.txt");
		if(hpregen_adrenaline_hurttime_enable_temp != null)
		{
			local hpregen_adrenaline_hurttime_enable_temp_int = hpregen_adrenaline_hurttime_enable_temp.tointeger();
			if(hpregen_adrenaline_hurttime_enable_temp_int == 2 || hpregen_adrenaline_hurttime_enable_temp_int == 1 || hpregen_adrenaline_hurttime_enable_temp_int == 0)
			{
				::HpRegenYammy.hpregen_adrenaline_hurttime_enable = hpregen_adrenaline_hurttime_enable_temp_int;
			}
		}
		
		local hpregen_adrenaline_maxtick_temp = FileToString("hpregen_hextomax/hpregen_adrenaline_maxtick.txt");
		if(hpregen_adrenaline_maxtick_temp != null)
		{
			local hpregen_adrenaline_maxtick_temp_int = hpregen_adrenaline_maxtick_temp.tointeger();
			if(hpregen_adrenaline_maxtick_temp_int >= 1 && hpregen_adrenaline_maxtick_temp_int <= 10)
			{
				::HpRegenYammy.hpregen_adrenaline_maxtick = hpregen_adrenaline_maxtick_temp_int;
			}
		}
		
		::HitCheckSur.IsNickHit = 0;
		::HitCheckSur.IsCoachHit = 0;
		::HitCheckSur.IsRochelleHit = 0;
		::HitCheckSur.IsEllisHit = 0;
		::HitCheckSur.IsBillHit = 0;
		::HitCheckSur.IsZoeyHit = 0;
		::HitCheckSur.IsLouisHit = 0;
		::HitCheckSur.IsFrancisHit = 0;
		
		::HitCheckSur.IsNickPillused = 0;
		::HitCheckSur.IsCoachPillused = 0;
		::HitCheckSur.IsRochellePillused = 0;
		::HitCheckSur.IsEllisPillused = 0;
		::HitCheckSur.IsBillPillused = 0;
		::HitCheckSur.IsZoeyPillused = 0;
		::HitCheckSur.IsLouisPillused = 0;
		::HitCheckSur.IsFrancisPillused = 0;
		
		::HitCheckSur.IsNickAdrenalineused = 0;
		::HitCheckSur.IsCoachAdrenalineused = 0;
		::HitCheckSur.IsRochelleAdrenalineused = 0;
		::HitCheckSur.IsEllisAdrenalineused = 0;
		::HitCheckSur.IsBillAdrenalineused = 0;
		::HitCheckSur.IsZoeyAdrenalineused = 0;
		::HitCheckSur.IsLouisAdrenalineused = 0;
		::HitCheckSur.IsFrancisAdrenalineused = 0;
		
		if(Entities.FindByName(null, "pill_Nick"))
		{
			Entities.FindByName(null, "pill_Nick").Kill();
		}
		if(Entities.FindByName(null, "pill_Coach"))
		{
			Entities.FindByName(null, "pill_Coach").Kill();
		}
		if(Entities.FindByName(null, "pill_Rochelle"))
		{
			Entities.FindByName(null, "pill_Rochelle").Kill();
		}
		if(Entities.FindByName(null, "pill_Ellis"))
		{
			Entities.FindByName(null, "pill_Ellis").Kill();
		}
		
		if(Entities.FindByName(null, "pill_Bill"))
		{
			Entities.FindByName(null, "pill_Bill").Kill();
		}
		if(Entities.FindByName(null, "pill_Zoey"))
		{
			Entities.FindByName(null, "pill_Zoey").Kill();
		}
		if(Entities.FindByName(null, "pill_Francis"))
		{
			Entities.FindByName(null, "pill_Francis").Kill();
		}
		if(Entities.FindByName(null, "pill_Louis"))
		{
			Entities.FindByName(null, "pill_Louis").Kill();
		}
		
		if(Entities.FindByName(null, "adrenaline_Nick"))
		{
			Entities.FindByName(null, "adrenaline_Nick").Kill();
		}
		if(Entities.FindByName(null, "adrenaline_Coach"))
		{
			Entities.FindByName(null, "adrenaline_Coach").Kill();
		}
		if(Entities.FindByName(null, "adrenaline_Rochelle"))
		{
			Entities.FindByName(null, "adrenaline_Rochelle").Kill();
		}
		if(Entities.FindByName(null, "adrenaline_Ellis"))
		{
			Entities.FindByName(null, "adrenaline_Ellis").Kill();
		}
		
		if(Entities.FindByName(null, "adrenaline_Bill"))
		{
			Entities.FindByName(null, "adrenaline_Bill").Kill();
		}
		if(Entities.FindByName(null, "adrenaline_Zoey"))
		{
			Entities.FindByName(null, "adrenaline_Zoey").Kill();
		}
		if(Entities.FindByName(null, "adrenaline_Francis"))
		{
			Entities.FindByName(null, "adrenaline_Francis").Kill();
		}
		if(Entities.FindByName(null, "adrenaline_Louis"))
		{
			Entities.FindByName(null, "adrenaline_Louis").Kill();
		}
	}

	function OnGameEvent_map_transition(params)
	{
		::HitCheckSur.IsNickHit = 0;
		::HitCheckSur.IsCoachHit = 0;
		::HitCheckSur.IsRochelleHit = 0;
		::HitCheckSur.IsEllisHit = 0;
		::HitCheckSur.IsBillHit = 0;
		::HitCheckSur.IsZoeyHit = 0;
		::HitCheckSur.IsLouisHit = 0;
		::HitCheckSur.IsFrancisHit = 0;
		
		if(::HpRegenYammy.hpregen_pill_enable == 1)
		{
			while(ent = Entities.FindByClassname(ent,"player"))
			{
				if(ent != null && ent.IsValid())
				{
					if(!ent.IsDead() && !ent.IsDying() && ent.IsSurvivor())
					{
						if(!ent.IsIncapacitated() && !ent.IsHangingFromLedge())
						{
							local Chara = ent.GetModelName();
							if(Chara == "models/survivors/survivor_gambler.mdl")
							{
								if(::HitCheckSur.IsNickPillused == 1)
								{
									if(::HitCheckSur.IsNickPill < ::HpRegenYammy.hpregen_pill_maxtick)
									{
										local Pill_Stack = ::HpRegenYammy.hpregen_pill_maxtick - ::HitCheckSur.IsNickPill;
										::HpRegenYam.HealingFunc_MapTransition(ent, Pill_Stack);
									}
									::HitCheckSur.IsNickPillused = 0;
								}
							}
							if(Chara == "models/survivors/survivor_coach.mdl")
							{
								if(::HitCheckSur.IsCoachPillused == 1)
								{
									if(::HitCheckSur.IsCoachPill < ::HpRegenYammy.hpregen_pill_maxtick)
									{
										local Pill_Stack = ::HpRegenYammy.hpregen_pill_maxtick - ::HitCheckSur.IsCoachPill;
										::HpRegenYam.HealingFunc_MapTransition(ent, Pill_Stack);
									}
									::HitCheckSur.IsCoachPillused = 0;
								}
							}
							if(Chara == "models/survivors/survivor_producer.mdl")
							{
								if(::HitCheckSur.IsRochellePillused == 1)
								{
									if(::HitCheckSur.IsRochellePill < ::HpRegenYammy.hpregen_pill_maxtick)
									{
										local Pill_Stack = ::HpRegenYammy.hpregen_pill_maxtick - ::HitCheckSur.IsRochellePill;
										::HpRegenYam.HealingFunc_MapTransition(ent, Pill_Stack);
									}
									::HitCheckSur.IsRochellePillused = 0;
								}
							}
							if(Chara == "models/survivors/survivor_mechanic.mdl")
							{
								if(::HitCheckSur.IsEllisPillused == 1)
								{
									if(::HitCheckSur.IsEllisPill < ::HpRegenYammy.hpregen_pill_maxtick)
									{
										local Pill_Stack = ::HpRegenYammy.hpregen_pill_maxtick - ::HitCheckSur.IsEllisPill;
										::HpRegenYam.HealingFunc_MapTransition(ent, Pill_Stack);
									}
									::HitCheckSur.IsEllisPillused = 0;
								}
							}
						
							if(Chara == "models/survivors/survivor_namvet.mdl")
							{
								if(::HitCheckSur.IsBillPillused == 1)
								{
									if(::HitCheckSur.IsBillPill < ::HpRegenYammy.hpregen_pill_maxtick)
									{
										local Pill_Stack = ::HpRegenYammy.hpregen_pill_maxtick - ::HitCheckSur.IsBillPill;
										::HpRegenYam.HealingFunc_MapTransition(ent, Pill_Stack);
									}
									::HitCheckSur.IsBillPillused = 0;
								}
							}
							if(Chara == "models/survivors/survivor_teenangst.mdl")
							{
								if(::HitCheckSur.IsZoeyPillused == 1)
								{
									if(::HitCheckSur.IsZoeyPill < ::HpRegenYammy.hpregen_pill_maxtick)
									{
										local Pill_Stack = ::HpRegenYammy.hpregen_pill_maxtick - ::HitCheckSur.IsZoeyPill;
										::HpRegenYam.HealingFunc_MapTransition(ent, Pill_Stack);
									}
									::HitCheckSur.IsZoeyPillused = 0;
								}
							}
							if(Chara == "models/survivors/survivor_manager.mdl")
							{
								if(::HitCheckSur.IsLouisPillused == 1)
								{
									if(::HitCheckSur.IsLouisPill < ::HpRegenYammy.hpregen_pill_maxtick)
									{
										local Pill_Stack = ::HpRegenYammy.hpregen_pill_maxtick - ::HitCheckSur.IsLouisPill;
										::HpRegenYam.HealingFunc_MapTransition(ent, Pill_Stack);
									}
									::HitCheckSur.IsLouisPillused = 0;
								}
							}
							if(Chara == "models/survivors/survivor_biker.mdl")
							{
								if(::HitCheckSur.IsFrancisPillused == 1)
								{
									if(::HitCheckSur.IsFrancisPill < ::HpRegenYammy.hpregen_pill_maxtick)
									{
										local Pill_Stack = ::HpRegenYammy.hpregen_pill_maxtick - ::HitCheckSur.IsFrancisPill;
										::HpRegenYam.HealingFunc_MapTransition(ent, Pill_Stack);
									}
									::HitCheckSur.IsFrancisPillused = 0;
								}
							}
						}
					}
				}
			}
		}
		
		if(::HpRegenYammy.hpregen_adrenaline_enable == 1)
		{
			while(ent = Entities.FindByClassname(ent,"player"))
			{
				if(ent != null && ent.IsValid())
				{
					if(!ent.IsDead() && !ent.IsDying() && ent.IsSurvivor())
					{
						if(!ent.IsIncapacitated() && !ent.IsHangingFromLedge())
						{
							local Chara = ent.GetModelName();
							if(Chara == "models/survivors/survivor_gambler.mdl")
							{
								if(::HitCheckSur.IsNickAdrenalineused == 1)
								{
									if(::HitCheckSur.IsNickAdrenaline < ::HpRegenYammy.hpregen_adrenaline_maxtick)
									{
										local Adrenaline_Stack = ::HpRegenYammy.hpregen_adrenaline_maxtick - ::HitCheckSur.IsNickAdrenaline;
										::HpRegenYam.HealingFunc_MapTransition_Adrenaline(ent, Adrenaline_Stack);
									}
									::HitCheckSur.IsNickAdrenalineused = 0;
								}
							}
							if(Chara == "models/survivors/survivor_coach.mdl")
							{
								if(::HitCheckSur.IsCoachAdrenalineused == 1)
								{
									if(::HitCheckSur.IsCoachAdrenaline < ::HpRegenYammy.hpregen_adrenaline_maxtick)
									{
										local Adrenaline_Stack = ::HpRegenYammy.hpregen_adrenaline_maxtick - ::HitCheckSur.IsCoachAdrenaline;
										::HpRegenYam.HealingFunc_MapTransition_Adrenaline(ent, Adrenaline_Stack);
									}
									::HitCheckSur.IsCoachAdrenalineused = 0;
								}
							}
							if(Chara == "models/survivors/survivor_producer.mdl")
							{
								if(::HitCheckSur.IsRochelleAdrenalineused == 1)
								{
									if(::HitCheckSur.IsRochelleAdrenaline < ::HpRegenYammy.hpregen_adrenaline_maxtick)
									{
										local Adrenaline_Stack = ::HpRegenYammy.hpregen_adrenaline_maxtick - ::HitCheckSur.IsRochelleAdrenaline;
										::HpRegenYam.HealingFunc_MapTransition_Adrenaline(ent, Adrenaline_Stack);
									}
									::HitCheckSur.IsRochelleAdrenalineused = 0;
								}
							}
							if(Chara == "models/survivors/survivor_mechanic.mdl")
							{
								if(::HitCheckSur.IsEllisAdrenalineused == 1)
								{
									if(::HitCheckSur.IsEllisAdrenaline < ::HpRegenYammy.hpregen_adrenaline_maxtick)
									{
										local Adrenaline_Stack = ::HpRegenYammy.hpregen_adrenaline_maxtick - ::HitCheckSur.IsEllisAdrenaline;
										::HpRegenYam.HealingFunc_MapTransition_Adrenaline(ent, Adrenaline_Stack);
									}
									::HitCheckSur.IsEllisAdrenalineused = 0;
								}
							}
						
							if(Chara == "models/survivors/survivor_namvet.mdl")
							{
								if(::HitCheckSur.IsBillAdrenalineused == 1)
								{
									if(::HitCheckSur.IsBillAdrenaline < ::HpRegenYammy.hpregen_adrenaline_maxtick)
									{
										local Adrenaline_Stack = ::HpRegenYammy.hpregen_adrenaline_maxtick - ::HitCheckSur.IsBillAdrenaline;
										::HpRegenYam.HealingFunc_MapTransition_Adrenaline(ent, Adrenaline_Stack);
									}
									::HitCheckSur.IsBillAdrenalineused = 0;
								}
							}
							if(Chara == "models/survivors/survivor_teenangst.mdl")
							{
								if(::HitCheckSur.IsZoeyAdrenalineused == 1)
								{
									if(::HitCheckSur.IsZoeyAdrenaline < ::HpRegenYammy.hpregen_adrenaline_maxtick)
									{
										local Adrenaline_Stack = ::HpRegenYammy.hpregen_adrenaline_maxtick - ::HitCheckSur.IsZoeyAdrenaline;
										::HpRegenYam.HealingFunc_MapTransition_Adrenaline(ent, Adrenaline_Stack);
									}
									::HitCheckSur.IsZoeyAdrenalineused = 0;
								}
							}
							if(Chara == "models/survivors/survivor_manager.mdl")
							{
								if(::HitCheckSur.IsLouisAdrenalineused == 1)
								{
									if(::HitCheckSur.IsLouisAdrenaline < ::HpRegenYammy.hpregen_adrenaline_maxtick)
									{
										local Adrenaline_Stack = ::HpRegenYammy.hpregen_adrenaline_maxtick - ::HitCheckSur.IsLouisAdrenaline;
										::HpRegenYam.HealingFunc_MapTransition_Adrenaline(ent, Adrenaline_Stack);
									}
									::HitCheckSur.IsLouisAdrenalineused = 0;
								}
							}
							if(Chara == "models/survivors/survivor_biker.mdl")
							{
								if(::HitCheckSur.IsFrancisAdrenalineused == 1)
								{
									if(::HitCheckSur.IsFrancisAdrenaline < ::HpRegenYammy.hpregen_adrenaline_maxtick)
									{
										local Adrenaline_Stack = ::HpRegenYammy.hpregen_adrenaline_maxtick - ::HitCheckSur.IsFrancisAdrenaline;
										::HpRegenYam.HealingFunc_MapTransition_Adrenaline(ent, Adrenaline_Stack);
									}
									::HitCheckSur.IsFrancisAdrenalineused = 0;
								}
							}
						}
					}
				}
			}
		}
	}
}
__CollectEventCallbacks(::HpRegenYam, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);