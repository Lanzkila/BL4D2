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
 * Wraps Valve's HUD system.
 */
if (!("HUD" in ::VSLib))
{
	::VSLib.HUD <-
	{
		_hud = { Fields = {} }
	}
}

/**
 * Text alignment enumerator
 */
::TextAlign <- {
	Left = g_ModeScript.HUD_FLAG_ALIGN_LEFT
	Center = g_ModeScript.HUD_FLAG_ALIGN_CENTER
	Right = g_ModeScript.HUD_FLAG_ALIGN_RIGHT
}

/**
 * Determine VGUI panel defaults
 * \todo @TODO Read from "hudscriptedmode.res" if possible and serialize data from that
 */
local _vguiBaseRes = { width = 640, height = 480 };
::_panelt <- {};
_panelt[g_ModeScript.HUD_RIGHT_TOP] <- { xpos = 400, ypos = 12, width = 120, height = 25  };
_panelt[g_ModeScript.HUD_RIGHT_BOT] <- { xpos = 400, ypos = 40, width = 120, height = 25  };
_panelt[g_ModeScript.HUD_MID_TOP] <- { xpos = 260, ypos = 12, width = 120, height = 25  };
_panelt[g_ModeScript.HUD_MID_BOT] <- { xpos = 260, ypos = 40, width = 120, height = 25  };
_panelt[g_ModeScript.HUD_LEFT_TOP] <- { xpos = 120, ypos = 12, width = 120, height = 25  };
_panelt[g_ModeScript.HUD_LEFT_BOT] <- { xpos = 120, ypos = 40, width = 120, height = 25  };
_panelt[g_ModeScript.HUD_TICKER] <- { xpos = 120, ypos = 70, width = 400, height = 20  };
_panelt[g_ModeScript.HUD_MID_BOX] <- { xpos = 260, ypos = 12, width = 120, height = 53  };
_panelt[g_ModeScript.HUD_FAR_LEFT] <- { xpos = 30, ypos = 12, width = 75, height = 25  };
_panelt[g_ModeScript.HUD_FAR_RIGHT] <- { xpos = 535, ypos = 12, width = 75, height = 25  };
_panelt[g_ModeScript.HUD_SCORE_TITLE] <- { xpos = 100, ypos = 140, width = 440, height = 40  };
_panelt[g_ModeScript.HUD_SCORE_1] <- { xpos = 100, ypos = 210, width = 440, height = 20  };
_panelt[g_ModeScript.HUD_SCORE_2] <- { xpos = 100, ypos = 240, width = 440, height = 20  };
_panelt[g_ModeScript.HUD_SCORE_3] <- { xpos = 100, ypos = 270, width = 440, height = 20  };
_panelt[g_ModeScript.HUD_SCORE_4] <- { xpos = 100, ypos = 300, width = 440, height = 20  };

/**
 * Store HUD variables in the global table
 */
::HUD_RIGHT_TOP <- g_ModeScript.HUD_RIGHT_TOP;
::HUD_RIGHT_BOT <- g_ModeScript.HUD_RIGHT_BOT;
::HUD_MID_TOP <- g_ModeScript.HUD_MID_TOP;
::HUD_MID_BOT <- g_ModeScript.HUD_MID_BOT;
::HUD_LEFT_TOP <- g_ModeScript.HUD_LEFT_TOP;
::HUD_LEFT_BOT <- g_ModeScript.HUD_LEFT_BOT;
::HUD_TICKER <- g_ModeScript.HUD_TICKER;
::HUD_MID_BOX <- g_ModeScript.HUD_MID_BOX;
::HUD_FAR_LEFT <- g_ModeScript.HUD_FAR_LEFT;
::HUD_FAR_RIGHT <- g_ModeScript.HUD_FAR_RIGHT;
::HUD_SCORE_TITLE <- g_ModeScript.HUD_SCORE_TITLE;
::HUD_SCORE_1 <- g_ModeScript.HUD_SCORE_1;
::HUD_SCORE_2 <- g_ModeScript.HUD_SCORE_2;
::HUD_SCORE_3 <- g_ModeScript.HUD_SCORE_3;
::HUD_SCORE_4 <- g_ModeScript.HUD_SCORE_4;

