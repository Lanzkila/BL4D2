/*  
 * Copyright (c) 2013 LuKeM aka Neil - 119 and Rayman1103
 * 
 * Permission is hereby granted, free of charge, to any person obtaining a copy of this software
 * and associated documentation files (the "Software"), to deal in the Software without
 * restriction, including without limitation the rights to use, copy, modify, merge, publish,
 * distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the
 * Software is furnished to do so, subject to the following conditions:
 * 
 * The above copyright notice and this permission notice shall be included in all copies or
 * substantial portions of the Software.
 * 
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING
 * BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
 * NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM,
 * DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
 * 
 */


/**
* Helper functions that VSLib uses.
*/
::VSLib.Utils <- {};


/**
 * Global constants
 */

// Campaigns to be used with GetCampaign()
getconsttable()["CUSTOM"] <- 0;
getconsttable()["DEAD_CENTER"] <- 1;
getconsttable()["DARK_CARNIVAL"] <- 2;
getconsttable()["SWAMP_FEVER"] <- 3;
getconsttable()["HARD_RAIN"] <- 4;
getconsttable()["THE_PARISH"] <- 5;
getconsttable()["THE_PASSING"] <- 6;
getconsttable()["THE_SACRIFICE"] <- 7;
getconsttable()["NO_MERCY"] <- 8;
getconsttable()["CRASH_COURSE"] <- 9;
getconsttable()["DEATH_TOLL"] <- 10;
getconsttable()["DEAD_AIR"] <- 11;
getconsttable()["BLOOD_HARVEST"] <- 12;
getconsttable()["COLD_STREAM"] <- 13;
getconsttable()["LAST_STAND"] <- 14;

// Stages to be used with GetNextStage() or Utils.TriggerStage().
getconsttable()["STAGE_PANIC"] <- 0;
getconsttable()["STAGE_TANK"] <- 1;
getconsttable()["STAGE_DELAY"] <- 2;
getconsttable()["STAGE_ONSLAUGHT"] <- 3;
getconsttable()["STAGE_SCRIPTED"] <- 3;
getconsttable()["STAGE_CLEAROUT"] <- 4;
getconsttable()["STAGE_SETUP"] <- 5;
getconsttable()["STAGE_UNKNOWN"] <- 6;
getconsttable()["STAGE_ESCAPE"] <- 7;
getconsttable()["STAGE_RESULTS"] <- 8;
getconsttable()["STAGE_NONE"] <- 9;

// Finale types to be used with Utils.GetFinaleType().
getconsttable()["FINALE_STANDARD"] <- 0;
getconsttable()["FINALE_GAUNTLET"] <- 1;
getconsttable()["FINALE_CUSTOM"] <- 2;
getconsttable()["FINALE_SCAVENGE"] <- 4;
::otlrl <- false;
::HasTank <- false;
::EMessage <- ["Hahaha. I kiled my creator!!!", "Don't comeback!!", "Haha... Served you right", "So pity. to be killed by your creation...", "Pathetic!!!", "Hastala Vista..."];
/**
 * Replaces parts of a string with another string,
 *
 * @param string The full string
 * @param original The string to replace
 * @param replacement The string to replace "original" with
 * 
 * @return The modified string
 */
function VSLib::Utils::StringReplace(string, original, replacement)
{
	local expression = regexp(original);
	local result = "";
	local position = 0;

	local captures = expression.capture(string);

	while (captures != null)
	{
		foreach (i, capture in captures)
		{
			result += string.slice(position, capture.begin);
			result += replacement;
			position = capture.end;
		}

		captures = expression.capture(string, position);
	}

	result += string.slice(position);

	return result;
}

/**
 * Searches in the Vars and RoundVars tables if not found in the root table.
 */
function VSLib::Utils::SearchMainTables(idx)
{
	if (idx in getroottable())
		return getroottable()[idx];
	else if (idx in ::VSLib.EasyLogic.UserDefinedVars)
		return ::VSLib.EasyLogic.UserDefinedVars[idx];
	else if (idx in ::VSLib.EasyLogic.RoundVars)
		return ::VSLib.EasyLogic.RoundVars[idx];
	
	throw null;
}

/**
 * Combines all elements of an array into one string
 */
function VSLib::Utils::CombineArray(args, delimiter = " ")
{
	local str = "";
	for (local i = 0; i < args.len(); i++)
		str += args[i].tostring() + delimiter;
	return str;
}

/**
 * Converts an array to a table
 */
function VSLib::Utils::ArrayToTable(arr)
{
	local t = {};
	foreach ( val in arr )
		t[val] <- 0;
	return t;
}

/**
 * Returns the ID of a value from an array
 */
function VSLib::Utils::GetIDFromArray(arr, value)
{
	foreach ( id, val in arr )
	{
		if ( val == value )
		{
			return id;
			break;
		}
	}
	return -1;
}

/**
 * Removes a value from an array
 */
function VSLib::Utils::RemoveValueFromArray(arr, value)
{
	local id = ::VSLib.Utils.GetIDFromArray(arr, value);
	
	if ( id != -1 )
		arr.remove(id);
}

/**
 * Deserializes and returns a table of integer string indexes converted to integer indexes
 */
function VSLib::Utils::DeserializeIdxTable(t)
{
	local reg = regexp("^[0-9]+$");

	foreach (idx, val in t)
	{
		if (typeof val == "table")
			t[idx] <- DeserializeIdxTable(val);

		if (reg.match(idx.tostring()))
		{
			delete t[idx];
			t[idx.tointeger()] <- val;
		}
	}

	return t;
}

/**
 * Prints a table or array
 */
function VSLib::Utils::PrintTable(debugTable, prefix = "")
{
	if (prefix == "")
	{
		if ( typeof(debugTable) == "table" )
			printl("{")
		else if ( typeof(debugTable) == "array" )
			printl("[")
		prefix = "   "
	}
	foreach (idx, val in debugTable)
	{
		if ( typeof(val) == "table" )
		{
			printl( prefix + idx + " = \n" + prefix + "{")
			::VSLib.Utils.PrintTable( val, prefix + "   " )
			printl(prefix + "}")
		}
		else if ( typeof(val) == "array" )
		{
			printl( prefix + idx + " = \n" + prefix + "[")
			::VSLib.Utils.PrintTable( val, prefix + "   " )
			printl(prefix + "]")
		}
		else if ( typeof(val) == "string" )
			printl(prefix + idx + "\t= \"" + val + "\"")
		else
			printl(prefix + idx + "\t= " + val)
	}
	if (prefix == "   ")
	{
		if ( typeof(debugTable) == "table" )
			printl("}")
		else if ( typeof(debugTable) == "array" )
			printl("]")
	}
}

/**
 * Prints a table or array
 */
function VSLib::Utils::PrintArray(debugArray, prefix = "")
{
	::VSLib.Utils.PrintTable(debugArray, prefix);
}

/**
 * Compares tables to see if they match
 */
function VSLib::Utils::CompareTables(table1, table2)
{
	if ( !table1 || !table2 )
		return false;
	
	if ( table1.len() != table2.len() )
		return false;
	
	foreach( key1, val1 in table1 )
	{
		if ( !( key1 in table2 ) )
			return false;
		
		local val2 = table2[key1];
		
		if ( val1 != val2 )
			return false;
	}
	
	return true;
}

/**
 * Returns a progress bar as a string.
 *
 * For example:  30%  ||||||--------------
 *
 *
 * @param width The length (number of chars) that this progress bar should have
 * @param count The current value
 * @param goal The maximum value possible
 * @param fill What character to fill in for a completed block
 * @param empty What character to fill in for an incomplete block
 *
 * @return A formatted progress bar as string
 */
function VSLib::Utils::BuildProgressBar(width, count, goal, fill = "|", empty = ".")
{
	if(count > goal)
		count = goal;
	
	local constant = goal.tofloat() / (width.tofloat() - 1.0);
	local bars = ceil( count.tofloat() / constant.tofloat() );
	
	local bar = "";
	
	for(local i = 0; i <= bars; i++)
		bar += fill;
	
	for(local i = bars + 1; i < width; i++)
		bar += empty;
	
	return bar;
}

/**
 * Add printf helper to global table.
 *
 * Really, really horrendous way to go about this, but this is the
 * only way since Squirrel cannot pass arbitrary stack levels onto
 * other functions.
 *
 * Supports up to 12 inputs, can easily add more below if needed.
 */
::printf <- function(str, ...)
{
	switch (vargv.len())
	{
		case 0:
			printl(str);
			break;
		case 1:
			printl(format(str, vargv[0]));
			break;
		case 2:
			printl(format(str, vargv[0], vargv[1]));
			break;
		case 3:
			printl(format(str, vargv[0], vargv[1], vargv[2]));
			break;
		case 4:
			printl(format(str, vargv[0], vargv[1], vargv[2], vargv[3]));
			break;
		case 5:
			printl(format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4]));
			break;
		case 6:
			printl(format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5]));
			break;
		case 7:
			printl(format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6]));
			break;
		case 8:
			printl(format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7]));
			break;
		case 9:
			printl(format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8]));
			break;
		case 10:
			printl(format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8], vargv[9]));
			break;
		case 11:
			printl(format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8], vargv[9], vargv[10]));
			break;
		case 12:
			printl(format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8], vargv[9], vargv[10], vargv[11]));
			break;
	}
}


/**
 * Wraps Say() to make it easier to read. This will Say to all.
 */
function VSLib::Utils::SayToAll(str, ...)
{
	switch (vargv.len())
	{
		case 0:
			Say(null, str, false);
			break;
		case 1:
			Say(null, format(str, vargv[0]), false);
			break;
		case 2:
			Say(null, format(str, vargv[0], vargv[1]), false);
			break;
		case 3:
			Say(null, format(str, vargv[0], vargv[1], vargv[2]), false);
			break;
		case 4:
			Say(null, format(str, vargv[0], vargv[1], vargv[2], vargv[3]), false);
			break;
		case 5:
			Say(null, format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4]), false);
			break;
		case 6:
			Say(null, format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5]), false);
			break;
		case 7:
			Say(null, format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6]), false);
			break;
		case 8:
			Say(null, format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7]), false);
			break;
		case 9:
			Say(null, format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8]), false);
			break;
		case 10:
			Say(null, format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8], vargv[9]), false);
			break;
		case 11:
			Say(null, format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8], vargv[9], vargv[10]), false);
			break;
		case 12:
			Say(null, format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8], vargv[9], vargv[10], vargv[11]), false);
			break;
	}
}

/**
 * Wraps Say() to make it easier to read. This will Say to the current team only.
 */
function VSLib::Utils::SayToTeam(player, str, ...)
{
	switch (vargv.len())
	{
		case 0:
			Say(player.GetBaseEntity(), str, true);
			break;
		case 1:
			Say(player.GetBaseEntity(), format(str, vargv[0]), true);
			break;
		case 2:
			Say(player.GetBaseEntity(), format(str, vargv[0], vargv[1]), true);
			break;
		case 3:
			Say(player.GetBaseEntity(), format(str, vargv[0], vargv[1], vargv[2]), true);
			break;
		case 4:
			Say(player.GetBaseEntity(), format(str, vargv[0], vargv[1], vargv[2], vargv[3]), true);
			break;
		case 5:
			Say(player.GetBaseEntity(), format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4]), true);
			break;
		case 6:
			Say(player.GetBaseEntity(), format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5]), true);
			break;
		case 7:
			Say(player.GetBaseEntity(), format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6]), true);
			break;
		case 8:
			Say(player.GetBaseEntity(), format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7]), true);
			break;
		case 9:
			Say(player.GetBaseEntity(), format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8]), true);
			break;
		case 10:
			Say(player.GetBaseEntity(), format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8], vargv[9]), true);
			break;
		case 11:
			Say(player.GetBaseEntity(), format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8], vargv[9], vargv[10]), true);
			break;
		case 12:
			Say(player.GetBaseEntity(), format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8], vargv[9], vargv[10], vargv[11]), true);
			break;
	}
}


/**
 * Says some text after a delay.
 */
function VSLib::Utils::SayToAllDel(str, ...)
{
	local temp = "";

	switch (vargv.len())
	{
		case 0:
			temp = str;
			break;
		case 1:
			temp = format(str, vargv[0]);
			break;
		case 2:
			temp = format(str, vargv[0], vargv[1]);
			break;
		case 3:
			temp = format(str, vargv[0], vargv[1], vargv[2]);
			break;
		case 4:
			temp = format(str, vargv[0], vargv[1], vargv[2], vargv[3]);
			break;
		case 5:
			temp = format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4]);
			break;
		case 6:
			temp = format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5]);
			break;
		case 7:
			temp = format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6]);
			break;
		case 8:
			temp = format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7]);
			break;
		case 9:
			temp = format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8]);
			break;
		case 10:
			temp = format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8], vargv[9]);
			break;
		case 11:
			temp = format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8], vargv[9], vargv[10]);
			break;
		case 12:
			temp = format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8], vargv[9], vargv[10], vargv[11]);
			break;
	}
	
	::VSLib.Timers.AddTimer ( 0.1, false, ::VSLib.Utils._sayfunc, { txt = temp, team = false } );
}


/**
 * Says some text after a delay to the team.
 */
function VSLib::Utils::SayToTeamDel(player, str, ...)
{
	local temp = "";

	switch (vargv.len())
	{
		case 0:
			temp = str;
			break;
		case 1:
			temp = format(str, vargv[0]);
			break;
		case 2:
			temp = format(str, vargv[0], vargv[1]);
			break;
		case 3:
			temp = format(str, vargv[0], vargv[1], vargv[2]);
			break;
		case 4:
			temp = format(str, vargv[0], vargv[1], vargv[2], vargv[3]);
			break;
		case 5:
			temp = format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4]);
			break;
		case 6:
			temp = format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5]);
			break;
		case 7:
			temp = format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6]);
			break;
		case 8:
			temp = format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7]);
			break;
		case 9:
			temp = format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8]);
			break;
		case 10:
			temp = format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8], vargv[9]);
			break;
		case 11:
			temp = format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8], vargv[9], vargv[10]);
			break;
		case 12:
			temp = format(str, vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8], vargv[9], vargv[10], vargv[11]);
			break;
	}
	
	::VSLib.Timers.AddTimer ( 0.1, false, ::VSLib.Utils._sayfunc, { txt = temp, team = true, p = player } );
}


/**
 * Used by SayToAllDel and SayToTeamDel
 */
function VSLib::Utils::_sayfunc(args)
{
	if ("p" in args)
		Say(args.p.GetBaseEntity(), args.txt, args.team);
	else
		Say(null, args.txt, args.team);
}


//
// Helper spawn functions
//

/**
 * Spawns a new entity and returns it as VSLib::Entity.
 *
 * @param _classname The classname of the entity
 * @param pos Where to spawn it (a Vector object)
 * @param ang Angles it should spawn with
 * @param kvs Other keyvalues you may want it to have
 * @return A VSLib entity object
 */
function VSLib::Utils::CreateEntity(_classname, pos = Vector(0,0,0), ang = QAngle(0,0,0), kvs = {})
{
	kvs.classname <- _classname;
	kvs.origin <- pos;
	kvs.angles <- ang;
	
	local ent = g_ModeScript.CreateSingleSimpleEntityFromTable(kvs);
	if ( !ent )
		return null;
	
	ent.ValidateScriptScope();
	
	return ::VSLib.Entity(ent);
}

/**
 * Alternative to Utils.CreateEntity(). Spawns a new entity and returns it as VSLib::Entity.
 *
 * @param _classname The classname of the entity
 * @param _targetname The targetname of the entity
 * @param pos Where to spawn it (a Vector object)
 * @param ang Angles it should spawn with
 * @param kvs Other keyvalues you may want it to have
 * @return A VSLib entity object
 */
function VSLib::Utils::SpawnEntity(_classname, _targetname = "", pos = Vector(0,0,0), ang = QAngle(0,0,0), kvs = {})
{
	local angvec = Vector( ang.x, ang.y, ang.z );
	kvs.targetname <- _targetname;
	kvs.origin <- pos;
	kvs.angles <- angvec;
	
	local ent = SpawnEntityFromTable(_classname, kvs);
	if ( !ent )
		return null;
	
	ent.ValidateScriptScope();
	
	return ::VSLib.Entity(ent);
}

/**
 * Converts one entity into another.
 */
function VSLib::Utils::ConvertEntity(entity, classname, kvs = {})
{
	local origin = entity.GetLocation();
	local angles = entity.GetAngles();
	entity.Kill();
	local ent = ::VSLib.Utils.CreateEntity( classname, origin, angles, kvs );
	
	return ent;
}
/**
 * Spawns an extra Survivor on your team.
 *
 * @authors Rayman1103
 */
function VSLib::Utils::SpawnSurvivor(survivor = null, pos = null, ang = QAngle(0,0,0), survType = null)
{
	::VSLib.EasyLogic.L4D1Behavior = Convars.GetFloat("sb_l4d1_survivor_behavior").tointeger();
	Convars.SetValue("sb_l4d1_survivor_behavior", 0);
	
	if ( survivor == null )
	{
		foreach( survivor in ::VSLib.EasyLogic.Players.AllSurvivors() )
		{
			if ( ::VSLib.Utils.GetSurvivorSet() == 1 )
			{
				if ( survivor.GetSurvivorCharacter() == 0 || survivor.GetSurvivorCharacter() == 4 )
				{
					::VSLib.EasyLogic.ExtraBills.append( survivor );
					::VSLib.EasyLogic.ExtraBillsData.rawset(survivor.GetIndex(), {});
					::VSLib.EasyLogic.ExtraBillsData[survivor.GetIndex()]["SurvivorCharacter"] <- survivor.GetSurvivorCharacter();
					::VSLib.EasyLogic.ExtraBillsData[survivor.GetIndex()]["Origin"] <- survivor.GetLocation();
					::VSLib.EasyLogic.ExtraBillsData[survivor.GetIndex()]["Angles"] <- survivor.GetAngles();
					survivor.SetNetProp("m_survivorCharacter", 4);
				}
			}
			else if ( ::VSLib.Utils.GetSurvivorSet() == 2 && survivor.GetSurvivorCharacter() == 4 )
			{
				::VSLib.EasyLogic.ExtraBills.append( survivor );
				::VSLib.EasyLogic.ExtraBillsData.rawset(survivor.GetIndex(), {});
				::VSLib.EasyLogic.ExtraBillsData[survivor.GetIndex()]["SurvivorCharacter"] <- survivor.GetSurvivorCharacter();
				::VSLib.EasyLogic.ExtraBillsData[survivor.GetIndex()]["Origin"] <- survivor.GetLocation();
				::VSLib.EasyLogic.ExtraBillsData[survivor.GetIndex()]["Angles"] <- survivor.GetAngles();
				survivor.SetNetProp("m_survivorCharacter", 8);
			}
		}
		if ( ::VSLib.EasyLogic.ExtraBills.len() > 0 )
			::VSLib.Timers.AddTimer(0.1, false, _ResetExtraBills );
		
		::VSLib.EasyLogic.SpawnExtraSurvivor++;
		if ( pos != null )
		{
			::VSLib.EasyLogic.ExtraSurvivorData.rawset(::VSLib.EasyLogic.SpawnExtraSurvivor, {});
			::VSLib.EasyLogic.ExtraSurvivorData[::VSLib.EasyLogic.SpawnExtraSurvivor]["Origin"] <- pos;
			::VSLib.EasyLogic.ExtraSurvivorData[::VSLib.EasyLogic.SpawnExtraSurvivor]["Angles"] <- ang;
		}
		::VSLib.Utils.SpawnL4D1Survivor(4);
	}
	else
	{
		if ( survivor == 4 )
			::VSLib.EasyLogic.SpawnL4D1Bill = true;
		else if ( survivor == 5 )
			::VSLib.EasyLogic.SpawnL4D1Zoey = true;
		else if ( survivor == 6 )
			::VSLib.EasyLogic.SpawnL4D1Francis = true;
		else if ( survivor == 7 )
			::VSLib.EasyLogic.SpawnL4D1Louis = true;
		
		if ( survType != null )
		{
			if ( survivor == 4 )
				::VSLib.EasyLogic.SpawnL4D1BotBill = survType;
			else if ( survivor == 5 )
				::VSLib.EasyLogic.SpawnL4D1BotZoey = survType;
			else if ( survivor == 6 )
				::VSLib.EasyLogic.SpawnL4D1BotFrancis = survType;
			else if ( survivor == 7 )
				::VSLib.EasyLogic.SpawnL4D1BotLouis = survType;
		}
		
		::VSLib.Utils.SpawnL4D1Survivor(survivor, pos, ang);
	}
	
	::VSLib.Timers.AddTimerByName("VSLibExtraSurvivorFailsafe", 0.1, false, _ExtraSurvivorFailsafe );
}

/**
 * Spawns the requested L4D1 Survivor at the location you want.
 *
 * @authors Rayman1103
 */
function VSLib::Utils::SpawnL4D1Survivor(survivor, pos = Vector(0,0,0), ang = QAngle(0,0,0))
{
	if ( survivor == 4 )
		::VSLib.Utils.PrecacheModel( "models/survivors/survivor_namvet.mdl" );
	else if ( survivor == 5 )
		::VSLib.Utils.PrecacheModel( "models/survivors/survivor_teenangst.mdl" );
	else if ( survivor == 6 )
		::VSLib.Utils.PrecacheModel( "models/survivors/survivor_biker.mdl" );
	else if ( survivor == 7 )
		::VSLib.Utils.PrecacheModel( "models/survivors/survivor_manager.mdl" );
	
	local ent = ::VSLib.Utils.CreateEntity("info_l4d1_survivor_spawn", pos, ang, { character = survivor });
	ent.Input( "SpawnSurvivor" );
	ent.Input( "Kill" );
}

/**
 * Spawns the requested zombie via the Director at the specified location.
 * If the location is null it will attempt to auto-spawn the zombie out in the world.
 */
function VSLib::Utils::SpawnZombie(zombieType, pos = null, ang = QAngle(0,0,0), offerTank = false, victim = null)
{
	if ( zombieType == 7 || zombieType == "witch" )
		::VSLib.Utils.PrecacheModel( "models/infected/witch.mdl" );
	else if ( zombieType == 11 || zombieType == "witch_bride" )
		::VSLib.Utils.PrecacheModel( "models/infected/witch_bride.mdl" );
	
	if ( (typeof zombieType) == "integer" )
	{
		if ( zombieType == 10 && pos == null )
			pos = Vector(0,0,0);
		
		return ZSpawn( { type = zombieType, pos = pos, ang = ang } );
	}
	else
	{
		local ent = ::VSLib.Utils.CreateEntity("info_zombie_spawn", pos, ang);
		ent.SetKeyValue("population", zombieType);
		ent.SetKeyValue("offer_tank", offerTank.tointeger());
		ent.Input("SpawnZombie");
		if ( victim != null )
			ent.Input("StartleZombie", victim, 0.1);
		
		ent.Input("Kill", "", 0.2);
	}
}

/**
 * Spawns the requested zombie near a player and also
 * checks to make sure that the spawn point is not visible to
 * any survivor. Attempts to locate a position 50 times.
 * If it can't find a suitable spawn location, it'll return false.
 * Keep in mind that the closer the min and max distances are to each
 * other, the lesser the chance that a suitable spawn will be found.
 * For a good spawn chance, keep the min and max dist far apart.
 * If by chance the survivors are looking everywhere at once,
 * the infected prob won't spawn!
 */
