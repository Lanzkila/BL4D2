"Resource/UI/HUD/ProgressBar.res"
{
	"BackgroundImage"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"BackgroundImage"
		"xpos"	"0"
		"ypos"	"0"
		"wide"	"217"
		"tall"	"54"
		"zpos"	"-1"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"
		"image"	"hud/progressbar_bg"
		"drawColor"	"80 76 82 255"
	}
	
	"BarLabel"
	{
		"ControlName"	"Label"
		"fieldName"	"BarLabel"
		"xpos"	"31"
		"ypos"	"7"
		"wide"	"232"
		"tall"	"9"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	""
		"textAlignment"	"west"
		"dulltext"	"0"
		"brighttext"	"0"
		"font"	"MenuTitle_DropShadowSmall"
		"fgcolor_override" "White"
        "allcaps"   "1"
	}
	
	"Bar"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"Bar"
		"xpos"	"26"
		"ypos"	"19"
		"wide"	"182"
		"tall"	"30"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"
		"image"	"vgui/hud/progressbar_fill"
	}

	"AwardIcon"
	{
		"ControlName"	"CIconPanel"
		"fieldName"	"AwardIcon"
		"xpos"	"7"
		"ypos"	"7"
		"wide"	"20"
		"tall"	"20"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"
		"icon"	"icon_healing"
	}

	"Subtext"
	{
		"ControlName"	"Label"
		"fieldName"	"Subtext"
		"xpos"	"7"
		"ypos"	"23"
		"wide"	"235"
		"tall"	"24"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	""
		"textAlignment"	"west"
		"font"	"PlayerDisplayNameSmall"
		"fgcolor_override" "White"	
	}
}