::HUD_FLAG_PRESTR <- g_ModeScript.HUD_FLAG_PRESTR;
::HUD_FLAG_POSTSTR <- g_ModeScript.HUD_FLAG_POSTSTR;
::HUD_FLAG_BEEP <- g_ModeScript.HUD_FLAG_BEEP;
::HUD_FLAG_BLINK <- g_ModeScript.HUD_FLAG_BLINK;
::HUD_FLAG_COUNTDOWN_WARN <- g_ModeScript.HUD_FLAG_COUNTDOWN_WARN;
::HUD_FLAG_NOBG <- g_ModeScript.HUD_FLAG_NOBG;
::HUD_FLAG_ALLOWNEGTIMER <- g_ModeScript.HUD_FLAG_ALLOWNEGTIMER;
::HUD_FLAG_NOTVISIBLE <- g_ModeScript.HUD_FLAG_NOTVISIBLE;
::HUD_FAR_RIGHT <- g_ModeScript.HUD_FAR_RIGHT;
::HUD_FLAG_ALIGN_LEFT <- g_ModeScript.HUD_FLAG_ALIGN_LEFT;
::HUD_FLAG_ALIGN_CENTER <- g_ModeScript.HUD_FLAG_ALIGN_CENTER;
::HUD_FLAG_ALIGN_RIGHT <- g_ModeScript.HUD_FLAG_ALIGN_RIGHT;
::HUD_FLAG_TEAM_SURVIVORS <- g_ModeScript.HUD_FLAG_TEAM_SURVIVORS;
::HUD_FLAG_TEAM_INFECTED <- g_ModeScript.HUD_FLAG_TEAM_INFECTED;
::HUD_FLAG_AS_TIME <- g_ModeScript.HUD_FLAG_AS_TIME;
::HUD_FLAG_TEAM_MASK <- g_ModeScript.HUD_FLAG_TEAM_MASK;

::HUD_SPECIAL_TIMER0 <- g_ModeScript.HUD_SPECIAL_TIMER0;
::HUD_SPECIAL_TIMER1 <- g_ModeScript.HUD_SPECIAL_TIMER1;
::HUD_SPECIAL_TIMER2 <- g_ModeScript.HUD_SPECIAL_TIMER2;
::HUD_SPECIAL_TIMER3 <- g_ModeScript.HUD_SPECIAL_TIMER3;
::HUD_SPECIAL_MAPNAME <- g_ModeScript.HUD_SPECIAL_MAPNAME;
::HUD_SPECIAL_MODENAME <- g_ModeScript.HUD_SPECIAL_MODENAME;
::HUD_SPECIAL_COOLDOWN <- g_ModeScript.HUD_SPECIAL_COOLDOWN;
::HUD_SPECIAL_ROUNDTIME <- g_ModeScript.HUD_SPECIAL_ROUNDTIME;


// Timer enums to be used with HUDManageTimers().
getconsttable()["TIMER_DISABLE"] <- 0;
getconsttable()["TIMER_COUNTUP"] <- 1;
getconsttable()["TIMER_COUNTDOWN"] <- 2;
getconsttable()["TIMER_STOP"] <- 3;
getconsttable()["TIMER_SET"] <- 4;


/**
 * \brief Binds external data in an intuitive way.
 *
 * Suppose you want to display "[some_player] killed [another_player]".
 * E.g. "Luke killed Tiger!" To do that, you can pass in the following specifier:
 *
 * 	HUD.Item someVariable ( "{1} killed {2}!", "Luke", "Tiger" );
 *
 * The {n} specifies the argument number. "Luke" is the first argument, and "Tiger"
 * is the second argument. If you wanted to change the format string to say
 * "Tiger was killed by Luke!", you simply have to change the order like so:
 *
 * 	HUD.Item someVariable ( "{2} was killed by {1}!", "Luke", "Tiger" );
 *
 * You can also get fancy by using SetValue() directly without passing in any
 * default arguments. Here's an example:
 *
 *	HUD.Item someVariable ( "{Victim} was killed by {Attacker}!" );
 *	someVariable.SetValue ( "Attacker", "Luke" );
 *	someVariable.SetValue ( "Victim", "Tiger" );
 *
 * See the API documentation for in-depth examples and how-to.
 */