function VSLib::Utils::SpawnZombieNearPlayer( player, zombie, maxDist = 128.0, minDist = 32.0, checkVisibility = true, offerTank = false, victim = null )
{
	if (!player)
		return false;
	
	maxDist = maxDist.tofloat();
	minDist = minDist.tofloat();
	
	if (maxDist < minDist)
		maxDist = minDist;
	
	local playerPos = null;
	if (player.IsDead())
		playerPos = player.GetLastDeathLocation();
	else
		playerPos = player.GetLocation();
	
	local survs = ::VSLib.EasyLogic.Players.AliveSurvivors();
	
	// Loop through some pathable location :\ cmon valve, give me
	// some function to get a pos the players can't see
	for (local i = 0; i < 50; i++)
	{
		local _pos = player.GetNearbyLocation( maxDist );
		local dist = ::VSLib.Utils.CalculateDistance(_pos, playerPos);
		
		if (dist > maxDist || dist < minDist)
			continue;
		
		local canSee = false;
		
		if ( checkVisibility )
		{
			// see if ppl can see this pos
			foreach (survivor in survs)
			{
				local survivorEyeAng = survivor.GetEyeAngles();
				local posLeft = _pos + survivorEyeAng.Left().Scale(64);
				local posRight = _pos + survivorEyeAng.Left().Scale(-64);
				
				if (
					survivor.CanTraceToLocation(_pos)
					|| survivor.CanTraceToLocation(_pos + Vector(0, 0, 128))
					|| survivor.CanTraceToLocation(posLeft)
					|| survivor.CanTraceToLocation(posRight)
				)
				{
					canSee = true;
					break;
				}
				
				local survdist = ::VSLib.Utils.CalculateDistance(_pos, survivor.GetLocation());
				if ((survivor.IsInEndingSafeRoom() && survdist < 800.0) || survdist < minDist)
				{
					canSee = true;
					break;
				}
			}
		}
		
		// If they cannot see it, then spawn.
		if (!canSee)
		{
			if ( (typeof zombie) == "integer" )
			{
				::VSLib.Utils.SpawnZombie(zombie, _pos);
				return true;
			}
			else
			{
				if ( zombie.find("common_") != null )
				{
					::VSLib.Utils.SpawnCommentaryZombie(zombie, _pos);
					return true;
				}
				else
				{
					if ( victim )
						::VSLib.Utils.SpawnZombie(zombie, _pos, QAngle(0,0,0), offerTank, victim);
					else
						::VSLib.Utils.SpawnZombie(zombie, _pos, QAngle(0,0,0), offerTank);
					return true;
				}
			}
		}
	}
	
	return false;
}

/**
 * Spawns the requested commentary zombie at the location you want.
 *
 * @authors Rayman1103
 */
function VSLib::Utils::SpawnCommentaryZombie(zombieModel, pos = Vector(0,0,0), ang = QAngle(0,0,0), name = "")
{
	if ( zombieModel == "witch" )
		::VSLib.Utils.PrecacheModel( "models/infected/witch.mdl" );
	
	//::VSLib.Utils.PrecacheModel( "models/infected/" + zombieModel + ".mdl" );
	local ent = ::VSLib.Utils.CreateEntity("commentary_zombie_spawner", pos, ang);
	if ( name != "" )
		ent.Input("SpawnZombie", zombieModel + "," + name);
	else
		ent.Input("SpawnZombie", zombieModel);
	ent.Input("Kill");
}

/**
 * Spawns a leaker at the specified location.
 *
 * @authors Rayman1103
 */
function VSLib::Utils::SpawnLeaker(pos = null, ang = QAngle(0,0,0))
{
	::VSLib.EasyLogic.LeakerChance = Convars.GetFloat("boomer_leaker_chance");
	Convars.SetValue("boomer_leaker_chance", 100);
	::VSLib.EasyLogic.SpawnLeaker++;
	
	if ( !::VSLib.Utils.SpawnZombie(Z_BOOMER, pos, ang) )
	{
		Convars.SetValue("boomer_leaker_chance", ::VSLib.EasyLogic.LeakerChance);
		::VSLib.EasyLogic.SpawnLeaker--;
		return false;
	}
	else
	{
		::VSLib.Timers.AddTimerByName("VSLibLeakerFailsafe", 0.1, false, _LeakerFailsafe );
		return true;
	}
}


//
// Below are helper math functions.
//

/**
 * Calculates the distance between two vectors.
 */
function VSLib::Utils::CalculateDistance(vec1, vec2)
{
	if (!vec1 || !vec2)
		return -1.0;
	
	return (vec2 - vec1).Length();
}

/**
 * Calculates the dot product of two vectors.
 */
function VSLib::Utils::VectorDotProduct(a, b)
{
	return (a.x * b.x) + (a.y * b.y) + (a.z * b.z);
}

/**
 * Calculates the cross product of two vectors.
 */
function VSLib::Utils::VectorCrossProduct(a, b)
{
	return Vector((a.y * b.z) - (a.z * b.y), (a.z * b.x) - (a.x * b.z), (a.x * b.y) - (a.y * b.x));
}


/**
 * Converts QAngles into vectors, with an optional vector length.
 * 
 * @authors Rectus
 */
function VSLib::Utils::VectorFromQAngle(angles, radius = 1.0)
{
	local function ToRad(angle)
	{
		return (angle * PI) / 180;
	}
	
	local yaw = ToRad(angles.Yaw());
	local pitch = ToRad(-angles.Pitch());
	
	local x = radius * cos(yaw) * cos(pitch);
	local y = radius * sin(yaw) * cos(pitch);
	local z = radius * sin(pitch);
	
	return Vector(x, y, z);
}


/**
 * Calculates the distance between two entities.
 */
function VSLib::Utils::GetDistBetweenEntities(ent1, ent2)
{
	return ::VSLib.Utils.CalculateDistance(ent1.GetLocation(), ent2.GetLocation());
}


//
// MISC HELPERS
//

/**
 * Draws a line from one location to another
 */
function VSLib::Utils::DrawLine(pos1, pos2, time = 10.0, red = 255, green = 0, blue = 0)
{
	DebugDrawLine(pos1, pos2, red, green, blue, true, time);
}

/**
 * Slows down time.
 */
::_vsl_func_timescale <- null;
function VSLib::Utils::SlowTime(desiredTimeScale = 0.2, re_Acceleration = 2.0, minBlendRate = 1.0, blendDeltaMultiplier = 2.0, allowResumeTime = true)
{
	if (_vsl_func_timescale == null)
	{
		_vsl_func_timescale = ::VSLib.Utils.SpawnEntity("func_timescale", "vslib_timescale");
		
		if (_vsl_func_timescale == null)
		{
			printf("Could not create _vsl_func_timescale.");
			return;
		}
	}
	
	_vsl_func_timescale.SetKeyValue("desiredTimescale", desiredTimeScale);
	_vsl_func_timescale.SetKeyValue("acceleration", re_Acceleration);
	_vsl_func_timescale.SetKeyValue("minBlendRate", minBlendRate);
	_vsl_func_timescale.SetKeyValue("blendDeltaMultiplier", blendDeltaMultiplier);
	
	_vsl_func_timescale.Input("Start");
	
	if ( allowResumeTime )
		::VSLib.Timers.AddTimer(1.5, 0, ::VSLib.Utils.ResumeTime, _vsl_func_timescale);
}

/**
 * Resumes time. The param is only for VSLib's SlowTime timer.
 */
function VSLib::Utils::ResumeTime(timescale = null)
{
	if (timescale)
	{
		timescale.Input("Stop");
		return;
	}
	
	if (_vsl_func_timescale != null)
		_vsl_func_timescale.Input("Stop");
}


/**
 * Plays a sound to all clients
 */
function VSLib::Utils::PlaySoundToAll(sound)
{
	foreach (p in ::VSLib.EasyLogic.Players.All())
		p.PlaySound(sound);
}

/**
 * Stops a sound on all clients
 */
function VSLib::Utils::StopSoundOnAll(sound)
{
	foreach (p in ::VSLib.EasyLogic.Players.All())
		p.StopSound(sound);
}


/**
 * Returns a table with some infected counts.
 */
function VSLib::Utils::GetInfectedStats()
{
	local t = {};
	g_MapScript.GetInfectedStats(t);
	
	return t;
}

/**
 * Returns the victim of the attacker player or null if there is no victim
 */
function VSLib::Utils::GetVictimOfAttacker( attacker )
{
	if (attacker.GetTeam() != INFECTED)
		return;
	
	foreach (surv in ::VSLib.EasyLogic.Players.Survivors())
	{
		local curattker = surv.GetCurrentAttacker();
		if (curattker != null && curattker.GetIndex() == attacker.GetIndex())
			return surv;
	}
}

/**
 * Checks if the entity belongs to CBaseEntity or CTerrorPlayer, then returns it as a VSLib entity
 */
function VSLib::Utils::GetEntityOrPlayer( ent )
{
	if ( (ent != null) && (ent.IsValid()) )
	{
		if ( ent.IsPlayer() )
			return ::VSLib.Player(ent);
		else
			return ::VSLib.Entity(ent);
	}
	
	return null;
}

/**
 * Returns the EHANDLE as a VSLib entity
 */
function VSLib::Utils::GetEntityFromHandle( ehandle )
{
	foreach( ent in ::VSLib.EasyLogic.Objects.OfClassname("*") )
	{
		if ( ent.GetEntityHandle() == ehandle )
			return ent;
	}
	
	return null;
}

/**
 * Returns the VSLib.Player from character ID
 */
function VSLib::Utils::GetPlayerFromCharacter( id )
{
	local player = g_MapScript.GetPlayerFromCharacter(id);
	
	if (player)
		return ::VSLib.Player(player);
	
	return null;
}

/**
 * Returns the VSLib.Player from UserID
 */
function VSLib::Utils::GetPlayerFromUserID( id )
{
	local player = g_MapScript.GetPlayerFromUserID(id);
	
	if (player)
		return ::VSLib.Player(player);
	
	return null;
}

/**
 * Returns the survivor's actor name as a VSLib.Player
 */
function VSLib::Utils::GetSurvivorFromActor( actor )
{
	foreach (name, target in rr_GetResponseTargets())
	{
		if ( actor == name )
			return ::VSLib.Player(target);
	}
	
	return null;
}

/**
 * Returns a player from name
 */
function VSLib::Utils::GetPlayerFromName( name )
{
	if ( typeof name != "string" )
		return null;
	
	local function NameMatches( player, name )
	{
		return ( (player.GetName() == name) || (player.GetName().tolower() == name.tolower()) || (player.IsSurvivor() && player.GetCharacterName().tolower() == name.tolower()) || (player.IsSurvivor() && player.GetBaseCharacterName().tolower() == name.tolower()) || (player.GetName().tolower().find(name.tolower()) != null) )
	}

	local skippedSurvivors = [];
	foreach (player in ::VSLib.EasyLogic.Players.AllSurvivors())
	{
		if ( player.GetNetPropInt( "m_survivorCharacter" ) < 4 )
		{
			skippedSurvivors.append( player );
			continue;
		}
		if ( NameMatches( player, name ) )
			return player;
	}
	if ( skippedSurvivors.len() )
	{
		foreach (survivor in skippedSurvivors)
		{
			if ( NameMatches( survivor, name ) )
				return survivor;
		}
	}
	foreach (player in ::VSLib.EasyLogic.Players.Infected())
	{
		if ( NameMatches( player, name ) )
			return player;
	}
	
	return null;
}

/**
 * Returns a player from Steam ID
 */
function VSLib::Utils::GetPlayerFromSteamID( id )
{
	foreach (player in ::VSLib.EasyLogic.Players.All())
	{
		if ( player.GetSteamID() == id )
			return player;
	}
	
	return null;
}

/**
 * Returns the host player.
 */
function VSLib::Utils::GetHostPlayer()
{
	local player = GetListenServerHost();
	
	if ( player )
		return ::VSLib.Player(player);
	else
		return null;
}

/**
 * Returns a pseudorandom number from min to max
 */
function VSLib::Utils::GetRandNumber( min, max )
{
	return rand() % (max - min + 1) + min;
}

// Seed rand num generator
srand( Time() );

/**
 * Forces a panic event
 */
function VSLib::Utils::ForcePanicEvent( )
{
	local ent = null;
	if (ent = Entities.FindByClassname(ent, "info_director"))
	{
		local vsent = ::VSLib.Entity(ent);
		vsent.Input("ForcePanicEvent");
	}
	else
	{
		ent = ::VSLib.Utils.CreateEntity("info_director");
		ent.Input("ForcePanicEvent");
		ent.Input("Kill");
	}
}

/**
 * Triggers a stage type
 */
function VSLib::Utils::TriggerStage( stage, value = 1 )
{
	DirectorScript.GetDirectorOptions().A_CustomFinale_StageCount <- 1;
	DirectorScript.GetDirectorOptions().A_CustomFinale1 <- stage.tointeger();
	DirectorScript.GetDirectorOptions().A_CustomFinaleValue1 <- value.tofloat();
	
	local ent = null;
	if (ent = Entities.FindByClassname(ent, "info_director"))
	{
		local vsent = ::VSLib.Entity(ent);
		vsent.Input("ScriptedPanicEvent");
	}
	else
	{
		ent = ::VSLib.Utils.CreateEntity("info_director");
		ent.Input("ScriptedPanicEvent");
		ent.Input("Kill");
	}
}

/**
 * Starts the finale
 */
function VSLib::Utils::StartFinale( )
{
	local ent = null;
	if (ent = Entities.FindByClassname(ent, "trigger_finale"))
	{
		local vsent = ::VSLib.Entity(ent);
		
		local finale_nav = ::VSLib.Utils.CreateEntity("point_nav_attribute_region", ::VSLib.EasyLogic.Players.AnyAliveSurvivor().GetLocation(), QAngle(0,0,0), { maxs = "999999 999999 999999", mins = "-999999 -999999 -999999", spawnflags = "64" });
		
		if ( Director.GetMapName() == "c2m5_concert" )
			EntFire( "stadium_entrance_door_relay", "Kill" );
		EntFire( "info_game_event_proxy", "Kill" );
		vsent.Input("ForceFinaleStart");
		finale_nav.Input("Kill");
	}
}

/**
 * Triggers the rescue vehicle to arrive
 */
function VSLib::Utils::TriggerRescue( )
{
	local ent = null;
	if (ent = Entities.FindByClassname(ent, "trigger_finale"))
	{
		local vsent = ::VSLib.Entity(ent);
		
		::VSLib.Utils.StartFinale();
		
		vsent.Input("FinaleEscapeStarted");
		EntFire( "relay_car_ready", "Trigger" );
		NavMesh.UnblockRescueVehicleNav();
	}
}

/**
 * Generates a game event
 */
function VSLib::Utils::GenerateGameEvent( str )
{
	local eventtbl =
	{
		event_name = str.tostring(),
		range = "0",
		spawnflags = "0",
		targetname = "vslib_tmp_" + UniqueString(),
	};
	
	local event_proxy = ::VSLib.Utils.CreateEntity("info_game_event_proxy", Vector(0, 0, 0), QAngle(0, 0, 0), eventtbl);
	
	event_proxy.Input("GenerateGameEvent");
	event_proxy.Input("Kill");
}

/**
 * Triggers the outro stats crawl
 */
function VSLib::Utils::RollStatsCrawl()
{
	local finaletbl =
	{
		disableshadows = "1",
		model = "models/props/terror/hamradio.mdl",
		skin = "0",
		VersusTravelCompletion = "0.2",
	};
	
	local fadetbl =
	{
		duration = "0",
		holdtime = "0",
		renderamt = "255",
		rendercolor = "0 0 0",
		spawnflags = "8",
	};
	
	local trigger_finale = ::VSLib.Utils.CreateEntity("trigger_finale", Vector(0, 0, 0), QAngle(0, 0, 0), finaletbl);
	local env_fade = ::VSLib.Utils.CreateEntity("env_fade", Vector(0, 0, 0), QAngle(0, 0, 0), fadetbl);
	local outtro_stats = ::VSLib.Utils.CreateEntity("env_outtro_stats");
	
	::VSLib.Utils.GenerateGameEvent("gameinstructor_nodraw");
	::VSLib.Utils.StopDirector();
	foreach( infected in ::VSLib.EasyLogic.Zombies.All() )
	{
		if ( infected.IsBot() )
			infected.Input("Kill");
	}
	env_fade.Input("Alpha", "255");
	env_fade.Input("Fade");
	trigger_finale.Input("FinaleEscapeFinished");
	trigger_finale.Input("FinaleEscapeForceSurvivorPositions");
	outtro_stats.Input("RollStatsCrawl", "", 0.1);
}


/**
 * Returns a table with the hours, minutes, and seconds provided the total seconds (e.g. Time())
 *
 * Example:
 *     local t = GetTimeTable ( Time() );
 *     printf("Hours: %i, Minutes: %i, Seconds: %i", t.hours, t.minutes, t.seconds);
 */
function VSLib::Utils::GetTimeTable( time )
{
	// Constants
	const SECONDS_IN_HOUR = 3600;
	const SECONDS_IN_MINUTE = 60;
	
	// Modulated values
	local bh = 0;
	local bm = 0;
	local bs = 0;
	
	// Determine the number of seconds left since the start time
	if (time < 0) time = 0;

	// Hours
	if (time >= SECONDS_IN_HOUR)
	{
	   bh = ceil(time.tointeger() / SECONDS_IN_HOUR);
	   time = time % SECONDS_IN_HOUR;
	}
	
	// Minutes
	if (time >= SECONDS_IN_MINUTE)
	{
	   bm = ceil(time.tointeger() / SECONDS_IN_MINUTE);
	   time = time % SECONDS_IN_MINUTE;
	}

	// Seconds
	bs = time;
	
	return { hours = bh.tointeger(), minutes = bm.tointeger(), seconds = bs.tointeger() };
}

/**
 * Returns the passed in time as a displayable string --:--
 */
function VSLib::Utils::GetDisplayTime( time )
{
	if ( time == null )
		return "--:--";
	
	return "0" + g_MapScript.TimeToDisplayString( time );
}

/**
 * Broadcasts a command to all clients
 *
 * @authors Rayman1103
 * Currently doesn't work for other clients, only works for the host.
 */
function VSLib::Utils::BroadcastClientCommand(command)
{
	local point_broadcastclientcommand = g_ModeScript.CreateSingleSimpleEntityFromTable({ classname = "point_broadcastclientcommand", origin = Vector(0,0,0), angles = Vector(0,0,0) });
	
	DoEntFire( "!self", "Command", command, 0, point_broadcastclientcommand, point_broadcastclientcommand );
	DoEntFire( "!self", "Kill", "", 0, null, point_broadcastclientcommand );
}

/**
 * Precaches a model
 *
 * @authors Rayman1103
 */
function VSLib::Utils::PrecacheModel( mdl )
{
	if ( !IsModelPrecached( mdl ) )
	{
		printf("VSLib: Precaching: %s", mdl);
		::PrecacheModel( mdl );
	}
}

/**
 * Precaches all survivor models
 *
 * @authors Rayman1103
 */
function VSLib::Utils::PrecacheSurvivors( )
{
	::VSLib.Utils.PrecacheModel( "models/survivors/survivor_coach.mdl" );
	::VSLib.Utils.PrecacheModel( "models/survivors/survivor_gambler.mdl" );
	::VSLib.Utils.PrecacheModel( "models/survivors/survivor_mechanic.mdl" );
	::VSLib.Utils.PrecacheModel( "models/survivors/survivor_producer.mdl" );
	::VSLib.Utils.PrecacheModel( "models/survivors/survivor_biker.mdl" );
	::VSLib.Utils.PrecacheModel( "models/survivors/survivor_manager.mdl" );
	::VSLib.Utils.PrecacheModel( "models/survivors/survivor_namvet.mdl" );
	::VSLib.Utils.PrecacheModel( "models/survivors/survivor_teenangst.mdl" );
	::VSLib.Utils.PrecacheModel( "models/survivors/survivor_biker_light.mdl" );
	::VSLib.Utils.PrecacheModel( "models/survivors/survivor_teenangst_light.mdl" );
}

/**
 * Precaches the CS:S weapons, making them usable
 *
 * @authors Rayman1103
 */
function VSLib::Utils::PrecacheCSSWeapons( )
{
	local weps = ["weapon_rifle_sg552", "weapon_smg_mp5", "weapon_sniper_awp", "weapon_sniper_scout"];

	foreach(wep in weps)
		PrecacheEntityFromTable( { classname = wep } );
}

/**
 * Spawns a dynamic model at the specified location
 */
function VSLib::Utils::SpawnDynamicProp( mdl, pos, ang = QAngle(0,0,0), keyvalues = {} )
{
	::VSLib.Utils.PrecacheModel( mdl );
	local t = { model = mdl, StartDisabled = "false", Solid = "6", spawnflags = "8" };
	foreach (idx, val in t)
		keyvalues[idx] <- val;
	return ::VSLib.Utils.CreateEntity("prop_dynamic_override", pos, ang, keyvalues);
}

/**
 * Spawns a physics model at the specified location
 */
function VSLib::Utils::SpawnPhysicsProp( mdl, pos, ang = QAngle(0,0,0), keyvalues = {} )
{
	::VSLib.Utils.PrecacheModel( mdl );
	local t = { model = mdl };
	foreach (idx, val in t)
		keyvalues[idx] <- val;
	return ::VSLib.Utils.CreateEntity("prop_physics", pos, ang, keyvalues);
}

/**
 * Spawns a ragdoll model at the specified location
 *
 * @authors Rayman1103
 */
function VSLib::Utils::SpawnRagdoll( mdl, pos, ang = QAngle(0,0,0), keyvalues = {} )
{
	::VSLib.Utils.PrecacheModel( mdl );
	local t = { model = mdl, body = "0", fademindist = "-1", fadescale = "1", skin = "0", spawnflags = "4", StartDisabled = "false", };
	foreach (idx, val in t)
		keyvalues[idx] <- val;
	return ::VSLib.Utils.CreateEntity("prop_ragdoll", pos, ang, keyvalues);
}

/**
 * Spawns a commentary dummy model at the specified location
 *
 * @authors Rayman1103
 */
function VSLib::Utils::SpawnCommentaryDummy( mdl = "models/survivors/survivor_gambler.mdl", weps = "weapon_pistol", anim = "Idle_Calm_Pistol", pos = Vector(0,0,0), ang = QAngle(0,0,0), keyvalues = {} )
{
	::VSLib.Utils.PrecacheModel( mdl );
	local t = { model = mdl, startinganim = anim, eyeheight = "64", startingweapons = weps, headyawposeparam = "head_yaw", headpitchposeparam = "head_pitch", lookatplayers = "1", };
	foreach (idx, val in t)
		keyvalues[idx] <- val;
	return ::VSLib.Utils.CreateEntity("commentary_dummy", pos, ang, keyvalues);
}

/**
 * Spawns a mounted machine gun at the specified location
 *
 * @authors Rayman1103
 */
function VSLib::Utils::SpawnMountedGun( pos, ang = QAngle(0,0,0), keyvalues = {} )
{
	local t = { model = "models/w_models/weapons/50cal.mdl", body = "0", fademindist = "-1", fadescale = "1", MaxAnimTime = "10", MaxPitch = "50", MaxYaw = "65", MinAnimTime = "5", MinPitch = "-25", spawnflags = "0", StartDisabled = "false", };
	foreach (idx, val in t)
		keyvalues[idx] <- val;
	return ::VSLib.Utils.CreateEntity("prop_mounted_machine_gun", pos, ang, keyvalues);
}

/**
 * Spawns a minigun at the specified location
 *
 * @authors Rayman1103
 */
function VSLib::Utils::SpawnMinigun( pos, ang = QAngle(0,0,0), keyvalues = {} )
{
	local t = { model = "models/w_models/weapons/50cal.mdl", body = "0", fademindist = "-1", fadescale = "1", MaxAnimTime = "10", MaxPitch = "50", MaxYaw = "65", MinAnimTime = "5", MinPitch = "-25", spawnflags = "0", StartDisabled = "false", };
	foreach (idx, val in t)
		keyvalues[idx] <- val;
	return ::VSLib.Utils.CreateEntity("prop_minigun", pos, ang, keyvalues);
}

/**
 * Spawns a L4D1 minigun at the specified location
 *
 * @authors Rayman1103
 */
function VSLib::Utils::SpawnL4D1Minigun( pos, ang = QAngle(0,0,0), keyvalues = {} )
{
	local t = { model = "models/w_models/weapons/w_minigun.mdl", body = "0", fademindist = "-1", fadescale = "1", MaxAnimTime = "10", MaxPitch = "50", MaxYaw = "65", MinAnimTime = "5", MinPitch = "-25", spawnflags = "0", StartDisabled = "false", };
	foreach (idx, val in t)
		keyvalues[idx] <- val;
	return ::VSLib.Utils.CreateEntity("prop_minigun_l4d1", pos, ang, keyvalues);
}

/**
 * Spawns the requested weapon at the specified location
 *
 * @authors Rayman1103
 */
function VSLib::Utils::SpawnWeapon( weapon, Count = 5, Ammo = 999, pos = Vector(0,0,0), ang = QAngle(0,0,90), keyvalues = {} )
{
	local SpawnFlags = 2;
	
	if ( weapon.find("weapon_") == null )
		weapon = "weapon_" + weapon;
	
	if ( weapon.find("_spawn") == null )
	{
		SpawnFlags = 1;
		Count = 1;
	}
	
	if ( Count == 0 )
	{
		SpawnFlags = 10;
		Count = 1;
	}
	
	if ( "spawnflags" in keyvalues )
		SpawnFlags = keyvalues.spawnflags;
	
	if ( weapon == "weapon_smg_mp5_spawn" )
	{
		local t = { spawn_without_director = 1, weapon_selection = "weapon_smg", count = Count, spawnflags = SpawnFlags, };
		foreach (idx, val in t)
			keyvalues[idx] <- val;
		local wep = ::VSLib.Utils.CreateEntity("weapon_spawn", pos, ang, keyvalues);
		wep.SetModel("models/w_models/weapons/w_smg_mp5.mdl");
		wep.SetNetProp("m_weaponID", 33);
		return wep;
	}
	else if ( weapon == "weapon_rifle_sg552_spawn" )
	{
		local t = { spawn_without_director = 1, weapon_selection = "weapon_rifle", count = Count, spawnflags = SpawnFlags, };
		foreach (idx, val in t)
			keyvalues[idx] <- val;
		local wep = ::VSLib.Utils.CreateEntity("weapon_spawn", pos, ang, keyvalues);
		wep.SetModel("models/w_models/weapons/w_rifle_sg552.mdl");
		wep.SetNetProp("m_weaponID", 34);
		return wep;
	}
	else if ( weapon == "weapon_sniper_awp_spawn" )
	{
		local t = { spawn_without_director = 1, weapon_selection = "weapon_sniper_military", count = Count, spawnflags = SpawnFlags, };
		foreach (idx, val in t)
			keyvalues[idx] <- val;
		local wep = ::VSLib.Utils.CreateEntity("weapon_spawn", pos, ang, keyvalues);
		wep.SetModel("models/w_models/weapons/w_sniper_awp.mdl");
		wep.SetNetProp("m_weaponID", 35);
		return wep;
	}
	else if ( weapon == "weapon_sniper_scout_spawn" )
	{
		local t = { spawn_without_director = 1, weapon_selection = "weapon_sniper_military", count = Count, spawnflags = SpawnFlags, };
		foreach (idx, val in t)
			keyvalues[idx] <- val;
		local wep = ::VSLib.Utils.CreateEntity("weapon_spawn", pos, ang, keyvalues);
		wep.SetModel("models/w_models/weapons/w_sniper_scout.mdl");
		wep.SetNetProp("m_weaponID", 36);
		return wep;
	}
	else
	{
		local t = { ammo = Ammo, count = Count, spawnflags = SpawnFlags, };
		foreach (idx, val in t)
			keyvalues[idx] <- val;
		
		return ::VSLib.Utils.CreateEntity(weapon, pos, ang, keyvalues);
	}
}

/**
 * Spawns an ammo pile at the specified location
 *
 * @authors Rayman1103
 */
function VSLib::Utils::SpawnAmmo( mdl = "models/props/terror/ammo_stack.mdl", pos = Vector(0,0,0), ang = QAngle(0,0,0), keyvalues = {} )
{
	::VSLib.Utils.PrecacheModel( mdl );
	local t = { model = mdl, count = "5", solid = "6", spawnflags = "2", };
	foreach (idx, val in t)
		keyvalues[idx] <- val;
	return ::VSLib.Utils.CreateEntity("weapon_ammo_spawn", pos, ang, keyvalues);
}

/**
 * Spawns an already deployed upgrade at the specified location
 *
 * @authors Rayman1103
 */
function VSLib::Utils::SpawnUpgrade( upgrade, count = 4, pos = Vector(0,0,0), ang = QAngle(0,0,0), keyvalues = {} )
{
	if ( typeof(upgrade) == "integer" )
	{
		if ( upgrade == 0 )
			upgrade = "upgrade_ammo_incendiary";
		else if ( upgrade == 1 )
			upgrade = "upgrade_ammo_explosive";
		else if ( upgrade == 2 )
			upgrade = "upgrade_laser_sight";
	}
	local t = { spawnflags = "2", };
	foreach (idx, val in t)
		keyvalues[idx] <- val;
	
	local ent = ::VSLib.Utils.CreateEntity(upgrade, pos, ang, keyvalues);
	ent.SetKeyValue("count", count);
	return ent;
}

/**
 * Spawns a fuel barrel at the specified location
 *
 * @authors Rayman1103
 */
function VSLib::Utils::SpawnFuelBarrel( pos, ang = QAngle(0,0,0), keyvalues = {} )
{
	local t = { model = "models/props_industrial/barrel_fuel.mdl", BasePiece = "models/props_industrial/barrel_fuel_partb.mdl", DetonateParticles = "weapon_pipebomb", DetonateSound = "BaseGrenade.Explode", fademindist = "-1", fadescale = "1", FlyingParticles = "barrel_fly", FlyingPiece01 = "models/props_industrial/barrel_fuel_parta.mdl", };
	foreach (idx, val in t)
		keyvalues[idx] <- val;
	return ::VSLib.Utils.CreateEntity("prop_fuel_barrel", pos, ang, keyvalues);
}

/**
 * Spawns a door at the specified location
 *
 * @authors Rayman1103
 */
function VSLib::Utils::SpawnDoor( mdl = "models/props_downtown/door_interior_112_01.mdl", pos = Vector(0,0,0), ang = QAngle(0,0,0), keyvalues = {} )
{
	::VSLib.Utils.PrecacheModel( mdl );
	local t = { model = mdl, axis = "-1692 -2016 -376.21, -1692 -2016 -376.21", body = "0", distance = "90", fademindist = "-1", fadescale = "1", forceclosed = "0", health = "0", returndelay = "-1", spawnpos = "0", speed = "200", spawnflags = "8192", };
	foreach (idx, val in t)
		keyvalues[idx] <- val;
	return ::VSLib.Utils.CreateEntity("prop_door_rotating", pos, ang, keyvalues);
}

/**
 * Spawns an ambient_generic and plays the desired .wav sound everywhere
 *
 * @authors Rayman1103
 */
function VSLib::Utils::PlaySound( sound, keyvalues = {} )
{
	local t = { health = "10", message = sound, pitch = "100", pitchstart = "100", radius = "1250", spawnflags = "33", };
	foreach (idx, val in t)
		keyvalues[idx] <- val;
	local ent = ::VSLib.Utils.CreateEntity("ambient_generic", Vector(0,0,0), QAngle(0,0,0), keyvalues);
	ent.Input("PlaySound");
	ent.Kill();
}

/**
 * Kills the given entity. Useful to use with timers.
 */
function VSLib::Utils::RemoveEntity( ent )
{
	ent.Kill();
}
/**
 * Returns a Vector position that is between the min and max radius, or null if not found.
 */
function VSLib::Utils::GetNearbyLocationRadius( player, minDist, maxDist )
{
	if (!player)
		return null;
	
	maxDist = maxDist.tofloat();
	minDist = minDist.tofloat();
	
	if (maxDist < minDist)
		maxDist = minDist;
	
	local playerPos = null;
	if (player.IsDead())
		playerPos = player.GetLastDeathLocation();
	else
		playerPos = player.GetLocation();
	
	for (local i = 0; i < 50; i++)
	{
		local _pos = player.GetNearbyLocation( maxDist );
		local dist = ::VSLib.Utils.CalculateDistance(_pos, playerPos);
		
		if (dist > maxDist || dist < minDist)
			continue;
		
		return _pos;
	}
}

/**
 * Spawns an inventory item that can be picked up by players. Returns the spawned item.
 *
 * @see Player::GetInventory()
 */
function VSLib::Utils::SpawnInventoryItem( itemName, mdl, pos )
{
	::VSLib.Utils.PrecacheModel(mdl);
	local vsent = ::VSLib.Utils.CreateEntity("prop_dynamic_override", pos, QAngle(0,0,0), { model = mdl, StartDisabled = "false", Solid = "6", spawnflags = "8" });
	vsent.Input("EnableCollision");
	vsent.Input("TurnOn");
	
	local function CalcPlayerPos()
	{
		foreach (surv in ::VSLib.EasyLogic.Players.AliveSurvivors())
			if (::VSLib.Utils.CalculateDistance(surv.GetLocation(), this.ent.GetLocation()) < 32.0)
				if (surv.CanTraceToOtherEntity(this.ent))
				{
					foreach (func in ::VSLib.EasyLogic.Notifications.OnPickupInvItem)
						func(surv, this.itemName, this.ent);
					
					surv.SetInventory( this.itemName, surv.GetInventory(this.itemName) + 1 );
					this.ent.Kill();
				}
	}
	
	vsent.GetScriptScope()["itemName"] <- itemName;
	vsent.AddThinkFunction(CalcPlayerPos);
	
	return vsent;
}

/**
 * Shows all survivors a hint.
 */
function VSLib::Utils::ShowHintSurvivors( text, duration = 5, icon = "icon_tip", binding = "", color = "255 255 255", pulsating = 0, alphapulse = 0, shaking = 0 )
{
	foreach( survivor in ::VSLib.EasyLogic.Players.Survivors() )
		survivor.ShowHint( text, duration, icon, color, binding, pulsating, alphapulse, shaking );
}

/**
 * Shows all infected a hint.
 */
function VSLib::Utils::ShowHintInfected( text, duration = 5, icon = "icon_tip", binding = "", color = "255 255 255", pulsating = 0, alphapulse = 0, shaking = 0 )
{
	foreach( infected in ::VSLib.EasyLogic.Players.Infected() )
		infected.ShowHint( text, duration, icon, color, binding, pulsating, alphapulse, shaking );
}

/**
 * Shows all players a hint.
 */
function VSLib::Utils::ShowHintAll( text, duration = 5, icon = "icon_tip", binding = "", color = "255 255 255", pulsating = 0, alphapulse = 0, shaking = 0 )
{
	foreach( player in ::VSLib.EasyLogic.Players.All() )
		player.ShowHint( text, duration, icon, color, binding, pulsating, alphapulse, shaking );
}

/**	
 * Creates a hint on the specified entity, optionally "parenting" the hint.
 *
 * \todo @TODO See why normal SetParent doesn't work, needed to "parent" manually
 *
 * @param entity The VSLib Entity or Player to set a hint to
 * @param hinttext The hint to display
 * @param icon The icon to show, see a list of icons here: https://developer.valvesoftware.com/wiki/Env_instructor_hint#Icons
 * @param range The maximum range to display this icon. Enter 0 for infinite range
 * @param parentEnt Set to true to make the hint "follow" the entity
 * @param duration How long to show the hint. Enter 0 for infinite time.
 *
 * @return The actual hint object's VSLib::Entity
 */
function VSLib::Utils::SetEntityHint( entity, hinttext, icon = "icon_info", range = 0, parentEnt = false, duration = 0.0, noOffScreen = 1 )
{
	local HintSpawnInfo =
	{
		hint_auto_start = "1"
		hint_range = range.tostring()
		hint_suppress_rest = "1"
		hint_nooffscreen = noOffScreen.tostring()
		hint_forcecaption = "1"
		hint_icon_onscreen = icon
	}
	
	local hintTargetName = "vslib_hint_" + UniqueString();
	g_MapScript.CreateHintTarget( hintTargetName, entity.GetLocation(), null, g_MapScript.TrainingHintTargetCB );
	g_MapScript.CreateHintOn( SessionState.TrainingHintTargetNextName, entity.GetLocation(), hinttext, HintSpawnInfo, g_MapScript.TrainingHintCB );
	
	local hintObject = ::VSLib.Entity(SessionState.TrainingHintTargetNextName);
	local baseEnt = hintObject.GetBaseEntity();
	
	if (baseEnt != null)
	{
		if (parentEnt)
		{
			baseEnt.ValidateScriptScope();
			local scrScope = baseEnt.GetScriptScope();
			scrScope.hint <- baseEnt;
			scrScope.prop <- entity.GetBaseEntity();
			scrScope["ThinkTimer"] <- function()
			{
				if (hint.IsValid() && prop.IsValid())
					hint.SetOrigin(prop.GetOrigin());
			}
			
			if (scrScope.prop != null)
				AddThinkToEnt(baseEnt, "ThinkTimer");
		}
		
		if (duration > 0.0)
			::VSLib.Timers.AddTimer(duration, false, ::VSLib.Utils.RemoveEntity, hintObject);
	}
	
	SessionState.rawdelete( "TrainingHintTargetNextName" );
	
	return hintObject;
}

/**
 * Manually compares two vectors and returns true if they are equal.
 * Fix for vector instance overloaded == not firing properly
 */
function VSLib::Utils::AreVectorsEqual(vec1, vec2)
{
	return vec1.x == vec2.x && vec1.y == vec2.y && vec1.z == vec2.z;
}

/**
 * Shakes the screen with the specified amplitude at the specified location. If the location specified is
 * null, then the map is shaken globally. Returns the env_shake entity. Note that the returned entity is
 * automatically killed after its use is done.
 *
 * @authors Rayman1103, Neil
 */
function VSLib::Utils::ShakeScreen(pos = null, _amplitude = 2, _duration = 5.0, _frequency = 35, _radius = 500)
{
	local spawn =
	{
		classname = "env_shake",
		amplitude = _amplitude,
		duration = _duration,
		frequency = _frequency,
		radius = _radius,
		targetname = "vslib_shake_script" + UniqueString(),
		origin = pos,
		angles = QAngle(0, 0, 0)
	};
	
	if (!pos)
	{
		spawn["spawnflags"] <- 1;
		spawn["origin"] <- Vector(0, 0, 0);
	}
	else
		spawn["spawnflags"] <- 0;
	
	local env_shake = ::VSLib.Entity(g_ModeScript.CreateSingleSimpleEntityFromTable(spawn));
	env_shake.Input("StartShake");
	
	if (_duration > 0.0)
		::VSLib.Timers.AddTimer(_duration, false, ::VSLib.Utils.RemoveEntity, env_shake);
	
	return env_shake;
}

/**
 * Fades player's screen with the specified color, alpha, etc. Returns the env_fade entity. Note that the entity is
 * automatically killed after its use is done.
 *
 * @authors Rayman1103, Neil
 */
function VSLib::Utils::FadeScreen(player, red = 0, green = 0, blue = 0, alpha = 255, _duration = 5.0, _holdtime = 5.0, modulate = false, fadeFrom = false)
{
	local flags = 4;
	
	if (modulate)
		flags = flags | 2;
	
	if (fadeFrom)
		flags = flags | 1;
	
	local spawn =
	{
		classname = "env_fade",
		duration = _duration,
		holdtime = _holdtime,
		renderamt = 255,
		rendercolor = red + " " + green + " " + blue,
		spawnflags = (8 | flags),
		targetname = "vslib_fade_script" + UniqueString(),
		origin = Vector(0, 0, 0),
		angles = Vector(0, 0, 0),
	};
	
	local env_fade = ::VSLib.Entity(g_ModeScript.CreateSingleSimpleEntityFromTable(spawn));
	env_fade.Input("Alpha", alpha);
	env_fade.Input("Fade", "", 0, player);
	
	if (_duration > 0.0)
		::VSLib.Timers.AddTimer(_duration + _holdtime + 3.0, false, ::VSLib.Utils.RemoveEntity, env_fade);
	
	return env_fade;
}

/**
 * Returns true if the specified classname is a valid melee weapon.
 */
function VSLib::Utils::IsValidMeleeWeapon(classname)
{
	return classname == "weapon_melee" || classname == "melee";
}

/**
 * Returns true if the specified classname is a valid fire weapon (does not include melee weapons).
 */
function VSLib::Utils::IsValidFireWeapon(weapon)
{
	return weapon.find("pistol") != null || weapon.find("shotgun") != null || weapon.find("rifle") != null || weapon.find("launcher") != null || weapon.find("sniper") != null || weapon.find("smg") != null;
}

/**
 * Returns true if the specified classname is a valid weapon (includes melee and fire weapons).
 */
function VSLib::Utils::IsValidWeapon(classname)
{
	return ::VSLib.Utils.IsValidMeleeWeapon(classname) || ::VSLib.Utils.IsValidFireWeapon(classname);
}

/**
 * Returns true if the current map has an intro.
 */
function VSLib::Utils::IsIntro()
{
	if ( Entities.FindByName( null, "lcs_intro" ) || Entities.FindByName( null, "fade_intro" ) || Entities.FindByName( null, "intro_lr" ) )
		return true;
	
	return false;
}

/**
 * Returns true if the current map has a finale.
 */
function VSLib::Utils::IsFinale()
{
	if ( (Entities.FindByClassname( null, "trigger_finale" ) || Entities.FindByClassname( null, "env_outtro_stats" )) && (::VSLib.Utils.GetNextMap() == "") )
		return true;
	
	return false;
}

/**
 * Returns true if the current map has a scavenge finale.
 */
function VSLib::Utils::IsScavengeFinale()
{
	if ( !::VSLib.Utils.IsFinale() )
		return false;
	
	if ( Entities.FindByClassname( null, "game_scavenge_progress_display" ) || Entities.FindByClassname( null, "weapon_scavenge_item_spawn" ) )
		return true;
	
	return false;
}

/**
 * Returns true if the finale is a Sacrifice finale.
 */
function VSLib::Utils::IsSacrificeFinale()
{
	if ( !Entities.FindByClassname( null, "trigger_finale" ) )
		return false;
	
	return ::VSLib.Entity("trigger_finale").GetNetPropBool( "m_bIsSacrificeFinale" );
}

/**
 * Gets the type of finale.
 */
function VSLib::Utils::GetFinaleType()
{
	if ( !Entities.FindByClassname( null, "trigger_finale" ) )
		return;
	
	return ::VSLib.Entity("trigger_finale").GetNetPropInt( "m_type" );
}

/**
 * Returns true if the finale has started.
 */
function VSLib::Utils::HasFinaleStarted()
{
	if ( !Entities.FindByClassname( null, "terror_player_manager" ) )
		return false;
	
	return ::VSLib.Entity("terror_player_manager").GetNetPropBool( "m_isFinale" );
}

/**
 * Returns true if the world is cold.
 */
function VSLib::Utils::IsColdWorld()
{
	if ( !Entities.FindByClassname( null, "worldspawn" ) )
		return false;
	
	return ::VSLib.Entity("worldspawn").GetNetPropBool( "m_bColdWorld" );
}

/**
 * Returns true if the world started dark.
 */
function VSLib::Utils::HasStartedDark()
{
	if ( !Entities.FindByClassname( null, "worldspawn" ) )
		return false;
	
	return ::VSLib.Entity("worldspawn").GetNetPropBool( "m_bStartDark" );
}

/**
 * Gets the time of day.
 */
function VSLib::Utils::GetTimeOfDay()
{
	if ( !Entities.FindByClassname( null, "worldspawn" ) )
		return;
	
	return ::VSLib.Entity("worldspawn").GetNetPropInt( "m_iTimeOfDay" );
}

/**
 * Sets the time of day.
 */
function VSLib::Utils::SetTimeOfDay( time )
{
	if ( !Entities.FindByClassname( null, "worldspawn" ) )
		return;
	
	::VSLib.Entity("worldspawn").SetNetProp( "m_iTimeOfDay", time.tointeger() );
}

/**
 * Gets a random value from an array
 */
function VSLib::Utils::GetRandValueFromArray(arr, removeValue = false)
{
	local arrlen = arr.len();
	
	if (arrlen <= 0)
		return null;
	
	local idx = RandomInt( 0, arrlen - 1 );
	local arrvalue = arr[ idx ];
	if ( removeValue )
		arr.remove( idx );
	
	return arrvalue;
	//return arr[ ::VSLib.Utils.GetRandNumber(0, arrlen - 1) ];
}

/**
 * Returns a value of 1 or 2 depending on survivor set
 */
function VSLib::Utils::GetSurvivorSet()
{
	return Director.GetSurvivorSet();
}

/**
 * Gets the base mode
 */
function VSLib::Utils::GetBaseMode()
{
	return Director.GetGameModeBase();
}

/**
 * Gets the current difficulty
 */
function VSLib::Utils::GetDifficulty()
{
	return Convars.GetStr( "z_difficulty" ).tolower();
}

/**
 * Gets the campaign
 */
function VSLib::Utils::GetCampaign()
{
	local mapname = Director.GetMapName().tolower();
	
	if ( mapname.find("c1m") != null )
		return DEAD_CENTER;
	else if ( mapname.find("c2m") != null )
		return DARK_CARNIVAL;
	else if ( mapname.find("c3m") != null )
		return SWAMP_FEVER;
	else if ( mapname.find("c4m") != null )
		return HARD_RAIN;
	else if ( mapname.find("c5m") != null )
		return THE_PARISH;
	else if ( mapname.find("c6m") != null )
		return THE_PASSING;
	else if ( mapname.find("c7m") != null )
		return THE_SACRIFICE;
	else if ( mapname.find("c8m") != null )
		return NO_MERCY;
	else if ( mapname.find("c9m") != null )
		return CRASH_COURSE;
	else if ( mapname.find("c10m") != null )
		return DEATH_TOLL;
	else if ( mapname.find("c11m") != null )
		return DEAD_AIR;
	else if ( mapname.find("c12m") != null )
		return BLOOD_HARVEST;
	else if ( mapname.find("c13m") != null )
		return COLD_STREAM;
	else if ( mapname.find("c14m") != null )
		return LAST_STAND;
	else
		return CUSTOM;
}

/**
 * Gets the next map name
 */
function VSLib::Utils::GetNextMap()
{
	local ent = null;
	if (ent = Entities.FindByClassname(ent, "info_changelevel"))
	{
		return ::VSLib.Entity(ent).GetNetPropString( "m_mapName" );
	}
	else if (ent = Entities.FindByClassname(ent, "trigger_changelevel"))
	{
		return ::VSLib.Entity(ent).GetNetPropString( "m_mapName" );
	}
	
	return "";
}

/**
 * Gets the previous map name
 */
function VSLib::Utils::GetPreviousMap()
{
	return ::VSLib.EasyLogic.MiscData.previousmap;
}

/**
 * Gets the number of times the map has been restarted
 */
function VSLib::Utils::GetMapRestarts()
{
	return ::VSLib.EasyLogic.MiscData.maprestarts;
}

/**
 * Returns true if the map has restarted at least once
 */
function VSLib::Utils::HasMapRestarted()
{
	return (::VSLib.EasyLogic.MiscData.maprestarted > 0) ? true : false;
}

/**
 * Gets the max incapacitated count
 */
function VSLib::Utils::GetMaxIncapCount()
{
	local maxIncap = Convars.GetFloat("survivor_max_incapacitated_count");
	
	if ( "SurvivorMaxIncapacitatedCount" in DirectorScript.GetDirectorOptions() )
		maxIncap = DirectorScript.GetDirectorOptions().SurvivorMaxIncapacitatedCount;
	
	return maxIncap;
}

/**
 * Gets the number of entities in the map
 */