class ::VSLib.HUD.Item
{
	///////////////////////////////////////////////////////////////////
	// Meta functions
	///////////////////////////////////////////////////////////////////

	/**
	 * Creates the HUD item with a format string set to default values.
	 */
	constructor(formatStr, ...)
	{
		_formatstr = null;
		_binddata = {};
		_cachestr = null;
		_modded = true;
		_isbound = false;
		_flags = 0;
		_dynrefcount = 0;
		_hudmode = -1;
		_width = 0.0;
		_height = 0.0;
		_xpos = 0.0;
		_ypos = 0.0;
		_blinktimer = -1;
		_visibletimer = -1;

		SetFormatString(formatStr);

		for(local i = 0; i < vargv.len(); i++)
			SetValue(i+1, vargv[i]);
	}

	/**
	 * Returns the HUD element type.
	 */
	function _typeof()
	{
		return "_VSLib_HUD_Item";
	}


	///////////////////////////////////////////////////////////////////
	// Class functions
	///////////////////////////////////////////////////////////////////

	/**
	 * Sets a new format string
	 */
	function SetFormatString(formatStr)
	{
		_formatstr = formatStr;
	}

	/**
	 * Sets a token's value.
	 */
	function SetValue(key, value)
	{
		// Update cache
		_modded = true;

		// The token var
		local token = "{" + key + "}";

		// The current type of the value
		local newtype = typeof value;

		// If this token existed beforehand, get its previous type
		local prevtype = "";
		if (token in _binddata)
			prevtype = typeof _binddata[token];

		// If it was a function before, and it's not anymore, down the refcount
		if (prevtype == "function" && newtype != "function")
			_dynrefcount--;

		// Otherwise, if it wasn't a func before, but now it is, upcount it
		else if (prevtype != "function" && newtype == "function")
			_dynrefcount++;

		// Set the new value
		_binddata[token] <- value;
	}

	/**
	 * Get a token's value.
	 */
	function GetValue(key)
	{
		local token = "{" + key + "}";

		if (typeof _binddata[token] != "function")
			return _binddata[token];
		else
			return _binddata[token]();
	}

	/**
	 * Gets the modified token string
	 */
	function GetString()
	{
		if (!_modded && _dynrefcount <= 0)
			return _cachestr;

		_modded = false;
		_cachestr = _formatstr;
		_cachestr = ParseString(_cachestr);

		return _cachestr;
	}

	/**
	 * Sets the HUD slot for this object. A value between 0 through 14 (inclusive) or Valve's enums.
	 */
	function AttachTo(hudtype)
	{
		Detach();

		///////////////////////////////////////////////////////
		// Estimate the approx. sizes and locations
		///////////////////////////////////////////////////////

		local basew = _vguiBaseRes.width.tofloat();
		local baseh = _vguiBaseRes.height.tofloat();

		_width = _panelt[hudtype].width.tofloat() / basew;
		_height = _panelt[hudtype].height.tofloat() / baseh;
		_xpos = _panelt[hudtype].xpos.tofloat() / basew;
		_ypos = _panelt[hudtype].ypos.tofloat() / baseh;

		::VSLib.HUD.Set(hudtype, this);

		ChangeHUD(_xpos, _ypos, _width, _height);
	}

	/**
	 * Removes the HUD panel for this object
	 */
	function Detach()
	{
		if (IsBound())
			foreach (tval in ::VSLib.HUD._hud.Fields)
				if ("_vslib_item" in tval)
					if (tval._vslib_item == this)
					{
						::VSLib.HUD.Remove(tval.slot); // do not use _hudmode directly
						break;
					}
	}