function VSLib::Utils::GetEntityCount()
{
	local count = 0;
	
	foreach( ent in ::VSLib.EasyLogic.Objects.All() )
		count++;
	
	return count;
}

/**
 * Gets a table of RGBA colors from 32 bit format to 8 bit.
 */
function VSLib::Utils::GetColor32( color32 )
{
	local t = {};
	local readColor = color32;
	
	// Reads the 8 bit color values by rightshifting and masking the lowest byte out with bitwise AND.
	// The >>> makes it consider the input value unsigned.
	t.red <- (readColor & 0xFF);
	t.green <- ((readColor >>> 8) & 0xFF);
	t.blue <- ((readColor >>> 16) & 0xFF);
	t.alpha <- ((readColor >>> 24) & 0xFF);
	return t;
}

/**
 * Sets the RGBA colors from 8 bit format to 32 bit.
 */
function VSLib::Utils::SetColor32( red, green, blue, alpha )
{
	// Shifts the bits left one byte and adds values to the lowest byte with bitwise OR.
	local color = alpha //alpha
	color = (color << 8) | blue //blue
	color = (color << 8) | green //green
	color = (color << 8) | red //red
	
	return color;
}

/**
 * Gets a string of RGB colors from 32 bit format.
 */
function VSLib::Utils::GetColor32String( color32 )
{
	local t = null;
	
	if ( typeof color32 == "integer" )
		t = ::VSLib.Utils.GetColor32( color32 );
	else
		t = color32;
	
	return t.red + " " + t.green + " " + t.blue;
}

/**
 * Sets the RGB colors from string to 32 bit format.
 */
function VSLib::Utils::SetColor32String( str )
{
	local arr = split(str, " ");
	
	local colors = {};
	local idx = 0;
	foreach (k, v in arr)
	{
		if (k != -1 && v != null && v != "")
		{
			colors[idx] <- v;
			idx++;
		}
	}
	
	return ::VSLib.Utils.SetColor32( colors[0].tointeger(), colors[1].tointeger(), colors[2].tointeger(), 255 );
}

/**
 * Checks if any players are stuck using a deleted minigun and frees them
 */
function VSLib::Utils::MountedGunFix()
{
	local playerIndexes = {};
	local owner = null;
	
	foreach( minigun in ::VSLib.EasyLogic.Objects.MountedGuns() )
	{
		owner = minigun.GetNetPropEntity( "m_owner" );
		
		if ( owner != null )
			playerIndexes[owner.GetIndex()] <- true;
	}
	foreach( player in ::VSLib.EasyLogic.Players.All() )
	{
		if ( player.IsUsingMountedGun() && !(player.GetIndex() in playerIndexes) )
		{
			player.SetNetProp( "m_usingMountedGun", 0 );
			player.SetNetProp( "m_usingMountedWeapon", 0 );
		}
	}
}

/**
 * Gets the number of survivors that are currently alive.
 */
function VSLib::Utils::GetNumberOfSurvivorsAlive()
{
	local teamAlive = 0;
	
	foreach( survivor in ::VSLib.EasyLogic.Players.AliveSurvivors() )
		teamAlive++;
	
	return teamAlive;
}

/**
 * Gets the number of survivors that are currently incapacitated.
 */
function VSLib::Utils::GetNumberOfSurvivorsIncapacitated()
{
	local teamIncapacitated = 0;
	
	foreach( survivor in ::VSLib.EasyLogic.Players.IncapacitatedSurvivors() )
		teamIncapacitated++;
	
	return teamIncapacitated;
}

/**
 * Gets the number of survivors that are currently dead.
 */
function VSLib::Utils::GetNumberOfSurvivorsDead()
{
	local teamDead = 0;
	
	foreach( survivor in ::VSLib.EasyLogic.Players.DeadSurvivors() )
		teamDead++;
	
	return teamDead;
}

/**
 * Returns true if a common infected is present in the world
 */
function VSLib::Utils::IsCommonInfectedPresent()
{
	foreach( common in ::VSLib.EasyLogic.Zombies.CommonInfected() )
		if ( common.IsAlive() )
			return true;
	
	return false;
}

/**
 * Returns true if an uncommon infected is present in the world
 */
function VSLib::Utils::IsUncommonInfectedPresent()
{
	foreach( uncommon in ::VSLib.EasyLogic.Zombies.UncommonInfected() )
		if ( uncommon.IsAlive() )
			return true;
	
	return false;
}

/**
 * Returns true if a witch is present in the world
 */
function VSLib::Utils::IsWitchPresent()
{
	foreach( witch in ::VSLib.EasyLogic.Zombies.Witches() )
		if ( witch.IsAlive() )
			return true;
	
	return false;
}

/**
 * Returns true if a smoker is present in the world
 */
function VSLib::Utils::IsSmokerPresent()
{
	foreach( smoker in ::VSLib.EasyLogic.Players.OfType(Z_SMOKER) )
		if ( smoker.IsAlive() )
			return true;
	
	return false;
}

/**
 * Returns true if a hunter is present in the world
 */
function VSLib::Utils::IsHunterPresent()
{
	foreach( hunter in ::VSLib.EasyLogic.Players.OfType(Z_HUNTER) )
		if ( hunter.IsAlive() )
			return true;
	
	return false;
}

/**
 * Returns true if a boomer is present in the world
 */
function VSLib::Utils::IsBoomerPresent()
{
	foreach( boomer in ::VSLib.EasyLogic.Players.OfType(Z_BOOMER) )
		if ( boomer.IsAlive() )
			return true;
	
	return false;
}

/**
 * Returns true if a spitter is present in the world
 */
function VSLib::Utils::IsSpitterPresent()
{
	foreach( spitter in ::VSLib.EasyLogic.Players.OfType(Z_SPITTER) )
		if ( spitter.IsAlive() )
			return true;
	
	return false;
}

/**
 * Returns true if a jockey is present in the world
 */
function VSLib::Utils::IsJockeyPresent()
{
	foreach( jockey in ::VSLib.EasyLogic.Players.OfType(Z_JOCKEY) )
		if ( jockey.IsAlive() )
			return true;
	
	return false;
}

/**
 * Returns true if a charger is present in the world
 */
function VSLib::Utils::IsChargerPresent()
{
	foreach( charger in ::VSLib.EasyLogic.Players.OfType(Z_CHARGER) )
		if ( charger.IsAlive() )
			return true;
	
	return false;
}

/**
 * Returns true if a tank is present in the world
 */
function VSLib::Utils::IsTankPresent()
{
	foreach( tank in ::VSLib.EasyLogic.Players.OfType(Z_TANK) )
		if ( tank.IsAlive() )
			return true;
	
	return false;
}

/**
 * Gets the origin vector for the ending saferoom
 */
function VSLib::Utils::GetSaferoomLocation()
{
	local mapname = Director.GetMapName().tolower();
	
	if ( mapname == "c1m1_hotel" )
		return Vector( 2031.436035, 4465.583984, 1184.031250 );
	else if ( mapname == "c3m1_plankcountry" )
		return Vector( -2666.985352, 460.419403, 56.031250 );
	else if ( mapname == "c4m1_milltown_a" )
		return Vector( 3911.232422, -1564.834961, 232.281250 );
	else if ( mapname == "c4m3_sugarmill_b" )
		return Vector( 3668.776123, -1693.819092, 232.281250 );
	else if ( mapname == "c5m4_quarter" )
		return Vector( 1476.493408, -3572.280518, 64.031250 );
	else if ( mapname == "c8m3_sewers" )
		return Vector( 12362.519531, 12528.189453, 16.031250 );
	else if ( mapname == "c10m2_drainage" )
		return Vector( -8597.331055, -5553.929688, -30.968748 );
	else if ( mapname == "c10m3_ranchhouse" )
		return Vector( -2563.044678, -43.700687, 160.031250 );
	else if ( mapname == "c12m1_hilltop" )
		return Vector( -6610.457520, -6730.503906, 348.031250 );
	else if ( mapname == "c13m3_memorialbridge" )
		return Vector( 6117.068848, -6170.154785, 386.031250 );
	else
	{
		foreach( landmark in ::VSLib.EasyLogic.Objects.OfClassname("info_landmark") )
		{
			local dist = ::VSLib.Utils.CalculateDistance(landmark.GetLocation(), ::VSLib.EasyLogic.Players.AnySurvivor().GetSpawnLocation());
			
			if ( dist > 2000 )
			{
				foreach( saferoomDoor in ::VSLib.EasyLogic.Objects.OfClassname("prop_door_rotating_checkpoint") )
				{
					if ( ::VSLib.Utils.CalculateDistance(saferoomDoor.GetLocation(), landmark.GetLocation()) < 2000 )
						return landmark.GetLocation();
				}
			}
		}
	}
}

::VSLib_DirectorDisabled <- false;
::VSLib_Restore_cm_DominatorLimit <- null;
::VSLib_Restore_DominatorLimit <- null;
::VSLib_Restore_cm_MaxSpecials <- null;
::VSLib_Restore_MaxSpecials <- null;
::VSLib_Restore_cm_CommonLimit <- null;
::VSLib_Restore_CommonLimit <- null;
::VSLib_Restore_SmokerLimit <- null;
::VSLib_Restore_BoomerLimit <- null;
::VSLib_Restore_HunterLimit <- null;
::VSLib_Restore_SpitterLimit <- null;
::VSLib_Restore_JockeyLimit <- null;
::VSLib_Restore_ChargerLimit <- null;
::VSLib_Restore_WitchLimit <- null;
::VSLib_Restore_cm_WitchLimit <- null;
::VSLib_Restore_TankLimit <- null;
::VSLib_Restore_cm_TankLimit <- null;
/**
 * Enables the Director
 */
function VSLib::Utils::StartDirector()
{
	if ( !::VSLib_DirectorDisabled )
		return;
	
	DirectorScript.GetDirectorOptions().cm_DominatorLimit = VSLib_Restore_cm_DominatorLimit;
	DirectorScript.GetDirectorOptions().DominatorLimit = VSLib_Restore_DominatorLimit;
	DirectorScript.GetDirectorOptions().cm_MaxSpecials = VSLib_Restore_cm_MaxSpecials;
	DirectorScript.GetDirectorOptions().MaxSpecials = VSLib_Restore_MaxSpecials;
	DirectorScript.GetDirectorOptions().cm_CommonLimit = VSLib_Restore_cm_CommonLimit;
	DirectorScript.GetDirectorOptions().CommonLimit = VSLib_Restore_CommonLimit;
	DirectorScript.GetDirectorOptions().SmokerLimit = VSLib_Restore_SmokerLimit;
	DirectorScript.GetDirectorOptions().BoomerLimit = VSLib_Restore_BoomerLimit;
	DirectorScript.GetDirectorOptions().HunterLimit = VSLib_Restore_HunterLimit;
	DirectorScript.GetDirectorOptions().SpitterLimit = VSLib_Restore_SpitterLimit;
	DirectorScript.GetDirectorOptions().JockeyLimit = VSLib_Restore_JockeyLimit;
	DirectorScript.GetDirectorOptions().ChargerLimit = VSLib_Restore_ChargerLimit;
	DirectorScript.GetDirectorOptions().WitchLimit = VSLib_Restore_WitchLimit;
	DirectorScript.GetDirectorOptions().cm_WitchLimit = VSLib_Restore_cm_WitchLimit;
	DirectorScript.GetDirectorOptions().TankLimit = VSLib_Restore_TankLimit;
	DirectorScript.GetDirectorOptions().cm_TankLimit = VSLib_Restore_cm_TankLimit;
	
	::VSLib_DirectorDisabled <- false;
}

/**
 * Disables the Director
 */
function VSLib::Utils::StopDirector()
{
	if ( ::VSLib_DirectorDisabled )
		return;
	
	if ( "cm_DominatorLimit" in DirectorScript.GetDirectorOptions() )
		VSLib_Restore_cm_DominatorLimit = DirectorScript.GetDirectorOptions().cm_DominatorLimit;
	else
		VSLib_Restore_cm_DominatorLimit = 2;
	if ( "DominatorLimit" in DirectorScript.GetDirectorOptions() )
		VSLib_Restore_DominatorLimit = DirectorScript.GetDirectorOptions().DominatorLimit;
	else
		VSLib_Restore_DominatorLimit = 2;
	if ( "cm_MaxSpecials" in DirectorScript.GetDirectorOptions() )
		VSLib_Restore_cm_MaxSpecials = DirectorScript.GetDirectorOptions().cm_MaxSpecials;
	else
	{
		if ( ::VSLib.Utils.GetBaseMode() == "survival" )
			VSLib_Restore_cm_MaxSpecials = Convars.GetFloat("survival_max_specials");
		else
			VSLib_Restore_cm_MaxSpecials = 2;
	}
	if ( "MaxSpecials" in DirectorScript.GetDirectorOptions() )
		VSLib_Restore_MaxSpecials = DirectorScript.GetDirectorOptions().MaxSpecials;
	else
	{
		if ( ::VSLib.Utils.GetBaseMode() == "survival" )
			VSLib_Restore_MaxSpecials = Convars.GetFloat("survival_max_specials");
		else
			VSLib_Restore_MaxSpecials = 2;
	}
	if ( "cm_CommonLimit" in DirectorScript.GetDirectorOptions() )
		VSLib_Restore_cm_CommonLimit = DirectorScript.GetDirectorOptions().cm_CommonLimit;
	else
		VSLib_Restore_cm_CommonLimit = Convars.GetFloat("z_common_limit");
	if ( "CommonLimit" in DirectorScript.GetDirectorOptions() )
		VSLib_Restore_CommonLimit = DirectorScript.GetDirectorOptions().CommonLimit;
	else
		VSLib_Restore_CommonLimit = Convars.GetFloat("z_common_limit");
	if ( "SmokerLimit" in DirectorScript.GetDirectorOptions() )
		VSLib_Restore_SmokerLimit = DirectorScript.GetDirectorOptions().SmokerLimit;
	else
	{
		if ( ::VSLib.Utils.GetBaseMode() == "survival" )
			VSLib_Restore_SmokerLimit = Convars.GetFloat("survival_max_smokers");
		else if ( ::VSLib.Utils.GetBaseMode() == "versus" )
			VSLib_Restore_SmokerLimit = Convars.GetFloat("z_versus_smoker_limit");
		else
			VSLib_Restore_SmokerLimit = Convars.GetFloat("z_smoker_limit");
	}
	if ( "BoomerLimit" in DirectorScript.GetDirectorOptions() )
		VSLib_Restore_BoomerLimit = DirectorScript.GetDirectorOptions().BoomerLimit;
	else
	{
		if ( ::VSLib.Utils.GetBaseMode() == "survival" )
			VSLib_Restore_BoomerLimit = Convars.GetFloat("survival_max_boomers");
		else if ( ::VSLib.Utils.GetBaseMode() == "versus" )
			VSLib_Restore_BoomerLimit = Convars.GetFloat("z_versus_boomer_limit");
		else
			VSLib_Restore_BoomerLimit = Convars.GetFloat("z_boomer_limit");
	}
	if ( "HunterLimit" in DirectorScript.GetDirectorOptions() )
		VSLib_Restore_HunterLimit = DirectorScript.GetDirectorOptions().HunterLimit;
	else
	{
		if ( ::VSLib.Utils.GetBaseMode() == "survival" )
			VSLib_Restore_HunterLimit = Convars.GetFloat("survival_max_hunters");
		else if ( ::VSLib.Utils.GetBaseMode() == "versus" )
			VSLib_Restore_HunterLimit = Convars.GetFloat("z_versus_hunter_limit");
		else
			VSLib_Restore_HunterLimit = Convars.GetFloat("z_hunter_limit");
	}
	if ( "SpitterLimit" in DirectorScript.GetDirectorOptions() )
		VSLib_Restore_SpitterLimit = DirectorScript.GetDirectorOptions().SpitterLimit;
	else
	{
		if ( ::VSLib.Utils.GetBaseMode() == "survival" )
			VSLib_Restore_SpitterLimit = Convars.GetFloat("survival_max_spitters");
		else if ( ::VSLib.Utils.GetBaseMode() == "versus" )
			VSLib_Restore_SpitterLimit = Convars.GetFloat("z_versus_spitter_limit");
		else
			VSLib_Restore_SpitterLimit = Convars.GetFloat("z_spitter_limit");
	}
	if ( "JockeyLimit" in DirectorScript.GetDirectorOptions() )
		VSLib_Restore_JockeyLimit = DirectorScript.GetDirectorOptions().JockeyLimit;
	else
	{
		if ( ::VSLib.Utils.GetBaseMode() == "survival" )
			VSLib_Restore_JockeyLimit = Convars.GetFloat("survival_max_jockeys");
		else if ( ::VSLib.Utils.GetBaseMode() == "versus" )
			VSLib_Restore_JockeyLimit = Convars.GetFloat("z_versus_jockey_limit");
		else
			VSLib_Restore_JockeyLimit = Convars.GetFloat("z_jockey_limit");
	}
	if ( "ChargerLimit" in DirectorScript.GetDirectorOptions() )
		VSLib_Restore_ChargerLimit = DirectorScript.GetDirectorOptions().ChargerLimit;
	else
	{
		if ( ::VSLib.Utils.GetBaseMode() == "survival" )
			VSLib_Restore_ChargerLimit = Convars.GetFloat("survival_max_chargers");
		else if ( ::VSLib.Utils.GetBaseMode() == "versus" )
			VSLib_Restore_ChargerLimit = Convars.GetFloat("z_versus_charger_limit");
		else
			VSLib_Restore_ChargerLimit = Convars.GetFloat("z_charger_limit");
	}
	if ( "WitchLimit" in DirectorScript.GetDirectorOptions() )
		VSLib_Restore_WitchLimit = DirectorScript.GetDirectorOptions().WitchLimit;
	else
	{
		if ( ::VSLib.Utils.GetBaseMode() == "survival" )
			VSLib_Restore_WitchLimit = 0;
		else
			VSLib_Restore_WitchLimit = 1;
	}
	if ( "cm_WitchLimit" in DirectorScript.GetDirectorOptions() )
		VSLib_Restore_cm_WitchLimit = DirectorScript.GetDirectorOptions().cm_WitchLimit;
	else
	{
		if ( ::VSLib.Utils.GetBaseMode() == "survival" )
			VSLib_Restore_cm_WitchLimit = 0;
		else
			VSLib_Restore_cm_WitchLimit = 1;
	}
	if ( "TankLimit" in DirectorScript.GetDirectorOptions() )
		VSLib_Restore_TankLimit = DirectorScript.GetDirectorOptions().TankLimit;
	else
	{
		if ( ::VSLib.Utils.GetBaseMode() == "survival" )
			VSLib_Restore_TankLimit = 2;
		else
			VSLib_Restore_TankLimit = 1;
	}
	if ( "cm_TankLimit" in DirectorScript.GetDirectorOptions() )
		VSLib_Restore_cm_TankLimit = DirectorScript.GetDirectorOptions().cm_TankLimit;
	else
	{
		if ( ::VSLib.Utils.GetBaseMode() == "survival" )
			VSLib_Restore_cm_TankLimit = 2;
		else
			VSLib_Restore_cm_TankLimit = 1;
	}
	
	DirectorScript.GetDirectorOptions().cm_DominatorLimit <- 0;
	DirectorScript.GetDirectorOptions().DominatorLimit <- 0;
	DirectorScript.GetDirectorOptions().cm_MaxSpecials <- 0;
	DirectorScript.GetDirectorOptions().MaxSpecials <- 0;
	DirectorScript.GetDirectorOptions().cm_CommonLimit <- 0;
	DirectorScript.GetDirectorOptions().CommonLimit <- 0;
	DirectorScript.GetDirectorOptions().SmokerLimit <- 0;
	DirectorScript.GetDirectorOptions().BoomerLimit <- 0;
	DirectorScript.GetDirectorOptions().HunterLimit <- 0;
	DirectorScript.GetDirectorOptions().SpitterLimit <- 0;
	DirectorScript.GetDirectorOptions().JockeyLimit <- 0;
	DirectorScript.GetDirectorOptions().ChargerLimit <- 0;
	DirectorScript.GetDirectorOptions().WitchLimit <- 0;
	DirectorScript.GetDirectorOptions().cm_WitchLimit <- 0;
	DirectorScript.GetDirectorOptions().TankLimit <- 0;
	DirectorScript.GetDirectorOptions().cm_TankLimit <- 0;
	
	::VSLib_DirectorDisabled <- true;
}

/**
 * Removes all weapons from the map (even held ones).
 *
 * edited to remove weapon_spawns and spawn variants as well
 * @authors shotgunefx
 */
function VSLib::Utils::SanitizeWeapons()
{
    EntFire( "weapon_*", "Kill" );
}

/**
 * Removes all held weapons from the map.
 * @authors Rayman1103
 */
function VSLib::Utils::SanitizeHeldWeapons()
{
	EntFire( "weapon_pistol", "Kill" );
	EntFire( "weapon_pistol_magnum", "Kill" );
	EntFire( "weapon_smg", "Kill" );
	EntFire( "weapon_pumpshotgun", "Kill" );
	EntFire( "weapon_autoshotgun", "Kill" );
	EntFire( "weapon_rifle", "Kill" );
	EntFire( "weapon_hunting_rifle", "Kill" );
	EntFire( "weapon_smg_silenced", "Kill" );
	EntFire( "weapon_shotgun_chrome", "Kill" );
	EntFire( "weapon_sniper_military", "Kill" );
	EntFire( "weapon_shotgun_spas", "Kill" );
	EntFire( "weapon_rifle_desert", "Kill" );
	EntFire( "weapon_rifle_ak47", "Kill" );
	EntFire( "weapon_smg_mp5", "Kill" );
	EntFire( "weapon_rifle_sg552", "Kill" );
	EntFire( "weapon_sniper_awp", "Kill" );
	EntFire( "weapon_sniper_scout", "Kill" );
	EntFire( "weapon_grenade_launcher", "Kill" );
	EntFire( "weapon_rifle_m60", "Kill" );
	EntFire( "weapon_melee", "Kill" );
	EntFire( "weapon_chainsaw", "Kill" );
}

/**
 * Removes all held primary weapons from the map.
 * @authors Rayman1103
 */
function VSLib::Utils::SanitizeHeldPrimary()
{
	EntFire( "weapon_smg", "Kill" );
	EntFire( "weapon_pumpshotgun", "Kill" );
	EntFire( "weapon_autoshotgun", "Kill" );
	EntFire( "weapon_rifle", "Kill" );
	EntFire( "weapon_hunting_rifle", "Kill" );
	EntFire( "weapon_smg_silenced", "Kill" );
	EntFire( "weapon_shotgun_chrome", "Kill" );
	EntFire( "weapon_sniper_military", "Kill" );
	EntFire( "weapon_shotgun_spas", "Kill" );
	EntFire( "weapon_rifle_desert", "Kill" );
	EntFire( "weapon_rifle_ak47", "Kill" );
	EntFire( "weapon_smg_mp5", "Kill" );
	EntFire( "weapon_rifle_sg552", "Kill" );
	EntFire( "weapon_sniper_awp", "Kill" );
	EntFire( "weapon_sniper_scout", "Kill" );
	EntFire( "weapon_grenade_launcher", "Kill" );
	EntFire( "weapon_rifle_m60", "Kill" );
}

/**
 * Removes all held secondary weapons from the map.
 * @authors Rayman1103
 */
function VSLib::Utils::SanitizeHeldSecondary()
{
	EntFire( "weapon_pistol", "Kill" );
	EntFire( "weapon_pistol_magnum", "Kill" );
	EntFire( "weapon_melee", "Kill" );
	EntFire( "weapon_chainsaw", "Kill" );
}

/**
 * Removes all held items from the map.
 * @authors Rayman1103
 */
function VSLib::Utils::SanitizeHeldItems()
{
	EntFire( "weapon_pipe_bomb", "Kill" );
	EntFire( "weapon_molotov", "Kill" );
	EntFire( "weapon_vomitjar", "Kill" );
	EntFire( "weapon_upgradepack_incendiary", "Kill" );
	EntFire( "weapon_upgradepack_explosive", "Kill" );
}

/**
 * Removes all held meds from the map.
 * @authors Rayman1103
 */
function VSLib::Utils::SanitizeHeldMeds()
{
	EntFire( "weapon_first_aid_kit", "Kill" );
	EntFire( "weapon_pain_pills", "Kill" );
	EntFire( "weapon_adrenaline", "Kill" );
	EntFire( "weapon_defibrillator", "Kill" );
}

/**
 * Removes all unheld weapons from the map.
 * @authors shotgunefx
 */
function VSLib::Utils::SanitizeAllUnheldWeapons()
{
	local weaponsToRemove =
	{
		weapon_pistol = 0
		weapon_pistol_magnum = 0
		weapon_smg = 0
		weapon_pumpshotgun = 0
		weapon_autoshotgun = 0
		weapon_rifle = 0
		weapon_hunting_rifle = 0
		weapon_smg_silenced = 0
		weapon_shotgun_chrome = 0
		weapon_rifle_desert = 0
		weapon_sniper_military = 0
		weapon_shotgun_spas = 0
		weapon_grenade_launcher = 0
		weapon_rifle_ak47 = 0
		weapon_smg_mp5 = 0
		weapon_rifle_sg552 = 0
		weapon_sniper_awp = 0
		weapon_sniper_scout = 0
		weapon_rifle_m60 = 0
		weapon_melee = 0
		weapon_chainsaw = 0
		weapon_pipe_bomb = 0
		weapon_molotov = 0
		weapon_vomitjar = 0
		weapon_first_aid_kit = 0
		weapon_pain_pills = 0
		weapon_adrenaline = 0
		weapon_defibrillator = 0
		weapon_upgradepack_incendiary = 0
		weapon_upgradepack_explosive = 0
		upgrade_item = 0
		ammo = 0
		weapon_spawn = 0
	}
	
	foreach (wclass, v in weaponsToRemove)
	{
		foreach(wep in ::VSLib.EasyLogic.Objects.OfClassname(wclass))
			if (wep.GetOwnerEntity() == null)
				wep.Kill();
		foreach(wep in ::VSLib.EasyLogic.Objects.OfClassname(wclass+"_spawn")) /*kill spawns as well #shotgunefx*/
			wep.Kill();
	}
}

/**
 * Removes all unheld weapons from the map.
 * @authors Rayman1103
 */
function VSLib::Utils::SanitizeUnheldWeapons()
{
	EntFire( "weapon_spawn", "Kill" );
	EntFire( "weapon_pistol_spawn", "Kill" );
	EntFire( "weapon_pistol_magnum_spawn", "Kill" );
	EntFire( "weapon_smg_spawn", "Kill" );
	EntFire( "weapon_pumpshotgun_spawn", "Kill" );
	EntFire( "weapon_autoshotgun_spawn", "Kill" );
	EntFire( "weapon_rifle_spawn", "Kill" );
	EntFire( "weapon_hunting_rifle_spawn", "Kill" );
	EntFire( "weapon_smg_silenced_spawn", "Kill" );
	EntFire( "weapon_shotgun_chrome_spawn", "Kill" );
	EntFire( "weapon_sniper_military_spawn", "Kill" );
	EntFire( "weapon_shotgun_spas_spawn", "Kill" );
	EntFire( "weapon_rifle_desert_spawn", "Kill" );
	EntFire( "weapon_rifle_ak47_spawn", "Kill" );
	EntFire( "weapon_smg_mp5_spawn", "Kill" );
	EntFire( "weapon_rifle_sg552_spawn", "Kill" );
	EntFire( "weapon_sniper_awp_spawn", "Kill" );
	EntFire( "weapon_sniper_scout_spawn", "Kill" );
	EntFire( "weapon_grenade_launcher_spawn", "Kill" );
	EntFire( "weapon_rifle_m60_spawn", "Kill" );
	EntFire( "weapon_melee_spawn", "Kill" );
	EntFire( "weapon_chainsaw_spawn", "Kill" );
}

/**
 * Removes all unheld primary weapons from the map.
 * @authors Rayman1103
 */
function VSLib::Utils::SanitizeUnheldPrimary()
{
	EntFire( "weapon_spawn", "Kill" );
	EntFire( "weapon_smg_spawn", "Kill" );
	EntFire( "weapon_pumpshotgun_spawn", "Kill" );
	EntFire( "weapon_autoshotgun_spawn", "Kill" );
	EntFire( "weapon_rifle_spawn", "Kill" );
	EntFire( "weapon_hunting_rifle_spawn", "Kill" );
	EntFire( "weapon_smg_silenced_spawn", "Kill" );
	EntFire( "weapon_shotgun_chrome_spawn", "Kill" );
	EntFire( "weapon_sniper_military_spawn", "Kill" );
	EntFire( "weapon_shotgun_spas_spawn", "Kill" );
	EntFire( "weapon_rifle_desert_spawn", "Kill" );
	EntFire( "weapon_rifle_ak47_spawn", "Kill" );
	EntFire( "weapon_smg_mp5_spawn", "Kill" );
	EntFire( "weapon_rifle_sg552_spawn", "Kill" );
	EntFire( "weapon_sniper_awp_spawn", "Kill" );
	EntFire( "weapon_sniper_scout_spawn", "Kill" );
	EntFire( "weapon_grenade_launcher_spawn", "Kill" );
	EntFire( "weapon_rifle_m60_spawn", "Kill" );
}

/**
 * Removes all unheld secondary weapons from the map.
 * @authors Rayman1103
 */
function VSLib::Utils::SanitizeUnheldSecondary()
{
	EntFire( "weapon_spawn", "Kill" );
	EntFire( "weapon_pistol_spawn", "Kill" );
	EntFire( "weapon_pistol_magnum_spawn", "Kill" );
	EntFire( "weapon_melee_spawn", "Kill" );
	EntFire( "weapon_chainsaw_spawn", "Kill" );
}

/**
 * Removes all unheld items from the map.
 * @authors Rayman1103
 */
function VSLib::Utils::SanitizeUnheldItems()
{
	EntFire( "weapon_pipe_bomb_spawn", "Kill" );
	EntFire( "weapon_molotov_spawn", "Kill" );
	EntFire( "weapon_vomitjar_spawn", "Kill" );
	EntFire( "weapon_upgradepack_incendiary_spawn", "Kill" );
	EntFire( "weapon_upgradepack_explosive_spawn", "Kill" );
	EntFire( "upgrade_item", "Kill" );
	EntFire( "ammo", "Kill" );
}

/**
 * Removes all unheld meds from the map.
 * @authors Rayman1103
 */
function VSLib::Utils::SanitizeUnheldMeds()
{
	EntFire( "weapon_first_aid_kit_spawn", "Kill" );
	EntFire( "weapon_pain_pills_spawn", "Kill" );
	EntFire( "weapon_adrenaline_spawn", "Kill" );
	EntFire( "weapon_defibrillator_spawn", "Kill" );
}

/**
 * Removes all miniguns from the map.
 * @authors Rayman1103
 */
function VSLib::Utils::SanitizeMiniguns()
{
	EntFire( "prop_minigun", "Kill" );
	EntFire( "prop_minigun_l4d1", "Kill" );
	EntFire( "prop_mounted_machine_gun", "Kill" );
}

/**
 * Removes common spawn locations.
 * @authors Rayman1103
 */
function VSLib::Utils::RemoveZombieSpawns()
{
	foreach( spawn in ::VSLib.EasyLogic.Objects.OfClassname("info_zombie_spawn") )
	{
		local population = spawn.GetNetPropString( "m_szPopulation" );
		
		if ( population != "church"	&& population != "smoker" && population != "hunter"	&& population != "boomer" && population != "tank" && population != "witch" && population != "witch_bride" && population != "jockey" && population != "charger" && population != "spitter" && population != "new_special" && population != "river_docks_trap" )
			spawn.Kill();
	}
}

/**
 * Removes special infected spawn locations.
 * @authors Rayman1103
 */
function VSLib::Utils::RemoveSpecialSpawns()
{
	foreach( spawn in ::VSLib.EasyLogic.Objects.OfClassname("info_zombie_spawn") )
	{
		local population = spawn.GetNetPropString( "m_szPopulation" );
		
		if ( population == "church"	|| population == "smoker" || population == "hunter"	|| population == "boomer" || population == "tank" || population == "witch" || population == "witch_bride" || population == "jockey" || population == "charger" || population == "spitter" || population == "new_special" || population == "river_docks_trap" )
			spawn.Kill();
	}
}

/**
 * Removes foot lockers.
 * @authors Rayman1103
 */
function VSLib::Utils::RemoveFootLockers()
{
    EntFire( "button_locker-1", "Kill" );
	EntFire( "button_locker-2", "Kill" );
	EntFire( "button_locker-3", "Kill" );
	EntFire( "button_locker-4", "Kill" );
	EntFire( "button_locker-5", "Kill" );
	EntFire( "button_locker-6", "Kill" );
	EntFire( "locker-1", "Kill" );
	EntFire( "locker-2", "Kill" );
	EntFire( "locker-3", "Kill" );
	EntFire( "locker-4", "Kill" );
	EntFire( "locker-5", "Kill" );
	EntFire( "locker-6", "Kill" );
	EntFire( "WorldFootLocker-1", "Kill" );
	EntFire( "WorldFootLocker-2", "Kill" );
	EntFire( "WorldFootLocker-3", "Kill" );
	EntFire( "WorldFootLocker-4", "Kill" );
	EntFire( "WorldFootLocker-5", "Kill" );
	EntFire( "WorldFootLocker-6", "Kill" );
}

/**
 * Disables car alarms.
 * @authors Rayman1103
 */
function VSLib::Utils::DisableCarAlarms()
{
	foreach (glass in ::VSLib.EasyLogic.Objects.OfModel("models/props_vehicles/cara_95sedan_glass_alarm.mdl"))
		glass.Kill();
	
	foreach (glass in ::VSLib.EasyLogic.Objects.OfModel("models/props_vehicles/cara_95sedan_glass.mdl"))
		glass.Input("Enable");
	
	foreach (remark in ::VSLib.EasyLogic.Objects.OfClassname("info_remarkable"))
	{
		local contextsubject = remark.GetNetPropString( "m_szRemarkContext" );
		if ( contextsubject == "remark_caralarm" )
			remark.Input( "Kill" );
	}
	
	EntFire( "prop_car_alarm", "Disable" );
	EntFire( "instructor_impound", "Kill" );
}

/**
 * Returns a table with the local time (second, minute, hour, day, month, year, dayofweek, dayofyear, daylightsavings).
 */
function VSLib::Utils::GetLocalTime()
{
	local tbl = {};
	LocalTime( tbl );
	return tbl;
}


/**
 * Gets the number of survivors currently inside a safe spot.
 */
function VSLib::Utils::GetNumberInSafeSpot()
{
	local survivor = ::VSLib.EasyLogic.Players.AnySurvivor();
	if ( !survivor )
		return;
	
	return ResponseCriteria.GetValue( survivor.GetBaseEntity(), "numberinsafespot" ).tointeger();
}

/**
 * Gets the number of survivors currently outside a safe spot.
 */
function VSLib::Utils::GetNumberOutsideSafeSpot()
{
	local survivor = ::VSLib.EasyLogic.Players.AnySurvivor();
	if ( !survivor )
		return;
	
	return ResponseCriteria.GetValue( survivor.GetBaseEntity(), "numberoutsidesafespot" ).tointeger();
}

/**
 * Get the time since the group was last in combat
 */
function VSLib::Utils::GetTimeSinceGroupInCombat()
{
	local survivor = ::VSLib.EasyLogic.Players.AnySurvivor();
	if ( !survivor )
		return;
	
	return ResponseCriteria.GetValue( survivor.GetBaseEntity(), "timesincegroupincombat" ).tofloat();
}

/**
 * Get the intro actor for The Passing
 */
function VSLib::Utils::GetIntroActor()
{
	local survivor = ::VSLib.EasyLogic.Players.AnySurvivor();
	if ( !survivor )
		return;
	
	return ResponseCriteria.GetValue( survivor.GetBaseEntity(), "introactor" );
}

/**
 * Get the random number for this campaign
 */
function VSLib::Utils::GetCampaignRandomNum()
{
	local survivor = ::VSLib.EasyLogic.Players.AnySurvivor();
	if ( !survivor )
		return;
	
	return ResponseCriteria.GetValue( survivor.GetBaseEntity(), "campaignrandomnum" ).tointeger();
}

/**
 * Returns true if low violence is enabled (-lv)
 */
function VSLib::Utils::IsLowViolence()
{
	local survivor = ::VSLib.EasyLogic.Players.AnySurvivor();
	if ( !survivor )
		return;
	
	return (ResponseCriteria.GetValue( survivor.GetBaseEntity(), "LowViolence" ).tointeger() > 0) ? true : false;
}

/**
 * Gets the number of survivors that are currently in the starting area.
 */
function VSLib::Utils::GetNumberOfSurvivorsInStartArea()
{
	local inStart = 0;
	
	foreach( survivor in ::VSLib.EasyLogic.Players.AliveSurvivors() )
	{
		if ( survivor.IsInStartArea() )
			inStart++;
	}
	
	return inStart;
}

/**
 * Gets the number of survivors that are currently in the checkpoint.
 */
function VSLib::Utils::GetNumberOfSurvivorsInCheckpoint()
{
	local inCheckpoint = 0;
	
	foreach( survivor in ::VSLib.EasyLogic.Players.AliveSurvivors() )
	{
		if ( survivor.IsInCheckpoint() )
			inCheckpoint++;
	}
	
	return inCheckpoint;
}

/**
 * Gets the number of survivors that are currently in a safe spot.
 */
function VSLib::Utils::GetNumberOfSurvivorsInSafeSpot()
{
	local inSafeSpot = 0;
	
	foreach( survivor in ::VSLib.EasyLogic.Players.AliveSurvivors() )
	{
		if ( survivor.IsInSafeSpot() )
			inSafeSpot++;
	}
	
	return inSafeSpot;
}

/**
 * Gets the number of survivors that are currently in a battlefield.
 */
function VSLib::Utils::GetNumberOfSurvivorsInBattlefield()
{
	local inBattlefield = 0;
	
	foreach( survivor in ::VSLib.EasyLogic.Players.AliveSurvivors() )
	{
		if ( survivor.IsInBattlefield() )
			inBattlefield++;
	}
	
	return inBattlefield;
}