	/**
	 * Returns true if this item is currently bound to a slot.
	 */
	function IsBound()
	{
		return _isbound;
	}

	/**
	 * Gets the object's flags
	 */
	function GetFlags()
	{
		return _flags;
	}

	/**
	 * Sets the object's flags
	 */
	function SetFlags(newFlags)
	{
		_flags = newFlags;

		if (IsBound())
			::VSLib.HUD._hud.Fields[_hudmode].flags <- newFlags;
	}

	/**
	 * Changes the alignment of the text
	 */
	function SetTextPosition(alignFlag)
	{
		_flags = _flags & ~(TextAlign.Left | TextAlign.Center | TextAlign.Right);
		SetFlags(_flags | alignFlag);
	}

	/**
	 * Stops blinking this object.
	 */
	function StopBlinking()
	{
		::VSLib.Timers.RemoveTimer(_blinktimer);
		_blinktimer = -1;
		SetFlags(_flags & ~(g_ModeScript.HUD_FLAG_BEEP | g_ModeScript.HUD_FLAG_BLINK));
	}

	/**
	 * Starts blinking this object.
	 */
	function StartBlinking()
	{
		::VSLib.Timers.RemoveTimer(_blinktimer);
		_blinktimer = -1;
		SetFlags(_flags | g_ModeScript.HUD_FLAG_BEEP | g_ModeScript.HUD_FLAG_BLINK);
	}

	/**
	 * Returns true if blinking.
	 */
	function IsBlinking()
	{
		return IsFlagSet(g_ModeScript.HUD_FLAG_BLINK);
	}

	/**
	 * Hides this object.
	 */
	function Hide()
	{
		::VSLib.Timers.RemoveTimer(_visibletimer);
		_visibletimer = -1;
		AddFlag(g_ModeScript.HUD_FLAG_NOTVISIBLE);
	}

	/**
	 * Shows this object.
	 */
	function Show()
	{
		::VSLib.Timers.RemoveTimer(_visibletimer);
		_visibletimer = -1;
		RemoveFlag(g_ModeScript.HUD_FLAG_NOTVISIBLE);
	}

	/**
	 * Returns true if this object is hidden.
	 */
	function IsHidden()
	{
		return IsFlagSet(g_ModeScript.HUD_FLAG_NOTVISIBLE);
	}

	/**
	 * Adds a flag.
	 */
	function AddFlag(flag)
	{
		SetFlags(_flags | flag);
	}

	/**
	 * Removes a flag.
	 */
	function RemoveFlag(flag)
	{
		SetFlags(_flags & ~flag);
	}

	/**
	 * Returns true if a flag is set.
	 */
	function IsFlagSet(flag)
	{
		return (_flags & flag) > 0;
	}

	/**
	 * Returns the slot of this object
	 */
	function GetSlot()
	{
		return _hudmode;
	}

	/**
	 * Resizes the HUD object
	 */
	function Resize(width, height)
	{
		if (IsBound() && (0.0 <= height) && (height <= 1.0) && (0.0 <= width) && (width <= 1.0))
			HUDPlace(_hudmode, _xpos, _ypos, (_width = width), (_height = height));
	}

	/**
	 * Resizes the HUD object's width
	 */
	function SetWidth(width)
	{
		if (IsBound() && (0.0 <= width) && (width <= 1.0))
			HUDPlace(_hudmode, _xpos, _ypos, (_width = width), _height);
	}

	/**
	 * Resizes the HUD object's height
	 */
	function SetHeight(height)
	{
		if (IsBound() && (0.0 <= height) && (height <= 1.0))
			HUDPlace(_hudmode, _xpos, _ypos, _width, (_height = height));
	}

	/**
	 * Repositions the HUD object
	 */
	function SetPosition(x, y)
	{
		if (IsBound() && (0.0 <= x) && (x <= 1.0) && (0.0 <= y) && (y <= 1.0))
			HUDPlace(_hudmode, (_xpos = x), (_ypos = y), _width, _height);
	}