// Add a weak reference to the global table.
::Utils <- ::VSLib.Utils.weakref();
//--------------------------------------------------------Super Tanks Utils----------------------------------------------------------------
::arsmg <- 
{
	weapon_rifle = 0, 
	weapon_rifle_ak47 = 0, 
	weapon_rifle_sg552 = 0, 
	weapon_smg_mp5 = 0, 
	weapon_smg = 0, 
	weapon_smg_silenced = 0, 
	weapon_rifle_desert = 0,
	
};
::shotguns <-
{
	weapon_autoshotgun = 0, 
	weapon_pumpshotgun = 0, 
	weapon_shotgun_spas = 0, 
	weapon_shotgun_chrome = 0
};
::snipers <- 
{
	weapon_hunting_rifle = 0,
	weapon_sniper_military = 0, 
	weapon_sniper_awp = 0, 
	weapon_sniper_scout = 0,
	weapon_pistol_magnum = 0
};
::SpawnTankIfnone <- function(ent)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!(Utils.IsFinale()) && Director.GetMapName().tolower() != "c1m1_hotel")
	{
		if(HasTank)
			return false;
		
		local Target = Director.GetHighestFlowSurvivor();
		if(Target != null && Target.IsValid())
		{
			local flow_percent = g_ModeScript.GetCurrentFlowPercentForPlayer(Target);
			if(flow_percent > RandomFloat(75.0, 87.0) && !HasTank && TankSettingOption.Tank_Spawner > 0)
				ZSpawn({ type = 8, pos = Target.TryGetPathableLocationWithin(1500.0)});
		}
	}
	else
		return false
}
::TraceFlakSentry <- function(entity, target)
{
	local traceTable =	
	{
		start = entity.GetOrigin()
		end = target.GetOrigin() + Vector(0,0,44)
		ignore = entity
	}
	TraceLine(traceTable);
	if("enthit" in traceTable)
	{
		return traceTable.enthit.GetOrigin() + Vector(0,0,44);
	}
	if(traceTable.hit)
	{
		return traceTable.pos
	}
	else
	{
		return target.GetOrigin() + Vector(0,0,44);
	}
}
::GetNearbySurvivors <- function(entity, radius = 100.0)
{
	local table = {};
	local ent = null;
	local i = -1;
	while (ent = Entities.FindByClassname(ent, "player"))
	{
		if (ent.IsValid() && ent.GetZombieType() == 9 && !ent.IsDead() && (ent.GetOrigin() - entity.GetOrigin()).Length() < radius)
		{
			table[++i] <- ent;
		}
	}
	return table;
}
::GetPrimaryWeaponName <- function(player)
{
	local invTable = {};
	GetInvTable(player, invTable);

	if(!("slot0" in invTable))
		return null;
		
	local weapon = invTable.slot0;
	
	if(weapon)
		return weapon.GetClassname();
		
	return null;
}
::GetSecondaryWeaponName <- function(player)
{
	local invTable = {};
	GetInvTable(player, invTable);

	if(!("slot1" in invTable))
		return null;
		
	local weapon = invTable.slot1;
	
	if(weapon)
		return weapon.GetClassname();
		
	return null;
}
::GetGlowColor <- function(entity)
{
	local glow = NetProps.GetPropInt(entity, "m_Glow.m_glowColorOverride");
	return abs(glow);
}
::VectorFromQAngle <- function(angles, radius = 1.0)
{
	local function ToRad(angle)
	{
		return (angle * PI) / 180;
	}
	local yaw = ToRad(angles.Yaw());
	local pitch = ToRad(-angles.Pitch());
	local x = radius * cos(yaw) * cos(pitch);
	local y = radius * sin(yaw) * cos(pitch);
	local z = radius * sin(pitch);
	return Vector(x, y, z);
}
::QAngleFromVector <- function(vector, roll = 0)
{
	local function RadianToDegree(angle)
	{
		return angle * 180 / PI
	}
	if(vector.LengthSqr() == 0.0)
	{
		return QAngle(0, 0, roll)
	}  
	local yaw = RadianToDegree(atan(vector.y/vector.x))
	local pitch = -RadianToDegree(atan(vector.z/vector.Length2D()))
	if(vector.x < 0)
	{
		yaw += 180;
	}
   
	return QAngle(pitch, yaw, roll)
}
local move_deley = 0.01; //smallest possible
::MoveEntityForward <- function(entity, endpos, speed)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

    local ent,e_scope,vec_dir,idx;
	ent = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("logic_relay", {});
    ent.ValidateScriptScope();
    e_scope = ent.GetScriptScope();
    vec_dir = endpos - entity.GetOrigin();
    idx = (speed / move_deley).tointeger();
    e_scope.step_a <- idx;
    e_scope.i <- 0;	
    e_scope.end_pos <- endpos;
    e_scope.entity <- entity;
    e_scope.step_b <- Vector(vec_dir.x/idx, vec_dir.y/idx, vec_dir.z/idx);
    e_scope.move <- function() 
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

        if(i++ < step_a) 
		{
            entity.SetOrigin(entity.GetOrigin() + step_b);
        }
        else 
		{
            entity.SetOrigin(end_pos);
			ExecuteEntity(entity);
            self.Kill();
            return 1;
        }
        return move_deley;
    }
    /* AddThinkToEnt */ KirinSTToggle_AddThink(ent, "move");
}
::ExecuteEntity <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local particle_prop =
	{
		classname = "info_particle_system",
		targetname = "prop_exec" + UniqueString(),
		origin = Vector(0, 0, 0),
		angles = Vector(0,0,0),
		effect_name = "",
		start_active = "1"
	}
	local point_h =
	{
		classname = "point_hurt",
		targetname = "hurt_you" + UniqueString(),
		origin = Vector(0,0,0),
		angles = QAngle(0,0,0),
		damage = 0,
		DamageType = 0,
		DamageRadius = 0.0
	}
	if(entity.GetClassname() == "env_sprite")
	{
		if(entity.GetName().find("Ion_sprite") != null)
			entity.Kill();
		return;
	}
	if(entity.GetClassname() == "beam")
	{
		if(entity.GetName().find("Ion_Child_beam") != null)
			entity.Kill();

		return;
	}
	if(entity.GetModelName() == "models/props_debris/concrete_chunk01a.mdl")
	{
		if(entity.GetName().find("meteor_rock") != null)
		{
			local dmg = TankPowerSetting.Meteor.Meteor_Damage;
			if(dmg < 2)
				dmg = 2;
			particle_prop.effect_name = "gas_explosion_fireballsmoke";
			local clone_b = clone particle_prop
			clone_b.effect_name = "gas_explosion_fireball";
			local mt_explode_a = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(particle_prop);
			local mt_explode_b = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(clone_b);
			point_h.damage = dmg;
			point_h.DamageRadius = 220.0;
			point_h.DamageType = 64;
			local p_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(point_h);
			p_hurt.SetOrigin(entity.GetOrigin());
			mt_explode_a.SetOrigin(entity.GetOrigin());
			mt_explode_b.SetOrigin(entity.GetOrigin());
			EmitSoundOn("BaseGrenade.Explode", entity);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, p_hurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, p_hurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, entity);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.5, null, mt_explode_a);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.5, null, mt_explode_b);
		}
		else
			entity.Kill();
		
		return;
	}
	if(entity.GetModelName() == "models/props/cs_militia/militiarock01.mdl")
	{
		local dmg = TankPowerSetting.Meteor.Huge_Meteor_Damage;
		if(dmg < 2)
			dmg = 2;
		particle_prop.effect_name = "explosion_huge";
		point_h.damage = 30;
		point_h.DamageRadius = 800;
		point_h.DamageType = 64;
		local p_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(point_h);
		local dheadmetexplode = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(particle_prop);
		dheadmetexplode.SetOrigin(entity.GetOrigin());
		p_hurt.SetOrigin(entity.GetOrigin());
		EmitSoundOn("BaseGrenade.Explode", entity);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, p_hurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, p_hurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, entity);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.5, null, dheadmetexplode);
		return;
	}
	if(entity.GetModelName() == "models/missiles/f18_agm65maverick.mdl")
	{
		if(entity.GetName().find("scd_missile") != null)
		{
			local scdmisexp = clone EffectTemplate;
			local scdmishurt = clone HurtTemplate;
			scdmisexp.targetname = "scd_mis_explosion" + UniqueString();
			scdmisexp.effect_name = "missile_hit1";
			delete scdmisexp.cpoint1;
			scdmishurt.targetname = "scd_cloud_hurt" + UniqueString();
			scdmishurt.damage = 10;
			scdmishurt.DamageRadius = 180;
			scdmishurt.DamageType = 64;
			local scd_explosion = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_system", scdmisexp);
			scd_explosion.SetOrigin(entity.GetOrigin());
			EmitSoundOn("GrenadeLauncher.Explode", scd_explosion);
			local SCD_MIS_HURT = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("point_hurt", scdmishurt);
			SCD_MIS_HURT.SetOrigin(entity.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0.1, null, SCD_MIS_HURT);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.2, null, SCD_MIS_HURT);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.5, null, scd_explosion);
			for(local i = 0; i < 3; ++i)
			{
				local ScudMark = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("light_dynamic",
				{	
					_light = "0 255 88",
					spotlight_radius = 140,
					distance = 140,
					brightness = 1, 
					style = 6
				});
				local scdcloud = clone EffectTemplate;
				scdcloud.targetname = "scd_toxic_cloud" + UniqueString();
				scdcloud.effect_name = "vomit_jar_c";
				delete scdcloud.cpoint1;
				local SCD_TOXIC_GAS = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_system", scdcloud);
				SCD_TOXIC_GAS.SetOrigin(entity.GetOrigin() + Vector(RandomInt(-200, 200),RandomInt(-200, 200),7));
				ScudMark.SetOrigin(SCD_TOXIC_GAS.GetOrigin());
				local cloudhurt = clone HurtTemplate;
				cloudhurt.targetname = "scd_toxic_hurt" + UniqueString();
				cloudhurt.damage = 3;
				cloudhurt.DamageRadius = 140;
				cloudhurt.DamageType = 0;
				cloudhurt.DamageDelay <- 0.5;
				local CloudHurt = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("point_hurt", cloudhurt);
				CloudHurt.SetOrigin(SCD_TOXIC_GAS.GetOrigin());
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0.1, null, CloudHurt);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 7 - 1, null, CloudHurt);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 7, null, SCD_TOXIC_GAS);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 7, null, ScudMark);						
			}
			entity.Kill();
			return;
		}
		particle_prop.effect_name = "missile_hit1";
		point_h.damage = 5;
		point_h.DamageRadius = 280.0;
		point_h.DamageType = 64;
		local miss_bomb = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(particle_prop);
		miss_bomb.SetOrigin(entity.GetOrigin());
		local p_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(point_h);
		p_hurt.SetOrigin(miss_bomb.GetOrigin());
		EmitSoundOn("weapons/hegrenade/explode3.wav", miss_bomb);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, miss_bomb);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, p_hurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, p_hurt);
		entity.Kill();
		return;
	}
	if(entity.GetModelName() == "models/weapons/melee/w_machete.mdl" || entity.GetModelName() == "models/weapons/melee/w_katana.mdl")
	{
		if(entity.GetName().find("reality_marble_sword") != null)
		{
			local owner = NetProps.GetPropEntity(entity, "m_hOwnerEntity");
			if(owner == null || !owner.IsValid() || owner.IsDead())
			{
				entity.Kill()
				return;
			}
			local ang = owner.GetAngles();
			ang.x = 90;
			entity.SetAngles(ang);
			local vecDir = entity.GetOrigin() + VectorFromQAngle(owner.GetAngles(), 3000.0);
			entity.__KeyValueFromString("targetname", "reality_sword_launching" + UniqueString());
			entity.ValidateScriptScope();
			entity.GetScriptScope().DamageInterval <- function()
			{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

				if(!self.IsValid())
					return 1;
						
				foreach(entity in Objects.AroundRadius(self.GetOrigin(), 54.0))
				{
					if(entity.GetClassname() == "infected" || entity.GetClassname() == "witch")
						entity.Hurt(200, 64);
					if(entity.GetClassname() == "player" && entity.GetBaseEntity() != owner)
						entity.Hurt(1, 2);
				}
				return 0.2;
			}
			/* AddThinkToEnt */ KirinSTToggle_AddThink(entity, "DamageInterval");
			MoveEntityForward(entity, vecDir, 1.2);
			return;
		}
		else if(entity.GetName().find("sword_rain_prop") != null)
		{
			local phurt =
			{
				targetname = "steel_rain" + UniqueString(),
				origin = "0 0 0",
				angles = "0 0 0",
				damage = 2,
				DamageType = 64,
				DamageRadius = 67.0
			}
			local hurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", phurt);
			hurt.SetOrigin(entity.GetOrigin());
			EmitSoundOn("Metal_Barrel.BulletImpact", entity);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, hurt);
			hurt.Kill();
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 3, null, entity);
			return;
		}
		else
			entity.Kill();
		return;
	}
	if(entity.GetClassname() == "info_target")
	{
		if(entity.GetName().find("flak_target") != null)
		{
			local flakbomb = 
			{
				classname = "info_particle_system",
				targetname = "explode_eff" + UniqueString(),
				origin = Vector(0, 0, 0),
				angles = Vector(0,0,0),
				effect_name = "weapon_grenade_explosion",
				start_active = "1"
			}
			local explosionHurt =
			{
				classname = "point_hurt",
				targetname = "hurt_you" + UniqueString(),
				origin = Vector(0,0,0),
				angles = QAngle(0,0,0),
				damage = 4,
				DamageType = 64,
				DamageRadius = 150.0
			}
			local bullet = 
			{
				classname = "info_particle_system",
				targetname = "flak_bullet" + UniqueString(),
				origin = Vector(9999,9999,9999),
				angles = Vector(0,0,0),
				effect_name = "weapon_tracers_explosive",
				start_active = "1"
				cpoint1 = ""
			}
			local t_target = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_target", { targetname = "target_flak_b" + UniqueString(), spawnflags = 0});
			t_target.SetOrigin(entity.GetOrigin());
			bullet.cpoint1 = t_target.GetName();
			local flak_bullet = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(bullet);
			local base_sen = GetSentryBasePosition();
			if(base_sen != null)
			{
				flak_bullet.SetOrigin(base_sen + Vector(-7,8,80));
				local flakdet = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(flakbomb);
				flakdet.SetOrigin(entity.GetOrigin());
				local p_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(explosionHurt);
				p_hurt.SetOrigin(flakdet.GetOrigin());
				EmitSoundOn("weapons/hegrenade/explode3.wav", flakdet);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.25, null, flakdet);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, flak_bullet);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, p_hurt);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, p_hurt);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, t_target);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, entity);
			}
			else
				entity.Kill();
		}
		if(entity.GetName().find("ovl_shif_tow") != null)
		{
			local owner = NetProps.GetPropEntity(entity, "m_hOwnerEntity");
			if(owner.IsValid() && !IsTankDying(owner))
			{
				owner.SetOrigin(entity.GetOrigin());
				CreateSparkCircle(entity, 15, 24, 180.0);
			}
			entity.Kill();
		}
		if(entity.GetName().find("Ion_Child_Target") != null)
			entity.Kill();
		
		return;
	}
	if(entity.GetClassname() == "info_particle_system")
	{
		if(entity.GetName().find("ovl_fire_ball") != null)
		{
			local flame_hurt =
			{
				classname = "point_hurt",
				targetname = "ovl_rain_hurts" + UniqueString(),
				origin = Vector(0,0,0),
				angles = QAngle(0,0,0),
				damage = 4,
				DamageDelay = 0.3,
				DamageType = 8,
				DamageRadius = 110.0
			}
			local FireRain = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(fire_ball);
			local FireRain_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(flame_hurt);
			FireRain.SetOrigin(entity.GetOrigin());
			FireRain_hurt.SetOrigin(FireRain.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.05, FireRain, FireRain_hurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0.05, null, FireRain_hurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.5, null, entity);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 4.5, null, FireRain);
		}
		else if(entity.GetName().find("praise_the_sun") != null)
			entity.GetScriptScope().ReachOuter = true;
		else
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0, null, entity);
	}
	else
		entity.Kill();
}
::RGBtoINT <- function(red, green, blue)
{
	if(typeof(red) != "integer" || typeof(green) != "integer" || typeof(blue) != "integer")
		return;

	return (blue * 65536) + (green * 256) + red;
}
function SetGlowColorInterger(value, entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(value == null || typeof(value) != "string")
		return;
	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;
	
	local r = 255;
	local g = 255;
	local b = 255;
	local SplitColor = [];
	local temp_string = split(value.tostring(), " |,");
	foreach(strings in temp_string)
		SplitColor.append(strings);
		
	if(SplitColor.len() > 0)
	{
		foreach(stings in SplitColor)
		{
			if(stings.find("r") != null)
			{
				stings = stings.slice(1, stings.len());
				local num = stings.tointeger();
				if(num.tostring() == stings && num < 255 && num >= 0)
					r = num;
				continue;
			}
			if(stings.find("g") != null)
			{
				stings = stings.slice(1, stings.len());
				local num = stings.tointeger();
				if(num.tostring() == stings && num < 255 && num >= 0)
					g = num;
				continue;
			}
			if(stings.find("b") != null)
			{
				stings = stings.slice(1, stings.len());
				local num = stings.tointeger();
				if(num.tostring() == stings && num < 255 && num >= 0)
					b = num;
			}
		}
	}
	local type = CustomTankTable[entity.GetScriptScope().TankClassString]["Glow_Type"];
	local Flash = CustomTankTable[entity.GetScriptScope().TankClassString]["Glow_Flashing"];
	if(type < 0)
		type = 1;
	else if(type > 3)
		type = 3;
	/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(r, g, b));
	/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 9999);
	/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", type);
	if(Flash)
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_bFlashing", type);
}
::GetEntityColor <- function(entity)
{
	local color = NetProps.GetPropInt(entity, "m_clrRender");
	return abs(color);
}
::RockAbilities <- function(ent)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!ent.IsValid())
		return false;

	local _r = null;
	while(_r = Entities.FindByClassname(_r, "tank_rock"))
	{
		if(_r != null)
		{
			local owner = NetProps.GetPropEntity(_r, "m_hOwnerEntity");
			local TankScope = owner.GetScriptScope();
			if(owner == ent && ("ShiftTank" in TankScope))
			{
				_r.SetOrigin(Players.RandomAliveSurvivor().GetLocation() + Vector(0,0,24));
			}
			if(("FireTank" in TankScope) || ("HellfireTank" in TankScope) || ("Hellflame" in TankScope))
			{
				_r.SetHealth(500);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Ignite", "", 0.1, null, _r);
			}
		}
		else
			return false;
	}
}
::GetSentryBasePosition <- function()
{
	local ent = null;
	while(ent = Entities.FindByModel(ent, "models/props_urban/roof_tower001.mdl"))
	{
		if(ent.IsValid() && ent.GetName().find("flak_tower") != null)
			return ent.GetOrigin();
	}
}
::GetDistanceToGround <- function(location, entity)
{
	local end_pos = location + Vector(0, 0, -99999);
	local m_trace = { start = location, end = end_pos, ignore = entity, mask = 1174421507 };
	TraceLine(m_trace);
	if (m_trace.enthit == entity || !m_trace.hit)
		return 0.0;
	
	local vec_a = location;
	local vec_b = m_trace.pos;
	local dist = null;
	if (!vec_a || !vec_b)
		dist = -1.0;
	
	dist = (vec_a - vec_b).Length();
	return dist;
}
::GetDistanceUpper <- function(location, entity)
{
	local end_pos = location + Vector(0, 0, 99999);
	local m_trace = { start = location, end = end_pos, ignore = entity, mask = 1174421507 };
	TraceLine(m_trace);
	if (m_trace.enthit == entity || !m_trace.hit)
		return 0.0;
	
	local vec_a = location;
	local vec_b = m_trace.pos;
	local dist = null;
	if (!vec_a || !vec_b)
		dist = -1.0;
	
	dist = (vec_a - vec_b).Length();
	return dist;
}
::SetPositionToGround <- function(location, entity)
{
	return DoTraceLine(location, Vector(0, 0, -1), 2, 100000, 1174421507, entity);
}
::DoTraceLine <- function(start_pos = Vector(), vecDir = Vector(), tr_type = 1, tr_dist = 100000, tr_mask = -1, tr_ignore = null)
{
    local ent;
    local end_pos = start_pos + vecDir.Scale(tr_dist);
    local m_trace =	{ start = start_pos, end = end_pos, ignore = tr_ignore, mask = tr_mask }
    TraceLine(m_trace);
    if (tr_type == 1)
        if (m_trace.hit)
            if ((ent = m_trace.enthit).GetEntityIndex() != 0)
                return ent;
			
    if (tr_type == 2) 
		return m_trace.pos;
	
    return null;
}
::GetEventString <- function(params, field)
{
	if (field in params)
		if (params[field] != "" && params[field] != null)
			return params[field].tostring();
	
	return null;
}
::GetEventInt <- function(params, field)
{
	if (field in params)
		if (params[field] != "" && params[field] != null)
			return params[field].tointeger();
	
	return null;
}
::VoidBody <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local body = null
	while(body = Entities.FindByClassname(body, "survivor_death_model"))
	{
		if(body.IsValid() && (body.GetOrigin() - entity.GetOrigin()).Length() < 250)
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.2, null, body);
	}
	return;
}
::SpawnSingleRandomItem <- function(table, loc)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local function CalculateProbability(list)
	{
		local total_prob = 0;
		foreach(item in list)
		total_prob += item.prob;
		return total_prob;
	}
	local function SpawnItem(CName, ammo, m_type, origin)
	{
		ItemTable <- {}
		if(CName == null)
		{
			return;
		}
		else
		{
			ItemTable <-
			{
				targetname	= "random_spawned_item"
				classname	= CName
				origin		= origin
				angles		= Vector(0, RandomFloat(0, 360), 0)
				solid		= "6"
			}
		}
		local itemEntity = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(ItemTable);
		if(ItemTable.targetname == "random_spawned_item")
		{
			return itemEntity;
		}
		return null;
	}
	local spawnedItem = null;
	local probCount = RandomInt(1, CalculateProbability(table));
	foreach(item in table)
	{
		if((probCount -= item.prob) <= 0)
		{
			spawnedItem = SpawnItem(item.ent, item.ammo, item.melee_type, loc);	
			break;
		}
	}
	return spawnedItem;
}
// ====================================================================================================
// KIRIN HUMAN TANK STATE FIX
// Prevents SuperTank timers/effects from following the same human player entity
// after the Tank dies or respawns as another Special Infected.
// ====================================================================================================
::SuperTankCleanupPatch <- "KirinHumanTankStateFix_v1";

::SuperTankEffectNamePrefixes <- [
	"hellhurt_pillar",
	"hellpillar_eff_m",
	"hellfire_rot",
	"firepillar_eff",
	"fire_pillar_hurt",
	"ovl_particles",
	"ovl_flame_wave",
	"ovl_flamew_hurt",
	"ovl_rain_hurt",
	"ovl_ball_hurt",
	"hellhurt_spot",
	"hellfire_par",
	"ovl_func_rot",
	"rot_propB",
	"ovl_fire_ball",
	"elef_a",
	"elt_hurt_a",
	"elef",
	"elt_hurt_p",
	"thund_stm",
	"ligtning_hurt",
	"sprk_effect",
	"ovl_thnd_hurt",
	"ovl_thndr_target",
	"ovl_elspot_prop",
	"ovl_elspot_hurt",
	"storm_eff",
	"ligthning_particle",
	"tank_ghost",
	"eleprop_",
	"ovl_blacklord",
	"black_hurt",
	"ovl_blacklord_throw",
	"blackhole_lord_par",
	"black_hole",
	"vomit_bomb",
	"ovl_boomlord_prop",
	"ovl_boom_bomb",
	"ovl_boom_spawner",
	"hyperdrive_par",
	"ovl_shift_teleport",
	"ovl_shif_tow",
	"stuck_think",
	"tank_shield",
	"smoke_par",
	"riot_spwn_ovl",
	"infect_fog",
	"inf_hurt",
	"explode_eff",
	"hurt_you",
	"vomit_dhead",
	"ovl_exsive_deto",
	"exsive_ovl_detonator",
	"quake_eff",
	"shaketheearth",
	"phase01_",
	"eq_hurt",
	"eq_outer_hurt_",
	"blood_e",
	"ach_light",
	"ach_fire",
	"Alch_FireBall",
	"Alch_eff",
	"Alch_eff_hurt",
	"ele_skill",
	"ele_burn_reaction",
	"ele_shock_reaction",
	"ele_explosion_reaction",
	"vac_ring_spinner",
	"praise_the_sun",
	"bmet_rock",
	"meteor_rock",
	"meteor_par",
	"reflect_ovl_shield",
	"samsara_par",
	"poison_hurt_",
	"acd_par",
	"acid_hurt",
	"frz_shd",
	"frz_eff",
	"dheadicy_stream",
	"ball_prop",
	"hydrop_",
	"freezing_spot",
	"ath_wave",
	"hurt_you_",
	"dhead_shield_ice",
	"dheadblack_hole",
	"bmet_fire_",
	"bmet_fire",
	"bmet_fire_b",
	"illeff",
	"illu_eff_a",
	"dheadtank_ghost",
	"dheadhurt_you",
	"necro_witch_spawner",
	"necro_par",
	"prop_shaman",
	"sha_hurt",
	"laser_shooter_short",
	"missile_prop",
	"beam",
	"flak_tower",
	"Ion_sprite",
	"Ion_Child_beam",
	"ion_ground_rumble",
	"Ion_Child_Target",
	"Ion_Main_beam",
	"main_ion_spr",
	"main_ion_spr_btm",
	"Ion_shake",
	"laser_beam",
	"laser_def",
	"laser_def_vec",
	"vac_sprite",
	"scd_missile",
	"Beam_Ion_child",
	"beam_ion_fire",
	"beam_ion_target",
	"death_prop",
	"jester_imp",
	"clown_spnw",
	"riot_spwn",
	"admin_tank_witch",
	"ovl_death_prop",
	"ovl_death_cloud",
	"Ball_prop_wind",
	"Ball_prop_windy",
	"wind_eff",
	"reality_marble_sword",
	"sword_guard",
	"sword_rain_prop",
	"sword_bullet_prop",
	"func_rot",
	"poison_ball",
	"leo_effect",
	"leo_spot_effect",
	"riot_spwn_leo",
	"leo_jail_beam",
	"Jail_sprite",
	"leo_jail_target",
	"tank_ovl_shield"
];

::SuperTankRuntimeStateKeys <- [
	"Abusive",
	"AcidTank",
	"AdminTank",
	"ArcanaTank",
	"Berserk",
	"ChainWindy",
	"CorruptedTank",
	"CustName",
	"CustomType",
	"DamageMulti",
	"DeerheadIllusion",
	"DelusionTank",
	"Delusioning",
	"DheadElectricFieldTimer",
	"DheadIcyTimer",
	"DisarmTank",
	"DoomsdayTank",
	"EQRing",
	"ElectricTimer",
	"ElementTank",
	"EverThink",
	"EvericeTank",
	"Exsive",
	"Freezelord",
	"GeneralTank",
	"HasAbilities",
	"HasShield",
	"HellfireTank",
	"Hellflame",
	"HungerTank",
	"HydroTank",
	"ImmTimer",
	"InfectTank",
	"IsFireImmune",
	"IsFortress",
	"IsIllusioning",
	"JesterTank",
	"LegionTank",
	"Lightning",
	"Linker",
	"MechOvl",
	"MeteorCount",
	"MeteorLord",
	"NecOvl",
	"NoxiousTank",
	"NukeTank",
	"Purloiner",
	"ReflectOvl",
	"Reflecting",
	"RuptureTank",
	"SamsaraTank",
	"ShamanTank",
	"Shield",
	"ShieldOvl",
	"ShieldPoint",
	"ShieldTank",
	"ShiftTank",
	"SingularityTank",
	"SpawnOvl",
	"SwatTank",
	"SwiftTank",
	"TankClassString",
	"TankLives",
	"TempestTank",
	"ThunderTank",
	"VenomTank",
	"VoidTank",
	"autholive",
	"bl_atkboost",
	"bl_hpthereshore",
	"bl_speed",
	"blacklord",
	"blood_regen_timer",
	"boomlord",
	"deathlord",
	"dheadtank",
	"er_atkboost",
	"er_hptheshold",
	"er_speed",
	"flashtank",
	"hpthreshold",
	"illuTimes",
	"ovlclass",
	"phantom",
	"shielddown",
	"shieldlord",
	"stforge",
	"wraithtank"
];

::IsTankDying <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return true;

	// Original v7.1 only checked Tank death animations 73/74.
	// A human player's entity is reused after respawn, so a Smoker/Jockey/etc
	// could still look "alive" to old repeating Tank timers.
	if(entity == null || !entity.IsValid())
		return true;

	if(entity.GetClassname() != "player")
		return true;

	if(entity.IsDead())
		return true;

	if(entity.GetZombieType() != 8)
		return true;

	local Anim = NetProps.GetPropInt(entity, "m_nSequence");
	if(Anim == 73 || Anim == 74)
		return true;

	return false;
}

::CleanupSuperTankPlayer <- function(entity, force = false)
{
	if(entity == null || !entity.IsValid() || entity.GetClassname() != "player")
		return false;

	entity.ValidateScriptScope();
	local scope = entity.GetScriptScope();
	local owned = ("SuperTankRuntimeOwner" in scope);

	if(!owned && !force)
		return false;

	// Remove only attached entities whose targetname belongs to this SuperTank
	// addon. This avoids deleting Flashlight or other addon entities parented
	// to the same player.
	local child = Entities.First();
	while(child != null)
	{
		local next = Entities.Next(child);

		if(child != entity && child.IsValid() && child.GetMoveParent() == entity)
		{
			local childName = child.GetName();
			local remove = false;

			if(childName != null && childName.len() > 0)
			{
				foreach(prefix in ::SuperTankEffectNamePrefixes)
				{
					if(childName.find(prefix) == 0)
					{
						remove = true;
						break;
					}
				}
			}

			if(remove)
				DoEntFire("!self", "KillHierarchy", "", 0, null, child);
		}

		child = next;
	}

	// Restore player properties commonly modified by SuperTank abilities.
	NetProps.SetPropInt(entity, "m_Glow.m_glowColorOverride", 0);
	NetProps.SetPropInt(entity, "m_Glow.m_nGlowRange", 0);
	NetProps.SetPropInt(entity, "m_Glow.m_iGlowType", 0);
	NetProps.SetPropInt(entity, "m_Glow.m_bFlashing", 0);
	NetProps.SetPropFloat(entity, "m_flLaggedMovementValue", 1.0);

	entity.__KeyValueFromInt("rendermode", 0);
	DoEntFire("!self", "Alpha", "255", 0, null, entity);
	DoEntFire("!self", "Color", "255 255 255", 0, null, entity);

	// Clear only keys owned by SuperTank. Do not clear the whole script scope,
	// because other VScript addons may store state on the same player entity.
	foreach(key in ::SuperTankRuntimeStateKeys)
	{
		if(key in scope)
			delete scope[key];
	}

	if("SuperTankRuntimeOwner" in scope)
		delete scope.SuperTankRuntimeOwner;

	return true;
}
::IsTankUsingThrow <- function(entity)
{
	local Anim = NetProps.GetPropInt(entity, "m_nSequence");
	if(Anim == 49 || Anim == 50 || Anim == 51)
	{
		return true;
	}
	return false;
}
::GetHostPlayer <- function()
{
	local mgr = null;
	if(mgr = Entities.FindByClassname(null, "terror_player_manager"))
	{
		local idx = 1;
		while(idx < NetProps.GetPropArraySize(mgr, "m_listenServerHost"))
		{
			if (NetProps.GetPropIntArray(mgr, "m_listenServerHost", idx))
				return PlayerInstanceFromIndex(idx);
			idx++;
		}
	}
	return null;
}
::showhud <- function(player, tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local hud = TankSettingOption.Tank_Health_Bar > 0 ? true:false;
	if(!IsTankDying(tank) && hud)
	{
		local HealthBar = GetTankType(tank) +" Tank HP: "+Utils.BuildProgressBar(100, tank.GetHealth(), tank.GetMaxHealth(), "|", "-")+"\n"+tank.GetHealth()+"/"+tank.GetMaxHealth();
		ClientPrint(player,4,HealthBar);
	}
}
::CreateSparkCircle <- function(entity, num, ang, dist)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;
	
	if(!IsTankDying(entity))
	{
		local dmg = TankPowerSetting.Swift.Overlord_Lightning_Damage;
		if(dmg < 2)
			dmg = 2;
		local elecprop = 
		{
			targetname = "ovl_shift_elec" + UniqueString(),
			origin = "9999 9999 999",
			angles = "0 0 0",
			effect_name = "electrical_arc_01_system",
			start_active = "1"
			cpoint1 = ""
		}
		local elt_hurt =
		{
			targetname = "ovl_shift_ele_hurt" + UniqueString(),
			origin = "9999 9999 999",
			angles = "0 0 0",
			damage = dmg,
			DamageType = 8,
			DamageRadius = 110.0
		}
		local elecprop_a = 
		{
			targetname = "ovl_shift_spark" + UniqueString(),
			origin = "9999 9999 999",
			angles = "0 0 0",
			effect_name = "sparks_generic_random",
			start_active = "1"
		}
		local _ang = 0;
		for(local i = 0; i < num; i++)
		{
			local spark = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", elecprop);
			local spark_gen = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", elecprop_a);
			local spark_hurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", elt_hurt)
			local pos = (entity.GetOrigin() + Vector(0,0,10)) + VectorFromQAngle(entity.GetAngles() + QAngle(0,_ang,0), dist);
			spark.SetOrigin(pos);
			spark_gen.SetOrigin(pos);
			spark_hurt.SetOrigin(spark.GetOrigin());
			_ang += ang;
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, spark_hurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, spark);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, spark_gen);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, spark_hurt);
			EmitSoundOn("ambient.electrical_zap_1", entity);
		}					
	}
}
::GetTankSpawnName <- function(string)
{
	local Name = null;
	local list = [];
	local TankTable = null;
	if(string == "def")
		TankTable = TankList;
	else
		TankTable = CustomList;
	
	foreach(idx, val in TankTable)
	{
		if(val == 1)
			continue;
		if(!(idx in list))
			list.append(idx);
	}
	if(list.len() > 0)
	{
		Name = list[RandomInt(0, list.len() - 1)];
		TankTable[Name] = 1;
	}
	else
	{
		foreach(idx, val in TankTable)
			TankTable[idx] = 0;
		return null;
	}
	if(Name == null)
	{
		foreach(idx, val in TankTable)
			TankTable[idx] = 0;
		return null;
	}
	if(!CheckDifficulty(Name, string))
	{
		return GetTankSpawnName(string);
	}
	return Name;
}
::UpdateTankList <- function()
{
	foreach(Tank, idx in TankSettingsTable)
	{
		foreach(key, val in idx)
		{
			if(key != "Enable")
				continue;
			if(TankSettingsTable[Tank][key])
			{
				if(!(Tank in TankList))
					TankList[Tank] <- 0;
			}
			else
			{
				if(Tank in TankList)
					delete TankList[Tank];
			}
		}
	}
	foreach(Tank, idx in CustomTankTable)
	{
		foreach(key, val in idx)
		{
			if(key != "Enable")
				continue;
			if(CustomTankTable[Tank][key])
			{
				if(!(Tank in CustomList))
					CustomList[Tank] <- 0;
			}
			else
			{
				if(Tank in CustomList)
					delete CustomList[Tank];
			}
		}
	}
	EntFire("worldspawn", "RunScriptCode", "g_ModeScript.UpdateTankList()", 2, null);
}
::CheckDifficulty <- function(TankClass, string)
{
	if(TankClass == null)
		return true;
	local TankTable = null;
	if(string == "def")
		TankTable = TankSettingsTable;
	else
		TankTable = CustomTankTable;
	local diff = GetDifficultyString().tolower();
    local DiffTable = 
    {
		"impossible" : 4,
		"hard" : 3,
		"normal" : 2,
		"easy" : 1,
	}
	local iDiff = DiffTable[diff];
	local TankDiff = null;
	local arr = [];
	foreach(key, idx in TankTable[TankClass])
	{
		if(key != "Difficulty_Appearance")
			continue;
		TankDiff = TankTable[TankClass][key];
		local sDiff = split(TankDiff.tostring().tolower(), "abcdefghijklmnopqrstuvwxyz _|-./+");
		foreach(value in sDiff)
		{
			if(!(value in arr))
				arr.append(value);
		}
	}
	if(arr.len() > 0)
	{
		if(arr.find("5") != null || arr.find("0") != null)
			return true;
		foreach(letter in arr)
		{
			if(letter.tointeger() == iDiff)
				return true;
		}
		return false;
	}
	return false;
}
::GetRandomInteger <- function(length)
{
	local val = (rand() % length);
	return val;
}
::GetTankType <- function(tank)
{
	local ent = GetEntityColor(tank);
	local TankScope = tank.GetScriptScope();
	
	if(("ArcanaTank" in TankScope))
		return "Arcana";
	if("TankClassString" in TankScope)
	{
		local name = TankScope.CustName;
		return name;
	}
	if(ent == 10046721)
	{
		if(("ovlclass" in TankScope))
			return "Aegisbreaker";
		if(!("IsFortress" in TankScope))
			return "Shield";
		else
			return "Fortress";
	}
	if(ent == 39322)
	{
		if(("ovlclass" in TankScope))
			return "Voidwalker";
		if(!("SwiftTank" in TankScope))
			return "Shift";
		else
			return "Swift";
	}
	if(ent == 12566464)
	{
		if(("ovlclass" in TankScope))
			return "Eventhorizon";
		if(!("SingularityTank" in TankScope))
			return "Black Hole";
		else
			return "Singularity";
	}
	if(ent == 39246)
	{
		if(("ovlclass" in TankScope))
			return "Cataclysm";
		if(!("CorruptedTank" in TankScope))
			return "Boomer";
		else
			return "Corrupted";
	}
	if(ent == 26317)
	{
		if(!("DelusionTank" in TankScope))
			return "Illusion";
		else
			return "Delusion";
	}
	if(ent == 3355648)
	{
		if(("ovlclass" in TankScope))
			return "Thunderwrath";
		if(!("ThunderTank" in TankScope))
			return "Lightning";
		else
			return "Thunderstorm"
	}
	if(ent == 8355712)
	{
		if(("ovlclass" in TankScope))
			return "Soulrender";
		if(!("VoidTank" in TankScope))
			return "Death";
		else
			return "Void";
	}
	if(ent == 10066177)
	{
		if(("ovlclass" in TankScope))
			return "Inferno";
		if(!("HellfireTank" in TankScope))
			return "Fire";
		else
			return "Hellfire";
	}
	if(ent == 10461088)
	{
		if(("ovlclass" in TankScope))
			return "Broodlord";
		if(!("GeneralTank" in TankScope))
			return "Spawner";
		else
			return "General";
	}
	if(ent == 52225)
	{
		if(!("InfectTank" in TankScope))
			return "Injury";
		else
			return "Infectious";
	}
	if(ent == 13369345)
	{
		if(("ovlclass" in TankScope))
			return "Annihilator";
		if(!("NukeTank" in TankScope))
			return "Explosive";
		else
			return "Nuke";
	}
	if(ent == 13395457)
	{
		if(!("DisruptiveTank" in TankScope))
			return "Earthquake";
		else
			return "Disruptive Tank";
	}
	if(ent == 16777018)
	{
		if(!("HungerTank" in TankScope))
			return "Bloodlust";
		else
			return "Bloodhunger";
	}
	if(ent == 10027162)
	{
		if(!("ElementTank" in TankScope))
			return "Alchemist";
		else
			return "Elementalist";
	}
	if(ent == 8453889)
	{
		if(("ovlclass" in TankScope))
			return "Amageddon";
		if(!("DoomsdayTank" in TankScope))
			return "Meteor";
		else
			return "Doomsday";
	}
	if(ent == 4276546)
	{
		if(("ovlclass" in TankScope))
			return "Mirrorbane";
		if(!("DisarmTank" in TankScope))
			return "Reflector";
		else
			return "Disarm";
	}
	if(ent == 16777114)
	{
		if(("ovlclass" in TankScope))
			return "Eternaldread";
		if(!("SamsaraTank" in TankScope))
			return "Immortal";
		else
			return "Samsara";
	}
	if(ent == 16738048)
	{
		if(!("NoxiousTank" in TankScope))
			return "Acid";
		else
			return "Corrosive";
	}
	if(ent == 154)
	{
		if(("ovlclass" in TankScope))
			return "Frostreaper";
		if(!("HydroTank" in TankScope))
			return "Freezing";
		else
			return "Hydrofrost";
	}
	if(ent == 16724890)
	{
		if(("ovlclass" in TankScope))
			return "Gravecaller";
		if(!("ShamanTank" in TankScope))
			return "Necromancer";
		else
			return "Shaman";
	}
	if(ent == 7829365)
	{
		if(("ovlclass" in TankScope))
			return "Aetherion";
		if(!("LegionTank" in TankScope))
			return "Mech";
		else
			return "Legion";
	}
	if(ent == 6750055)
	{
		if(!("JesterTank" in TankScope))
			return "Trickster";
		else
			return "Jester";
	}
	if(ent == 19866)
	{
		if(!("Abusive" in TankScope) && !("EvericeTank" in TankScope))
			return "Admin";
		else if(("EvericeTank" in TankScope))
			return "Everice";
		else
			return "Abusive";
	}
	if(("phantom" in TankScope))
		return "Phantom";
	
	if(("wraithtank" in TankScope))
		return "Wraith";
	
	if(ent == 1 && ("dheadtank" in TankScope))
		return "Authority";
		
	if(ent == 16757607)
	{
		if(!("Berserk" in TankScope))
			return "Enrage";
		else
			return "Berserker";
	}
	if(ent == 8388608)
	{
		if(!("TempestTank" in TankScope))
			return "Wind";
		else
			return "Tempest";
	}
	if(ent == 10395288)
	{
		if(!("stforge" in TankScope))
			return "Steelweaver";
		else
			return "Steelforge";
	}
	if(ent == 13436166)
	{
		if(!("Purloiner" in TankScope))
			return "Thief";
		else
			return "Purloiner";
	}
	if(ent == 16713472)
	{
		if(!("Linker" in TankScope))
			return "Binder";
		else
			return "Linker";
	}
	if(ent == 6750132)
	{
		if(!("VenomTank" in TankScope))
			return "Poison";
		else
			return "Venomous";
	}
	if(ent == 263173)
	{
		if(!("SwatTank" in TankScope))
			return "Police";
		else
			return "SWAT";
	}
	if(("deathlord" in TankScope))
		return "Soulrender";
	
	if(("blacklord" in TankScope))
		return "Eventhorizon";

	else
		return "Regular";
}
::GetCustomTankAbilities <- function(TankID, ent, type)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(ent == null || !ent.IsValid() || IsTankDying(ent) || TankID == null || !(TankID in CustomTankTable))
		return;
	ent.ValidateScriptScope();
	local TankScope = ent.GetScriptScope();
	local arr = [];
	foreach(idx, key in CustomTankTable[TankID])
	{
		if(idx != "Powers")
			continue;
		if(typeof(CustomTankTable[TankID][idx]) == "bool" && !CustomTankTable[TankID][idx])
		{
			arr = false;
			break;
		}
		idx = split(key, " ,|-");
		foreach(string in idx)
		{
			if(!(string in arr))
				arr.append(string.tolower());
		}
	}
	if(typeof(arr) == "bool" && !arr)
		return;

	local timerA = null;
	local timerB = null;
	local kirinCustomOverlordRegistered = false;
	if(arr.len() > 0)
	{
		TankScope.HasAbilities <- {};
		foreach(string in arr)
		{
			if(string.find("_common") == null && string.find("_variant") == null && string.find("_overlord") == null)
				string = string + "_" + type;
			if(string.find("death") != null)
			{
				TankScope.HasAbilities["Death"] <- true;
				if(string.find("overlord") != null)
				{
					if(!kirinCustomOverlordRegistered){ OverlordLimit++; kirinCustomOverlordRegistered = true; }
					TankScope.deathlord <- true; 
					TankScope.ovlclass <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, DeathCurse, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, DeathHole, ent);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_customAbility", 0);
				}
				else if(string.find("variant") != null)
				{
					local Smoke = 
					{
						classname = "info_particle_system",
						targetname = "storm_eff" + UniqueString(),
						origin = Vector(0, 0, 0),
						angles = Vector(0,0,0),
						effect_name = "smoke_window",
						start_active = "1"
					}
					for(local i = 0; i < 2; i++)
					{
						local smk = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(Smoke);
						smk.SetOrigin(ent.GetOrigin() + Vector(0,10,-10));
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, ent, smk);
					}
					TankScope.VoidTank <- true;
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_customAbility", 0);
				}
				else
				{
					local MoveSpeed = TankPowerSetting.Death.Death_Move_Speed;
					if(MoveSpeed < 0.3)
						MoveSpeed = 0.3;
					/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(ent, "m_flLaggedMovementValue",MoveSpeed);
				}
				continue;
			}
			if(string.find("fire") != null)
			{
				TankScope.HasAbilities["Fire"] <- true;
				if(string.find("overlord") != null)
				{
					if(!kirinCustomOverlordRegistered){ OverlordLimit++; kirinCustomOverlordRegistered = true; }
					timerA = TankPowerSetting.Fire.Overlord_Fire_Rains_Interval;
					timerB = TankPowerSetting.Fire.Overlord_Flame_Cloack_Interval;
					if(timerA < 1)
						timerA = 1;
					if(timerB < 0.1)
						timerB = 0.1;
					TankScope.Hellflame <- true;
					TankScope.ovlclass <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, FireRains, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, FlameSpin, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerB, true, FlameCloack, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, HellFlameWave, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, OverlordParticles, ent);
				}
				else if(string.find("variant") != null)
				{
					timerA = TankPowerSetting.Fire.Hellfire_Flame_Pillar_Interval;
					timerB = TankPowerSetting.Fire.Flame_Cloack_Interval;
					if(timerA <= 0)
						timerA = 0.1;
					if(timerB <= 0.3)
						timerB = 0.3;
					TankScope.HellfireTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, HellfirePillar, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer((timerB - 0.2), true, FlameCloack, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, FlameParticleEffect, ent);
				}
				else
				{
					timerA = TankPowerSetting.Fire.Fire_Tank_Burning_Ground_Interval;
					timerB = TankPowerSetting.Fire.Flame_Cloack_Interval
					if(timerA <= 5)
						timerA = 5;
					if(timerB <= 0)
						timerB = 0.1;
					TankScope.FireTank <- true;
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Ignite", "", 0.2, null, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, FireGround, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerB, true, FlameCloack, ent);
				}
				continue;
			}
			if(string.find("shield") != null)
			{
				TankScope.HasAbilities["Shield"] <- true;
				if(string.find("overlord") != null)
				{
					local SpawnTable = 
					{
						model = "models/props_unique/airport/atlas_break_ball.mdl",
						targetname = "tank_ovl_shield" + UniqueString(),
						solid = 61,
						rendermode = 3,
						origin = Vector(0, 0, 0),
						angles = "0 0 0"
					}
					local sp = TankPowerSetting.Shield.Overlord_Shield_Point;
					if(sp < 10)
						sp = 10;
					if(!kirinCustomOverlordRegistered){ OverlordLimit++; kirinCustomOverlordRegistered = true; }
					TankScope.ovlclass <- true;
					TankScope.shieldlord <- true;
					TankScope.ShieldOvl <- sp;
					local shield = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("prop_dynamic", SpawnTable);
					shield.SetOrigin(ent.GetOrigin() + Vector(0, 0, -120));
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, ent, shield);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 0", 0, null, shield);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "150", 0, null, shield);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, shield);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.3, true, LetMeProtectYou, {tank = ent, prop = shield});
				}
				else if(string.find("variant") != null)
				{
					TankScope.IsFortress <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.3, false, ActivateShield, ent);
				}
				else
				{
					TankScope.ShieldTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.3, false, ActivateShield, ent);
				}
				continue;
			}
			if(string.find("swift") != null)
			{
				TankScope.HasAbilities["Swift"] <- true;
				if(string.find("overlord") != null)
				{
					if(!kirinCustomOverlordRegistered){ OverlordLimit++; kirinCustomOverlordRegistered = true; }
					timerA = TankPowerSetting.Swift.Overlord_Teleport_Interval;
					if(timerA < 3)
						timerA = 3;
					TankScope.flashtank <- true; 
					TankScope.ovlclass <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(7, true, TeleportToSomeone, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, ShiftToward, ent);
					/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(ent, "m_flLaggedMovementValue", 1.35);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_customAbility", 0);
				}
				else if(string.find("variant") != null)
				{
					timerA = TankPowerSetting.Swift.Shift_Teleport_Interval;
					if(timerA <= 3)
						timerA = 3;
					TankScope.ShiftTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, Hyperdrive, ent);
				}
				else
				{
					local speed = TankPowerSetting.Swift.Move_Speed;
					if(speed < 1)
						speed = 1;
					TankScope.SwiftTank <- true;
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "g_MapScript.SwiftImpact(self)", 0.5, null, ent);
					/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(ent, "m_flLaggedMovementValue", speed);
				}
				continue;
			}
			if(string.find("acid") != null)
			{
				TankScope.HasAbilities["Acid"] <- true;
				timerA = TankPowerSetting.Acid.Acid_Droplet_Interval;
				if(string.find("variant") != null || string.find("overlord") != null)
				{
					TankScope.NoxiousTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, BurningAcid, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, AcidPath, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, AcidArea, ent);
				}
				else
				{
					timerA = TankPowerSetting.Acid.Acid_Droplet_Interval;
					if(timerA < 0.1)
						timerA = 0.1;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, BurningAcid, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, AcidPath, ent);
				}
				continue;
			}
			if(string.find("black_hole") != null)
			{
				TankScope.HasAbilities["BlackHole"] <- true;
				if(string.find("overlord") != null)
				{
					if(!kirinCustomOverlordRegistered){ OverlordLimit++; kirinCustomOverlordRegistered = true; }
					TankScope.ovlclass <- true;
					TankScope.blacklord <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, DeathBlackHole, ent);
					ent.__KeyValueFromInt("rendermode", 3);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "230", 0, null, ent);
				}
				else if(string.find("variant") != null)
				{
					local Black_hole_prop = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(blackhole_prop);
					Black_hole_prop.SetOrigin(ent.GetOrigin() + Vector(0,0,-120));
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 0", 0, null, Black_hole_prop);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "10", 0, null, Black_hole_prop);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, Black_hole_prop, Black_hole_prop);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(Black_hole_prop, "m_Glow.m_iGlowType", 3);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, ent, Black_hole_prop);
					TankScope.SingularityTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.02, true, SingularityEventHorizon, ent);
				}
				else
				{
					timerA = TankPowerSetting.Black_Hole.Black_Hole_Interval;
					if(timerA < 5)
						timerA = 5;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, ActivateBlackHole, ent);
				}
				continue;
			}
			if(string.find("boomer") != null)
			{
				TankScope.HasAbilities["Vomit"] <- true;
				if(string.find("overlord") != null)
				{
					if(!kirinCustomOverlordRegistered){ OverlordLimit++; kirinCustomOverlordRegistered = true; }
					timerA = TankPowerSetting.Boomer.Overlord_Vomit_Interval;
					if(timerA < 5)
						timerA = 5;
					TankScope.boomlord <- true; 
					TankScope.ovlclass <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, VomitOverlord, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, VomitOverlord, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(18, true, SpawnBoomerOverlord, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, SpawnBoomerOverlord, ent);
					
				}
				else if(string.find("variant") != null)
				{
					timerA = TankPowerSetting.Boomer.Corrupted_Vomit_Interval;
					if(timerA < 1)
						timerA = 1
					TankScope.CorruptedTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, VomitBomb, ent);
				}
				else
					TankScope.VomitCommon <- true;
				continue;
			}
			if(string.find("illusion") != null)
			{
				TankScope.HasAbilities["illusion"] <- true;
				if(string.find("variant") != null || string.find("overlord") != null)
				{         
					TankScope.DelusionTank <- true;
					TankScope.Delusioning <- false;
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_customAbility", 0);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, CreateDelusion, {tank = ent, colorid = SplitColor(CustomTankTable[TankScope.TankClassString]["Skin_Color"])});
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, DelusionGhostProp, {tank = ent, colorid = SplitColor(CustomTankTable[TankScope.TankClassString]["Skin_Color"])});
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(8, false, StartIllusionDoppel, {tank = ent, colorid = SplitColor(CustomTankTable[TankScope.TankClassString]["Skin_Color"])});
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(20, true, StartIllusionDoppel, {tank = ent, colorid = SplitColor(CustomTankTable[TankScope.TankClassString]["Skin_Color"])});
				}
				else
				{
					TankScope.IsIllusioning <- KirinSTToggle_ScopeValue(TankScope, "IsIllusioning", false);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_customAbility", 0);
				}
				continue;
			}
			if(string.find("lightning") != null)
			{
				TankScope.HasAbilities["Thunder"] <- true;
				if(string.find("overlord") != null)
				{
					timerA = TankPowerSetting.Lightning.Overlord_Electrocute_Interval;
					if(timerA < 1)
						timerA = 1;
					if(!kirinCustomOverlordRegistered){ OverlordLimit++; kirinCustomOverlordRegistered = true; }
					TankScope.Lightning <- true;
					TankScope.ovlclass <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, LightningZap, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, ThunderStorm, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1.0, false, ElectricFieldOverlord, ent);
				}
				else if(string.find("variant") != null)
				{
					timerA = TankPowerSetting.Lightning.Electric_Mine_Interval;
					timerB = TankPowerSetting.Lightning.Zap_Interval;
					if(timerA <= 0)
						timerA = 0.1;
					if(timerB <= 0)
						timerB = 0.1;
					TankScope.ThunderTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.2, false, ThunderZap, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, ElectricMineField, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerB, true, Electrocute, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, LightningParent, ent);
				}
				else
				{
					local timerA = TankPowerSetting.Lightning.Zap_Interval;
					if(timerA <= 0)
						timerA = 0.1;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, LightningParent, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, Electrocute, ent);
				}
				continue;
			}
			if(string.find("explosive") != null)
			{
				TankScope.HasAbilities["explosion"] <- true;
				local timerA = TankPowerSetting.Explosive.Explosion_Interval;
				if(timerA < 5)
					timerA = 5;
				if(string.find("overlord") != null)
				{
					if(!kirinCustomOverlordRegistered){ OverlordLimit++; kirinCustomOverlordRegistered = true; }
					TankScope.ovlclass <- true;
					TankScope.Exsive <- true;
					if(SelfBomb == null)
						SelfBomb <- /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("env_explosion", exploder);
					timerA = TankPowerSetting.Explosive.Overlord_Moving_Explosion_Interval;
					if(timerA < 5)
						timerA = 5;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, ExplosivePath, ent);
				}
				else if(string.find("variant") != null)
				{
					timerB = TankPowerSetting.Explosive.Nuke_Explosion_Interval;
					if(timerB < 5)
						timerB = 5;
					TankScope.NukeTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer((timerA - 1), true, MeguminExplosion, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerB, true, MeguminExplosions, ent);
				}
				else
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, MeguminExplosion, ent);
				continue;
			}
			if(string.find("spawner") != null)
			{
				TankScope.HasAbilities["spawner"] <- true;
				local MaxMinions = 0;
				local DScript = DirectorScript.GetDirectorOptions()
				if(string.find("overlord") != null)
				{
					timerA = TankPowerSetting.Spawner.Overlord_Spawn_Minions_Interval;
					if(timerA < 5)
						timerA = 5;
					if(!kirinCustomOverlordRegistered){ OverlordLimit++; kirinCustomOverlordRegistered = true; }
					TankScope.ovlclass <- true;
					TankScope.SpawnOvl <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, SpawnOvlMinion, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1.0, true, SpawnOvlDirector, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(11, true, CommandInfected, ent);
				}
				else if(string.find("variant") != null)
				{
					MaxMinions = TankPowerSetting.Spawner.General_Max_Minions;
					timerA = TankPowerSetting.Spawner.General_Spawn_Minions_Interval;
					if(MaxMinions < 1)
						MaxMinions = 1;
					if(timerA < 1)
						timerA = 1;
					if("MaxSpecials" in DScript)
						DScript.MaxSpecials = MaxMinions;
					else if(!("MaxSpecials" in DScript))
						DScript.MaxSpecials <- MaxMinions;
						
					if("DominatorLimit" in DScript)
						DScript.DominatorLimit = 4;
					else if(!("DominatorLimit" in DScript))
						DScript.DominatorLimit <- 4;
					TankScope.GeneralTank <- true;
					foreach(_inf in Objects.OfClassnameWithin("infected", ent.GetOrigin(), 4000.0))
					{
						_inf.BotAttack(Utils.GetRandValueFromArray(Players.Survivors()));
					}
					DScript.MaxSpecials = MaxMinions;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, SpawnMinions, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(11, true, CommandInfected, ent);
				}
				else
				{
					MaxMinions = TankPowerSetting.Spawner.Spawner_Max_Minions;
					timerA = TankPowerSetting.Spawner.Spawner_Spawn_Minions_Interval;
					if(timerA < 1)
						timerA = 1;
					if(MaxMinions <= 0)
						MaxMinions = 1;
					if("MaxSpecials" in DScript)
						DScript.MaxSpecials = MaxMinions;
					else if(!("MaxSpecials" in DScript))
						DScript.MaxSpecials <- MaxMinions;
						
					if("DominatorLimit" in DScript)
						DScript.DominatorLimit = 4;
					else if(!("DominatorLimit" in DScript))
						DScript.DominatorLimit <- 4;
					foreach(_inf in Objects.OfClassnameWithin("infected", ent.GetOrigin(), 4000.0))
					{
						_inf.BotAttack(Utils.GetRandValueFromArray(Players.Survivors()));
					}
					DScript.MaxSpecials = MaxMinions;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, SpawnMinions, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(14, true, CommandInfected, ent);
				}
				continue;
			}
			if(string.find("injury") != null)
			{
				TankScope.HasAbilities["injury"] <- true;
				local timerA = TankPowerSetting.Injury.Black_Fog_Interval;
				if(timerA <= 0)
					timerA = 0.1;
				
				if(string.find("variant") != null || string.find("overlord") != null)
				{
					TankScope.InfectTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, FogEffect, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, CreateInfectFog, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, InfectiousArea, ent);
				}
				else
				{
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, FogEffect, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, CreateInfectFog, ent);
				}
				continue;
			}
			if(string.find("earthquake") != null)
			{
				TankScope.HasAbilities["EQ"] <- true;
				timerA = TankPowerSetting.Earthquake.Earthquake_Interval;
				timerB = TankPowerSetting.Earthquake.Rupture_Seismic_Wave_Interval;
				if(timerB < 5)
					timerB = 5;
				if(timerA < 5)
					timerA = 5;
				if(string.find("variant") != null || string.find("overlord") != null)
				{
					TankScope.EQRing <- 0;
					TankScope.RuptureTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, EarthquakeEffectInner, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerB, true, DisruptionWorld, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, RuptureEffect, ent);
				}
				else
				{
					TankScope.EQRing <- 0;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, EarthquakeEffectInner, ent);
				}
				continue;
			}
			if(string.find("bloodlust") != null)
			{
				TankScope.HasAbilities["blood"] <- true;
				if(string.find("variant") != null || string.find("overlord") != null)
				{
					timerA = TankPowerSetting.Bloodlust.Bloodhunger_Health_Regen_Interval;
					timerB = TankPowerSetting.Bloodlust.Bloodhunger_Drain_Health_Interval;
					if(timerA < 0.1)
						timerA = 0.1;
					if(timerB < 0.1)
						timerB = 0.1;
					TankScope.HungerTank <- true;
					/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(ent, "m_flLaggedMovementValue", 1.2);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, HungerRegenHP, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerB, true, DrainHealth, ent);
				}
				else
				{
					timerA = TankPowerSetting.Bloodlust.Bloodlust_Health_Regen_Cooldown;
					if(timerA < 1)
						timerA = 1;
					TankScope.bl_atkboost <- 0;
					TankScope.bl_speed <- 1.0;
					TankScope.bl_hpthereshore <- 0.8;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, StartRegenHP, ent);
				}
			}
			if(string.find("alchemist") != null)
			{
				TankScope.HasAbilities["alchemist"] <- true;
				if(string.find("variant") != null || string.find("overlord") != null)
				{
					timerA = TankPowerSetting.Alchemist.Elementalist_Skill_Interval;
					if(timerA < 5)
						timerA = 5;
					TankScope.ElementTank <- true;
					ElementSkills(ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, ElementSkills, ent);
				}
				else
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, AlchemistEffect, ent);
			}
			if(string.find("meteor") != null)
			{
				TankScope.HasAbilities["meteor"] <- true;
				if(string.find("overlord") != null)
				{
					timerA = TankPowerSetting.Meteor.Overlord_Meteor_Rain_Interval;
					if(timerA < 0.1)
						timerA = 0.1;
					if(!kirinCustomOverlordRegistered){ OverlordLimit++; kirinCustomOverlordRegistered = true; }
					TankScope.ovlclass <- true;
					TankScope.MeteorLord <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, MeteorStormOverlord, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(20, true, StartMeteor, ent);
					TankScope.MeteorCount <- 0;
				}
				else if(string.find("variant") != null)
				{
					timerA = TankPowerSetting.Meteor.Meteor_Interval;
					timerB = TankPowerSetting.Meteor.Doomsday_Meteor_Rain_Interval;
					if((timerA - 1) < 0.1)
						timerA = 0.1;
					if(timerB < 0.1)
						timerB = 0.1;
					TankScope.DoomsdayTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, StartMeteor, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerB, true, MeteorStorm, ent);
					TankScope.MeteorCount <- 0;
				}
				else
				{
					timerA = TankPowerSetting.Meteor.Meteor_Interval;
					if(timerA < 0.1)
						timerA = 0.1;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, StartMeteor, ent);
					TankScope.MeteorCount <- 0;
				}
				continue;
			}
			if(string.find("immortal") != null) 
			{
				TankScope.HasAbilities["immortal"] <- true;
				if(string.find("overlord") != null)
				{
					if(!kirinCustomOverlordRegistered){ OverlordLimit++; kirinCustomOverlordRegistered = true; }
					local BaseTime = TankPowerSetting.Immortal.Overlord_Base_Timer;
					local dmult = TankPowerSetting.Immortal.Immortal_Timer_Difficulty_Multiply;
					local diff = 0;
					local sDiff = GetDifficultyString().tolower();
					if(sDiff == "easy")
						diff = 0;
					else if(sDiff == "normal")
						diff += dmult * 1;
					else if(sDiff == "hard")
						diff += dmult * 2;
					else
						diff += dmult * 3;
					
					TankScope.ImmTimer <- BaseTime + (BaseTime * diff);
					TankScope.ovlclass <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, true, Immortality, ent);
					ClientPrint(null, 5, "Immortal Timer: " + (BaseTime + (BaseTime * diff)));
				}
				else if(string.find("variant") != null)
				{
					local SamsaraLight = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("light_dynamic",
					{	_light = "204 204 0"
						spotlight_radius = 300
						distance = 300
						brightness = 1
						style = 6
					});
					local lives = TankPowerSetting.Immortal.Samsara_Lives;
					if(lives < 1)
						lives = 1;
					TankScope.SamsaraTank <- true;
					TankScope.TankLives <- lives;
					TankScope.DamageMulti <- 1;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, true, Nirvana, ent);
				}
				else
				{
					local BaseTime = TankPowerSetting.Immortal.Immortal_Base_Timer;
					local dmult = TankPowerSetting.Immortal.Immortal_Timer_Difficulty_Multiply;
					local diff = 0;
					local sDiff = GetDifficultyString().tolower();
					if(sDiff == "easy")
						diff = 0;
					else if(sDiff == "normal")
						diff += dmult * 1;
					else if(sDiff == "hard")
						diff += dmult * 2;
					else
						diff += dmult * 3;
					
					TankScope.ImmTimer <- BaseTime + (BaseTime * diff);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, true, Immortality, ent);
					ClientPrint(null, 5, "Immortal Time: " + "\x03" + (BaseTime + (BaseTime * diff)));
				}
				continue;
			}
			if(string.find("reflector") != null)
			{
				TankScope.HasAbilities["reflect"] <- true;
				if(string.find("overlord") != null)
				{
					if(!kirinCustomOverlordRegistered){ OverlordLimit++; kirinCustomOverlordRegistered = true; }
					TankScope.ovlclass <- true;
					TankScope.ReflectOvl <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.3, false, ReflecShieldOvl, ent);
				}
				else if(string.find("variant") != null)
				{
					TankScope.DisarmTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, DisarmShield, ent);
				}
				else
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, ReflectShield, ent);
				continue;	
			}
			if(string.find("freezing") != null)
			{
				TankScope.HasAbilities["freezing"] <- true;
				if(string.find("overlord") != null)
				{
					if(!kirinCustomOverlordRegistered){ OverlordLimit++; kirinCustomOverlordRegistered = true; }
					TankScope.ovlclass <- true;
					TankScope.Freezelord <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, FreezingAuraOvl, ent);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_customAbility", 0);
					/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(ent, "m_flLaggedMovementValue", 1.25);
				}
				else if(string.find("variant") != null)
				{
					timerA = TankPowerSetting.Freezing.Hydro_Circular_Bomb_Interval;
					if(timerA < 5)
						timerA = 5;
					TankScope.HydroTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, HydroBomb, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.02, false, FreezingTankSet, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.6, false, FreezingAura, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, HydroImapct, ent);
				}
				else
				{
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.02, false, FreezingTankSet, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.6, false, FreezingAura, ent);
				}
				continue;
			}
			if(string.find("mech") != null)
			{
				TankScope.HasAbilities["mecha"] <- true;
				local timerA = TankPowerSetting.Mech.Air_Strike_Interval;
				if(timerA < 5)
					timerA = 5;
				local timerC = null;
				if(string.find("overlord") != null)
				{
					if(!kirinCustomOverlordRegistered){ OverlordLimit++; kirinCustomOverlordRegistered = true; }
					TankScope.ovlclass <- true;
					TankScope.MechOvl <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, CreateIonCannon, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, BeamIon, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, LaserDefense, ent);
				}
				else if(string.find("variant") != null)
				{
					timerB = TankPowerSetting.Mech.Legion_Laser_Tower_Interval;
					timerC = TankPowerSetting.Mech.Legion_Flak_Tower_Interval;
					if(timerB < 5)
						timerB = 5;
					if(timerC < 5)
						timerC = 5;
					TankScope.LegionTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, LegionLaserShort, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerB, true, LegionLaserBeam, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerC, true, LegionFlaskSentry, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, LegionAirStrike, ent);
				}
				else
				{
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, LegionLaserShort, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(13.5, true, LegionLaserBeam, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, LegionAirStrike, ent);
				}
				continue;
			}
			if(string.find("necromancer") != null)
			{
				TankScope.HasAbilities["nec"] <- true;
				if(string.find("overlord") != null)
				{
					if(!kirinCustomOverlordRegistered){ OverlordLimit++; kirinCustomOverlordRegistered = true; }
					TankScope.ovlclass <- true;
					TankScope.NecOvl <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.3, true, NecroOvlAura, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, CallUndead, ent);
				}
				else if(string.find("variant") != null)
				{
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, NecroSmoke, ent);
					TankScope.ShamanTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.25, true, ShamanBuff, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, CallUndead, ent)
				}
				else
				{
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.3, true, NecromancerAura, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, NecroSmoke, ent);
				}
				continue;
			}
			if(string.find("trickster") != null)
			{
				TankScope.HasAbilities["trick"] <- true;
				if(string.find("variant") != null || string.find("overlord") != null)
				{
					TankScope.JesterTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, JesterRoulette, ent);
				}
				else
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, JesterRoulette, ent);
				continue;
			}
			if(string.find("admin") != null)
			{
				TankScope.HasAbilities["admin"] <- true;
				if(string.find("variant") != null || string.find("overlord") != null)
				{
					TankScope.Abusive <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, AdminCommands, ent);
				}
				else
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, CuteCommands, ent);
				continue;
			}
			if(string.find("phantom") != null)
			{
				TankScope.HasAbilities["phantom"] <- true;
				if(string.find("variant") != null || string.find("overlord") != null)
				{
					TankScope.wraithtank <- true;
					ent.__KeyValueFromInt("rendermode", 3);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_customAbility", 0);
					/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(ent, "m_flLaggedMovementValue", 1.2);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "30", 0.1, null, ent);
				}
				else
				{
					ent.__KeyValueFromInt("rendermode", 3);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_customAbility", 0);
					/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(ent, "m_flLaggedMovementValue", 1.25);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "80", 0.1, null, ent);
					TankScope.phantom <- true;
				}
				continue;
			}
			if(string.find("enrage") != null)
			{
				TankScope.HasAbilities["enrage"] <- true;
				if(string.find("variant") != null || string.find("overlord") != null)
				{
					TankScope.Berserk <- true;
					TankScope.er_atkboost <- 0.0;
					TankScope.er_speed <- 1.3;
					TankScope.er_hptheshold <- 0.9;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.15, true, EnrageMeter, ent);
					/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(ent, "m_flLaggedMovementValue", 1.3);
				}
				else
				{
					TankScope.er_atkboost <- 0;
					TankScope.er_speed <- 1.0;
					TankScope.er_hptheshold <- 0.8;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.15, true, EnrageMeter, ent);
				}
				continue;
			}
			if(string.find("wind") != null)
			{
				TankScope.HasAbilities["wind"] <- true;
				if(string.find("variant") != null || string.find("overlord") != null)
				{
					timerA = TankPowerSetting.Wind.Tempest_Wind_Current_Interval;
					if(timerA < 3)
						timerA = 3;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, SetUpWindTank, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, SetUpStormTank, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, ReleaseWindyPowaaaaa, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.3, true, StormCurrentPowa, ent);
					TankScope.TempestTank <- true;
					TankScope.ChainWindy <- 0;
					/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(ent, "m_flLaggedMovementValue", 1.15);
				}
				else
				{
					timerA = TankPowerSetting.Wind.Wind_Tank_Current_Interval;
					if(timerA < 1)
						timerA = 1;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, SetUpWindTank, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, ReleaseWindyPowaaaaa, ent);
				}
				continue;
			}
			if(string.find("steelweaver") != null)
			{
				TankScope.HasAbilities["steel"] <- true;
				if(string.find("variant") != null || string.find("overlord") != null)
				{
					timerA = TankPowerSetting.Steelweaver.Forge_Flying_Weapons_Interval;
					if(timerA < 0)
						timerA = 0.1;
					TankScope.stforge <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, SwordGuardian, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, GateOfBabylon, ent);
				}
				else
				{
					timerA = TankPowerSetting.Steelweaver.Weaver_Skill_Interval;
					if(timerA < 5)
						timerA = 5;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, SwordGuardian, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, RealityMarble, ent);
				}
				continue;
			}
			if(string.find("thief") != null)
			{
				TankScope.HasAbilities["thief"] <- true;
				if(string.find("variant") != null || string.find("overlord") != null)
					TankScope.Purloiner <- true;
				continue;
			}
			if(string.find("binder") != null)
			{
				TankScope.HasAbilities["binder"] <- true;
				if(string.find("variant") != null || string.find("overlord") != null)
				{
					TankScope.LinkerVictim <- {};
					TankScope.Linker <- 0;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.2, true, GetLinker, ent);
				}
				else
				{
					TankScope.BinderVictim <- {};
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.2, true, GetBinder, ent);
				}
				continue;
			}
			if(string.find("poison") != null)
			{
				TankScope.HasAbilities["poison"] <- true;
				if(string.find("variant") != null || string.find("overlord") != null)
				{
					TankScope.VenomTank <- true;
					VenomTankSetup(ent);
				}
				continue;
			}
			if(string.find("police") != null)
			{
				TankScope.HasAbilities["police"] <- true;
				if(string.find("variant") != null || string.find("overlord") != null)
				{
					TankScope.SwatTank <- true;
					TankScope.hpthreshold <- 0.75;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, PoliceSetting, ent);
				}
				else
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, PoliceSetting, ent);
			}
		}
	}
}
::CalculateShieldPoint <- function(entity, weapons)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local TankScope = entity.GetScriptScope();
	if(("ShieldOvl" in TankScope))
	{
		if(TankScope.ShieldOvl > 0)
		{
			if(weapons.GetClassname() in arsmg)
				TankScope.ShieldOvl -= RandomFloat(0.5, 0.8);
			else if(weapons.GetClassname() in shotguns)
				TankScope.ShieldOvl -= RandomFloat(0.88, 1.0);
			else if(weapons.GetClassname() in snipers)
				TankScope.ShieldOvl -= RandomFloat(2.5, 3.5);
			else if(weapons.GetClassname() == "weapon_melee")
				TankScope.ShieldOvl -= 0.5;
			else if(weapons.GetClassname() == "weapon_rifle_m60")
				TankScope.ShieldOvl -= RandomFloat(2.22, 3.33);
			else if(weapons.GetClassname() == "weapon_grenade_launcher")
				TankScope.ShieldOvl -= 13.5;
			else
				TankScope.ShieldOvl -= RandomFloat(0.2, 0.35);
		}
		else if(TankScope.ShieldOvl <= 0)
			TankScope.ShieldOvl = 0;
		return;
	}
	if(("Shield" in TankScope) && TankScope.Shield > 0)
	{
		if(weapons.GetClassname() in arsmg)
			TankScope.Shield -= RandomFloat(0.5, 0.8);
		else if(weapons.GetClassname() in shotguns)
			TankScope.Shield -= RandomFloat(0.88, 0.93);
		else if(weapons.GetClassname() in snipers)
			TankScope.Shield -= RandomFloat(2.5, 3.5);
		else if(weapons.GetClassname() == "weapon_melee")
			TankScope.Shield -= 1;
		else if(weapons.GetClassname() == "weapon_rifle_m60")
			TankScope.Shield -= RandomFloat(2.22, 3.33);
		else if(weapons.GetClassname() == "weapon_grenade_launcher")
			TankScope.Shield -= 13.5;
		else
			TankScope.Shield -= RandomFloat(0.2, 0.35);
	}
}
::SplitColor <- function(string)
{
	local r = 255;
	local g = 255;
	local b = 255;
	local SplitColor = [];
	local temp_string = split(string.tostring(), " |,");
	foreach(strings in temp_string)
		SplitColor.append(strings);
		
	if(SplitColor.len() > 0)
	{
		foreach(stings in SplitColor)
		{
			if(stings.find("r") != null)
			{
				stings = stings.slice(1, stings.len());
				local num = stings.tointeger();
				if(num.tostring() == stings && num < 255 && num >= 0)
					r = num;
				continue;
			}
			if(stings.find("g") != null)
			{
				stings = stings.slice(1, stings.len());
				local num = stings.tointeger();
				if(num.tostring() == stings && num < 255 && num >= 0)
					g = num;
				continue;
			}
			if(stings.find("b") != null)
			{
				stings = stings.slice(1, stings.len());
				local num = stings.tointeger();
				if(num.tostring() == stings && num < 255 && num >= 0)
					b = num;
			}
		}
	}
	else
		return null;
	return r.tostring() + " " + g.tostring() + " " + b.tostring();
}
::IsBeingPinned <- function(entity)
{
	if(!entity.IsValid())
		return;
	
	if(NetProps.GetPropInt(entity, "m_jockeyAttacker") > 0)
		return true;
	if(NetProps.GetPropInt(entity, "m_isHangingFromTongue") > 0)
		return true;
	if(NetProps.GetPropInt(entity, "m_pummelAttacker") > 0)
		return true;
	if(NetProps.GetPropInt(entity, "m_pounceAttacker") > 0)
		return true;
	if(NetProps.GetPropInt(entity, "m_carryAttacker") > 0)
		return true;
	if(NetProps.GetPropInt(entity, "m_tongueOwner") > 0)
		return true;
	
	return false;
}
::EffectTemplate <-
{
	targetname = ""
	origin = "0 0 0",
	angles = "0 0 0",
	effect_name = "",
	start_active = "1",
	cpoint1 = ""
}
::HurtTemplate <-
{
	targetname = "",
	origin = "0 0 0",
	angles = "0 0 0",
	damage = 0,
	DamageType = 0,
	DamageRadius = 0
}
::PDynamicProp <-
{
	targetname = ""
	solid = 61
	rendermode = 3
	model = "models/props_debris/concrete_chunk01a.mdl"
	origin = "9999 9999 9999"
	angles = "0 0 0"
	disablereceiveshadows = 0,
	disableshadows = 0,
	renderamt = 0
}
::rotator <-
{
	fanfriction = 100,
	maxspeed = 100,
	solid = 61,
	targetname = ""
	origin = "0 0 0",
	angles = "0 0 0",
	rendermode = 0,
	spawnflags = 1,
}
::GlowSprite <-
{
	targetname = ""
	disablereceiveshadows = 0,
	fademindist = -1,
	spawnflags = 1,
	scale = 1.5,
	framerate = 10,
	rendermode = 3,
	GlowProxySize = 3.5,
	HDRColorScale = 0.9,
	rendercolor = "255 128 0",
	renderamt = 190,
	model = "sprites/light_glow03_nofog.vmt"
}
::LightDynamic <-
{	
	_light = "0 255 88",
	spotlight_radius = 200,
	distance = 200,
	brightness = 1, 
	style = 6
};
/*
::TransformMatrix <- function(loc, rot, scale)
{
	local roll = rot.z * PI / 180;
	local pitch = rot.x * PI / 180;
	local yaw = rot.y * PI / 180;
	
	local RY = base(
	[
		[1.0, 0, 0, 0], 
		[0, cos(roll), -sin(roll), 0], 
		[0, sin(roll), cos(roll) ,	0], 
		[0, 0, 0, 1.0]
	], 4, 4); //Roll
	
	local RX = base(
	[
		[cos(pitch), 0, sin(pitch), 0], 
		[0, 1.0, 0, 0], 
		[-sin(pitch), 0, cos(pitch), 0], 
		[0, 0, 0, 1.0]
	], 4, 4); //Pitch
	
	local RZ = base(
	[
		[cos(yaw), -sin(yaw), 0, 0], 
		[sin(yaw), cos(yaw), 0, 0], 
		[0, 0, 1.0, 0], 
		[0, 0, 0, 1.0]
	], 4, 4);//Yaw
	
	local _scaleMatrix = base(
	[
		[scale.x, 0, 0, 0], 
		[0, scale.y, 0, 0], 
		[0, 0, scale.z, 0], 
		[0, 0, 0, 1.0] 
	], 4, 4);
	
	local _locMatrix = base(
	[
		[1.0, 0, 0, loc.x], 
		[0, 1.0, 0, loc.y ], 
		[0, 0, 1.0, loc.z	], 
		[0, 0, 0, 1.0]
	], 4, 4);
	 
	local MatMult = MatrixMultiply((RY, RX), RZ);
	if(MatMult != null)
		return MatMult;
}
::AnglesEqual <- function(ang1, ang2, precision = 0.0001)
{
	local quat = QuaternionMultiply(ang1.ToQuat(), ang2.ToQuat().Invert())
	return quat.Dot(Quaternion(0,0,0,1)) >= 1 - precision;
}
::QuaternionMultiply <- function(qa1, qa2)
{
	local x = (qa1.w * qa2.x) + (qa1.x * qa2.w) + (qa1.y * qa2.z) - (qa1.z * qa2.y);
	local y = (qa1.w * qa2.y) - (qa1.x * qa2.z) + (qa1.y * qa2.w) + (qa1.z * qa2.x);
	local z = (qa1.w * qa2.z) + (qa1.x * qa2.y) - (qa1.y * qa2.x) + (qa1.z * qa2.w);
	local w = (qa1.w * qa2.w) - (qa1.x * qa2.x) - (qa1.y * qa2.y) - (qa1.z * qa2.z);
	return Quaternion(x, y, z, w);
}
::OrbitalMoveStep <- function(loc1, loc2, speed = 1.5) 
{
	local dist = (loc1 - loc2).Length();
    local ang = angle(loc1, loc2);
    loc2.x += speed * cos(ang);
    loc2.y += speed * sin(ang);

    local orbitRadius = dist;
    local orbitSpeed = 0.05;
    local px = loc1.x + orbitRadius * cos(ang + orbitSpeed);
    local py = loc1.y + orbitRadius * sin(ang + orbitSpeed);

    return Vector(px, py, loc2.z);
}
*/