	/**
	 * Repositions the HUD object's X position
	 */
	function SetPositionX(x)
	{
		if (IsBound() && (0.0 <= x) && (x <= 1.0))
			HUDPlace(_hudmode, (_xpos = x), _ypos, _width, _height);
	}

	/**
	 * Repositions the HUD object's Y position
	 */
	function SetPositionY(y)
	{
		if (IsBound() && (0.0 <= y) && (y <= 1.0))
			HUDPlace(_hudmode, _xpos, (_ypos = y), _width, _height);
	}

	/**
	 * Repositions and resizes the HUD object
	 */
	function ChangeHUD(x, y, width, height)
	{
		if (IsBound() && (0.0 <= height) && (height <= 1.0) && (0.0 <= width) && (width <= 1.0) && (0.0 <= x) && (x <= 1.0) && (0.0 <= y) && (y <= 1.0))
			HUDPlace(_hudmode, (_xpos = x), (_ypos = y), (_width = width), (_height = height));
	}

	/**
	 * Centers the HUD object in the middle of the screen without changing its Y coordinate
	 */
	function CenterHorizontal()
	{
		_xpos = (1.0 - _width) / 2;
		SetPositionX(_xpos);
	}

	/**
	 * Centers the HUD object in the middle of the screen without changing its X coordinate
	 */
	function CenterVertical()
	{
		_ypos = (1.0 - _height) / 2;
		SetPositionY(_ypos);
	}

	/**
	 * Centers the HUD object in the middle of the screen.
	 */
	function CenterScreen()
	{
		_ypos = (1.0 - _height) / 2;
		_xpos = (1.0 - _width) / 2;
		SetPosition(_xpos, _ypos);
	}

	/**
	 * Blinks the text for the specified time in seconds
	 */
	function BlinkTime(seconds)
	{
		StartBlinking();
		_blinktimer = ::VSLib.Timers.AddTimer(seconds, 0, @(hudobj) hudobj.StopBlinking(), this);
	}

	/**
	 * Shows the GUI panel for the specified time before hiding it again
	 */
	function ShowTime(seconds, detachAfter = false)
	{
		Show();

		local function _ShowFunc(params)
		{
			if (params.detach)
				params.hudobj.Detach();
			else
				params.hudobj.Hide();
		}

		_visibletimer = ::VSLib.Timers.AddTimer(seconds, 0, _ShowFunc, { hudobj = this, detach = detachAfter });
	}

	/**
	 * Returns the current position of the object
	 *
	 * @return A table with keys: x and y
	 */
	function GetPosition()
	{
		return {x = _xpos, y = _ypos};
	}

	/**
	 * Returns the current dimensions of the object
	 *
	 * @return A table with keys: width and height
	 */
	function GetSize()
	{
		return {width = _width, height = _height};
	}

	/**
	 * Returns the center point of the HUD object
	 */
	function GetCenterPoint()
	{
		return {x = _xpos + (_width / 2), y = _ypos + (_height / 2)};
	}

	/**
	 * It can be difficult to think in terms of a fraction (0.0 - 1.0),
	 * so this function attempts to scale native screen resolution positions
	 * to VGUI positions. For example, if you have a 1600 x 900 res screen,
	 * and you want to move the object to x = 400 and y = 300, this function
	 * will convert these coordinates to fractions between 0.0 - 1.0.
	 * The resulting movement should be the same in all screen resolutions
	 * because the calculations are proportional.
	 *
	 * @param x The X position to move to
	 * @param y The Y position to move to
	 * @param resx Your horizontal screen resolution (for example, 1024)
	 * @param resy Your vertical screen resolution (for example, 768)
	 */
	function SetPositionNative(x, y, resx, resy)
	{
		x = x.tofloat();
		y = y.tofloat();
		resx = resx.tofloat();
		resy = resy.tofloat();

		local basew = _vguiBaseRes.width.tofloat();
		local baseh = _vguiBaseRes.height.tofloat();

		SetPosition ( (x/(resx/basew))/basew, (y/(resy/baseh))/baseh );
	}

	/**
	 * @see SetPositionNative
	 * Does practically the same thing, but this time scales for width and height
	 * proportional to a screen resolution.
	 *
	 * @param width The new width
	 * @param height The new height
	 * @param resx Your horizontal screen resolution (for example, 1024)
	 * @param resy Your vertical screen resolution (for example, 768)
	 */
	function ResizeNative(width, height, resx, resy)
	{
		width = width.tofloat();
		height = height.tofloat();
		resx = resx.tofloat();
		resy = resy.tofloat();

		local basew = _vguiBaseRes.width.tofloat();
		local baseh = _vguiBaseRes.height.tofloat();

		Resize ( (width/(resx/basew))/basew, (height/(resy/baseh))/baseh );
	}

	/**
	 * @see SetPositionNative
	 * @see ResizeNative
	 *
	 * Basically combines SetPositionNative() and ResizeNative()
	 *
	 * @param x The X position to move to
	 * @param y The Y position to move to
	 * @param width The new width
	 * @param height The new height
	 * @param resx Your horizontal screen resolution (for example, 1024)
	 * @param resy Your vertical screen resolution (for example, 768)
	 */
	function ChangeHUDNative(x, y, width, height, resx, resy)
	{
		width = width.tofloat();
		height = height.tofloat();
		resx = resx.tofloat();
		resy = resy.tofloat();
		x = x.tofloat();
		y = y.tofloat();

		local basew = _vguiBaseRes.width.tofloat();
		local baseh = _vguiBaseRes.height.tofloat();

		ChangeHUD ( (x/(resx/basew))/basew, (y/(resy/baseh))/baseh, (width/(resx/basew))/basew, (height/(resy/baseh))/baseh );
	}

	/**
	 * Parses the input string.
	 */
	 function ParseString(str)
	 {
		foreach (bindidx, bindval in _binddata)
			str = ::VSLib.Utils.StringReplace(str, bindidx.tostring(), (typeof bindval == "function") ? bindval().tostring() : bindval.tostring());
		return str;
	 }



	///////////////////////////////////////////////////////////////////
	// Class variables
	///////////////////////////////////////////////////////////////////
	_formatstr = null;
	_binddata = {};
	_cachestr = null;
	_modded = true;
	_isbound = false;
	_flags = 0;
	_dynrefcount = 0;
	_hudmode = -1;
	_width = 0.0;
	_height = 0.0;
	_xpos = 0.0;
	_ypos = 0.0;
	_blinktimer = -1;
	_visibletimer = -1;
}


/**
 * Binds a HUD item to a Valve panel
 */
function VSLib::HUD::Set(hudtype, item)
{
	VSLib.HUD.Remove(hudtype);
	item._isbound = true;
	item._hudmode = hudtype;
	::VSLib.HUD._hud.Fields[hudtype] <- { slot = hudtype, flags = item.GetFlags(), datafunc = @() item.GetString(), _vslib_item = item.weakref() }
}

/**
 * Removes any HUD item bound to a slot
 */
function VSLib::HUD::Remove(hudtype)
{
	foreach (idx, row in ::VSLib.HUD._hud.Fields)
	{
		if (row.slot == hudtype)
		{
			if ("_vslib_item" in row)
			{
				row._vslib_item._isbound = false;
				row._vslib_item._hudmode = -1;
			}

			delete ::VSLib.HUD._hud.Fields[idx];
		}
	}
}

/**
 * Returns the item that is currently bound
 */
function VSLib::HUD::Get(hudtype)
{
	if (hudtype in ::VSLib.HUD._hud.Fields)
		if ("_vslib_item" in ::VSLib.HUD._hud.Fields[hudtype])
			return ::VSLib.HUD._hud.Fields[hudtype]._vslib_item;
	return null;
}

/**
 * Returns the HUD layout table
 */
function VSLib::HUD::GetLayout()
{
	return ::VSLib.HUD._hud.weakref();
}


// Load the HUD table
HUDSetLayout( ::VSLib.HUD._hud );


// Add a weak reference to the global table.
::HUD <- ::VSLib.HUD.weakref();
